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
local dressed,redraw = load("Scene").create()
assert(dressed:GetAttribute("Dressed") and dressed:GetAttribute("ImportedSign"))
local state = E.new()
state.hens = 2
redraw(state)
local parts,hens = 0,0
for _,child in dressed:GetChildren() do
	if child:IsA("BasePart") then parts+=1 end
	if child.Name=="Hen" then
		hens+=1
		assert(child:GetPivot().Position.Y==300)
	end
end
assert(parts==4 and hens==2)
print("Dressed scene retains ground and three paths, both hens grounded, imported sign detected")
