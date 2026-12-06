--[[
	Heizölpreise Plugin lua v0.7
	Copyright (C) 2018-2022,  Jacek Jendrzej 'satbaby'
	Copyright (C) 2026 Tuxbox-Project (rework for the new price page)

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
]]

local hop={}
local top={}
n = neutrino()
local FontMenu = FONT.MENU
local FontTitle = FONT.MENU_TITLE
local conf = {}

function loadConfig()
	local Nconfig	= configfile.new()
	local config_dir = "/var/tuxbox/config"
	if DIR and DIR.CONFIGDIR then
		config_dir = DIR.CONFIGDIR
	end
	Nconfig:loadConfig(config_dir .. "/neutrino.conf")
	conf.corner_on = Nconfig:getInt32("rounded_corners", 0)
	conf.corner_large = 0
	conf.corner_top = 0
	conf.corner_bottom = 0
	conf.select = 0
	if conf.corner_on then
		 conf.corner_large = CORNER.RADIUS_LARGE
		 conf.corner_top = (CORNER.TOP_LEFT + CORNER.TOP_RIGHT)
		 conf.corner_bottom = (CORNER.BOTTOM_LEFT + CORNER.BOTTOM_RIGHT)
	end
end
-- character table string
local b='ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/'

-- decode
function dec(data)
	data = string.gsub(data, '[^'..b..'=]', '')
	return (data:gsub('.', function(x)
    	if (x == '=') then return '' end
    	local r,f='',(b:find(x)-1)
    	for i=6,1,-1 do r=r..(f%2^i-f%2^(i-1)>0 and '1' or '0') end
    	return r;
	end):gsub('%d%d%d?%d?%d?%d?%d?%d?', function(x)
    	if (#x ~= 8) then return '' end
    	local c=0
    	for i=1,8 do c=c+(x:sub(i,i)=='1' and 2^(8-i) or 0) end
    	return string.char(c)
	end))
end

function decodeImage(b64Image)
	local imgTyp = b64Image:match("data:image/(.-);base64,")
	local repData = "data:image/" .. imgTyp .. ";base64,"
	local b64Data = string.gsub(b64Image, repData, "");

	local tmpImg = os.tmpname()
	local retImg = tmpImg .. "." .. imgTyp

	local f = io.open(retImg, "w+")
	f:write(dec(b64Data))
	f:close()
	os.remove(tmpImg)

	return retImg
end


function getdata(Url,outputfile)
	if Url == nil then return nil end

	if Curl == nil then
		Curl = curl.new()
	end

	if Url:sub(1, 2) == '//' then
		Url =  'http:' .. Url
	end

	local ret, data = Curl:download{url=Url,A="Mozilla/5.0;",maxRedirs=5,followRedir=true,o=outputfile }
	if ret == CURL.OK then
		if outputfile then
			return 1
		end
		return data
	else
		return nil
	end
end

-- Text of a table cell: tags removed, white space collapsed.
function celltext(cell)
	cell = cell:gsub('<.->', "")
	cell = cell:gsub("&#150;", "-")
	cell = cell:gsub("&nbsp;", " ")
	cell = cell:gsub('%s+', " ")
	cell = cell:gsub("^ ", "")
	cell = cell:gsub(" $", "")
	return cell
end

-- Reads the price table of the page: the column titles into top, one row
-- per region into hop ([0] address of its page, [1] name, [2] and [3]
-- prices, [4] difference). Returns false when the page has no such table.
function gethtml(hosturl)
	local data = getdata(hosturl .. '/heizoelpreise.htm')
	if data == nil then return false end
	local thead = data:match("<thead>(.-)</thead>")
	local tbody = data:match("</thead>%s*<tbody>(.-)</tbody>")
	if thead == nil or tbody == nil then return false end
	for th in thead:gmatch("<th[^>]*>(.-)</th>") do
		top[#top + 1] = celltext(th)
	end
	for tr in tbody:gmatch("<tr[^>]*>(.-)</tr>") do
		local row = {}
		row[0] = tr:match('<a href="(.-)"')
		for td in tr:gmatch("<td[^>]*>(.-)</td>") do
			row[#row + 1] = celltext(td)
		end
		if row[0] and #row >= 4 then
			hop[#hop + 1] = row
		end
	end
	if #top < 4 or #hop == 0 then return false end
	top.title = "Heizölpreise"
	local stand = data:match("Stand: (%d+%.%d+%.%d+, %d+:%d+ Uhr)")
	if stand then top.title = top.title .. ", Stand " .. stand end
	return true
end

function paintFrame(x, y, w, h, c)
	local  f = 2 -- breite
	hi= h-(2*f)
	-- top
	local _x = x - SCREEN.OFF_X
	local _y = y - SCREEN.OFF_Y
	n:PaintBox(_x, _y    , w, f, c, conf.corner_large, conf.corner_top)
	-- bottom
 	n:PaintBox(_x, _y+h-f, w, f, c, conf.corner_large, conf.corner_bottom)
	-- left
  	n:PaintBox(_x  , _y+f, f, hi , c)
	-- right
 	n:PaintBox(_x+w-f, _y+f, f, hi, c)
end

function getMaxScreenWidth()
	local max_w = SCREEN.END_X - SCREEN.OFF_X
	return max_w
end

function getMaxScreenHeight()
	local max_h = SCREEN.END_Y - SCREEN.OFF_Y
	return max_h
end

-- True when the file begins like a PNG, JPEG or GIF picture.
function isPicture(file)
	local f = io.open(file, "rb")
	if f == nil then return false end
	local head = f:read(4) or ""
	f:close()
	return head == "\137PNG" or head:sub(1, 3) == "\255\216\255" or head:sub(1, 3) == "GIF"
end

function picView(hosturl,url,titletxt)
	local fpic = "/tmp/chart.png"
	local data = getdata(hosturl .. "/" .. url)
	local ww = nil
	if data then
		-- The page names several pictures. The price chart is the one
		-- that is no map, and a picture the page names need not exist.
		for urlPic in data:gmatch('<img class="img%-fluid" src="(/FE_CHARTS/pngs/[^"]-)"') do
			if not urlPic:find("map_chart", 1, true) and getdata(hosturl .. urlPic,fpic) and isPicture(fpic) then
				local picW,picH = n:GetSize(fpic)
				ww = cwindow.new{x=0, y=0, dx=picW+20, dy=picH+20, title=titletxt, icon="info"}
				cpicture.new{parent=ww, x=10, y=0, dx=picW, dy=picH, image=fpic}
				ww:setCenterPos{3}
				ww:paint()
				break
			end
		end
	end
	if ww then
		local msg, data = nil,nil
		local ok = 0
		repeat
			msg, data = n:GetInput(500)
			if msg == RC.ok then
				ok = ok + 1
			end
		until msg == RC.home or msg == RC.setup or (RC.ok and ok == 1)
		ww:hide()
	else
		local text = "Für diese Region gibt es kein Verlaufsbild."
		if not data then
			text = "Die Seite der Region konnte nicht gelesen werden."
		end
		messagebox.exec{title=titletxt, text=text, icon="info", timeout=5, buttons={"ok"}}
	end
	os.remove(fpic)
end

function start(deat)
	hop = {}
	top = {}

	local hosturl = "https://www.fastenergy." .. deat
	local flag = ""
	if deat == "at" then
		flag = decodeImage("data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABQAAAANCAIAAAAmMtkJAAAAO0lEQVQokWO8IcfKQC5gIlsnpZpZ/n3/TbZmxjf9TeRr/v//P9maBzDA3k5oJlsz4zVRCmxm4hyKKQwAZ68L/TO9MI8AAAAASUVORK5CYII=")
	else
		flag = decodeImage("data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABQAAAAMCAIAAADtbgqsAAAAL0lEQVQokWNgGJKAkYkSzRsp0fyIAs0svyjRzKFJvmbG/2cosJmBguCmJKYo0wwAOIMEotbwjZsAAAAASUVORK5CYII=")
	end
	if not gethtml(hosturl) then
		os.remove(flag)
		messagebox.exec{title="Heizölpreise", text="Die Preise konnten nicht gelesen werden.", icon="error", timeout=10, buttons={"ok"}}
		return
	end
	conf.selectMax = #hop
	local vSpace = n:FontHeight(FontMenu)
	local vS = math.floor((vSpace/7))
	vSpace = vSpace + math.floor(vSpace/10)+vS
	local vSHalf = math.floor(vSpace/2)
	local xStart = 40
	local yStart = vSHalf
	local _dy = (conf.selectMax+1)*vSpace+vSHalf+(n:FontHeight(FontTitle)*2)+yStart --h
	local sh = getMaxScreenHeight()
	local y =  math.floor((sh-_dy)/2) + SCREEN.OFF_Y

	local textMax = 0
	for k, v in pairs(hop) do
		local tw = n:getRenderWidth(FontMenu,v[1])
		if tw>textMax then textMax = tw end
	end
	local minusW  = n:getRenderWidth(FontMenu,"-:")
	local row = n:getRenderWidth(FontMenu,hop[1][2])
	row = math.floor(row+(row/2))
	local sw = getMaxScreenWidth()
	local _dx = (xStart*2)+textMax+(row*4)  --w
	if _dx > sw then _dx = sw end
	local x = math.floor((sw-_dx)/2) + SCREEN.OFF_X
	local land = "Deutschland"
	if deat == "de" then land = "Österreich" end
	local w = cwindow.new{x=x, y=y, dx=_dx, dy=_dy, title=top.title, icon=flag, btnRed="Heizölpreise für " .. land}
	local ct = ctext.new {parent=w, x=xStart,  y=yStart  , dx=_dx, dy=vSpace-vSHalf, text=top[1] , font_text=FontMenu}
	ctext.new{parent=w, x=xStart+textMax+ row, y=yStart  , dx=_dx, dy=vSpace-vSHalf, text=top[2] , font_text=FontMenu}
	ctext.new{parent=w, x=xStart+textMax+(row*2), y=yStart  , dx=_dx, dy=vSpace-vSHalf, text=top[3] , font_text=FontMenu}
	ctext.new{parent=w, x=xStart+textMax+(row*3), y=yStart  , dx=_dx, dy=vSpace-vSHalf, text=top[4] , font_text=FontMenu}
	yStart = yStart + vSHalf
	local lineH = 0
	for k, v in pairs(hop) do
		lineH = vSpace*k
		ctext.new{parent=w, x=xStart, y=yStart+lineH  , dx=_dx, dy=vSpace-vSHalf, text=v[1], font_text=FontMenu}
		ctext.new{parent=w, x=xStart+textMax+row, y=yStart+lineH  , dx=_dx, dy=vSpace-vSHalf, text=v[2], font_text=FontMenu}
		ctext.new{parent=w, x=xStart+textMax+(row*2), y=yStart+lineH  , dx=_dx, dy=vSpace-vSHalf, text=v[3], font_text=FontMenu}
		-- The difference reads "+ 0,22 €", "- 0,03 €" or "0,00 €".
		local pm = v[4]:match("^([%+%-])") or " "
		local diff = v[4]:match("(%d+,%d+.*)$") or v[4]
		local coltext = COL.WHITE 
		if pm == "-" then coltext = COL.GREEN
		elseif pm == "+" then coltext = COL.RED end
		ctext.new{parent=w, x=xStart+textMax+(row*3), y=yStart+lineH  , dx=_dx, dy=vSpace-vSHalf, text=pm, font_text=FontMenu,color_text=coltext}
		ctext.new{parent=w, x=xStart+textMax+(row*3)+minusW, y=yStart+lineH  , dx=_dx, dy=vSpace-vSHalf, text=diff, font_text=FontMenu,color_text=coltext}
	end
	w:paint()
	conf.select = 1
-------------------------------

	local Space = y+yStart+vSpace
	paintFrame(x,Space+(vSpace*conf.select)+vS,_dx,vSpace,COL.WHITE)
	n:PaintBox(x+20-SCREEN.OFF_X,Space+math.floor((vSpace/2))-SCREEN.OFF_Y, _dx-40, 1, COL.WHITE)
	local msg, data = nil,nil
	local restart = false
	repeat
		msg, data = n:GetInput(500)
		if msg == RC.down then
			paintFrame(x,Space+(vSpace*conf.select)+vS,_dx,vSpace,COL.MENUCONTENT )
			conf.select = conf.select + 1
			if conf.select > conf.selectMax then conf.select = 1 end
		elseif msg == RC.up then
			paintFrame(x,Space+(vSpace*conf.select)+vS,_dx,vSpace,COL.MENUCONTENT )
			conf.select = conf.select - 1
			if conf.select < 1 then conf.select = conf.selectMax end
		elseif msg == RC.ok then
-- 			w:hide()
			picView(hosturl,hop[conf.select][0],hop[conf.select][1])
-- 			w:paint()
		elseif msg == RC.red then
			if deat == "de" then deat = "at" else deat = "de" end
			restart = true
		end
		paintFrame(x,Space+(vSpace*conf.select)+vS,_dx,vSpace,COL.WHITE)

	until msg == RC.home or msg == RC.setup or restart
	w:hide()
	os.remove(flag)
	if restart then	start(deat) end
end

function main()
	loadConfig()
	start("de")
end

main()
