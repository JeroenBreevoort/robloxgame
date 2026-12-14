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
		__sub = function(a,b) return {Magnitude=math.abs(a.X-b.X)+math.abs(a.Y-b.Y)+math.abs(a.Z-b.Z)} end,
	})
end
local CFrame = {new=function(p) return p end}
local workspace = {}
local Enum = {HumanoidDisplayDistanceType={None=0}}
local function character()
	local c = { Humanoid={} }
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
local tap = event()
local Instance = {new=function() return {OnServerEvent=tap} end}
local script = {
	Economy=require("../src/Economy"),
	Scene={
		spawn=Vector3.new(0,300,8),
		stops={nest1=Vector3.new(-18,300,0)},
		create=function() return {SetAttribute=function() end},function() end end,
	},
}
local function require(module) return module end
local function start()
	__SERVER__
end
start()
players.PlayerAdded.fire(player)
for _ = 1,2 do
	local c = character()
	player.Character = c
	local attach = coroutine.create(player.CharacterAdded.fire)
	assert(coroutine.resume(attach,c))
	assert(coroutine.resume(attach))
	local root = c.HumanoidRootPart
	assert(not root.Anchored)
	c.Parent = workspace
	assert(coroutine.resume(attach))
	assert(root.Anchored and root.Position.Y == 303)
	root.Position = Vector3.new(0,4,0)
	heartbeat.fire(0.1)
	assert(root.Position.Y == 303 and root.Position.Z == 8 and view.opening)
	tap.fire(player,"nest1")
	assert(view.busy)
	player.CharacterRemoving.fire(c)
	player.Character = nil
	heartbeat.fire(1)
	assert(view.held == 0)
end
print("Delayed spawn, late engine reposition, reset and cancelled trip passed")
