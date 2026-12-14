local E = require("../src/Economy")

local function ticks(s, n)
	for _ = 1,n do E.step(s) end
end

local function act(s, key)
	assert(E.act(s,key), key.." at "..s.time)
end

local function waitFor(s, predicate)
	for _ = 1,1800 do
		if predicate(s) then return end
		E.step(s)
	end
	error("timeout at "..s.time)
end

local function sellByHand(s, goal)
	while s.cash < goal do
		if s.nests[1] > 0 then act(s,"nest1") end
		if s.nests[2] > 0 then act(s,"nest2") end
		if s.held > 0 then act(s,"stock") end
		ticks(s,10)
		assert(s.time < 120)
	end
end

for choice in E.upgrades do
	local s = E.new()
	assert(s.cash == 0 and s.nests[1] == 2 and s.hens == 1)
	for _,key in {"stock","nest2","hen","hire","price","plant","invalid"} do
		assert(not E.act(s,key))
	end
	act(s,"nest1")
	assert(s.held == 2 and not E.act(s,"nest1"))
	act(s,"stock")
	ticks(s,59)
	assert(s.cash == 0 and #s.stock == 2)
	E.step(s)
	assert(s.cash == 5 and #s.stock == 1 and not E.act(s,"hen"))
	ticks(s,60)
	assert(s.cash == 10 and s.nests[1] == 1 and not E.act(s,choice))
	act(s,"hen")
	ticks(s,29)
	assert(s.hens == 1 and s.cash == 0 and not E.cost(s,choice))
	E.step(s)
	assert(s.hens == 2 and s.nests[2] == 0 and not E.act(s,choice))
	ticks(s,120)
	assert(s.nests[2] == 1)
	sellByHand(s,15)
	assert(not E.act(s,"hire") and not E.act(s,"hen"))
	act(s,choice)
	assert(s.cash == 5 and not E.act(s,"hire"))
	sellByHand(s,15)
	assert(not E.act(s,choice))
	for key in E.upgrades do
		if key ~= choice then assert(E.cost(s,key) == 10) end
	end
	act(s,"hire")
	waitFor(s,function(state) return state.before == 1 end)
	assert(not s.completed and s.last.source == "carrier")
	act(s,"plant")
	assert(not E.act(s,"plant") and not s.completed)
	waitFor(s,function(state) return state.after == 1 end)
	assert(s.completed > s.planted and s.before == 1)
	local first = s.completed
	waitFor(s,function(state) return state.after >= 4 end)
	assert(s.completed == first and not E.act(s,"hire"))
	for key in E.upgrades do
		if key ~= choice then act(s,key) end
	end
	print(choice,"first post-plant carrier sale",first,"seconds")
end

local full = E.new()
ticks(full,1000)
assert(full.nests[1] == E.capacity)
act(full,"nest1")
ticks(full,119)
assert(full.nests[1] == 0)
E.step(full)
assert(full.nests[1] == 1)

local fifo = E.new()
fifo.hens = 2
fifo.cash = 45
act(fifo,"production")
act(fifo,"speed")
act(fifo,"price")
act(fifo,"nest1")
act(fifo,"hire")
act(fifo,"stock")
ticks(fifo,39)
assert(fifo.cash == 0 and fifo.nests[1] == 0)
E.step(fifo)
assert(fifo.cash == 7 and fifo.last.source == "player")
ticks(fifo,40)
assert(fifo.nests[1] == 1 and fifo.nests[2] == 1)
act(fifo,"nest1")
ticks(fifo,20)
assert(fifo.carrier.target == 2 and #fifo.stock == 0)
act(fifo,"stock")
ticks(fifo,20)
assert(fifo.nests[2] == 0 and fifo.carrier.target == "stock")
act(fifo,"plant")
ticks(fifo,20)
assert(fifo.last.source == "player" and not fifo.completed and fifo.stock[1] == "carrier")
ticks(fifo,40)
assert(fifo.after == 1 and fifo.before == 0 and fifo.cash == 28)

local mixed = E.new()
mixed.hens = 2
mixed.cash = 25
act(mixed,"price")
act(mixed,"hire")
ticks(mixed,21)
act(mixed,"nest1")
act(mixed,"stock")
ticks(mixed,20)
assert(table.concat(mixed.stock,",") == "player,carrier")
act(mixed,"plant")
ticks(mixed,40)
assert(mixed.after == 0 and mixed.last.source == "player" and mixed.stock[1] == "carrier")
ticks(mixed,60)
assert(mixed.after == 1)

for _,upgrade in {"none","production","speed","price","both"} do
	local s = E.new()
	s.hens = 2
	s.nests = {0,0}
	if upgrade == "both" then
		s.upgrades.production, s.upgrades.speed = true,true
	elseif upgrade ~= "none" then
		s.upgrades[upgrade] = true
	end
	for _ = 1,6600 do
		for i = 1,2 do E.act(s,"nest"..i) end
		E.act(s,"stock")
		E.step(s)
		if s.tick == 600 then s.cash, s.sales = 0,0 end
	end
	print(upgrade,s.sales/10,"sales/min",s.cash/10,"cash/min",#s.stock,"queued")
	assert(s.sales == (if upgrade == "both" then 150 else 100))
	assert(s.cash == (if upgrade == "price" then 700 elseif upgrade == "both" then 750 else 500))
end
print("Economy tests passed")
