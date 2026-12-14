--[[
	dailyme TV - Live-TV
	Vers.: 0.1

	Addon Description:
	The addon shows the live channels of www.dailyme.de and plays them
	with the neutrino movie player.

	dailyme TV has two kinds of live channels: streams, which run like a
	TV channel, and playlist channels, which play a schedule of single
	films and clips. A playlist channel starts with the film that runs
	now, from its beginning, and goes on with the next film of the
	schedule when it ends.

	The playlist channels whose films come from selocon are left out:
	their films are encrypted, with a key only the player of the site
	has.

	Channel up/down in the player zap to the next or previous channel of
	the list the channel was started from; INFO on the infobar shows
	the schedule.

	This addon is not endorsed, certified or otherwise approved in any
	way by dailyme TV or the providers of its channels.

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

	Copyright (C) for the channels, their programmes and the dailyme TV
	logo by dailyme TV and the respective owners!
]]

-- cjson decodes livetv.json, some 400 kB, in a fraction of the time
-- json.lua needs
local decode
do
	local ok, cjson = pcall(require, "cjson")
	if ok and cjson then
		decode = cjson.decode
	else
		local json = require "json"
		decode = function(s) return json:decode(s) end
	end
end

local NAME = "dailyme TV"
local liveUrl = "https://www.dailyme.de/fast/livetv.json"
local userAgent = "Mozilla/5.0"

-- the groups of the main menu, in this order; a channel names its group
-- in "kategorie" or, where that is missing, in "rubrik"
local groups = {
	{key="spielfilme", name="Filme"},
	{key="serien", name="Serien & Krimis"},
	{key="dokus", name="Dokus & Wissen"},
	{key="news", name="Nachrichten & Promis"},
	{key="kinder", name="Kinder"},
	{key="musik", name="Musik"},
	{key="sport", name="Sport & Lifestyle"},
	{key="weitere", name="Weitere"},
}
local rubrikGroup = {
	["Filme"] = "spielfilme",
	["Serien"] = "serien",
	["Krimi"] = "serien",
	["Reality-TV"] = "serien",
	["Dokumentationen"] = "dokus",
	["Nachrichten"] = "news",
	["Musik"] = "musik",
	["Sport"] = "sport",
	["Lifestyle"] = "sport",
	["Kochen"] = "sport",
}
-- for channels without both, words of the (lower case) title
local titleGroup = {
	{"racing", "sport"},
	{"sport", "sport"},
	{"motor", "sport"},
	{"news", "news"},
	{"kids", "kinder"},
	{"film", "spielfilme"},
	{"movie", "spielfilme"},
	{"doku", "dokus"},
}

local n = nil
local icon = nil
local Curl = nil
local vPlay = nil

local live = nil	-- the last livetv.json, decoded
local channels = {}	-- all channels, in the order of the site
local menus = {}

-- what INFO shows while a channel plays
local infoTitle = ""
local infoProgs = {}	-- the schedule for INFO
local infoIdx = nil	-- the programme playing, nil for the one on air now

function script_path()
	local str = debug.getinfo(2, "S").source:sub(2)
	return str:match("(.*/)")
end

function getdata(url)
	if url == nil then return nil end
	if Curl == nil then
		Curl = curl.new()
	end
	local ret, data = Curl:download{url=url, A=userAgent, followRedir=true}
	if ret == CURL.OK then
		return data
	end
	return nil
end

function decodejson(data)
	if data == nil then return nil end
	local ok, t = pcall(decode, data)
	if ok and type(t) == "table" then
		return t
	end
	return nil
end

function with_hint(text, f)
	local h = hintbox.new{caption=NAME, text=text}
	h:paint()
	local r = f()
	h:hide()
	return r
end

function error_box(text)
	messagebox.exec{title=NAME, text=text, icon="error", timeout=5, buttons={"ok"}}
end

-- a string of the JSON, or nil; cjson gives null as a userdata
function str(v)
	if type(v) == "string" and v ~= "" then
		return v
	end
	return nil
end

function hhmm(t)
	return os.date("%H:%M", t)
end

function group_of(c)
	for _, g in ipairs(groups) do
		if g.key == str(c.kategorie) then
			return g.key
		end
	end
	local g = rubrikGroup[str(c.rubrik) or ""]
	if g then
		return g
	end
	-- some channels have neither, such as Motor Racing: guess from the title
	local title = (str(c.title) or ""):lower()
	for _, t in ipairs(titleGroup) do
		if title:find(t[1]) then
			return t[2]
		end
	end
	-- "Weitere" only shows in the main menu when a channel is left here
	return "weitere"
