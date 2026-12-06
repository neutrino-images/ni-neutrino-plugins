
--[[ The Tuxbox Copyright

 Copyright 2019 Markus Volk

 Redistribution and use in source and binary forms, with or without modification,
 are permitted provided that the following conditions are met:

 Redistributions of source code must retain the above copyright notice, this list
 of conditions and the following disclaimer. Redistributions in binary form must
 reproduce the above copyright notice, this list of conditions and the following
 disclaimer in the documentation and/or other materials provided with the distribution.

 THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS ``AS IS`` AND ANY EXPRESS OR IMPLIED
 WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE IMPLIED WARRANTIES OF MERCHANTABILITY
 AND FITNESS FOR A PARTICULAR PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT
 HOLDER OR CONTRIBUTORS BE LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL,
 EXEMPLARY, OR CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
 SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION)
 HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
 OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE OF THIS
 SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

 The views and conclusions contained in the software and documentation are those of the
 authors and should not be interpreted as representing official policies, either expressed
 or implied, of the Tuxbox Project.]]

n = neutrino()
fh = filehelpers.new()

tmp = "/tmp/logoupdate"
this_dir = debug.getinfo(1,"S").source:sub(2):match("(.*/)")
bgimage = this_dir .. "logoupdater.png"
logo_source = tmp .. "/logos"
logo_event_source = tmp .. "/logos-events"
logo_popup_source = tmp .. "/logos-popup"
logolinker = tmp .. "/logo-links/logo-linker.sh"
logo_intro = tmp .. "/logo-intro/lua-version"
logodb = tmp .. "/logo-links/logo-links.db"
logoupdater_cfg = DIR['DATADIR_VAR'] .. "/config/logoupdater.cfg"

local has_posix, posix = pcall(require, "posix")

neutrino_conf = configfile.new()
neutrino_conf:loadConfig(DIR['CONFIGDIR'] .. "/neutrino.conf")
lang = neutrino_conf:getString("language", "english")
timing_menu = neutrino_conf:getInt32("timing.menu", 240)
osd_resolution = neutrino_conf:getInt32("osd_resolution", 1)

-- Plugin version (calendar year.month.patch); the patch is bumped by CI
-- from the v{year}.{month} anchor tag. tagit rewrites the three numbers.
local ver_major = 2026
local ver_minor = 12
local ver_micro = 0
local version = ver_major .. "." .. ver_minor .. "." .. ver_micro

caption = "Logo Updater " .. version

local function shq(s)
	return ("%q"):format(tostring(s or ""))
end

local function normalize_exec(raw)
	if type(raw) == "boolean" then return raw end
	return raw == 0
end

local function execute_command(command)
	io.write(string.format("execute: %s\n", command))
	local out_path = "/tmp/lua_execute_tmp_file"
	local err_path = out_path .. ".err"
	local raw = os.execute(command .. " >" .. out_path .. " 2>" .. err_path)
	local ok = normalize_exec(raw)
	local fo = io.open(out_path, "r")
	local stdout = fo and fo:read("*all") or ""
	if fo then fo:close() end
	local fe = io.open(err_path, "r")
	local stderr = fe and fe:read("*all") or ""
	if fe then fe:close() end
	return ok, stdout, stderr
end

-- Stream command output line-by-line for live progress feedback.
-- Exit code is captured via a __RC=$? sentinel because io.popen :close()
-- semantics differ between Lua 5.1 and 5.2+.
local function execute_command_streaming(command, on_line)
	io.write(string.format("execute: %s\n", command))
	local p = io.popen(command .. " 2>&1; echo __RC=$?", "r")
	if not p then return false end
	local rc = -1
	for line in p:lines() do
		local m = line:match("^__RC=(%-?%d+)$")
		if m then
			rc = tonumber(m)
		elseif on_line then
			on_line(line)
		end
	end
	p:close()
	return rc == 0
end

-- Count items rsync will actually report during the real run by replaying
-- the same command with --dry-run and counting itemized lines. This gives
-- a max value that exactly matches the live tick stream.
local function count_rsync_items(dry_cmd)
	local p = io.popen(dry_cmd .. " 2>/dev/null")
	if not p then return 0 end
	local n = 0
	for line in p:lines() do
		if line:match("^[<>ch%.%*]") then n = n + 1 end
	end
	p:close()
	return n
end

