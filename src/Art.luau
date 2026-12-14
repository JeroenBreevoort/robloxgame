local Art = {}
local assets = game:GetService("ServerStorage"):FindFirstChild("FarmArt")
local v = Vector3.new
local cream, wood, honey, leaf = 0xFFF1CB, 0x854732, 0xE7A34E, 0x488243

local function block(parent, color, x,y,z, w,h,d, shape, angle)
	local p = Instance.new("Part")
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.Material = Enum.Material.SmoothPlastic
	p.Color = Color3.fromHex(string.format("%06x", color))
	p.Size = v(w,h,d)
	p.CFrame = CFrame.new(x,y,z) * CFrame.Angles(0,0,math.rad(angle or 0))
	p.Shape = shape or Enum.PartType.Block
	p.Parent = parent
	return p
end

Art.block = block
local ball = Enum.PartType.Ball
local build = {}

function build.Hen(m)
	for _, x in {-0.48, 0.48} do
		block(m,honey,x,0.4,0, 0.25,0.8,0.32)
		block(m,cream,x*2,1.4,0, 0.8,1.2,1.5,ball)
	end
	block(m,0xFFFAE9,0,1.4,0, 2.2,2,2.3,ball)
	block(m,cream,0,2.3,0.65, 1.6,1.6,1.5,ball)
	for _, x in {-0.38, 0.38} do
		block(m,0x322637,x,2.45,1.3, 0.22,0.25,0.2,ball)
		block(m,0xD34635,x*0.6,3,0.65, 0.55,0.8,0.58,ball)
	end
	block(m,0xFFAA29,0,2.1,1.5, 0.55,0.32,0.5)
end

function build.Egg(m)
	block(m,cream,0,0.58,0, 0.91,1.16,0.91,ball)
end

function build.Crate(m)
	block(m,wood,0,0.12,0, 4,0.24,2)
	for _, sign in {-1,1} do
		for _, y in {0.32,0.76} do
			block(m,honey,0,y,sign, 4,0.34,0.14)
			block(m,honey,sign*1.91,y,0, 0.18,0.34,2)
		end
	end
end

function build.Nest(m)
	block(m,wood,0,0.3,0, 5,0.6,3.6)
	block(m,0xF6CA69,0,0.66,0, 4.9,0.6,3.5,ball)
	for _, z in {-1.6,1.6} do
		block(m,honey,0,0.68,z, 5,0.45,0.28)
	end
end

function build.Stand(m)
	block(m,wood,0,1,0, 8,2,3.8)
	for i = -3,3 do
		block(m,honey,i,1,1.94, 0.88,1.75,0.1)
		local stripe = if i%2 == 0 then cream else 0xE4543E
		block(m,stripe,i*1.3,6,-0.85, 1.3,0.43,3.5)
		block(m,stripe,i*1.3,5.65,0.8, 1.3,0.86,0.3,ball)
	end
	for _,x in {-3.6,3.6} do
		block(m,wood,x,4,-1.3, 0.4,4,0.4)
	end
	block(m,cream,0,2.1,0, 8.4,0.25,4.25)
end

local function person(m, jacket, skin, hat)
	for _,sign in {-1,1} do
		block(m,0x354763,sign*0.41,0.6,0, 0.68,1.2,0.82)
		block(m,skin,sign*1.02,1.75,0.1, 0.5,1.34,0.64)
		block(m,0x30263A,sign*0.34,3.2,0.79, 0.15,0.24,0.12,ball)
	end
	block(m,jacket,0,1.86,0, 1.65,1.65,1.15)
	block(m,skin,0,3.2,0, 1.85,1.66,1.7,ball)
	block(m,hat,0,3.86,0, 2.7,0.28,2.7,ball)
	block(m,hat,0,4,0, 1.98,0.94,1.88,ball)
end

function build.Carrier(m)
	person(m,0x348B7B,0xA95D39,0xFFD066)
end

function build.Shopper(m)
	person(m,0xB45270,0xF7BE8D,0x792F43)
end

function build.Basket(m)
	block(m,wood,0,0.4,0, 1.94,0.8,1.44)
	block(m,honey,0,0.76,0, 2.08,0.2,1.58)
	for _,x in {-0.9,0.9} do
		block(m,honey,x,1.14,0, 0.16,1,0.16)
	end
	block(m,honey,0,1.63,0, 1.94,0.16,0.16)
end

function build.Patch(m)
	block(m,wood,0,0.15,0, 8,0.3,5)
	for i = -2,2 do
		block(m,0xAA6545,i*1.5,0.36,0, 1.34,0.38,4.6)
	end
end

function build.Seed(m)
	block(m,cream,0,1.3,0, 2.1,2.6,0.35)
	block(m,0xF98324,0,1.08,0.2, 0.88,1.42,0.22,ball,-24)
	block(m,leaf,0.35,1.88,0.2, 0.62,0.75,0.25,ball)
end

function build.Sprout(m)
	for _,sign in {-1,1} do
		block(m,leaf,sign*0.41,0.63,0, 0.8,1.6,0.78,ball,-sign*42)
	end
end

local widths = {
	Hen=2.7, Egg=0.91, Crate=4, Nest=5, Stand=9.1, Carrier=2.7,
	Shopper=2.7, Basket=2, Patch=8, Seed=2.1, Sprout=1.6,
}

function Art.make(parent, name, position, action)
	local source = assets and assets:FindFirstChild(name)
	local model = Instance.new("Model")
	model.Name = name
	if source and (source:IsA("BasePart") or source:IsA("Model") and source:FindFirstChildWhichIsA("BasePart", true)) then
		local copy = source:Clone()
		copy.Parent = model
		for _,child in model:GetDescendants() do
			if child:IsA("LuaSourceContainer") then
				child:Destroy()
			elseif child:IsA("BasePart") then
				child.Anchored = true
				child.CanCollide = false
				child.CanTouch = false
				child.CanQuery = true
			end
		end
		model:ScaleTo(widths[name] / model:GetExtentsSize().X)
	else
		build[name](model)
	end
	local frame, size = model:GetBoundingBox()
	model.WorldPivot = CFrame.new(frame.Position - v(0,size.Y/2,0))
	model:PivotTo(CFrame.new(position))
	model:SetAttribute("Action", action)
	model.Parent = parent
	return model
end

return Art
