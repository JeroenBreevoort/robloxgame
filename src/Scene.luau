local Art = require(script.Parent.Art)
local Economy = require(script.Parent.Economy)
local Scene = {}
local make, block = Art.make, Art.block
local v = Vector3.new
local floor = 300
local function pos(x,z,y)
	return v(x, floor + (y or 0), z)
end

local nests = { pos(-18,-4), pos(-6,-4) }
local stand = pos(12,-6)
local patch = pos(12,9)
local crate = stand+v(0,3.10,1.66)
local paths = {
	[1] = pos(-16,0), [2] = pos(-4,0), stock = pos(10,0), hire = pos(-17,9),
}
Scene.stops = {
	nest1 = pos(-22.5,-4), nest2 = pos(-10.5,-4), stock = pos(5.5,-4),
	plant = pos(6,9),
}
Scene.spawn = pos(0,8)

local function landscape(root)
	block(root,0x92BF61,0,floor-1,0, 160,2,120).CanCollide = true
	block(root,0xEECB8F,23,floor,0, 8,0.08,100)
	block(root,0xEECB8F,1,floor,1, 42,0.06,4)
	block(root,0xEECB8F,0,floor,9, 6,0.07,14)
	if workspace:FindFirstChild("Scenery") then
		root:SetAttribute("Dressed",true)
		return
	end
	for i = -6,5 do
		block(root,0xA5633C,i*5,floor+1,-20, 0.55,2.5,0.55)
		for _, y in {0.65,1.55} do
			block(root,0xF1CC86,i*5+2.5,floor+y,-20, 5,0.4,0.28)
		end
	end
	for _,p in { {-28,-10}, {-26,10}, {32,6}, {-20,-16}, {3,-16}, {31,-12}, {25,21}, {-18,22} } do
		local x,z = p[1],p[2]
		block(root,0x7B5031,x,floor+2,z, 1.4,4,1.4)
		block(root,0x43865A,x,floor+5,z, 7,7,7,Enum.PartType.Ball)
		block(root,0x69A746,x+1,floor+7,z, 5,5,5,Enum.PartType.Ball)
	end
	local random = Random.new(21)
	for _ = 1,90 do
		local x,z = random:NextNumber(-24,18),random:NextNumber(-13,14)
		if math.abs(z-1) > 2.4 and math.abs(x) > 3 then
			block(root,0x77A84A,x,floor,z, 0.78,0.2,0.41,Enum.PartType.Ball)
			if random:NextNumber() < 0.28 then
				block(root,0xFFE698,x,floor+0.23,z, 0.44,0.45,0.44,Enum.PartType.Ball)
			end
		end
	end
end

local function move(model, from, to, fraction)
	local p = math.clamp(fraction,0,1)
	local bounce = math.abs(math.sin(p*math.pi*7))
	local direction = if to.X < from.X then -1 else 1
	model:PivotTo(CFrame.new(from:Lerp(to,p) + v(0,bounce*0.31,0))
		* CFrame.Angles(0,direction*0.75,math.sin(p*math.pi*7)*0.09))
end

function Scene.create()
	local root = Instance.new("Model")
	root.Name = "FarmSession"
	root.ModelStreamingMode = Enum.ModelStreamingMode.Persistent
	landscape(root)
	local coop = make(root,"Coop",pos(-12,-13.5))
	make(root,"Stand",stand,"stock")
	local sign = make(root,"OpenSign",stand+v(0,4.81,0.25),"stock")
	root:SetAttribute("ImportedSign",sign:GetAttribute("Imported"))
	make(root,"Crate",crate,"stock")
	local bowls, eggs = {}, { {}, {} }
	for i,location in nests do
		bowls[i] = make(root,"Nest",location)
	end
	local henHeight = 0
	if not (coop:GetAttribute("Imported") and bowls[1]:GetAttribute("Imported")) then
		henHeight = 0.7
		for i,location in nests do
			local perch = block(root,0xA5633C,location.X,floor+0.35,-8, 5.4,0.7,1.1)
			if i == 2 then perch:SetAttribute("Action","hen") end
		end
	end
	make(root,"Hen",pos(-18,-8,henHeight),"nest1")
	local secondHome = pos(-6,-8,henHeight)
	local hire = make(root,"Basket",paths.hire,"hire")
	hire.Parent = nil
	local second, carrier, basket, cargo, soil, packet
	local shopper = make(root,"Shopper",pos(23,-11))
	local bought = make(root,"Egg",stand)
	local shelf = {}
	local function draw(s)
		for i,location in nests do
			local action = if i <= s.hens then "nest"..i elseif not s.arrival then "hen" else nil
			bowls[i]:SetAttribute("Action",action)
			for j = 1,Economy.capacity do
				if j <= s.nests[i] and not eggs[i][j] then
					eggs[i][j] = make(root,"Egg",location+v((j-2)*1.17,0.88,0),action)
				elseif j > s.nests[i] and eggs[i][j] then
					eggs[i][j]:Destroy()
					eggs[i][j] = nil
				end
			end
		end
		if s.arrival or s.hens == 2 then
			second = second or make(root,"Hen",pos(4,-8),"nest2")
			if s.arrival then
				move(second,pos(4,-8),secondHome,1-(s.arrival-s.tick)/30)
			else
				second:PivotTo(CFrame.new(secondHome))
			end
		end
		for j = 1,3 do
			if s.stock[j] and not shelf[j] then
				shelf[j] = make(root,"Egg",crate+v((j-2)*1.15,0.50,0),"stock")
			elseif not s.stock[j] and shelf[j] then
				shelf[j]:Destroy()
				shelf[j] = nil
			end
		end
		hire.Parent = if Economy.cost(s,"hire") then root else nil
		local c = s.carrier
		if c then
			if not carrier then
				carrier = make(root,"Carrier",paths.hire)
				basket = make(root,"Basket",paths.hire)
				cargo = make(root,"Egg",paths.hire)
				soil = make(root,"Patch",patch,"plant")
				packet = make(root,"Seed",patch+v(0,0.50,0),"plant")
			end
			if s.planted and packet then
				packet:Destroy()
				packet = nil
				soil:SetAttribute("Action",nil)
				make(root,"Sprout",patch+v(0,0.5,0))
			end
			if c.target then
				move(carrier,paths[c.at],paths[c.target],1-(c.due-s.tick)/20)
			else
				carrier:PivotTo(CFrame.new(paths[c.at]))
			end
			local hand = carrier:GetPivot() * CFrame.new(0,1.2,1.2)
			basket:PivotTo(hand)
			cargo.Parent = if c.target == "stock" then root else nil
			cargo:PivotTo(hand * CFrame.new(0,0.62,0))
		end
		local elapsed = if s.last then s.time-s.last.time else math.huge
		local counter = pos(18,-1)
		if elapsed < 1.8 then
			shopper.Parent = root
			move(shopper,counter,pos(26,6),elapsed/1.8)
			bought.Parent = root
			bought:PivotTo(shopper:GetPivot() * CFrame.new(-0.65,1.7,0.96))
		else
			bought.Parent = nil
			local remaining = Economy.value(s,"speed")-(s.shopping or 0)/10
			shopper.Parent = if #s.stock > 0 and remaining <= 2 then root else nil
			move(shopper,pos(25,-3),counter,1-remaining/2)
		end
	end
	return root, draw
end

return Scene