-- Approximate upper bound for the linker step: number of non-comment,
-- non-empty entries in logo-links.db. Actual symlink count may be lower
-- when the linker skips entries (e.g. logo .png missing).
local function count_link_items(db_path)
	if not db_path or db_path == "" then return 0 end
	local p = io.popen(
		"grep -cE '^[[:space:]]*[^#;[:space:]]' " .. shq(db_path)
		.. " 2>/dev/null")
	if not p then return 0 end
	local s = p:read("*all") or ""
	p:close()
	return tonumber(s) or 0
end

local function sleep(sec)
	if has_posix and posix.sleep then
		posix.sleep(sec)
	else
		os.execute("sleep " .. tonumber(sec))
	end
end

function exists(file)
	if fh:exist(file, "f") == false then
		io.write(string.format("NOTE: file %s does not exist...\n", file))
		return false
	end
	return true
end

function isdir(path)
	if fh:exist(path, "d") == false then
		io.write(string.format("NOTE: path %s does not exist...\n", path))
		return false
	end
	return true
end

local function ensure_dir(path)
	if not path or path == "" then return false end
	if fh:exist(path, "d") then return true end
	local ok = execute_command("mkdir -p " .. shq(path))
	return ok and fh:exist(path, "d") == true
end

-- Mirrors Neutrino's own logo search order:
--   logo_hdd_dir -> LOGODIR_VAR -> LOGODIR
-- (see pictureviewer.cpp). Creates the user-configured dir on demand so
-- a fresh install with a missing logo_hdd_dir still succeeds.
-- Path is taken straight from neutrino.conf; the plugin never persists
-- its own logo path.
local function resolve_logo_dir(conf)
	local neutrino_path = conf:getString("logo_hdd_dir", "")
	local candidates = {
		{ source = "neutrino.conf (logo_hdd_dir)", path = neutrino_path },
		{ source = "LOGODIR_VAR",                  path = DIR['LOGODIR_VAR'] },
		{ source = "LOGODIR",                      path = DIR['LOGODIR'] },
	}
	for _, c in ipairs(candidates) do
		if c.path and c.path ~= "" then
			if ensure_dir(c.path) then
				io.write(string.format(
					"logoupdater: using logo dir %q (source: %s)\n",
					c.path, c.source))
				return c.path
			else
				io.write(string.format(
					"logoupdater: WARNING candidate %q (source: %s) is unusable, trying next\n",
					c.path, c.source))
			end
		end
	end
	io.write(string.format(
		"logoupdater: WARNING falling back to hardcoded %q\n", DIR['LOGODIR']))
	return DIR['LOGODIR']
end

