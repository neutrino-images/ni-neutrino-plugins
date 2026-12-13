--[[
	TIERWELT live-App
	Vers.: 0.5
	Copyright
        (C) 2020 fritz

        Addon Description:
        The addon evaluates Videos from the Tierwelt-live.de Homepage and 
        provides the videos for playing with the neutrino media player on.

        This addon is not endorsed, certified or otherwise approved in any 
        way by Doclights GmbH.

        The plugin respects Doclights's General Terms and Conditions of Use, 
        which prohibits the publishing or making publicly available of any 
        software, app or similar which allows the livestream / videos to 
        be fully or partially definitely and permanently downloaded.

	License: GPL

	This program is free software; you can redistribute it and/or
	modify it under the terms of the GNU General Public
	License as published by the Free Software Foundation; either
	version 2 of the License, or (at your option) any later version.

	This program is distributed in the hope that it will be useful,
	but WITHOUT ANY WARRANTY; without even the implied warranty of
	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the GNU
	General Public License for more details.

	You should have received a copy of the GNU General Public
	License along with this program; if not, write to the
	Free Software Foundation, Inc., 51 Franklin St, Fifth Floor,
	Boston, MA  02110-1301, USA.

        Copyright (C) for the linked videos and for the TIERWELT live -Logo by Doclights GmbH, Hamburg or the respective owners!
]]

local json = require "json"

-- The site's REST API is published in versions: version.json names the
-- current one, which is part of every path below restapi/.
local versionUrl = "https://twl-ivms2-restapi.s3.amazonaws.com/version.json"
local apiBase = "https://d36olg7tmj6zg3.cloudfront.net/"
local mediaBase = "https://cdn-media.tierwelt-live.de/"
local restapi = nil
local cache = {}
local menus = {}

local epg = ""
local title = ""

--Objekte
function script_path()
	local str = debug.getinfo(2, "S").source:sub(2)
	return str:match("(.*/)")
end

function init()
	n = neutrino();
	tierwelt = script_path() .. "tierwelt_hint.png"
end

function getdata(Url)
	if Url == nil then return nil end
	if Curl == nil then
		Curl = curl.new()
	end
	local ret, data = Curl:download{url=Url,A="Mozilla/5.0;",followRedir=true}
	if ret == CURL.OK then
		return data
	else
		return nil
	end
end

function decodejson(data)
	if data == nil then return nil end
	local ok, t = pcall(function() return json:decode(data) end)
	if ok and type(t) == "table" then
		return t
	end
	return nil
end

-- an object of the API, e.g. "channels/7968"; nil if it does not exist
function getjson(path)
	if cache[path] == nil then
		cache[path] = decodejson(getdata(restapi .. path .. ".json"))
	end
	return cache[path]
end

function init_api()
	local t = decodejson(getdata(versionUrl))
	if t == nil or t.version_name == nil then
		return false
	end
	restapi = apiBase .. t.version_name .. "/restapi/"
	return true
end

-- Duration
function msec_to_min(_string)
	local seconds = tonumber(_string/1000) -- json therefore returns time in msec
		if seconds <= 0 then
		return "00:00:00";
	else
		hours = string.format("%02.f", math.floor(seconds/3600));
		mins = string.format("%02.f", math.floor(seconds/60 - (hours*60)));
		secs = string.format("%02.f", math.floor(seconds - hours*3600 - mins *60));
--		return hours..":"..mins..":"..secs -- hours, minutes and seconds are displayed
		return " " ..mins.. " Min." -- only minutes are displayed, default
	end
end

function epgInfo (xres, yres, aspectRatio, framerate)
	if #epg < 1 then return end
	local dx = 700;
	local dy = 400;
	local x = 290;
	local y = 0;

	local hw = n:getRenderWidth(FONT['MENU'],title) + 20
	if hw > 400 then
		dy = hw
	end
	if dy >  SCREEN.END_X - SCREEN.OFF_X - 20 then
		dy = SCREEN.END_X - SCREEN.OFF_X - 20
	end
	local wh = cwindow.new{x=x, y=y, dx=dx, dy=dy, title="TIERWELT live", icon=tierwelt, has_shadow="true", show_header="true", show_footer="false"};  -- with out footer
	dy = dy + wh:headerHeight()

	local ct = ctext.new{parent=wh, x=20, y=0, dx=0, dy=dy, text = epg, font_text=FONT['MENU'], mode = "ALIGN_SCROLL | DECODE_HTML"};
 	h = ct:getLines() * n:FontHeight(FONT['MENU'])
	h = (ct:getLines() +4) * n:FontHeight(FONT['MENU'])
	if h > SCREEN.END_Y - SCREEN.OFF_Y -20 then
		h = SCREEN.END_Y - SCREEN.OFF_Y -20
	end
 	wh:setDimensionsAll(x,y,dx,h)
        ct:setDimensionsAll(20,0,dx-40,h)
	wh:setCenterPos{3}
	wh:paint()

	repeat
		msg, data = n:GetInput(500)
		if msg == RC.up or msg == RC.page_up then
			ct:scroll{dir="up"};
		elseif msg == RC.down or msg == RC.page_down then
			ct:scroll{dir="down"};
		end
	until msg == RC.ok or msg == RC.home
	wh:hide()
end

function godirectkey(d)
	if d  == nil then return d end
	local  _dkey = ""
	if d == 1 then
		_dkey = RC.red
	elseif d == 2 then
		_dkey = RC.green
	elseif d == 3 then
		_dkey = RC.yellow
	elseif d == 4 then
		_dkey = RC.blue
	elseif d < 14 then
		_dkey = RC[""..d - 4 ..""]
	elseif d == 14 then
		_dkey = RC["0"]
	else
		-- rest
		_dkey = ""
	end
	return _dkey
