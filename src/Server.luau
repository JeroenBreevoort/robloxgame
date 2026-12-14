local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local run = game:GetService("RunService")
local Economy = require(script.Economy)
local Scene = require(script.Scene)

local farm, draw, prompts = Scene.create()
local s = Economy.new()
local owner, avatar, humanoid, previous
local lastAction = -1
local gamepad = Instance.new("RemoteEvent")
gamepad.Name = "GamepadPreferred"
gamepad.Parent = farm
gamepad.OnServerEvent:Connect(function(player,preferred)
	if player ~= owner or type(preferred) ~= "boolean" then return end
	player.DevComputerMovementMode = if preferred then Enum.DevComputerMovementMode.UserChoice else Enum.DevComputerMovementMode.KeyboardMouse
end)

local function update()
	draw(s)
	local json = HttpService:JSONEncode({
		cash=s.cash, held=s.held, sales=s.sales, last=s.last, completed=s.completed,
	})
	if previous ~= json then
		farm:SetAttribute("View",json)
		previous = json
	end
	farm:SetAttribute("CarrierSalesBeforePlant",s.before)
	farm:SetAttribute("CarrierSalesAfterPlant",s.after)
	farm:SetAttribute("PlantedAt",s.planted)
	farm:SetAttribute("CompletedAt",s.completed)
end

local function place(root)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = CFrame.new(Scene.spawn+Vector3.new(0,3,0))
end

local function attach(player,character)
	local root = character:WaitForChild("HumanoidRootPart",10)
	local human = character:WaitForChild("Humanoid",10)
	if not root or not human then return end
	repeat
		run.Heartbeat:Wait()
		if player ~= owner or character ~= player.Character or not root.Parent then return end
	until character:IsDescendantOf(workspace)
	human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	place(root)
	avatar,humanoid = root,human
	character:SetAttribute("FarmReady",true)
end

local function join(player)
	if owner then return end
	owner = player
	player.DevComputerMovementMode = Enum.DevComputerMovementMode.KeyboardMouse
	player.DevTouchMovementMode = Enum.DevTouchMovementMode.DynamicThumbstick
	player.CharacterRemoving:Connect(function(character)
		if player == owner and avatar and avatar.Parent == character then
			avatar,humanoid = nil,nil
		end
	end)
	player.CharacterAdded:Connect(function(character) attach(player,character) end)
	if player.Character then task.spawn(attach,player,player.Character) end
end

Players.PlayerRemoving:Connect(function(player)
	if owner == player then
		owner,avatar,humanoid = nil,nil,nil
		for _,other in Players:GetPlayers() do
			if other ~= player then
				join(other)
				break
			end
		end
	end
end)
Players.PlayerAdded:Connect(join)
for _,player in Players:GetPlayers() do join(player) end

for action,prompt in prompts do
	prompt.Triggered:Connect(function(player)
		if player ~= owner or not avatar or not avatar.Parent or avatar.Parent ~= player.Character then return end
		if humanoid.Health <= 0 or not prompt.Enabled or s.time-lastAction < 0.15 then return end
		if not ((avatar.Position-prompt.Parent.Position).Magnitude <= prompt.MaxActivationDistance) then return end
		lastAction = s.time
		if Economy.act(s,action) then update() end
	end)
end

update()
farm.Parent = workspace
local accumulated = 0
run.Heartbeat:Connect(function(dt)
	if not owner or not avatar or not avatar.Parent or humanoid.Health <= 0 then return end
	if avatar.Position.Y < Scene.spawn.Y-4 then place(avatar) end
	accumulated += dt
	while accumulated >= 0.1 do
		accumulated -= 0.1
		Economy.step(s)
		update()
	end
end)
