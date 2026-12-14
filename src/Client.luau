local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local input = game:GetService("UserInputService")
local player = Players.LocalPlayer
local farm = workspace:WaitForChild("FarmSession")
local remote = farm:WaitForChild("Tap")
local gui = Instance.new("ScreenGui")
gui.Name = "FarmHUD"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local ink = Color3.fromHex("23463C")
local paper = Color3.fromHex("FFF5D9")
local gold = Color3.fromHex("FFCF62")
local green = Color3.fromHex("257761")
local view
local function tap(action)
	if not view or view.busy or not action then return end
	if view.buttons[action] or view.upgrades[action] then
		remote:FireServer(action)
	end
end

local function badge(action, background, foreground)
	local item = Instance.new(if action then "TextButton" else "TextLabel")
	item.AnchorPoint = Vector2.new(0.5,0.5)
	item.BackgroundColor3 = background
	item.TextColor3 = foreground
	item.Font = Enum.Font.GothamBold
	item.TextScaled = true
	item.Visible = false
	item.Parent = gui
	local font = Instance.new("UITextSizeConstraint")
	font.MaxTextSize = 26
	font.Parent = item
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0,12)
	corner.Parent = item
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0.06,0)
	padding.PaddingRight = UDim.new(0.06,0)
	padding.PaddingTop = UDim.new(0.1,0)
	padding.PaddingBottom = UDim.new(0.1,0)
	padding.Parent = item
	if action then
		item.AutoButtonColor = false
		item.Activated:Connect(function() tap(action) end)
	end
	return item
end

local balance = badge(nil,ink,paper)
local payout = badge(nil,gold,ink)
local basket = badge(nil,ink,gold)
local milestone = badge(nil,green,paper)
milestone.Text = "Farm running on its own"
local delta = ""
local function showCash()
	balance.Text = "Farm  $"..view.cash..delta..(if view.held > 0 then "   •   "..view.held.." held" else "")
end
local buttons, upgrades = {}, {}
local stations = {
	nest1 = {-18,4.9,11.5}, nest2 = {-6,4.9,11.5}, hen = {-6,4.9,11.5},
	stock = {12,4.9,16}, hire = {-17,13,17}, plant = {12,13,17},
}
local order = {"production","price","speed"}
for name in stations do
	buttons[name] = badge(name,paper,ink)
end
for _,name in order do
	upgrades[name] = badge(name,green,paper)
end

local function refresh()
	local json = farm:GetAttribute("View")
	if not json then return end
	local old = view
	view = HttpService:JSONDecode(json)
	balance.Visible = true
	for name, button in buttons do
		button.Visible = view.buttons[name] ~= nil
		button.Text = view.buttons[name] or ""
		local active = (name == "nest1" and view.opening)
			or (name == "stock" and view.held > 0) or name == "plant"
			or (name == "hen" and view.cash >= 10) or (name == "hire" and view.cash >= 15)
		button.BackgroundColor3 = if active then gold else paper
	end
	for name, button in upgrades do
		button.Visible = view.upgrades[name] ~= nil
		button.Text = view.upgrades[name] or ""
		button.BackgroundColor3 = if view.cash >= 10 then green else ink
	end
	basket.Visible = view.basket ~= nil
	if view.basket then
		basket.Text = if view.basket == 1 then "🧺 Next" else "🧺 #"..view.basket
	end
	if old and view.sales > old.sales then
		if view.completed and not old.completed and view.last.time == view.completed then
			milestone.Visible = true
			task.delay(3,function() milestone.Visible = false end)
		end
		delta = "  +"..view.last.amount
		payout.Text = (if view.last.source == "carrier" then "🧺 " else "").."+$"..view.last.amount
		payout.Visible = true
		task.delay(1.6,function()
			payout.Visible = false
			delta = ""
			showCash()
		end)
	end
	showCash()
end
farm:GetAttributeChangedSignal("View"):Connect(refresh)
refresh()

local function layout()
	local camera = workspace.CurrentCamera
	if not camera then return end
	camera.CameraType = Enum.CameraType.Scriptable
	local size = camera.ViewportSize
	if size.X < 2 or size.Y < 2 then return end
	local scale = math.min(size.X/56,size.Y/44)
	local center = Vector3.new(0,300,0)
	camera.CFrame = CFrame.lookAt(center+Vector3.new(0,120,80),center)
	camera.Focus = CFrame.new(center)
	camera.FieldOfView = math.deg(2*math.atan(size.Y/(2*scale*(camera.CFrame.Position-center).Magnitude)))
	local h = math.clamp(scale*3.6,36,58)
	local function place(item,x,z,width)
		local p = camera:WorldToViewportPoint(center+Vector3.new(x,0,z))
		item.Position = UDim2.fromOffset(p.X,math.min(p.Y,size.Y-h*2.14-12))
		item.Size = UDim2.fromOffset(width*scale,h)
	end
	for name, spec in stations do
		place(buttons[name],spec[1],spec[2],spec[3])
	end
	place(payout,19,-7,6)
	place(basket,20,-16,6)
	balance.Position = UDim2.new(0.5,scale*3,0,h/2+7)
	balance.Size = UDim2.fromOffset(math.clamp(scale*18,160,320),h)
	milestone.Position = UDim2.new(0.5,0,0,h*1.5+12)
	milestone.Size = UDim2.fromOffset(math.clamp(scale*23,220,360),h)
	local width = math.min(size.X*0.29,255)
	for i,name in order do
		local button = upgrades[name]
		button.Position = UDim2.new(0.5,(i-2)*(width+7),1,-h*0.82-8)
		button.Size = UDim2.fromOffset(width,h*1.64)
	end
end

local function hit(point)
	local ray = workspace.CurrentCamera:ViewportPointToRay(point.X,point.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = {farm}
	local result = workspace:Raycast(ray.Origin,ray.Direction*400,params)
	local obj = result and result.Instance
	while obj and obj ~= farm do
		local action = obj:GetAttribute("Action")
		if action then
			tap(action)
			return
		end
		obj = obj.Parent
	end
end
input.InputBegan:Connect(function(event, processed)
	if not processed and event.UserInputType == Enum.UserInputType.MouseButton1 then
		hit(input:GetMouseLocation())
	end
end)
input.TouchTapInWorld:Connect(function(point,processed)
	if not processed then hit(point) end
end)
game:GetService("RunService"):BindToRenderStep("FarmView",Enum.RenderPriority.Camera.Value+1,layout)
local controller = player.PlayerScripts:WaitForChild("PlayerModule",10)
if controller then
	local controls = require(controller):GetControls()
	local function disableMovement(character)
		repeat
			game:GetService("RunService").Heartbeat:Wait()
			if player.Character ~= character then return end
		until character:IsDescendantOf(workspace) and character:FindFirstChildOfClass("Humanoid")
		controls:Disable()
	end
	player.CharacterAdded:Connect(disableMovement)
	if player.Character then task.spawn(disableMovement,player.Character) end
end
