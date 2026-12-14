local R = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local camera = {}
function camera:WorldToViewportPoint(point)
	local p = self.CFrame:PointToObjectSpace(point)
	local half = self.ViewportSize/2
	local scale = half.Y/(-p.Z*math.tan(math.rad(self.FieldOfView/2)))
	return half + R.Vector2.new(p.X,-p.Y)*scale
end

local function item()
	return {UITextSizeConstraint={}}
end
local buttons = {nest1=item(),nest2=item(),hen=item(),stock=item(),hire=item(),plant=item()}
local upgrades = {production=item(),price=item(),speed=item()}
local env = {
	farm={GetAttribute=function(self,key) return self[key] end},
	workspace={CurrentCamera=camera},buttons=buttons,upgrades=upgrades,
	sign=item(),balance=item(),milestone=item(),basket=item(),payout=item(),
}
for key,value in R do env[key]=value end
local client = fs.readFile("src/Client.luau")
local source = assert(client:match("local order = ([^\n]+)"))
local layout = luau.load("local order = "..source.."\n"..assert(client:match("(local function layout%(%).-)\nlocal function hit")).."\nreturn layout",{environment=env})()

local function rect(item)
	local x,y = item.Position.X.Offset,item.Position.Y.Offset
	local w,h = item.Size.X.Offset/2,item.Size.Y.Offset/2
	return {x-w,y-h,x+w,y+h}
end
local function separate(a,b)
	return a[3]<=b[1] or b[3]<=a[1] or a[4]<=b[2] or b[4]<=a[2]
end
local function box(x,y,z,w,h,d)
	local bounds = {math.huge,math.huge,-math.huge,-math.huge}
	for _,i in {-1,1} do
		for _,j in {0,1} do
			for _,k in {-1,1} do
				local p = camera:WorldToViewportPoint(R.Vector3.new(x+i*w/2,300+y+j*h,z+k*d/2))
				bounds[1],bounds[2] = math.min(bounds[1],p.X),math.min(bounds[2],p.Y)
				bounds[3],bounds[4] = math.max(bounds[3],p.X),math.max(bounds[4],p.Y)
			end
		end
	end
	return bounds
end
local function check(w,h,dressed)
	camera.ViewportSize = R.Vector2.new(w,h)
	env.farm.Dressed,env.farm.ImportedSign = dressed,dressed
	for _,purchased in upgrades do
		for _,button in upgrades do button.Visible = button~=purchased end
		layout()
		assert(env.milestone.Position==purchased.Position and env.milestone.Size==purchased.Size)
		assert(purchased.Size.Y.Offset>=44 and purchased.Size.X.Offset>=44)
	end
	upgrades.production.Visible,upgrades.price.Visible,upgrades.speed.Visible = false,true,true
	layout()
	if w==801 then
		assert(env.sign.Visible==not dressed)
		assert(buttons.stock.TextSize==18 and upgrades.price.Size.Y.Offset>=56)
	end
	local controls = {balance=env.balance,payout=env.payout,basket=env.basket,milestone=env.milestone,
		price=upgrades.price,speed=upgrades.speed}
	if env.sign.Visible then controls.sign=env.sign end
	for key,button in buttons do
		assert(button.Size.Y.Offset>=44 and button.Size.X.Offset>=44)
		assert(button.TextSize==buttons.stock.TextSize)
		if key~="hen" then controls[key]=button end
	end
	assert(buttons.hen.Position==buttons.nest2.Position and buttons.hen.Size==buttons.nest2.Size)
	local obstacles = {
		spawn=box(0,0,8,4,6,2),plantStop=box(6,0,9,4,6,2),
		patch=box(12,0,9,8,0.5,5),packet=box(12,0.5,9,2.1,2.6,0.5),
		coop=box(-12,0,-13.5,7.19,8.51,8.72),eggs=box(12,3.6,-4.34,3.21,1.16,0.91),
		shopper=box(25,0,-3,2.7,4.34,2.4),
		departure=box(26,0,6,3.6,4.34,3.6),
	}
	if dressed and w==801 then
		obstacles.windmill = box(6,0,-27,3.68,5.49,2.87)
		local mill = obstacles.windmill
		print("Windmill projected extent",mill[2],mill[4])
		assert(mill[2]>0)
		for _,bounds in {box(-34,0,-29,12.19,12.74,11),box(-4,0,-31,11.01,10.07,10.33)} do
			print("Tree projected extent",bounds[2],bounds[4])
			assert(bounds[4]>0 and bounds[3]>0 and bounds[1]<w)
		end
	end
	for name,control in controls do
		local r = rect(control)
		assert(r[1]>=0 and r[2]>=0 and r[3]<=w and r[4]<=h,`{w}x{h}: {name} off screen`)
		for key,other in controls do
			assert(key==name or separate(r,rect(other)),`{w}x{h}: {name} overlaps {key}`)
		end
		for key,bounds in obstacles do
			assert(separate(r,bounds),`{w}x{h}: {name} covers {key}`)
		end
	end
	print(`{w}x{h}: {buttons.stock.TextSize}px station text, {buttons.stock.Size.Y.Offset}px targets`)
end
for _,size in {{801,413},{568,320},{640,360},{768,1024},{1280,720},{1920,1080},{320,568},{390,844}} do
	check(size[1],size[2],false)
	check(size[1],size[2],true)
end
