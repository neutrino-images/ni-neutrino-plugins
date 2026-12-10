useDynFont = true -- Do not change!

function checkKillKey(msg)
	if (msg == RC.tv) or (msg == RC.radio) then
		forcePluginExit = true
	elseif (msg == RC.standby) then
		M:postMsg(POSTMSG.STANDBY_ON)
		forcePluginExit = true
	end
end

-- Check whether the user wants to abort a running (paged) search.
-- Reads all pending input without waiting, so keys pressed during a
-- blocking download are seen too. KEY_HOME and KEY_EXIT both arrive
-- as RC.home. TV/Radio/Standby abort as well (plugin exit).
function searchAbortRequested()
	if not (N and N.GetInput) then
		return false
	end
	local abort = false
	for _ = 1, 32 do
		local msg = N:GetInput(0)
		-- RC_timeout (-1) or RC_nokey (-2): nothing left in the queue
		if (msg == nil) or (msg < 0) then
			break
		end
		checkKillKey(msg)
		if (msg == RC.home) or (forcePluginExit == true) then
			abort = true
		end
	end
	return abort
end

function killPlugin(id)
	if (id == 'standby') then
		M:postMsg(POSTMSG.STANDBY_ON)
	end
	forcePluginExit = true
	menuRet = MENU_RETURN.EXIT_ALL
	return menuRet
end

function addKillKey(menu)
	menu:addKey{directkey=RC.tv,		id='tv',	action='killPlugin'}
	menu:addKey{directkey=RC.radio,		id='radio',	action='killPlugin'}
	menu:addKey{directkey=RC.standby,	id='standby',	action='killPlugin'}
end

function resolveIconRef(ref)
	if type(ref) == 'table' and ref.__icon_name then
		local icon = _G[ref.__icon_name]
		if type(icon) == 'string' then
			if icon == '' or H.fileExist(icon) ~= true then
				return nil
			end
		end
		return icon
	end
	return ref
end

function loadJsonResponse(cacheKey, url, mode, postData)
	local dataFile = createCacheFileName(cacheKey, 'json')
	local urlList = {}
	if type(url) == 'table' then
		urlList = url
	else
		urlList = { url }
	end
	local lastErr = nil
	for _, u in ipairs(urlList) do
		local s, err = getJsonData2(u, dataFile, postData, mode)
		if s then
			local j_table, decodeErr = decodeJson(s)
			if not j_table then
				lastErr = 'json'
				os.execute('rm -f ' .. dataFile)
			elseif checkJsonError(j_table) == false then
				os.execute('rm -f ' .. dataFile)
				if j_table.err == 2 then
					return j_table, 'nodata'
				end
				lastErr = 'api'
			else
				return j_table, nil
			end
		else
			lastErr = 'network'
		end
	end
	messagebox.exec{title=pluginName, text=l.networkError, buttons={'ok'}}
	return nil, lastErr or 'network'
end

