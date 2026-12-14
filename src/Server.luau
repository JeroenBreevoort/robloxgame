local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Economy = require(script.Economy)
local Scene = require(script.Scene)
local Art = require(script.Art)

local farm, draw = Scene.create()
local request = Instance.new("RemoteEvent")
request.Name = "Tap"
request.Parent = farm
local s = Economy.new()
local owner, avatar, trip, hand, resting
local previous

local function nestLabel(count)
	return (if count > 0 then "Collect  " else "Nest  ")..count.."/"..Economy.capacity
end

local function update()
	draw(s)
	local buttons = {
		nest1 = nestLabel(s.nests[1]),
		stock = if s.held > 0 then "Stock "..s.held.."  •  "..#s.stock.." here" else "Stand  •  "..#s.stock,
	}
	if s.hens == 2 then
		buttons.nest2 = nestLabel(s.nests[2])
	elseif not s.arrival then
		buttons.hen = "Hen  •  $10"
	end
	if Economy.cost(s,"hire") then
		buttons.hire = "Hire carrier  •  $15"
	elseif s.carrier and not s.planted then
		buttons.plant = "Plant carrot  •  Free"
	end
	local upgrades = {}
	for key, spec in Economy.upgrades do
		if Economy.cost(s,key) then
			local prefix = if key == "price" then "$" else ""
			upgrades[key] = string.format("%s  •  $10\n%s%d%s → %s%d%s",
				spec.label,prefix,spec.base,spec.unit,prefix,spec.improved,spec.unit)
		end
	end
	local index = table.find(s.stock,"carrier")
	local json = HttpService:JSONEncode({
		cash = s.cash, buttons = buttons, upgrades = upgrades, held = s.held,
		sales = s.sales, last = s.last, basket = index, busy = trip ~= nil,
		opening = s.sales == 0 and s.held == 0 and #s.stock == 0,
		completed = s.completed,
	})
	if previous ~= json then
		farm:SetAttribute("View",json)
		previous = json
	end
	farm:SetAttribute("CarrierSalesBeforePlant",s.before)
	farm:SetAttribute("CarrierSalesAfterPlant",s.after)
	farm:SetAttribute("PlantedAt",s.planted)
	farm:SetAttribute("CompletedAt",s.completed)
	if avatar and avatar.Parent then
		if s.held > 0 then
			hand = hand or Art.make(farm,"Egg",Scene.spawn,"stock")
			hand:PivotTo(CFrame.new(avatar.Position + Vector3.new(1.55,0,0.65)))
		elseif hand then
			hand:Destroy()
			hand = nil
		end
	end
end

local run = game:GetService("RunService")
local lastTap = -1
local function attach(player, character)
	local root = character:WaitForChild("HumanoidRootPart",10)
	local human = character:WaitForChild("Humanoid",10)
	if not root or not human then return end
	repeat
		run.Heartbeat:Wait()
		if player ~= owner or character ~= player.Character or not root.Parent then return end
	until character:IsDescendantOf(workspace)
	human.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
	root.Anchored = true
	resting = Scene.spawn+Vector3.new(0,3,0)
	root.CFrame = CFrame.new(resting)
	avatar = root
	trip = nil
	lastTap = -1
end

local function join(player)
	if owner then return end
	owner = player
	player.CharacterRemoving:Connect(function(character)
		if player == owner and avatar and avatar.Parent == character then
			avatar, trip = nil, nil
			if hand then
				hand:Destroy()
				hand = nil
			end
		end
	end)
	player.CharacterAdded:Connect(function(character)
		attach(player,character)
	end)
	if player.Character then task.spawn(attach,player,player.Character) end
end

Players.PlayerRemoving:Connect(function(player)
	if owner == player then
		owner, avatar, trip = nil, nil, nil
		for _,other in Players:GetPlayers() do
			if other ~= player then
				join(other)
				break
			end
		end
	end
end)
Players.PlayerAdded:Connect(join)
for _, player in Players:GetPlayers() do join(player) end

request.OnServerEvent:Connect(function(player, action)
	if player ~= owner or trip or not avatar or not avatar.Parent or type(action) ~= "string" then return end
	if #action > 16 or s.time-lastTap < 0.15 then return end
	lastTap = s.time
	if Economy.upgrades[action] or action == "hen" or action == "hire" then
		if Economy.act(s,action) then update() end
		return
	end
	local stop = Scene.stops[action]
	if not stop or (action == "plant" and (not s.carrier or s.planted)) then return end
	if action == "nest2" and s.hens < 2 then return end
	trip = { from = avatar.Position, to = stop+Vector3.new(0,3,0), action = action, ticks = 0 }
	update()
end)

update()
farm.Parent = workspace
local accumulated = 0
run.Heartbeat:Connect(function(dt)
	if not owner or not avatar or not avatar.Parent then return end
	if not trip and (avatar.Position-resting).Magnitude > 0.05 then
		avatar.CFrame = CFrame.new(resting)
	end
	accumulated += dt
	while accumulated >= 0.1 do
		accumulated -= 0.1
		Economy.step(s)
		if trip then
			trip.ticks += 1
			local progress = trip.ticks/10
			local p = trip.from:Lerp(trip.to,progress)
			avatar.CFrame = CFrame.new(p+Vector3.new(0,math.abs(math.sin(progress*math.pi*4))*0.34,0))
			if trip.ticks == 10 then
				resting = trip.to
				Economy.act(s,trip.action)
				trip = nil
			end
		end
		update()
	end
end)
