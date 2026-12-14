local roblox = require("@lune/roblox")
local luau = require("@lune/luau")
local fs = require("@lune/fs")
local E = require("../src/Economy")
local V, C = roblox.Vector3.new, roblox.CFrame.new
local function near(a,b)
	assert((a-b).Magnitude < 0.001,`{a} should be {b}`)
end

local storage = roblox.Instance.new("ServerStorage")
local env = {
	workspace=roblox.Instance.new("Folder"),
	game={GetService=function() return storage end},
	Random={new=function() return { NextNumber=function() return 0 end } end},
	script={Parent={Economy=E}},
	require=function(module) return module end,
}
for key,value in roblox do env[key]=value end
local function load(name)
	return luau.load(fs.readFile("src/"..name..".luau"),{environment=env})()
end

roblox.implementMethod("Model","GetBoundingBox",function() return C(),V(1,1,1) end)
roblox.implementMethod("Model","PivotTo",function(m,frame) m.WorldPivot=frame end)
roblox.implementMethod("Model","GetPivot",function(m) return m.WorldPivot end)
env.script.Parent.Art = load("Art")
local scene = load("Scene")
local farm,draw = scene.create()
local s = E.new()
draw(s)
near(farm.Coop:GetPivot().Position,V(-12,300,-13.5))
near(farm.Hen:GetPivot().Position,V(-18,300.7,-8))
assert(not farm:GetAttribute("ImportedSign") and not farm:GetAttribute("Dressed"))
near(farm.OpenSign:GetPivot().Position,V(12,304.81,-5.75))
near(farm.Crate:GetPivot().Position,V(12,303.1,-4.34))
assert(farm.OpenSign:GetAttribute("Action") == "stock")
local function findEgg(point)
	for _,item in farm:GetChildren() do
		if item.Name == "Egg" and (item:GetPivot().Position-point).Magnitude < 0.001 then
			return item
		end
	end
	error(`Missing egg at {point}`)
end
findEgg(V(-19.17,300.88,-4))
s.hens = 2
s.stock = {"player","player","player"}
s.shopping = 0
s.carrier = {at="hire"}
draw(s)
for i = -1,1 do findEgg(V(12+i*1.15,303.60,-4.34)) end
near(farm.Seed:GetPivot().Position,V(12,300.5,9))
assert(E.act(s,"plant"))
for _ = 1,31 do E.step(s) end
draw(s)
assert(not farm:FindFirstChild("Seed"))
near(farm.Sprout:GetPivot().Position,V(12,300.5,9))
local carrier = farm.Carrier:GetPivot()
local basket = farm.Basket:GetPivot()
near(carrier:PointToObjectSpace(basket.Position),V(0,1.2,1.2))
assert(math.abs(carrier.LookVector.X) > 0.5)
local cargo = findEgg((basket*C(0,0.62,0)).Position)
near(cargo:GetPivot().UpVector,carrier.UpVector)
for _ = 1,33 do E.step(s) end
draw(s)
local shopper = farm.Shopper:GetPivot()
local purchase = findEgg((shopper*C(-0.65,1.7,0.96)).Position)
near(purchase:GetPivot().LookVector,shopper.LookVector)
print("Native placeholder creation, station placement, egg sockets, planting and rotated NPC attachments passed")

local assets = roblox.Instance.new("Folder")
assets.Name = "FarmArt"
assets.Parent = storage
local widths = {
	Coop=7.19, Hen=2.7, Nest=5, Egg=0.91, Stand=9.1, OpenSign=3.89, Crate=4,
	Carrier=2.7, Basket=2, Shopper=2.7, Patch=8, Seed=2.1, Sprout=1.6,
}
roblox.implementMethod("Model","GetExtentsSize",function() return V(2,4,6) end)
roblox.implementMethod("Model","ScaleTo",function(model,scale)
	assert(math.abs(scale*2-widths[model.Name]) < 0.001)
	model:SetAttribute("scaled",true)
end)
local art = load("Art")
for name in widths do
	local source = roblox.Instance.new("MeshPart")
	source.Name = name
	source.Archivable = true
	source.Anchored = false
	source.Parent = assets
	local slot = art.make(farm,name,V(0,300,0))
	assert(slot:GetAttribute("scaled") and slot[name].Anchored and not slot[name].CanCollide)
	assert(source.Parent == assets and not source.Anchored)
