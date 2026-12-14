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
	padding.PaddingLeft = UDim.new(0,4)
	padding.PaddingRight = UDim.new(0,4)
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
local sign = badge(nil,ink,paper)
sign.Text = "Open"
local milestone = badge(nil,green,paper)
milestone.Text = "Farm running\non its own"
local delta = ""
local function showCash()
	balance.Text = "Farm  $"..view.cash..delta..(if view.held > 0 then "   •   "..view.held.." held" else "")
end
local buttons, upgrades = {}, {}
local order = {"production","price","speed"}
for _,name in {"nest1","nest2","hen","stock","hire","plant"} do
	buttons[name] = badge(name,paper,ink)
	buttons[name].TextScaled = false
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
	local compact = size.X < 560 and size.Y >= 500
	local dressed = farm:GetAttribute("Dressed") and size.Y >= 400 and not compact
	local baseScale = math.min(size.X/(if compact then 56 else 64),size.Y/44)
	local scale = if dressed then math.min(baseScale,size.Y/49) else baseScale
	local center = Vector3.new(0,300,0)
	local focus = center+Vector3.new(0,0,if dressed then -2 else 0)
	camera.CFrame = CFrame.lookAt(focus+Vector3.new(0,120,80),focus)
	camera.Focus = CFrame.new(focus)
	camera.FieldOfView = math.deg(2*math.atan(size.Y/(2*scale*(camera.CFrame.Position-focus).Magnitude)))
	local function project(x,y,z)
		return camera:WorldToViewportPoint(center+Vector3.new(x,y,z))
	end
	local function place(item,x,y,w,h)
		item.Position = UDim2.fromOffset(x,y)
		item.Size = UDim2.fromOffset(w,h)
	end
	local mid = size.X/2
	local h = math.clamp(baseScale*3.6,44,58)
	local font = math.min(math.clamp(math.floor(baseScale*2),18,24),math.floor(size.X/35))
	local nestWidth = font*6.3
	local sideWidth = font*7.5
	local row = project(0,0,0.7).Y+h/2
	local secondX = math.min(project(-6,0,-4).X,mid-3.2*scale-nestWidth/2)
	local firstX = math.min(project(-18,0,-4).X,secondX-nestWidth-6)
	local standX = project(16.55,5,-3).X+8+sideWidth/2
	local patchX = project(16,0,11.5).X+8+sideWidth/2
	local small = math.clamp(scale*3,28,46)
	local standY = math.max(project(12,9,-9).Y,16+small*2+h/2)
	local patchY = project(12,0,8).Y+h/2
	local hireX = math.max(6+sideWidth/2,project(-18,0,10).X-8-sideWidth/2)
	if compact then
		nestWidth = math.min(120,(size.X-20)/3)
		font = math.floor(nestWidth/6.6)
		sideWidth = nestWidth
		secondX = mid
		firstX = mid-nestWidth-5
		standX = mid+nestWidth+5
		row = project(0,0,12).Y+h/2+5
		standY = row
		patchX = standX
		hireX = firstX
		patchY = row+h+5
	end
	for _,button in buttons do button.TextSize = font end
	place(buttons.nest1,firstX,row,nestWidth,h)
	place(buttons.nest2,secondX,row,nestWidth,h)
	place(buttons.hen,secondX,row,nestWidth,h)
	place(buttons.stock,standX,standY,sideWidth,h)
	place(buttons.plant,patchX,patchY,sideWidth,h)
	place(buttons.hire,hireX,math.max(patchY,row+h+5),sideWidth,h)
	local panel = project(12,5.61,-5.51)
	sign.Visible = scale < 16 and not farm:GetAttribute("ImportedSign")
	place(sign,panel.X,math.min(panel.Y,project(12,4.76,-4.8).Y-11),52,18)
	local top = if compact then 60 else 6
	local balanceWidth = math.clamp(scale*18,160,320)
	local balanceX = if dressed then math.min(size.X-balanceWidth/2-10,mid+scale*10+balanceWidth/2) else mid+balanceWidth/2-scale*6
	place(balance,balanceX,small/2+top,balanceWidth,small)
	local badgeWidth = math.max(74,scale*6)
	local badgeY = math.max(small*1.5+top+4,project(12,9.58,-9.17).Y-small/2-6)
	local payoutX = (if compact then size.X else standX-sideWidth/2)-badgeWidth/2-5
	place(payout,payoutX,badgeY,badgeWidth,small)
	place(basket,payoutX-badgeWidth-6,badgeY,badgeWidth,small)
	local width = math.min(size.X*0.29,255)
	local upgradeH = math.clamp(baseScale*6,48,92)
	local slot
	for i,name in order do
		local button = upgrades[name]
		button.UITextSizeConstraint.MaxTextSize = font
		place(button,mid+(i-2)*(width+7),size.Y-upgradeH/2-8,width,upgradeH)
		if not slot and not button.Visible then slot = button end
	end
	if slot then
		milestone.Position = slot.Position
		milestone.Size = slot.Size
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
