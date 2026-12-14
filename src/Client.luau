local FIRST_PERSON = true
local player = game:GetService("Players").LocalPlayer
local HttpService = game:GetService("HttpService")
local run = game:GetService("RunService")
local farm = workspace:WaitForChild("FarmSession")
local input = game:GetService("UserInputService")
local gamepad = farm:WaitForChild("GamepadPreferred")
local function updateInput()
	gamepad:FireServer(input.PreferredInput == Enum.PreferredInput.Gamepad)
end
input:GetPropertyChangedSignal("PreferredInput"):Connect(updateInput)
updateInput()

local function faceFarm(character)
	local human = character:WaitForChild("Humanoid",10)
	local head = character:WaitForChild("Head",10)
	if not human or not head then return end
	repeat
		run.RenderStepped:Wait()
		if player.Character ~= character or not head.Parent then return end
	until character:GetAttribute("FarmReady") and workspace.CurrentCamera
	local camera = workspace.CurrentCamera
	camera.CameraSubject = human
	camera.CameraType = Enum.CameraType.Custom
	player.CameraMode = if FIRST_PERSON then Enum.CameraMode.LockFirstPerson else Enum.CameraMode.Classic
	local focus = head.Position
	local direction = CFrame.Angles(math.rad(-6),0,0).LookVector
	camera.CFrame = CFrame.lookAt(focus-direction*(if FIRST_PERSON then 0 else 10),focus+direction)
end
player.CharacterAdded:Connect(faceFarm)
if player.Character then task.spawn(faceFarm,player.Character) end

local gui = Instance.new("ScreenGui")
gui.Name = "FarmHUD"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")

local function badge(y,width,color)
	local label = Instance.new("TextLabel")
	label.AnchorPoint = Vector2.new(1,0)
	label.Position = UDim2.new(1,-10,0,y)
	label.Size = UDim2.fromOffset(width,34)
	label.BackgroundColor3 = Color3.fromHex(color)
	label.TextColor3 = Color3.fromHex("FFF5D9")
	label.Font = Enum.Font.GothamBold
	label.TextSize = 17
	label.Visible = false
	label.Parent = gui
	Instance.new("UICorner").Parent = label
	return label
end

local balance = badge(8,108,"23463C")
local held = badge(46,108,"257761")
local milestone = badge(84,250,"257761")
milestone.Text = "Farm running on its own"
local view
local delta = ""
local function showCash()
	balance.Text = "$"..view.cash..delta
	balance.Size = UDim2.fromOffset(if delta=="" then 108 else 220,34)
end

local function refresh()
	local json = farm:GetAttribute("View")
	if not json then return end
	local old = view
	view = HttpService:JSONDecode(json)
	balance.Visible = true
	held.Visible = view.held > 0
	held.Text = view.held..(if view.held==1 then " egg" else " eggs")
	if old and view.sales > old.sales then
		delta = "   +"..view.last.amount..(if view.last.source=="carrier" then " · Carrier" else " · Manual")
		task.delay(1.6,function()
			delta = ""
			showCash()
		end)
		if view.completed and not old.completed then
			milestone.Visible = true
			task.delay(3,function() milestone.Visible = false end)
		end
	end
	showCash()
end
farm:GetAttributeChangedSignal("View"):Connect(refresh)
refresh()
