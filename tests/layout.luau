local R = require("@lune/roblox")
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local client = fs.readFile("src/Client.luau")
local V = R.Vector3.new
local function event()
	return {Connect=function(self,fn) self.fire=fn end,Wait=function() end}
end
local changed = event()
local view = {cash=0,held=0,sales=0}
local farm = {GetAttributeChangedSignal=function() return changed end,GetAttribute=function() return view end}
local inputChanged = event()
local preferred
function farm:WaitForChild(key)
	assert(key=="GamepadPreferred")
	return {FireServer=function(_,value) preferred=value end}
end
local camera = {}
local player = {CharacterAdded=event(),WaitForChild=function() return R.Instance.new("Folder") end}
local services = {
	UserInputService={GetPropertyChangedSignal=function() return inputChanged end},
	Players={LocalPlayer=player},RunService={RenderStepped=event()},
	HttpService={JSONDecode=function(_,data) return data end},
}
local delayed = {}
local env = {
	workspace={CurrentCamera=camera,WaitForChild=function() return farm end},
	game={GetService=function(_,key) return services[key] end},
	task={delay=function(t,fn) delayed[t]=fn end},
}
for key,value in R do env[key]=value end
local function spawn()
	local character = {
		Head={Parent=true,Position=V(0,304.5,18)},Humanoid={},
		WaitForChild=function(self,key) return self[key] end,
		GetAttribute=function() return true end,
	}
	player.Character=character
	player.CharacterAdded.fire(character)
	assert(camera.CameraSubject==character.Humanoid and camera.CameraType==R.Enum.CameraType.Custom)
end
local function run(source)
	player.Character=nil
	return luau.load(source.."\nreturn gui,balance,held,milestone",{environment=env})()
end
local gui,balance,held,milestone=run(client)
assert(preferred==false)
services.UserInputService.PreferredInput=R.Enum.PreferredInput.Gamepad
inputChanged.fire()
assert(preferred==true)
spawn()
assert(player.CameraMode==R.Enum.CameraMode.LockFirstPerson)
assert((camera.CFrame.Position-player.Character.Head.Position).Magnitude<0.01)
assert(camera.CFrame.LookVector.Z < -0.98)
assert(#gui:GetChildren()==3 and not gui.ResetOnSpawn and not held.Visible and not milestone.Visible)
view={cash=0,held=2,sales=0}
changed.fire()
assert(held.Visible and held.Text=="2 eggs")
spawn()
assert(held.Visible)
view={cash=5,held=0,sales=1,last={amount=5,source="carrier"},completed=65}
changed.fire()
assert(not held.Visible and milestone.Visible and balance.Text:find("Carrier"))
local function check(w,h)
	for _,item in gui:GetChildren() do
		assert(item.Position.X.Scale==1 and item.AnchorPoint.X==1)
		assert(item.Position.Y.Offset+item.Size.Y.Offset<h and item.Size.X.Offset-item.Position.X.Offset<w)
	end
	assert(balance.Position.Y.Offset+balance.Size.Y.Offset<held.Position.Y.Offset)
	assert(held.Position.Y.Offset+held.Size.Y.Offset<milestone.Position.Y.Offset)
	local function project(x,y,z)
		local p=camera.CFrame:PointToObjectSpace(V(x,300+y,z))
		assert(p.Z<0)
		local scale=h/(-2*p.Z*math.tan(math.rad(35)))
		return w/2+p.X*scale,h/2-p.Y*scale
	end
	for _,p in {{-15.595,8.51,-9.14},{-8.405,0,-17.86},{16.55,9.58,-2.83},{7.45,0,-9.17}} do
		local x,y=project(table.unpack(p))
		assert(y>0 and y<h and (w<h or (x>0 and x<w)))
	end
	if w>h then
		local a=project(-18,4.9,-4)
		local b=project(-6,4.9,-4)
		local c=project(12,7.85,-2.6)
		assert(a>34 and b-a>68 and c-b>107 and c+73<w)
	end
	print(`{w}x{h}: HUD fits; spawn building bounds checked {if w>h then "both axes + counts" else "vertically"}`)
end
for _,size in {{801,413},{568,320},{640,360},{768,1024},{1280,720},{1920,1080},{320,568},{390,844}} do
	check(size[1],size[2])
end
delayed[1.6]()
delayed[3]()
assert(not milestone.Visible and balance.Text=="$5")
view={cash=10,held=0,sales=2,last={amount=5,source="player"},completed=65}
changed.fire()
assert(not milestone.Visible and balance.Text:find("Manual"))
run((client:gsub("FIRST_PERSON = true","FIRST_PERSON = false")))
spawn()
assert(player.CameraMode==R.Enum.CameraMode.Classic)
assert((camera.CFrame.Position-player.Character.Head.Position).Magnitude>9)
print("Camera modes, respawn, held count, sale source and one-time milestone passed")