end
print("13 named art slot widths, clone isolation and collision flags passed")
local scenery = roblox.Instance.new("Folder")
scenery.Name = "Scenery"
scenery.Parent = env.workspace
env.script.Parent.Art = art
local dressed,redraw,prompts = load("Scene").create()
assert(dressed:GetAttribute("Dressed") and dressed:GetAttribute("ImportedSign"))
local state = E.new()
redraw(state)
assert(prompts.nest1.Enabled and prompts.hen.Enabled and not prompts.nest2.Enabled)
assert(not prompts.stock.Enabled and not prompts.price.Enabled and not prompts.hire.Enabled)
state.held=2
redraw(state)
assert(prompts.stock.Enabled)
state.held=0
state.hens = 2
state.nests[2]=1
redraw(state)
assert(prompts.nest2.Enabled and not prompts.hen.Enabled)
local parts,hens = 0,0
for _,child in dressed:GetChildren() do
	if child:IsA("BasePart") then parts+=1 end
	if child.Name=="Hen" then
		hens+=1
		assert(child:GetPivot().Position.Y==300)
	end
end
assert(parts==5 and hens==2)
print("Dressed scene retains ground and four paths, both hens grounded, imported sign detected")
local walls = dressed.Collision
local posts,edges=0,0
for _,wall in walls:GetChildren() do
	assert(wall.Anchored and wall.CanCollide and wall.Transparency==1)
	if wall.Name=="PennantPost" then
		local p=wall.CFrame.Position
		near(p,V(if p.X<0 then -6.78 else 5.82,303.495,-12.05))
		posts+=1
	elseif wall.Name=="Edge" then
		local p=wall.CFrame.Position
		assert(math.abs(p.X)==79.5 or math.abs(p.Z)==59.5)
		edges+=1
	end
end
assert(#walls:GetChildren()==10 and posts==2 and edges==4)
near(walls.BackFence.CFrame.Position,V(-5.9,301.12,-20))
near(walls.BackFence.Size,V(48.8,2.24,0.49))
near(walls.LeftFence.Size,V(0.49,2.24,39.04))
near(walls.Coop.Size,V(7.19,8.51,8.72))
near(walls.Stand.Size,V(9.1,9.58,6.34))
local approaches = {
	nest1={-18,1}, nest2={-6,1}, hen={-6,1}, stock={12,1},
	hire={-13,9}, plant={6,9}, production={-19,1}, price={4,1}, speed={17,1},
}
for key,point in approaches do
	local p=V(point[1],303,point[2])
	local prompt=prompts[key]
	assert((prompt.Parent.CFrame.Position-p).Magnitude < prompt.MaxActivationDistance,key)
	for _,wall in walls:GetChildren() do
		local delta=wall.CFrame:PointToObjectSpace(p)
		assert(math.abs(delta.X)>wall.Size.X/2+1 or math.abs(delta.Z)>wall.Size.Z/2+1,key)
	end
end
for key in E.upgrades do
	local prompt=prompts[key]
	assert(prompt.Enabled and prompt.Parent.CanCollide and prompt.ActionText:find("$10",1,true))
	assert(prompt.ObjectText:find("→"))
end
assert(prompts.price.ObjectText=="Egg price $5 → $7")
state.cash=25
assert(E.act(state,"price"))
redraw(state)
assert(not prompts.price.Enabled and not prompts.price.Parent.CanCollide and prompts.production.Enabled and prompts.speed.Enabled)
assert(prompts.hire.Enabled and not prompts.plant.Enabled)
assert(E.act(state,"hire"))
state.stock={"player","carrier"}
state.shopping=59
redraw(state)
local stand=prompts.stock.Parent.BillboardGui.TextLabel
assert(stand.Text=="Stand · 2\nCarrier #2")
assert(prompts.plant.Enabled and not prompts.hire.Enabled)
E.step(state)
redraw(state)
assert(stand.Text=="Stand · 1\nManual +$7")
for _=1,60 do E.step(state) end
redraw(state)
assert(stand.Text:find("Carrier +$7",1,true))
for _,npc in {dressed.Carrier,dressed.Shopper,dressed.Basket} do
	for _,part in npc:GetDescendants() do
		if part:IsA("BasePart") then assert(not part.CanCollide) end
	end
end
print("Collision shells, all path approaches, physical upgrades, hire, patch, NPC pass-through and FIFO payout labels passed")