local function generate_sid(length)
	math.randomseed(os.time())
	local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local sid = {}
	for i = 1, length do
		local rand_index = math.random(1, #chars)
		sid[i] = chars:sub(rand_index, rand_index)
	end
	return table.concat(sid)
end

function curlDownload(url, file, postData, hideBox, _ua, uriDecode)
	return downloadFileInternal(url, file, hideBox, _ua, postData, uriDecode)
end

function downloadFile(url, file, hideBox, _ua)
	return downloadFileInternal(url, file, hideBox, _ua, nil, nil)
end

function downloadFileInternal(url, file, hideBox, _ua, postData_, uriDecode)
	local ua = user_agent
	if _ua ~= nil then ua = _ua end
	box = paintAnInfoBox(l.readDataInfoMsg, WHERE.CENTER)
	if file ~= '' then os.remove(file) end
	local postData
	if postData_ ~= nil then
		postData = postData_
	else
		postData = ''
	end

	local v4 = false
	if (conf.networkIPV4Only == 'on') then
		v4 = true
	end
	local s  = true
	if (conf.networkDlSilent == 'on') then
		s  = false
	end
	local v = false
	if (conf.networkDlVerbose == 'on') then
		v = true
	end
dlDebug = true
	if (dlDebug == true) then
		H.printf( '\n' ..
			'   remote url: %s\n' ..
			'         file: %s\n' ..
			'     postData: %s\n' ..
			'     ipv4only: %s\n' ..
			'   user_agent: %s\n' ..
			'       silent: %s\n' ..
			'      verbose: %s' ..
			'', url, tostring(file), C:decodeUri(tostring(postData)), tostring(v4), ua, tostring(s), tostring(v))
	end

	s = false
	v = true
	local ret, data
	if uriDecode == nil then
		if file ~= '' then
			ret, data	= C:download{url=url, o=file, A=ua, ipv4=v4, s=s, v=v, postfields=postData}
		else
			ret, data	= C:download{url=url,         A=ua, ipv4=v4, s=s, v=v, postfields=postData}
		end
	else
		ret, data		= C:download{url=url,         A=ua, ipv4=v4, s=s, v=v, postfields=postData}
		if (ret == 0) then
			data = C:decodeUri(data)
			if ((file ~= '') and (data ~= nil)) then
				local f = io.open(file, 'w+')
				if f ~= nil then
					f:write(data)
					f:close()
					data = ''
				end
			end
		end
	end

	if (hideBox == true) then
		G.hideInfoBox(box)
		box = nil
	end
	return box, ret, data
end

function store_hls(videoUrl, audioUrl)
local m3u = string.format([[#EXTM3U
#EXT-X-VERSION:7

#EXT-X-MEDIA:TYPE=AUDIO,NAME="Audio",GROUP-ID="audio-group",URI="%s"
#EXT-X-STREAM-INF:AUDIO="audio-group"
%s
]], audioUrl, videoUrl)

	local filename = "/tmp/neutrino_hls.m3u8"
	local file = io.open(filename, "w")
	if file then
		file:write(m3u)
		file:close()
		return filename
	end
	return nil
end

function playMovie(url, title, info1, info2, enableMovieInfo, url2)
	if not url then
		return nil
	end

	volumePlugin = M:getVolume()
	M:AudioMute(muteStatusPlugin, true)

	if enableMovieInfo == true then
		V:setInfoFunc('movieInfoMP')
	end

	url2 = url2 or ""
	if url2 ~= "" then
		url = store_hls(url, url2)
	end

	local status = V:PlayFile(title, url, info1, info2)
	if status == PLAYSTATE.LEAVE_ALL then
		forcePluginExit = true
	end

	muteStatusPlugin = M:isMuted()
	volumePlugin = M:getVolume()
	M:enableMuteIcon(false)
	M:enableInfoClock(false)

	V:ShowPicture(backgroundImage)

	M:AudioMute(false, true)
end

-- wrap s in single quotes for the shell; a literal ' becomes '\''
local function shell_quote(s)
	local q = tostring(s):gsub("'", "'\\''")
	return "'" .. q .. "'"
end

function downloadMovie(url, channel, title, description, theme, duration, date, time, url2)
	url2 = url2 or ''
	local function constructXMLFile(channel, title, description, theme, duration, date, time, downloadQuality)
		local function escape(s, w)
			local t = ''
			for i=1, #s do
				c = string.sub(s, i, i)
				t = t .. c
				if (c == w) then t = t .. c end
			end
			return t
		end
		
		local xml = {}
		xml[1]	= '<?xml version="1.0" encoding="UTF-8"?>'
		xml[2]	= '<neutrino commandversion="1">'
		xml[3]	= '	<record command="record">'
		xml[4]	= '		<channelname>' .. channel .. '</channelname>'
		xml[5]	= '		<epgtitle>' .. title .. '</epgtitle>'
		xml[6]	= '		<id>0</id>'
		xml[7]	= '		<info1>' .. description .. '</info1>'
		xml[8]	= '		<info2>' .. string.format(l.xmlInfo2, theme, downloadQuality, date, time) .. '</info2>'
		xml[9]	= '		<epgid>0</epgid>'
		xml[10]	= '		<mode>1</mode>'
		xml[11]	= '		<videopid>0</videopid>'
		xml[12]	= '		<videotype>0</videotype>'
		xml[13]	= '		<vtxtpid>0</vtxtpid>'
		xml[14]	= '		<genremajor>0</genremajor>'
		xml[15]	= '		<genreminor>0</genreminor>'
		xml[16]	= '		<seriename></seriename>'
		xml[17]	= '		<length>' .. duration .. '</length>'
		xml[18]	= '		<productioncountry></productioncountry>'
		xml[19]	= '		<productiondate></productiondate>'
		xml[20]	= '		<rating>0</rating>'
		xml[21]	= '		<quality>' .. downloadQuality .. '</quality>'
		xml[22]	= '		<parentallockage>0</parentallockage>'
		xml[23]	= '		<dateoflastplay>0</dateoflastplay>'
		xml[24]	= '		<bookmark>'
		xml[25]	= '			<bookmarkstart>0</bookmarkstart>'
		xml[26]	= '			<bookmarkend>0</bookmarkend>'
		xml[27]	= '			<bookmarklast>0</bookmarklast>'
		xml[28]	= '			<bookmarkuser bookmarkuserpos="0" bookmarkusertype="0" bookmarkusername=""/>'
		xml[29]	= '		</bookmark>'
		xml[30]	= '	</record>'
		xml[31]	= '</neutrino>'

		local s = ''
		for i=1, #xml do
			s = s .. escape(xml[i], '\'') .. string.char(10)
		end
		return s
	end

	local function validName(s)
		local t = ''
		for i=1, #s do
			local r = string.sub(s, i, i)
			if ((r >= 'A' and r <= 'Z') or
				(r >= 'a' and r <= 'z') or
				(r >= '0' and r <= '9') or
				r == '.' or r == ',' or r == ':' or r == ';' or
				r == '-' or r == '?' or r == '!') then -- () removed, because download problems [BP]
				t = t .. r
			else
				t = t .. '_'
			end
		end
		return t
	end

	if (conf.downloadPath ~= '/') then
		local format_ext = 'mp4'
		local download_cmd = ""
		local fileMP4 = ""
		local filePathNameWOExt = ""
		local info1 = ""
		local info2 = ""
		if (string.sub(url, -4) == '.mp4') or (string.sub(url, -5) == '.m3u8') then
			local DLtool = url:match("%.mp4$") and "wget" or "ffmpeg"
			local DLbin = H.which(DLtool)
			if DLbin == "" then
				local warn1 = string.format(l.statusDLTool, DLtool)
				local warn2 = l.statusDLNotFound
				paintInfoBoxAndWait(warn1, warn2, 3)
			else
				local date4Name = string.sub(date, 7, 10) .. string.sub(date, 4, 5) .. string.sub(date, 1, 2)
				local time4Name = string.sub(time, 1,  2) .. string.sub(time, 4, 5) .. '00'
				filePathNameWOExt = conf.downloadPath .. '/' .. validName(channel) .. '_' .. validName(title) .. '_' .. date4Name .. '_' .. time4Name
				fileMP4 = '"' .. filePathNameWOExt .. '.mp4"'
				local fileXML = '"' .. filePathNameWOExt .. '.xml"'
				info1 = l.statusDLStarted
				info2 = string.format(l.statusDLWhat, channel, title, description, theme, duration, date, time, conf.downloadQuality, fileMP4, url, DLtool)
				local durationInMinutes = tostring(tonumber(string.sub(duration, 1, 2)) * 60 + tonumber(string.sub(duration, 4, 5)) + 1)
				local tagsXML = constructXMLFile(channel, title, description, theme, durationInMinutes, date, time, conf.downloadQuality)
				os.execute('echo \'' .. tagsXML .. '\' > ' .. fileXML)
				if (string.sub(url, -4) == '.mp4') then
					if (is_BB_wget() == true) then
						download_cmd = 'wget -c --no-check-certificate -U ' .. user_agent2 .. ' -O ' .. fileMP4 .. ' ' .. url
					else
						download_cmd = 'wget --continue --no-check-certificate --user-agent=' .. user_agent2 .. ' -O ' .. fileMP4 .. ' ' .. url
					end
				elseif (string.sub(url, -5) == '.m3u8') then
					local cur_major, cur_minor, cur_patch = getLibavformatVersion()
					local uaOpt = '-user_agent \"Mozilla/5.0\"'
					if not isFFmpegGreater(cur_major, cur_minor, cur_patch, 58, 8, 99) then
						uaOpt = '-user-agent \"Mozilla/5.0\"'
					end
					-- the audio may live in a separate rendition; hand both
					-- inputs to ffmpeg and map them explicitly
					local inputs = uaOpt .. ' -i ' .. shell_quote(url)
					if url2 ~= '' then
						inputs = inputs .. ' ' .. uaOpt .. ' -i ' .. shell_quote(url2) .. ' -map 0:v -map 1:a'
					end
					download_cmd = 'ffmpeg -y ' .. inputs .. ' -bsf:a aac_adtstoasc -vcodec copy -c copy ' .. fileMP4
				end
			end
		else
			paintAnInfoBoxAndWait(l.statusDLNot, WHERE.CENTER, conf.guiTimeMsg)
		end

		if (download_cmd ~= "") then
			local loopback = '127.0.0.1'
			local file_id = generate_sid(16)
			local encoded_title = url_encode(title)
			local dl_sh  = "/tmp/.mediathek_dl_" .. file_id .. ".sh"
			local script=io.open(dl_sh, "w")
			script:write('echo "download start" ;\n')
			script:write(download_cmd .. "\n")
			script:write('if [ $? -eq 0 ]; then \n')
			script:write('sleep 2 ;\n')
			if format_ext == 'mp4' then
				script:write('mv -f ' .. filePathNameWOExt .. '.' .. format_ext .. ' ' .. filePathNameWOExt .. '.ts\n')
			end
			script:write('wget -q ' .. loopback .. '/control/message?popup="Video \\"' .. encoded_title .. '\\" wurde heruntergeladen." -O /dev/null &\n')
			script:write('echo "download success" ;\n')
			script:write('else \n')
			script:write('wget -q ' .. loopback .. '/control/message?popup="Download \\"' .. encoded_title .. '\\" FEHLGESCHLAGEN" -O /dev/null &\n')
			script:write('echo "download failed" ;\n')
			script:write('fi \n')
			script:write('rm ' .. dl_sh .. ' ; \n')
			script:close()
			os.execute('sh  ' .. dl_sh .. ' &')
			paintInfoBoxAndWait(info1, info2, conf.guiTimeMsg)
		end
	else
		paintAnInfoBoxAndWait(string.format(l.statusDLNoPath, conf.downloadPath), WHERE.CENTER, conf.guiTimeMsg)
		local info1 = l.statusDLSpace
		local info2 = runACommand('df | grep Filesystem ; df -m | grep /dev/')
		paintInfoBoxAndWait(info1, info2, conf.guiTimeMsg)
	end

	V:ShowPicture(backgroundImage)
end

function debugPrint(msg)
	print('[' .. pluginName .. '] ' .. msg)
end

function debugPrintf(...)
	print('[' .. pluginName .. '] ' .. string.format(...))
end

function mtInfoBox(hdr, w, h)
	local dx, dy
	if not w then dx = 800 else dx = w end
	if not h then dy = 360 else dy = h end
	if dx > SCREEN.X_RES then dx = SCREEN.X_RES end
	if dy > SCREEN.Y_RES then dx = SCREEN.Y_RES end
	local x = ((SCREEN.END_X - SCREEN.OFF_X) - dx) / 2
	local y = ((SCREEN.END_Y - SCREEN.OFF_Y) - dy) / 2
	if x < 0 then x = 0 end
	if y < 0 then y = 0 end
	local ib = cwindow.new{x=x, y=y, dx=dx, dy=dy, title=hdr, btnRed=l.btnBeenden, icon="information", has_shadow=true, shadow_mode=1, show_footer=true}
	ib:paint()
	return ib
end

function autoLineBreak(str, len, font)
	if (not str) then return nil end
	if (not len) then return nil end
	if (not font) then return nil end

	local function checkLen(str, font)
		return N:getRenderWidth(useDynFont, font, str)
	end

	local ret = {}
	local w = checkLen(str, font)
	if ((w <= len) or (len < 20)) then
		ret[1] = str
		return ret
	end

	local words = H.split(str, ' ')
	local lines = 1
	local tmpStr = ''
	for i=1, #words do
		if (checkLen(tmpStr .. ' ' .. words[i], font) <= len) then
			if (#tmpStr == 0) then
				tmpStr = words[i]
			else
				tmpStr = tmpStr .. ' ' .. words[i]
			end
		else
			ret[lines] = tmpStr
			lines = lines + 1
			tmpStr = words[i]
		end
		if ((i == #words) and (#tmpStr > 0)) then
			ret[lines] = tmpStr
		end
	end
	return ret
end

function adjustStringLen(str, len, font)
	local w = N:getRenderWidth(useDynFont, font, str)
	if (w <= len) then
		return str
	else
		local z = '...'
		local wz = N:getRenderWidth(useDynFont, font, z)
		if (len <= 2*wz) then return str end
		str = string.sub(str, 1, #str-2)
		while (w+wz > len) do
			str = string.sub(str, 1, #str-1)
			w = N:getRenderWidth(useDynFont, font, str)
		end
		return str .. z
	end
end

function createCacheFileName(url, ext)
	local d = V:createChannelIDfromUrl(url)
	d = string.gsub(d, 'ffffffff', '')
	return pluginTmpPath .. '/data_' .. d .. '.' .. ext
end

function getApiUrlList()
	if apiCandidates and #apiCandidates > 0 then
		return apiCandidates
	end
	return { url_new }
end

function buildApiUrls(action)
	local list = {}
	for _, base in ipairs(getApiUrlList()) do
		table.insert(list, base .. action)
	end
	return list
end

-- url_decode/url_encode code from: http://lua-users.org/wiki/StringRecipes
function url_decode(str)
	str = string.gsub (str, '+', ' ')
	str = string.gsub (str, '%%(%x%x)',
		function(h) return string.char(tonumber(h,16)) end)
	str = string.gsub (str, '\r\n', '\n')
	return str
end

function url_encode(str)
    -- Ersetze jedes Zeichen durch seinen Prozent-codierten Wert
    str = string.gsub(str, "([^%w%-%.%_])", function(c)
        return string.format("%%%02X", string.byte(c))
    end)
    return str
end

function decodeImage(b64Data, imgTyp, path)
	local tmpImg = os.tmpname()
	local retImg
	if path ~= nil then
		retImg = string.gsub(tmpImg, '/tmp/', path .. '/') .. '.' .. imgTyp
	else
		retImg = tmpImg .. '.' .. imgTyp
	end
	os.remove(tmpImg)
	local f = io.open(retImg, 'w+')
	if f ~= nil then
		f:write(H.base64Dec(b64Data))
		f:close()
	else
		print('Create image [' .. retImg .. '] failed.')
		return ''
	end
	return retImg
end

function saveFullScreen()
	return N:saveScreen(0, 0, SCREEN.X_RES, SCREEN.Y_RES)
end

function restoreFullScreen(screen, del)
	N:restoreScreen(0, 0, SCREEN.X_RES, SCREEN.Y_RES, screen, del)
end

function setFonts()
	if (useDynFont == false) then error('Failed to create fonts.') end
	local fontError = 0
	if (fontMainMenu == nil) then
		fontMainMenu, fontError = N:getDynFont(0, N:scale2Res(conf.guiMainMenuSize))
		fontMainMenu_h = N:FontHeight(useDynFont, fontMainMenu)
	end
	if (fontMiniInfo == nil) then
		fontMiniInfo, fontError = N:getDynFont(0, N:scale2Res(26))
		fontMiniInfo_h = N:FontHeight(useDynFont, fontMiniInfo)
	end
	if (fontLeftMenu1 == nil) then
		fontLeftMenu1, fontError = N:getDynFont(0, N:scale2Res(24))
		fontLeftMenu1_h = N:FontHeight(useDynFont, fontLeftMenu1)
	end
	if (fontLeftMenu2 == nil) then
		fontLeftMenu2, fontError = N:getDynFont(0, N:scale2Res(26), '', DYNFONT.STYLE_BOLD)
		fontLeftMenu2_h = N:FontHeight(useDynFont, fontLeftMenu2)
	end
end

function paintInfoBox(txt1, txt2)
	local tmp1_h = math.floor(fontLeftMenu1_h + N:scale2Res(4))
	local tmp2_h = math.floor(fontLeftMenu2_h + N:scale2Res(4))

	local crCount2 = 0
	for i = 1, #txt2 do
		if string.sub(txt2, i, i) == '\n' then
			crCount2 = crCount2 + 1
		end
	end

	crCount2 = crCount2 + 1
	txt2 = txt2 .. '\n'

	local _txt = txt2
	local maxLen = 0
	for i = 1, crCount2 do
		local s, e = string.find(_txt, '\n')
		if s ~= nil then
			local txt = string.sub(_txt, 1, s - 1)
			_txt = string.sub(_txt, e + 1)
			local len = N:getRenderWidth(useDynFont, fontLeftMenu2, txt)
			if len > maxLen then maxLen = len end
		end
	end

	local screenWidth = SCREEN.END_X - SCREEN.OFF_X
	local margin = 15 -- Abstand links und rechts
	local boxWidth = screenWidth - 2 * margin -- Box-Breite mit symmetrischem Abstand

	if maxLen > boxWidth - 30 then maxLen = boxWidth - 30 end

	local boxHeight = (crCount2 * tmp2_h) + tmp1_h + 10
	local startX = SCREEN.OFF_X + margin
	local startY = math.floor((SCREEN.END_Y - SCREEN.OFF_Y) / 2 - boxHeight / 2)

	local ib = paintEmptyInfoBox(startX, startY, boxWidth, boxHeight)
	G.paintSimpleFrame(startX, startY, boxWidth - 1, boxHeight - 1, COL.FRAME_PLUS_0)

	local _x = startX + 15
	local _y = startY + tmp1_h
	local widthX = N:getRenderWidth(useDynFont, fontLeftMenu1, txt1)
	N:RenderString(useDynFont, fontLeftMenu1, txt1, _x, _y, COL.MENUCONTENT_TEXT, widthX, tmp1_h, 0)

	_txt = txt2
	_y = _y + tmp1_h
	for i = 1, crCount2 do
		local s, e = string.find(_txt, '\n')
		if s ~= nil then
			local txt = string.sub(_txt, 1, s - 1)
			_txt = string.sub(_txt, e + 1)
			local widthX = N:getRenderWidth(useDynFont, fontLeftMenu2, txt)
			if widthX > maxLen then
				while N:getRenderWidth(useDynFont, fontLeftMenu2, txt) > maxLen - 12 do
					txt = string.sub(txt, 1, -2)
				end
				txt = txt .. "..."
				widthX = N:getRenderWidth(useDynFont, fontLeftMenu2, txt)
			end
			local _x = math.floor((startX + boxWidth / 2) - (widthX / 2))
			N:RenderString(useDynFont, fontLeftMenu2, txt, _x, _y, COL.MENUCONTENT_TEXT, widthX, tmp2_h, 0)
			_y = _y + tmp2_h
		end
	end

	return ib
end

function paintInfoBoxAndWait(txt1, txt2, sec)
	local box = paintInfoBox(txt1, txt2)
	if sec and sec > 0 then
		os.execute(string.format("sleep %d", sec))
	end
	G.hideInfoBox(box)
end

-- Progress helper: prefers cprogresswindow, falls back to simple info box.
-- Pass {textOnly=true} to force the lightweight text overlay even if cprogresswindow exists.
function createProgressWindow(title, opts)
	opts = opts or {}
	local textOnly = opts.textOnly == true
	local dual = opts.dual == true  -- NEW: Activate dual mode

	if (not textOnly) and cprogresswindow and cprogresswindow.new then
		local pw = cprogresswindow.new{title=title or ''}

		-- Initialize both bars with dummy values BEFORE first paint()
		if dual and pw then
			if pw.showGlobalStatus then
				pw:showGlobalStatus{prog=0, max=100, statusText=title or ''}
			end
			if pw.showLocalStatus then
				pw:showLocalStatus{prog=0, max=1, statusText=''}
			end
		end

		if pw and pw.paint then
			pw:paint()
		end

		if dual then
			-- DUAL-MODE: Two independent bars
			return {
				paint = function()
					if pw and pw.paint then
						pw:paint()
					end
				end,
				updateGlobal = function(_, current, total, statusText)
					if pw and pw.showGlobalStatus then
						local max = (total and total > 0) and total or 100
						local prog = current or 0
						pw:showGlobalStatus{prog=prog, max=max, statusText=statusText or ''}
						-- paint() removed: showGlobalStatus already does intelligent partial redraw
					end
				end,
				updateLocal = function(_, current, total, statusText)
					if pw and pw.showLocalStatus then
						local max = (total and total > 0) and total or 1
						local prog = current or 0
						pw:showLocalStatus{prog=prog, max=max, statusText=statusText or ''}
						-- paint() removed: showLocalStatus already does intelligent partial redraw
					end
				end,
				close = function()
					if pw and pw.hide then
						pw:hide()
					end
				end
			}
		else
			-- SINGLE-MODE: As before (fallback for compatibility)
			return {
				update = function(_, current, total, statusText)
					if pw and pw.showStatus then
						local max = (total and total > 0) and total or 1
						local prog = current or 0
						pw:showStatus{prog=prog, max=max, statusText=statusText or ''}
					end
				end,
				close = function()
					if pw and pw.hide then
						pw:hide()
					end
				end
			}
		end
	end

	-- Fallback: Text-Only Mode
	local box = paintAnInfoBox(title or '', WHERE.CENTER)
	return {
		update = function(_, _, _, statusText)
			if box then
				G.hideInfoBox(box)
			end
			box = paintAnInfoBox(statusText or title or '', WHERE.CENTER)
		end,
		updateGlobal = function(_, _, _, statusText)
			if box then
				G.hideInfoBox(box)
			end
			box = paintAnInfoBox(statusText or title or '', WHERE.CENTER)
		end,
		updateLocal = function(_, _, _, statusText)
			-- Ignored in text mode (only global is displayed)
		end,
		close = function()
			if box then
				G.hideInfoBox(box)
			end
		end
	}
end

function paintAnInfoBox(txt, where)
	local _w = N:getRenderWidth(useDynFont, fontMiniInfo, txt)
	local _h = N:FontHeight(useDynFont, fontMiniInfo)
	local dx = math.floor(_w + 40)
	local dy = math.floor(_h)
	local x, y
	if (where == WHERE.CENTER) then
		x  = math.floor(((SCREEN.END_X - SCREEN.OFF_X) - dx) / 2)
		y  = math.floor(((SCREEN.END_Y - SCREEN.OFF_Y) - dy) / 2)
	elseif (where == WHERE.TOPRIGHT) then
		x  = math.floor(SCREEN.END_X - dx)
		y  = math.floor(dy + 5)
	end
	local ib = paintEmptyInfoBox(x, y, dx, dy)
	N:RenderString(useDynFont, fontMiniInfo, txt, x, y+dy, COL.MENUCONTENTSELECTED_TEXT, dx, dy, 1)
	return ib
end

function paintAnInfoBoxAndWait(txt, where, sec)
	local box = paintAnInfoBox(txt, where)
	if sec and sec > 0 then
		os.execute(string.format("sleep %d", sec))
	end
	G.hideInfoBox(box)
end

function paintTopRightInfoBox(txt)
	local _w = N:getRenderWidth(useDynFont, fontMiniInfo, txt)
	local _h = N:FontHeight(useDynFont, fontMiniInfo)
	local dx = math.floor(_w + 40)
	local dy = math.floor(_h)
	local x  = math.floor(SCREEN.END_X - dx)
	local y  = math.floor(dy + 5)
	local ib = paintEmptyInfoBox(x, y, dx, dy)
	N:RenderString(useDynFont, fontMiniInfo, txt, x, y+dy, COL.YELLOW, dx, dy, 1)
	return ib
end

function paintTopRightInfoBoxAndWait(txt, sec)
	local box = paintTopRightInfoBox(txt)
	if sec and sec > 0 then
		os.execute(string.format("sleep %d", sec))
	end
	G.hideInfoBox(box)
end

function paintEmptyInfoBox(x, y, w, h)
	local dx, dy
	if not w then dx = 250 else dx = w end
	if not h then dy = 50 else dy = h end
	if not x then x = ((SCREEN.END_X - SCREEN.OFF_X) - dx) / 2 end
	if not y then y = ((SCREEN.END_Y - SCREEN.OFF_Y) - dy) / 2 end

	local text = COL.MENUCONTENTSELECTED_TEXT
	local body = COL.MENUCONTENTSELECTED_PLUS_0
	x  = math.floor(x)
	y  = math.floor(y)
	dy = math.floor(dy)
	dx = math.floor(dx)

	local ib = cwindow.new{color_body=body, x=x, y=y, dx=dx, dy=dy, has_shadow=true, shadow_mode=1, show_footer=false, show_header=false}
	ib:paint()
	return ib
end

menuRet = nil -- global return value

function key_home(a)
	menuRet = MENU_RETURN.EXIT
	return menuRet
end

function key_setup(a)
	ret = MENU_RETURN.EXIT_ALL
	return menuRet
end

function hideMenu(menu)
	if menu ~= nil then menu:hide() end
end

function getSendDataHead(mode)
	local ret = {}
	ret['software']	= softwareSig
	if (pluginVersionBeta == 0) then
		ret['isBeta'] = false
	else
		ret['isBeta'] = true
	end
	ret['vBeta']	= pluginVersionBeta
	ret['vMajor']	= pluginVersionMajor
	ret['vMinor']	= pluginVersionMinor
	if pluginVersionPatch ~= nil then
		ret['vPatch'] = pluginVersionPatch
	end
	ret['mode']	= mode		

	return ret
end

function runACommand(cmd)
	local handle = io.popen(cmd)
	local result = handle:read("*a")
	handle:close()
	return result
end

function getLibavformatVersion()
	local paths = {"/usr/lib", "/lib"}
	for _, dir in ipairs(paths) do
		local pipe = io.popen("ls -l " .. dir .. "/libavformat.so* 2>/dev/null")
		if pipe then
			for line in pipe:lines() do
				local major, minor, patch = line:match("libavformat.so%.(%d+)%.(%d+)%.(%d+)$")
				if major ~= nil then
						pipe:close()
						return major, minor, patch
				end
			end
			pipe:close()
		end
	end
	return nil, nil, nil
end

function isFFmpegGreater(cur_major, cur_minor, cur_patch, major, minor, patch)
	if tonumber(cur_major) ~= major then
		return tonumber(cur_major) > major
	end
	if tonumber(cur_minor) ~= minor then
		return tonumber(cur_minor) > minor
	end
	return tonumber(cur_patch) > patch
end

function is_BB_wget()
	local handle = io.popen("which wget 2>/dev/null")
	local wget_path = handle:read("*a"):gsub("%s+", "")
	handle:close()

	if wget_path == "" then
		return nil
	end

	-- Check if the file is a symbolic link
	handle = io.popen("ls -l " .. wget_path .. " 2>/dev/null")
	local ls_output = handle:read("*a"):lower()
	handle:close()

	if ls_output:match("->") then
		-- It's a symlink, check if it links to BusyBox
		if ls_output:match("busybox") then
			return true
		end
	end

	return false
end
