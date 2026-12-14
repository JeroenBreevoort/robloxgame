local function event()
	return {
		Connect = function(self,fn) self.fire = fn end,
		Wait = function() coroutine.yield() end,
	}
end
local Vector3 = {}
function Vector3.new(x,y,z)
	return setmetatable({X=x,Y=y,Z=z}, {
		__add = function(a,b) return Vector3.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z) end,
		__sub = function(a,b) return {Magnitude=math.sqrt((a.X-b.X)^2+(a.Y-b.Y)^2+(a.Z-b.Z)^2)} end,
	})
end
local CFrame = {new=function(p) return p end}
local workspace = {}
local Enum = {HumanoidDisplayDistanceType={None=0},DevComputerMovementMode={KeyboardMouse=1,UserChoice=3},DevTouchMovementMode={DynamicThumbstick=2}}
local preference=event()
local Instance={new=function() return {OnServerEvent=preference} end}
local function character()
	local c = { Humanoid={Health=100} }
	function c:SetAttribute(k,v) self[k]=v end
	c.HumanoidRootPart = setmetatable({Parent=c,Position=Vector3.new(0,3,0)}, {
		__newindex = function(t,k,v)
			if k == "CFrame" then t.Position = v else rawset(t,k,v) end
		end,
	})
	function c:WaitForChild(k) return self[k] end
	function c:IsDescendantOf(parent) return self.Parent == parent end
	return c
end
local heartbeat = event()
local player = {CharacterAdded=event(),CharacterRemoving=event()}
local players = {PlayerAdded=event(),PlayerRemoving=event(),GetPlayers=function() return {} end}
local view
local game = {
	GetService=function(self,key) return self[key] end,
	Players=players, RunService={Heartbeat=heartbeat},
	HttpService={JSONEncode=function(_,data) view=data return "view" end},
}
local prompts = {}
for i,key in {"nest1","nest2","stock","hen","hire","plant","price","production","speed"} do
	prompts[key]={Triggered=event(),MaxActivationDistance=7,Enabled=true,Parent={Position=Vector3.new(i*15,303,0)}}
end
local state
local script = {
	Economy=require("../src/Economy"),
	Scene={
		spawn=Vector3.new(0,300,18),
		create=function() return {SetAttribute=function() end},function(s) state=s end,prompts end,
	},
}
local function require(module) return module end
local function start()
	__SERVER__
end
start()
players.PlayerAdded.fire(player)
assert(player.DevComputerMovementMode==1 and player.DevTouchMovementMode==2)
preference.fire(player,true)
assert(player.DevComputerMovementMode==3)
preference.fire(player,false)
assert(player.DevComputerMovementMode==1)
for round = 1,2 do
	local c = character()
	player.Character = c
	local attach = coroutine.create(player.CharacterAdded.fire)
	assert(coroutine.resume(attach,c))
	assert(coroutine.resume(attach))
	local root = c.HumanoidRootPart
	assert(not root.Anchored)
	c.Parent = workspace
	assert(coroutine.resume(attach))
	assert(not root.Anchored and root.Position.Y == 303 and c.FarmReady)
	root.Position = Vector3.new(0,4,0)
	heartbeat.fire(0.1)
	assert(root.Position.Y == 303 and root.Position.Z == 18)
	root.Position = Vector3.new(3,303,6)
	heartbeat.fire(0.1)
	assert(root.Position.X==3 and root.Position.Z==6)
	if round==1 then
		local nest = prompts.nest1
		root.Position = Vector3.new(15,310.01,0)
		nest.Triggered.fire(player)
		root.Position = Vector3.new(15,310,0)
		nest.Triggered.fire({})
		c.Humanoid.Health=0
		nest.Triggered.fire(player)
		c.Humanoid.Health=100
		nest.Enabled=false
		nest.Triggered.fire(player)
		assert(view.held==0)
		nest.Enabled=true
		nest.Triggered.fire(player)
		assert(view.held==2)
		root.Position = prompts.stock.Parent.Position
		prompts.stock.Triggered.fire(player)
		assert(view.held==2)
	else
		assert(view.held==2)
		state.cash=100
		local function trigger(key,check)
			local prompt=prompts[key]
			heartbeat.fire(0.3)
			root.Position = prompt.Parent.Position + Vector3.new(6,0,4)
			prompt.Triggered.fire(player)
			assert(not check(),key.." accepted from outside radius")
			root.Position = prompt.Parent.Position + Vector3.new(5,0,4)
			prompt.Triggered.fire(player)
			assert(check(),key.." rejected in range")
		end
		trigger("stock",function() return view.held==0 end)
		trigger("hen",function() return state.arrival end)
		heartbeat.fire(3.1)
		state.nests[2]=1
		trigger("nest2",function() return view.held>0 end)
		for _,key in {"price","production","speed"} do
			trigger(key,function() return state.upgrades[key] end)
		end
		trigger("hire",function() return state.carrier end)
		trigger("plant",function() return state.planted end)
	end
	player.CharacterRemoving.fire(c)
	player.Character = nil
	local before=view.held
	prompts.stock.Triggered.fire(player)
	heartbeat.fire(1)
	assert(view.held==before)
end
print("Free movement, fall recovery, reset, retained carry, ownership, health, cooldown and nine station ranges passed")