-- Migrates image files AND image-named symlinks from old_dir to new_dir
-- when the user changed the Neutrino logo path. Scope and policy:
--   * Image-named entries only: *.png, *.jpg, *.jpeg, *.gif
--     (both regular files and symlinks — see plan "Symlink handling")
--   * Skip if old_dir is empty, equal to new_dir, missing, or a system
--     default (LOGODIR / LOGODIR_VAR — those are shared/read-only).
--   * Conflict handling honors keep_files:
--       keep_files=0 -> overwrite destination, source is removed
--       keep_files=1 -> if dest exists and is byte-identical, just remove
--                       source; if dest exists and differs, leave both;
--                       if dest missing, plain move
--     Symlinks always take the keep_files=0 path: cmp on a link compares
--     the dereferenced target, which conflates link vs. file equality.
--     A duplicate-named link in the destination is overwritten unless
--     keep_files=1 AND the dest is a real file (in which case we skip).
--   * After moves, empty subdirectories under old_dir are pruned.
--   * Some symlinks may break (absolute targets into old_dir). User is
--     advised to re-run the in-plugin update to refresh them.
local function migrate_logos(old_dir, new_dir, keep_files)
	if not old_dir or old_dir == "" then return end
	if old_dir == new_dir then return end
	if old_dir == DIR['LOGODIR'] or old_dir == DIR['LOGODIR_VAR'] then
		io.write(string.format(
			"logoupdater: skipping migration from system default %q\n", old_dir))
		return
	end
	if not isdir(old_dir) then return end
	if not isdir(new_dir) then
		io.write(string.format(
			"logoupdater: migration target %q missing, skipping\n", new_dir))
		return
	end

	io.write(string.format(
		"logoupdater: migrating image files and symlinks from %q to %q (keep_files=%d)\n",
		old_dir, new_dir, keep_files or 0))

	-- Collect candidate image-named entries: regular files OR symlinks.
	-- Case-insensitive extension match.
	local find_cmd = string.format(
		"find %s \\( -type f -o -type l \\) "
		.. "\\( -iname '*.png' -o -iname '*.jpg' "
		.. "-o -iname '*.jpeg' -o -iname '*.gif' \\) -print",
		shq(old_dir))
	local ok_find, find_out = execute_command(find_cmd)
	if not ok_find then
		io.write("logoupdater: migration scan failed, skipping\n")
		return
	end

	local moved, skipped, removed, links_moved = 0, 0, 0, 0
	for src in string.gmatch(find_out or "", "[^\n]+") do
		-- Compute path relative to old_dir to mirror structure under new_dir.
		local rel = src:sub(#old_dir + 2) -- strip "old_dir/"
		local dst = new_dir .. "/" .. rel
		local dst_parent = string.match(dst, "(.+)/[^/]+$")
		if dst_parent then ensure_dir(dst_parent) end

		-- Distinguish symlink vs regular file at source. fh:exist with "f"
		-- follows symlinks, so we probe via shell: test -L for "is a link".
		local is_link = execute_command("test -L " .. shq(src))

		if fh:exist(dst, "f") then
			if keep_files == 1 and not is_link then
				-- Byte-identical regular file already in destination?
				-- Then the source is redundant; remove it.
				local same = execute_command("cmp -s " .. shq(src) .. " " .. shq(dst))
				if same then
					execute_command("rm -f " .. shq(src))
					removed = removed + 1
				else
					io.write(string.format(
						"logoupdater: keep_files=1, dest %q differs, leaving source in place\n",
						dst))
					skipped = skipped + 1
				end
			else
				-- keep_files=0, or source is a symlink: overwrite/move.
				execute_command("mv -f " .. shq(src) .. " " .. shq(dst))
				if is_link then links_moved = links_moved + 1
				else moved = moved + 1 end
			end
		else
			execute_command("mv -f " .. shq(src) .. " " .. shq(dst))
			if is_link then links_moved = links_moved + 1
			else moved = moved + 1 end
		end
	end

	-- Prune any now-empty subdirectories under old_dir. Use empty-only
	-- delete so directories that still hold non-image content survive.
	execute_command("find " .. shq(old_dir) ..
		" -mindepth 1 -type d -empty -delete")
	-- Try to remove the top-level old_dir itself if it is now empty; ignore
	-- failure (rmdir refuses non-empty dirs, which is fine).
	execute_command("rmdir " .. shq(old_dir) .. " 2>/dev/null || true")

	io.write(string.format(
		"logoupdater: migration done — files-moved=%d, links-moved=%d, "
			.. "dup-removed=%d, skipped=%d\n",
		moved, links_moved, removed, skipped))
	if links_moved > 0 then
		io.write("logoupdater: NOTE symlinks with absolute targets into the old "
			.. "directory may now be broken. Re-run the in-plugin update to "
			.. "regenerate them if any logos appear missing.\n")
	end
end

logodir = resolve_logo_dir(neutrino_conf)

locale = {}
locale["deutsch"] = {
fetch_source = "Die aktuellen Logos werden geladen",
fetch_failed = "Download fehlgeschlagen",
copy_logos = "Die Logos werden ins Logoverzeichnis kopiert",
copy_failed = "Kopieren fehlgeschlagen",
copy_eventlogos = "Die Event-Logos werden ins Logoverzeichnis kopiert",
copy_popuplogos = "Die Popup-Logos werden ins Logoverzeichnis kopiert",
link_logos = "Es werden benötigte Links erstellt",
link_failed = "Erstellen der Links fehlgeschlagen",
cleanup = "Temporäre Dateien werden gelöscht",
cleanup_failed = "Temporäre Dateien konnten nicht entfernt werden",
menu_options = "Einstellungen",
menu_update = "Update starten",
yes = "ja",
no = "nein",
cfg_popup = "Popup Logos installieren",
cfg_event = "Event Logos installieren",
cfg_git = "Git für den Download verwenden",
cfg_keep = "Bestehende Dateien behalten",
msg_end = "Logos wurden erfolgreich nach %s installiert",
confirm_text = "Logos werden installiert nach:\n\n%s\n\nFortfahren?",
}
locale["english"] = {
fetch_source = "The latest logos are getting downloaded.",
fetch_failed = "Download failed",
copy_logos = "Copy logos to its destination",
copy_failed = "Copying data failed",
copy_eventlogos = "Copying eventlogos",
copy_popuplogos = "Copying popuplogos",
link_logos = "Creating needed links",
link_failed = "Linking failed",
cleanup = "Cleanup temporary files",
cleanup_failed = "Cleanup data failed",
menu_options = "Options",
menu_update = "Start update",
yes = "yes",
no = "no",
cfg_popup = "Install popup logos",
cfg_event = "Install event logos",
cfg_git = "Use git for downloading",
cfg_keep = "Keep existing files",
msg_end = "Logos were successfully installed into %s",
confirm_text = "Logos will be installed into:\n\n%s\n\nContinue?",
}

-- The plugin only ships deutsch/english; fall back so a box configured with
-- any other language (nederlands, slovak, ...) does not crash on locale[lang].
if not locale[lang] then lang = "english" end

local function create_logoupdater_cfg()
	local cfg_dir = string.match(logoupdater_cfg, "(.+)/[^/]+$")
	if cfg_dir and not isdir(cfg_dir) then
		fh:mkdir(cfg_dir)
	end

	local f = io.open(logoupdater_cfg, "w")
	if not f then
		io.write(string.format("ERROR: unable to open %s for writing\n", logoupdater_cfg))
		return false
	end
	f:write("eventlogos=1\n")
	f:write("popuplogos=0\n")
	f:write("use_git=0\n")
	f:write("keep_files=0\n")
	f:write("last_logodir=\n")
	f:close()
	return true
end

if not exists(logoupdater_cfg) then
	create_logoupdater_cfg()
end

local function get_cfg_value(str)
	if not exists(logoupdater_cfg) then
		return 0
	end

	local value = 0
	for line in io.lines(logoupdater_cfg) do
		if line:match("^" .. str .. "=") then
			local _, j = string.find(line, str .. "=")
			value = tonumber(string.sub(line, j+1, #line)) or 0
			break
		end
	end
	return value
end

local function get_cfg_string(str, default)
	if not exists(logoupdater_cfg) then
		return default or ""
	end
	for line in io.lines(logoupdater_cfg) do
		if line:match("^" .. str .. "=") then
			local _, j = string.find(line, str .. "=")
			return string.sub(line, j + 1, #line)
		end
	end
	return default or ""
end

local function set_cfg_value(key, value)
	local lines = {}
	local found = false
	if exists(logoupdater_cfg) then
		for line in io.lines(logoupdater_cfg) do
			if line:match("^" .. key .. "=") then
				line = key .. "=" .. tostring(value)
				found = true
			end
			table.insert(lines, line)
		end
	end
	if not found then
		table.insert(lines, key .. "=" .. tostring(value))
	end
	local f = io.open(logoupdater_cfg, "w")
	if not f then
		io.write(string.format("ERROR: unable to open %s for writing\n", logoupdater_cfg))
		return false
	end
	for _, l in ipairs(lines) do f:write(l, "\n") end
	f:close()
	return true
end

-- Reconcile the resolved logo dir with the path used on the previous run.
-- The plugin never exposes a path setting of its own — logodir always
-- comes from neutrino.conf. last_logodir is internal bookkeeping so we
-- can move orphaned image files when the user changes the Neutrino path.
local last_logodir = get_cfg_string("last_logodir", "")
if last_logodir == "" then
	-- First run after the update introducing last_logodir — no prior
	-- path recorded. Just remember the current path; never speculatively
	-- migrate, because we have no trustworthy "previous" state.
	set_cfg_value("last_logodir", logodir)
elseif last_logodir ~= logodir then
	io.write(string.format(
		"logoupdater: logo dir changed (%q -> %q), running migration\n",
		last_logodir, logodir))
	migrate_logos(last_logodir, logodir, get_cfg_value("keep_files"))
	set_cfg_value("last_logodir", logodir)
end

if get_cfg_value("use_git") == 1 then
	logo_url = "https://github.com/neutrino-images/ni-logo-stuff"
else
	logo_url = "https://codeload.github.com/neutrino-images/ni-logo-stuff/zip/master"
end

local function show_error(msg)
	local hb = hintbox.new { title = caption, icon = "settings", text = msg }
	hb:paint()
	sleep(3)
	hb:hide()
end

local function download_logos()
	local ok
	if get_cfg_value("use_git") == 1 then
		ok = execute_command("git clone " .. logo_url .. " " .. shq(tmp))
	else
		local zip = tmp .. ".zip"
		ok = execute_command("curl " .. logo_url .. " -o " .. shq(zip))
		if ok then
			if not fh:exist(tmp, "d") then
				execute_command("mkdir -p " .. shq(tmp))
			end
			ok = execute_command("unzip -x " .. shq(zip) .. " -d " .. shq(tmp))
			if ok then
				-- The GitHub zip wraps everything in a single top-level
				-- directory (<repo>-<branch>). Flatten it into tmp so the
				-- copy step finds logos/ directly. Done in the shell because
				-- luaposix is optional and absent on some Neutrino builds
				-- (e.g. the generic-pc build); the previous posix.glob path
				-- silently skipped the flatten there, leaving the archive
				-- unflattened and making the copy step fail.
				execute_command("for d in " .. shq(tmp) .. "/*/; do " ..
					"[ -d \"$d\" ] || continue; " ..
					"mv -f \"$d\"* " .. shq(tmp) .. "/ 2>/dev/null; " ..
					"rmdir \"$d\" 2>/dev/null; " ..
					"done")
			end
			execute_command("rm -rf " .. shq(zip))
		end
	end
	if not ok then
		show_error(locale[lang].fetch_failed)
		return false
	end
	return true
end

function start_update()
	chooser:hide()

	local res = messagebox.exec{
		title = caption,
		icon = "settings",
		text = string.format(locale[lang].confirm_text, logodir),
		buttons = {"yes", "no"},
		default = "yes",
		timeout = -1,
	}
	if res ~= "yes" then return end

	local total = 2 -- fetch + copy_logos always run
	if get_cfg_value("eventlogos") == 1 then total = total + 1 end
	if get_cfg_value("popuplogos") == 1 then total = total + 1 end
	total = total + 2 -- link + cleanup

	if isdir(tmp) then
		execute_command("rm -rf " .. shq(tmp))
	end

	local pw = cprogresswindow.new{ name = caption }
	pw:paint{}

	-- Global bar runs at 1000-units per step so we can update it
	-- fractionally during streaming steps for smooth motion between
	-- step boundaries.
	local current = 0
	local gmax = total * 1000
	local function set_global(frac, txt)
		-- frac in [0,1] within the current step
		local prog = (current - 1) * 1000 + math.floor(frac * 1000)
		if prog < 0 then prog = 0 end
		if prog > gmax then prog = gmax end
		pw:showGlobalStatus{ prog = prog, max = gmax, statusText = txt }
	end
	local function begin_step(key)
		current = current + 1
		local txt = locale[lang][key]
		set_global(0, txt)
		pw:showLocalStatus{ prog = 0, max = 100, statusText = txt }
		return txt
	end
	local function finish_step(txt)
		pw:showLocalStatus{ prog = 100, max = 100, statusText = txt }
		set_global(1, txt)
	end
	local function fail(err_key)
		pw:hide()
		show_error(locale[lang][err_key])
	end

	local txt = begin_step("fetch_source")
	if not download_logos() then pw:hide(); return end
	finish_step(txt)

	local delete = ""
	if get_cfg_value("keep_files") == 0 then delete = "--delete " end

	local function rsync_step(key, src_arg, err_key)
		local stxt = begin_step(key)
		local rsync_args = "rsync -rlpgoD --size-only -i " .. delete
				.. src_arg .. " " .. shq(logodir)
		local max = count_rsync_items(rsync_args .. " --dry-run")
		if max < 1 then max = 1 end
		local done = 0
		local ok = execute_command_streaming(rsync_args, function(line)
			-- rsync -i prints one itemized line per touched file
			if line:match("^[<>ch%.%*]") then
				done = done + 1
				if done > max then done = max end
				pw:showLocalStatus{ prog = done, max = max,
						statusText = stxt }
				set_global(done / max, stxt)
			end
		end)
		if not ok then fail(err_key); return false end
		finish_step(stxt)
		return true
	end

	if not rsync_step("copy_logos",
			shq(logo_source .. "/"), "copy_failed") then
		return
	end

	if get_cfg_value("eventlogos") == 1 then
		if not rsync_step("copy_eventlogos",
				shq(logo_event_source) .. "/*", "copy_failed") then
			return
		end
	end

	if get_cfg_value("popuplogos") == 1 then
		if not rsync_step("copy_popuplogos",
				shq(logo_popup_source) .. "/*", "copy_failed") then
			return
		end
	end

	-- todo: implement lua-filesystem to improve linking performance
	txt = begin_step("link_logos")
	-- Upstream logo-linker.sh ships the per-symlink echo commented out,
	-- so the success path is silent. Unmute it on the downloaded copy
	-- to feed the local bar.
	execute_command("sed -i 's/^[[:space:]]*#echo \"linking/echo \"linking/' "
			.. shq(logolinker))
	local lmax = count_link_items(logodb)
	if lmax < 1 then lmax = 1 end
	local ldone = 0
	local link_ok = execute_command_streaming(
			shq(logolinker) .. " " .. shq(logodb) .. " " .. shq(logodir),
			function(line)
				if line:match("^linking ") then
					ldone = ldone + 1
					if ldone > lmax then ldone = lmax end
					pw:showLocalStatus{ prog = ldone, max = lmax,
							statusText = txt }
					set_global(ldone / lmax, txt)
				end
			end)
	if not link_ok then fail("link_failed"); return end
	finish_step(txt)

	txt = begin_step("cleanup")
	if not execute_command("rm -rf " .. shq(tmp)) then
		fail("cleanup_failed"); return
	end
	finish_step(txt)

	pw:hide()

	messagebox.exec{ title = caption,
		text = string.format(locale[lang].msg_end, logodir),
		buttons = {"ok"}, timeout = 6 }
end

local function write_cfg(_, v, key)
	local new = (v == locale[lang].yes) and "1" or "0"
	local lines = {}
	for line in io.lines(logoupdater_cfg) do
		if line:match("^" .. key .. "=") then
			line = key .. "=" .. new
		end
		table.insert(lines, line)
	end
	local f = assert(io.open(logoupdater_cfg, "w"))
	for _, l in ipairs(lines) do f:write(l, "\n") end
	f:close()
end

function eventlogos_cfg(k, v)
	write_cfg(k, v, "eventlogos")
end

function popuplogos_cfg(k, v)
	write_cfg(k, v, "popuplogos")
end

function use_git_cfg(k, v)
	write_cfg(k, v, "use_git")
end

function keep_files_cfg(k, v)
	write_cfg(k, v, "keep_files")
end

local function chooser_pair(current)
	local opt = { locale[lang].yes, locale[lang].no }
	if current == 1 then
		return { opt[1], opt[2] }
	else
		return { opt[2], opt[1] }
	end
end

function options()
	chooser:hide()
	local m = menu.new{ name = locale[lang].menu_options }
	m:addItem{ type = "back" }
	m:addItem{ type = "separatorline" }
	m:addItem{ type = "chooser", action = "eventlogos_cfg",
		options = chooser_pair(get_cfg_value("eventlogos")),
		id = "ID1", icon = 1, directkey = RC["1"], name = locale[lang].cfg_event }
	m:addItem{ type = "chooser", action = "popuplogos_cfg",
		options = chooser_pair(get_cfg_value("popuplogos")),
		id = "ID2", icon = 2, directkey = RC["2"], name = locale[lang].cfg_popup }
	m:addItem{ type = "chooser", action = "use_git_cfg",
		options = chooser_pair(get_cfg_value("use_git")),
		id = "ID3", icon = 3, directkey = RC["3"], name = locale[lang].cfg_git }
	m:addItem{ type = "chooser", action = "keep_files_cfg",
		options = chooser_pair(get_cfg_value("keep_files")),
		id = "ID4", icon = 4, directkey = RC["4"], name = locale[lang].cfg_keep }
	m:exec()
	main()
end

function main()
	local chooser_dx = n:scale2Res(560)
	local chooser_dy = n:scale2Res(350)
	local chooser_x = SCREEN.OFF_X + (((SCREEN.END_X - SCREEN.OFF_X) - chooser_dx) / 2)
	local chooser_y = SCREEN.OFF_Y + (((SCREEN.END_Y - SCREEN.OFF_Y) - chooser_dy) / 2)

	chooser = cwindow.new {
		name = caption,
		x = chooser_x,
		y = chooser_y,
		dx = chooser_dx,
		dy = chooser_dy,
		icon = "settings",
		has_shadow = true,
		btnGreen = locale[lang].menu_update,
		btnRed = locale[lang].menu_options
	}

	chooser:setBodyImage{ image_path = bgimage }
	chooser:paint()

	local i = 0
	local d = 500 -- ms
	local t = (timing_menu * 1000) / d
	if t == 0 then
		t = -1 -- no timeout
	end
	local colorkey = nil
	local msg, data
	repeat
		i = i + 1
		msg, data = n:GetInput(d)
		if msg == RC['red'] then
			options()
			colorkey = true
		elseif msg == RC['green'] then
			start_update()
			colorkey = true
		end
	until msg == RC['home'] or colorkey or i == t
	chooser:hide()
end

main()
