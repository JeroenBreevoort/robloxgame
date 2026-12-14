local Economy = {}

Economy.capacity = 3
Economy.upgrades = {
	production = { label = "Laying", base = 12, improved = 8, unit = "s" },
	price = { label = "Egg price", base = 5, improved = 7, unit = "" },
	speed = { label = "Shoppers", base = 6, improved = 4, unit = "s" },
}

function Economy.new()
	return {
		tick = 0, time = 0, cash = 0, held = 0, sales = 0,
		nests = { 2, 0 }, laid = { 0, 0 }, stock = {},
		upgrades = {}, hens = 1, nextNest = 1,
		before = 0, after = 0,
	}
end

function Economy.value(s, key)
	local spec = Economy.upgrades[key]
	return if s.upgrades[key] then spec.improved else spec.base
end

function Economy.cost(s, action)
	if action == "hen" and s.hens == 1 and not s.arrival then
		return 10
	elseif Economy.upgrades[action] and s.hens == 2 and not s.upgrades[action] then
		return 10
	elseif action == "hire" and next(s.upgrades) and not s.carrier then
		return 15
	end
	return nil
end

local function stock(s, source)
	if #s.stock == 0 then
		s.shopping = 0
	end
	table.insert(s.stock, source)
end

function Economy.act(s, action)
	local nest = if action == "nest1" then 1 elseif action == "nest2" then 2 else nil
	if nest and s.nests[nest] > 0 then
		s.held += s.nests[nest]
		s.nests[nest] = 0
	elseif action == "stock" and s.held > 0 then
		for _ = 1, s.held do
			stock(s, "player")
		end
		s.held = 0
	elseif action == "plant" and s.carrier and not s.planted then
		s.planted = s.time
	else
		local cost = Economy.cost(s, action)
		if not cost or s.cash < cost then
			return false
		end
		s.cash -= cost
		if action == "hen" then
			s.arrival = s.tick + 30
		elseif action == "hire" then
			s.carrier = { at = "hire" }
		else
			if action == "speed" and s.shopping then
				s.shopping = math.max(0,s.shopping - 20)
			end
			s.upgrades[action] = true
		end
	end
	return true
end

local function dispatch(s, c, target)
	c.target = target
	c.due = s.tick + 20
end

local function carry(s, c)
	if c.target then
		if s.tick < c.due then
			return
		end
		c.at = c.target
		c.target = nil
		if c.at == "stock" then
			stock(s, "carrier")
		elseif s.nests[c.at] > 0 then
			s.nests[c.at] -= 1
			dispatch(s, c, "stock")
			return
		end
	end
	for _ = 1, 2 do
		local i = s.nextNest
		s.nextNest = 3 - i
		if s.nests[i] > 0 then
			dispatch(s, c, i)
			return
		end
	end
end

local function sell(s)
	local source = table.remove(s.stock, 1)
	local amount = Economy.value(s, "price")
	s.shopping = 0
	s.cash += amount
	s.sales += 1
	s.last = { source = source, amount = amount, time = s.time }
	if source == "carrier" then
		if s.planted then
			s.after += 1
			s.completed = s.completed or s.time
		else
			s.before += 1
		end
	end
end

function Economy.step(s)
	s.tick += 1
	s.time = s.tick / 10
	if #s.stock > 0 then
		s.shopping += 1
		if s.shopping >= 10 * Economy.value(s, "speed") then
			sell(s)
		end
	end
	for i = 1, s.hens do
		if s.nests[i] < Economy.capacity then
			s.laid[i] += 1
			if s.laid[i] >= 10 * Economy.value(s, "production") then
				s.laid[i] = 0
				s.nests[i] += 1
			end
		end
	end
	if s.arrival and s.tick >= s.arrival then
		s.hens = 2
		s.arrival = nil
	end
	if s.carrier then
		carry(s, s.carrier)
	end
end

return Economy