end

function with_hint(text, f)
	local h = hintbox.new{caption="TIERWELT live", text=text}
	h:paint()
	local r = f()
	h:hide()
	return r
end

function error_box(text)
	messagebox.exec{title="TIERWELT live", text=text, icon="error", timeout=5, buttons={"ok"}}
end

function path_of(kind, id)
	if kind == "channel" then
		return "channels/" .. id
	end
	return "playlists/" .. id
end

-- the channels and playlists of a page of the site, e.g. "kanaele",
-- as its containers list them
function page_entries(slug)
	local entries = {}
	local page = getjson("pages/" .. slug)
	if page == nil or page.items == nil then return entries end
	for _, pi in ipairs(page.items) do
		if pi.module == "container" then
			local c = getjson("containers/" .. pi.id)
			if c and c.items then
				for _, ci in ipairs(c.items) do
					if (ci.module == "channel" or ci.module == "playlist") and ci.id and ci.unicode then
						entries[#entries+1] = {kind=ci.module, id=ci.id, title=ci.unicode}
					end
				end
			end
		end
	end
	return entries
end

function exec_menu(m)
	if #menus > 0 then
		menus[#menus]:hide()
	end
	menus[#menus+1] = m
	m:exec()
	table.remove(menus)
end

local directkey = 0

function add_entries(m, entries)
	for _, e in ipairs(entries) do
		directkey = directkey + 1
		m:addItem{type="forwarder", name=e.title, action="open_entry", id=e.kind .. ":" .. e.id, hint=" Beiträge aus der Rubrik: " .. e.title, directkey=godirectkey(directkey)}
	end
end

function open_entry(id)
	local kind, num = id:match("^(%a+):(%d+)$")
	if kind == nil then return MENU_RETURN.REPAINT end
	local t = with_hint("Lade Rubrik ...", function() return getjson(path_of(kind, num)) end)
	if t == nil then
		error_box("Die Rubrik konnte nicht geladen werden.")
		return MENU_RETURN.REPAINT
	end
	local children = t.child_channels or t.child_playlists
	if children and #children > 0 then
		-- a channel like "Slow TV" only groups others
		local entries = with_hint("Lade Rubrik ...", function()
			local e = {}
			for _, cid in ipairs(children) do
				local c = getjson(path_of(kind, cid))
				if c and c.title then
					e[#e+1] = {kind=kind, id=cid, title=c.title}
				end
			end
			return e
		end)
		local m = menu.new{name=t.title, icon=tierwelt}
		m:addItem{type="back"}
		m:addItem{type="separatorline"}
		local saved = directkey
		directkey = 0
		add_entries(m, entries)
		directkey = saved
		exec_menu(m)
	else
		show_films(t)
	end
	return MENU_RETURN.REPAINT
end

function set_pmid(id)
	pmid = tonumber(id);
	return MENU_RETURN["EXIT_ALL"];
end

function show_films(t)
	local films = {}
	for _, f in ipairs(t.contains_media or {}) do
		if f.pk and f.title then
			films[#films+1] = {title=f.title, teaser=f.teaser or "", pk=f.pk, duration=f.duration_in_ms or 0, rubrik=t.title or ""}
		end
	end
	if #films == 0 then
		error_box("In dieser Rubrik gibt es zur Zeit keine Filme.")
		return
	end

	local m = menu.new{name=t.title, icon=tierwelt}
	m:addItem{type="back"}
	m:addItem{type="separatorline"}
	for i, f in ipairs(films) do
		m:addItem{type="forwarder", action="set_pmid", id=i, icon="streaming", name=f.title, hint=f.teaser, hint_icon="hint_reload"}
	end

	-- leave the menu while a film plays
	repeat
		pmid = 0
		exec_menu(m)
		if pmid == 0 then
			return
		end
		play_film(films[pmid])
	until false
end

function play_film(f)
	local js = with_hint("Lade Film ...", function() return getjson("media/" .. f.pk) end)
	if js == nil or js.uuid == nil then
		error_box("Der Film konnte nicht geladen werden.")
		return
	end
	local duration = "Dauer: " .. msec_to_min(f.duration)
	epg = 'Rubrik ' .. f.rubrik .. ': ' .. f.title .. '\n\n' .. f.teaser .. '\n\n' .. duration
	title = f.title
	if vPlay == nil then
		vPlay = video.new()
	end
	vPlay:setInfoFunc("epgInfo")
	local url = mediaBase .. js.uuid .. '_twl_720p.m4v' -- 360p = _twl_0500_16x9.m4v, 480p = _twl_480p.m4v, 720p = _twl_720p.m4v
	vPlay:PlayFile("TIERWELT live", url, " " .. f.title, " " .. duration);
end

function selectmenu(rubriken)
	local sm = menu.new{name="TIERWELT live", icon=tierwelt}
	sm:addItem{type="separator"}
	sm:addItem{type="back"}
	if #rubriken.kanaele > 0 then
		sm:addItem{type="separatorline", name="Kanäle"}
		add_entries(sm, rubriken.kanaele)
	end
	if #rubriken.themen > 0 then
		sm:addItem{type="separatorline", name="Themen"}
		add_entries(sm, rubriken.themen)
	end
	exec_menu(sm)
end

--Main
init()
local rubriken = with_hint("Lade Rubriken ...", function()
	if not init_api() then
		return nil
	end
	return {kanaele=page_entries("kanaele"), themen=page_entries("themen")}
end)
if rubriken == nil or #rubriken.kanaele + #rubriken.themen == 0 then
	error_box("Die Rubriken von TIERWELT live konnten nicht geladen werden.")
else
	selectmenu(rubriken)
end