end

-- whether a playlist channel has its films from selocon, whose films
-- are encrypted with a key only the player of the site has
function encrypted(c)
	if str(c.hlsUrl) or type(c.programmes) ~= "table" then
		return false
	end
	for _, p in ipairs(c.programmes) do
		local url = str(p.url)
		if url and url:find("selocon.com/", 1, true) then
			return true
		end
	end
	return false
end

-- load livetv.json and build the channel list; keeps the old one if
-- loading fails
function load_live()
	local t = decodejson(getdata(liveUrl .. "?t=" .. os.time()))
	if t == nil or type(t.channels) ~= "table" then
		return false
	end

	local byId = {}
	for _, c in ipairs(t.channels) do
		if str(c.id) and str(c.title) and c.nurTest ~= true then
			byId[c.id] = c
		end
	end

	-- the site shows the channels "liveReihenfolge" lists, in its
	-- order; it names the playlist channels without their prefix
	-- "cms_fast_"
	local list = {}
	local seen = {}
	for _, id in ipairs(t.liveReihenfolge or {}) do
		local c = byId[id] or byId["cms_fast_" .. tostring(id)]
		if c and not seen[c.id] and (str(c.hlsUrl) or type(c.programmes) == "table") and not encrypted(c) then
			seen[c.id] = true
			list[#list+1] = {id=c.id, title=c.title, group=group_of(c), hls=str(c.hlsUrl)}
		end
	end
	if #list == 0 then
		return false
	end

	live = {byId=byId, validUntil=(tonumber(t.validUntil) or 0) / 1000}
	channels = list
	return true
end

-- the channel as the current livetv.json has it; loads a new one when
-- the site says the old one is outdated
function channel_data(id)
	if live == nil or os.time() >= live.validUntil then
		load_live()
	end
	return live and live.byId[id]
end

function programmes(c)
	if c and type(c.programmes) == "table" then
		return c.programmes
	end
	return {}
end

-- the programme of a channel at time t, and its index
function programme_at(progs, t)
	for i, p in ipairs(progs) do
		if (tonumber(p.startUtc) or 0) <= t and t < (tonumber(p.endUtc) or 0) then
			return p, i
		end
	end
	return nil, nil
end

function now_text(id)
	local c = live and live.byId[id]
	if c == nil then return "" end
	local p = programme_at(programmes(c), os.time())
	if p == nil or str(p.title) == nil then return "" end
	return "Jetzt: " .. hhmm(p.startUtc) .. " " .. p.title
end

-- the schedule window, for INFO on the infobar: a column of times and
-- one of titles, the programme playing on the bar of a selected item
function epgInfo(xres, yres, aspectRatio, framerate)
	local progs = infoProgs
	local first = infoIdx
	if first == nil then
		local _, k = programme_at(progs, os.time())
		first = k
	end
	if first == nil then return end

	local font = FONT['MENU']
	local fh = n:FontHeight(font)
	local pad = 20
	local dx = math.floor((SCREEN.END_X - SCREEN.OFF_X) * 0.7)
	local maxdy = SCREEN.END_Y - SCREEN.OFF_Y - 40
	local tw = n:getRenderWidth(font, "00:00 - 00:00") + pad
	local titledx = dx - 2 * pad - tw
	local wh = cwindow.new{x=0, y=0, dx=dx, dy=maxdy, title=infoTitle, icon=icon, has_shadow=true, show_header=true, show_footer=false}
	local maxbody = maxdy - wh:headerHeight() - pad

	local y = pad
	for k = first, #progs do
		local p = progs[k]
		if str(p.title) then
			-- how many lines the title needs, measured before it is placed
			local m = ctext.new{x=0, y=0, dx=titledx, dy=4 * fh, text=p.title, font_text=font}
			local lines = math.max(1, math.min(m:getLines(), 3))
			local h = lines * fh
			if y + h > maxbody then break end
			local col, body = COL['MENUCONTENT_TEXT'], COL['MENUCONTENT']
			if k == first then
				col, body = COL['MENUCONTENTSELECTED_TEXT'], COL['MENUCONTENTSELECTED']
			end
			-- both reach to the edge of the bar, half the padding out
			ctext.new{parent=wh, x=pad / 2, y=y, dx=tw + pad / 2, dy=h, text=hhmm(p.startUtc) .. " - " .. hhmm(p.endUtc), font_text=font, color_text=col, color_body=body}
			ctext.new{parent=wh, x=pad + tw, y=y, dx=titledx + pad / 2, dy=h, text=p.title, font_text=font, color_text=col, color_body=body}
			y = y + h + math.floor(fh / 4)
		end
	end

	wh:setDimensionsAll(0, 0, dx, wh:headerHeight() + y + pad - math.floor(fh / 4))
	wh:setCenterPos{3}
	wh:paint()
	repeat
		local msg, data = n:GetInput(500)
	until msg == RC.ok or msg == RC.home or msg == RC.info
	wh:hide()
end

-- whether neutrino has Lua API major.minor or a later one
function api_at_least(major, minor)
	if type(APIVERSION) ~= "table" then return false end
	local ma, mi = tonumber(APIVERSION.MAJOR) or 0, tonumber(APIVERSION.MINOR) or 0
	return ma > major or (ma == major and mi >= minor)
end

-- live: for a stream, which has no length of its own, its schedule from
-- the programme on air on, as { {start, end, title}, ... }; the infobar
-- shows the progress and the titles of the programme on air then, and
-- goes on with the next one. Neutrino knows setLive() from Lua API
-- 1.116, with a schedule from 1.117; in between, only the programme on
-- air at the start is handed over.
function play(title, url, info1, info2, live)
	if vPlay == nil then
		vPlay = video.new()
	end
	if vPlay.setLive then
		if live == nil then
			vPlay:setLive(false)
		elseif api_at_least(1, 117) then
			vPlay:setLive(true, live)
		elseif live[1] then
			vPlay:setLive(true, live[1][1], live[1][2])
		else
			vPlay:setLive(true)
		end
	end
	vPlay:setInfoFunc("epgInfo")
	return vPlay:PlayFile(title, url, info1 or "", info2 or "")
end

-- a stream channel runs until it is left
function play_stream(ch)
	local c = channel_data(ch.id)
	local progs = programmes(c)
	local p, i = programme_at(progs, os.time())
	local info1, info2 = "", ""
	local live = {}
	for k = i or #progs + 1, #progs do
		local q = progs[k]
		local start = tonumber(q.startUtc)
		local stop = tonumber(q.endUtc) or (progs[k+1] and tonumber(progs[k+1].startUtc))
		if start and stop and stop > start then
			live[#live+1] = {start, stop, str(q.title) or ""}
		end
	end
	if p and str(p.title) then
		info1 = hhmm(p.startUtc) .. " " .. p.title
		if progs[i+1] and str(progs[i+1].title) then
			info2 = hhmm(progs[i+1].startUtc) .. " " .. progs[i+1].title
		end
	end
	infoProgs = progs
	infoIdx = nil
	infoTitle = ch.title
	return play(ch.title, ch.hls, info1, info2, live)
end

-- a playlist channel plays one film after the other
function play_playlist(ch)
	local lastEnd = nil
	local failed = 0
	local ret
	repeat
		local c = channel_data(ch.id)
		local progs = programmes(c)
		local p, i
		if lastEnd == nil then
			p, i = programme_at(progs, os.time())
		else
			-- the film after the one that just ended, even if the
			-- schedule is ahead of us by now
			for k, q in ipairs(progs) do
				if (tonumber(q.startUtc) or 0) >= lastEnd - 5 and str(q.url) then
					p, i = q, k
					break
				end
			end
			if p == nil then
				p, i = programme_at(progs, os.time())
			end
		end
		if p == nil or str(p.url) == nil then
			error_box("Auf " .. ch.title .. " läuft zur Zeit nichts.")
			return PLAYSTATE.STOP
		end

		local info2 = ""
		if progs[i+1] and str(progs[i+1].title) then
			info2 = progs[i+1].title
		end
		infoTitle = ch.title
		infoProgs = progs
		infoIdx = i
		local started = os.time()
		ret = play(ch.title, p.url, str(p.title) or "", info2)
		lastEnd = tonumber(p.endUtc) or os.time()
		-- a film that ended by itself is followed by the next one; one
		-- that ends at once did not play, and three of them in a row
		-- end the channel
		if ret == PLAYSTATE.NORMAL and os.time() - started < 10 then
			failed = failed + 1
			if failed >= 3 then
				error_box(ch.title .. " konnte nicht abgespielt werden.")
				return PLAYSTATE.STOP
			end
		else
			failed = 0
		end
	until ret ~= PLAYSTATE.NORMAL
	return ret
end

-- play channel idx of list; channel up/down zap through the list
function watch(list, idx)
	repeat
		local ch = list[idx]
		local ret
		if ch.hls then
			ret = play_stream(ch)
		else
			ret = play_playlist(ch)
		end
		if ret == PLAYSTATE.NEXT then
			idx = idx % #list + 1
		elseif ret == PLAYSTATE.PREV then
			idx = (idx - 2) % #list + 1
		elseif ret == PLAYSTATE.LEAVE_ALL then
			return MENU_RETURN.EXIT_ALL, idx
		else
			return MENU_RETURN.REPAINT, idx
		end
	until false
end

function exec_menu(m)
	if #menus > 0 then
		menus[#menus]:hide()
	end
	menus[#menus+1] = m
	local ret = m:exec()
	table.remove(menus)
	return ret
end

function godirectkey(d)
	if d == 1 then
		return RC.red
	elseif d == 2 then
		return RC.green
	elseif d == 3 then
		return RC.yellow
	elseif d == 4 then
		return RC.blue
	elseif d < 14 then
		return RC["" .. d - 4 .. ""]
	elseif d == 14 then
		return RC["0"]
	end
	return ""
end

-- the channel list the menu at hand shows, and the channel picked in it
-- the channel picked in a channel menu
local picked = nil

function start_channel(id)
	picked = tonumber(id)
	-- leave the menu while the channel plays; EXIT_ALL, as EXIT would
	-- fade the menu out and leave a shadow of it over the video
	return MENU_RETURN.EXIT_ALL
end

-- the menu is made anew after each channel, for the hints of what runs
-- now, with the channel last watched selected
function channel_menu(name, list)
	local selected = nil
	repeat
		local m = menu.new{name=name, icon=icon}
		m:addItem{type="back"}
		m:addItem{type="separatorline"}
		for i, ch in ipairs(list) do
			local hint = now_text(ch.id)
			if hint == "" then
				hint = ch.title
			end
			m:addItem{type="forwarder", name=ch.title, action="start_channel", id=i, icon="streaming", hint=hint, directkey=godirectkey(i)}
		end
		if selected then
			-- "back" and the separator line come first
			m:setSelected{preselected=selected + 1}
		end
		picked = nil
		local ret = exec_menu(m)
		if picked == nil then
			return ret
		end
		local idx
		ret, idx = watch(list, picked)
		if ret == MENU_RETURN.EXIT_ALL then
			return ret
		end
		selected = idx
	until false
end

function open_group(key)
	local list = {}
	local name = NAME
	for _, ch in ipairs(channels) do
		if key == "alle" or ch.group == key then
			list[#list+1] = ch
		end
	end
	for _, g in ipairs(groups) do
		if g.key == key then
			name = g.name
		end
	end
	if #list == 0 then
		return MENU_RETURN.REPAINT
	end
	if channel_menu(name, list) == MENU_RETURN.EXIT_ALL then
		return MENU_RETURN.EXIT_ALL
	end
	return MENU_RETURN.REPAINT
end

function main_menu()
	local m = menu.new{name=NAME, icon=icon}
	m:addItem{type="separator"}
	m:addItem{type="back"}
	m:addItem{type="separatorline", name="Live-TV"}
	local k = 0
	for _, g in ipairs(groups) do
		local count = 0
		for _, ch in ipairs(channels) do
			if ch.group == g.key then
				count = count + 1
			end
		end
		if count > 0 then
			k = k + 1
			m:addItem{type="forwarder", name=g.name, action="open_group", id=g.key, value=tostring(count), hint="Die Sender der Rubrik " .. g.name, directkey=godirectkey(k)}
		end
	end
	m:addItem{type="separatorline"}
	m:addItem{type="forwarder", name="Alle Sender", action="open_group", id="alle", value=tostring(#channels), hint="Alle Live-Sender von dailyme TV", directkey=RC["0"]}
	exec_menu(m)
end

--Main
n = neutrino()
icon = script_path() .. "dailyme_hint.png"
if with_hint("Lade Sender ...", load_live) then
	main_menu()
else
	error_box("Die Sender von dailyme TV konnten nicht geladen werden.")
end
