require"table.new"
local g = love.graphics

local tester = {}
local w, h = g.getDimensions()
local samples = math.floor(w/4)
local next_sample = 1

local floor = math.floor

local samp = {
	table.new(samples,1),
	table.new(samples,1),
	table.new(samples,1),
	table.new(samples,1),
}

for i=1,samples do
	samp[1][i] = 0
	samp[2][i] = 0
	samp[3][i] = 0
	samp[4][i] = 0
end
samp[1].avg = 0
samp[2].avg = 0
samp[3].avg = 0
samp[4].avg = 0

local subject = {}

function tester.set_subjects(a,b,c,d)
	subject[1], subject[2] = a, b
	subject[3], subject[4] = c, d
end

function tester.update()
	for i=1,4 do
		samp[i][next_sample] = love.timer.getTime()
		if subject[i] then subject[i]() end
		samp[i][next_sample] = love.timer.getTime() - samp[i][next_sample]
	end
	next_sample = next_sample%samples + 1

	--compute averages
	for i=1,samples do
		samp[1].avg = samp[1].avg+samp[1][i]
		samp[2].avg = samp[2].avg+samp[2][i]
		samp[3].avg = samp[3].avg+samp[3][i]
		samp[4].avg = samp[4].avg+samp[4][i]
	end
	samp[1].avg = samp[1].avg / samples
	samp[2].avg = samp[2].avg / samples
	samp[3].avg = samp[3].avg / samples
	samp[4].avg = samp[4].avg / samples
end

function tester.draw()
	local ms_scale = 200*h -- 1/5 of screen height is 1ms
	g.push("all")
	g.setLineStyle("rough")
	g.setLineWidth(.5)

	g.setColor(0,1,0)
	for i = 1, samples do
		g.line(i*4-3.5, h, i*4-3.5, h-(samp[1][i]*ms_scale))
	end
	g.line(0, h-floor(samp[1].avg*ms_scale)+.5, w, h-floor(samp[1].avg*ms_scale)+.5)
	g.print(samp[1].avg,10,20)

	g.setColor(1,0,0)
	for i = 1, samples do
		g.line(i*4-2.5, h, i*4-2.5, h-(samp[2][i]*ms_scale))
	end
	g.line(0, h-floor(samp[2].avg*ms_scale)+.5, w, h-floor(samp[2].avg*ms_scale)+.5)
	g.print(samp[2].avg, 10, 40)

	g.setColor(0,0,1)
	for i = 1, samples do
		g.line(i*4-2.5, h, i*4-2.5, h-(samp[3][i]*ms_scale))
	end
	g.line(0, h-floor(samp[3].avg*ms_scale)+.5, w, h-floor(samp[3].avg*ms_scale)+.5)
	g.print(samp[3].avg, 10, 60)

	g.setColor(1,1,1)
	for i = 1, samples do
		g.line(i*4-2.5, h, i*4-2.5, h-(samp[4][i]*ms_scale))
	end
	g.line(0, h-floor(samp[4].avg*ms_scale)+.5, w, h-floor(samp[4].avg*ms_scale)+.5)
	g.print(samp[4].avg, 10, 80)

	g.setColor(0,0,0)
	g.rectangle("fill",0,0,70,20)
	g.rectangle("fill",0,h*4/5-20,70,20)
	g.rectangle("fill",0,h*3/5-20,70,20)
	g.setColor(1,1,1)
	g.line(0, h*4/5-.5, w, h*4/5-.5)
	g.line(0, h*3/5-.5, w, h*3/5-.5)
	g.line(next_sample*4-3.5, h*3/5, next_sample*4-3.5, h)
	g.print("1ms", 0, h*4/5-20)
	g.print("2ms", 0, h*3/5-20)
	g.pop()
end

return tester
