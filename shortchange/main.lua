local jit = require("jit")
jit.on()
require"table.new"

local tester = require("tester")

local g = love.graphics
local rnd = love.math.newRandomGenerator(1337)

local fdt = 1/100
local t = 0
local pause = false
local n = 1000
local m = 100

local result_n = table.new(n,0)
local result_b = table.new(n,0)
local result_b2 = table.new(n,0)

for i=1,n do
	result_n[i]=0
	result_b[i]=0
	result_b2[i]=0
end

--naive tosser
local function naive_toss(n)
	local c = 0
	for i=1,n do
		c = c + rnd:random(0,1)
		--if rnd:random() > .5 then c = c+1 end
	end
	return c
end

local function naive()
	for i=1,n do
		result_n[i] = naive_toss(m)
	end
end

local lut = table.new(256,0)
lut[0] = 0
for i = 1,255 do
	lut[i] = i%2 + lut[math.floor(i/2)]
end

local pot = table.new(48,0)
pot[1] = 1
for i=2,48 do
	pot[i] = pot[i-1]*2+1
end

local function toss(n)
	local count = 0
	while n > 0 do
		local v = rnd:random(0, pot[math.min(48,n)])
		while v > 0 do
			count = count + lut[v%256]
			v = math.floor(v/256)
		end
		n = n-48
	end
	return count
end

local function bitcount()
	for i=1,n do
		result_b[i] = toss(m)
	end
end

-- bitop method 31 at a time
-- TODO: fix the 32-nd bit bug
-- bitop method 32 at a time
local bit = require("bit")
local function toss2(n)
	local count = 0
	while n > 0 do
		local v = rnd:random(0, pot[math.min(31,n)])
		local v = rnd:random(0, pot[math.min(32,n)])
		v = v - bit.band(0x55555555, bit.rshift(v,1))
		v = bit.band(0x33333333, v) + bit.band(0x33333333, bit.rshift(v,2))
		count = count + bit.rshift(bit.band(0x0f0f0f0f,v+bit.rshift(v,4))*0x01010101,24)
		n = n-31
		count = count + bit.rshift(bit.band(0x0f0f0f0f,v+bit.rshift(v,4))*0x01010101%0x100000000,24)
		n = n-32
	end
	return count
end

local function bitcount2()
	for i=1,n do
		result_b[i] = toss2(m)
		result_b2[i] = toss2(m)
	end
end

tester.set_subjects(naive,bitcount,bitcount2)

function love.update(dt)
	if pause then dt = 0 end
	t = t + dt
	while t>fdt do
		t = t -fdt
		tester.update()
	end
end

local outs = table.new(m,0)
for i=0,m do
	outs[i] = 0
end

local w,h = g.getDimensions()
function love.draw()
	tester.draw()

	for i=0,m do
		outs[i] = 0
	end
	for i=1,n do
		outs[result_b[i]] = outs[result_b[i]]+1
	end
	g.setColor(1,0,0)
	g.setLineWidth(.5)
	g.setLineStyle("smooth")
	for i = 0,m do
		g.line(w/2+i*4-m*2, h/2, w/2+i*4-m*2, h/2 - outs[i])
	end
	g.setColor(1,1,1)
	g.print(love.timer.getFPS())
end

function love.keypressed(k,s,r)
	if k == "escape" then love.event.quit(0) end
	if k == "space" then pause = not pause end
end
