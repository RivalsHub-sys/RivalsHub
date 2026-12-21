local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local MarketplaceService = game:GetService("MarketplaceService")
local VirtualUser = game:GetService("VirtualUser")
local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local Stats = game:GetService("Stats")
local Workspace = workspace

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

local MotionReduced = false
local HubUserClosed = false

local Config = {
	Version = "1.0.0",
	WindowSize = UDim2.new(0, 540, 0, 340),
	BgColor = Color3.fromRGB(14, 15, 18),
	SidebarColor = Color3.fromRGB(20, 22, 26),
	ContainerColor = Color3.fromRGB(28, 30, 36),
	ContainerActive = Color3.fromRGB(44, 48, 58),
	Accent = Color3.fromRGB(255, 255, 255),
	RedGlow = Color3.fromRGB(235, 65, 75),
	TextPrimary = Color3.fromRGB(242, 246, 255),
	TextSecondary = Color3.fromRGB(145, 152, 165),
	CloseRed = Color3.fromRGB(255, 75, 75),
	DiscordInviteUrl = "https://discord.gg/R5awAM2YFb"
}

local function DetectExecutor()
	local name, ver = "Unknown Executor", ""
	if type(identifyexecutor) == "function" then
		local ok, n, v = pcall(identifyexecutor)
		if ok and n and tostring(n) ~= "" then
			name = tostring(n)
			if v and tostring(v) ~= "" then ver = tostring(v) end
		end
	elseif type(getexecutorname) == "function" then
		local ok, n, v = pcall(getexecutorname)
		if ok and n and tostring(n) ~= "" then
			name = tostring(n)
			if v and tostring(v) ~= "" then ver = tostring(v) end
		end
	end
	if ver ~= "" then
		return name .. " (" .. ver .. ")"
	end
	return name
end

local function FetchGameInfo()
	local info = {
		Name = "Roblox Experience",
		Thumbnail = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=256&h=256"
	}
	pcall(function()
		local productInfo = MarketplaceService:GetProductInfoAsync(game.PlaceId, Enum.InfoType.Asset)
		if productInfo and productInfo.Name and tostring(productInfo.Name) ~= "" then
			info.Name = tostring(productInfo.Name)
		end
	end)
	if info.Name == "Roblox Experience" then
		pcall(function()
			local productInfo = MarketplaceService:GetProductInfo(game.PlaceId)
			if productInfo and productInfo.Name and tostring(productInfo.Name) ~= "" then
				info.Name = tostring(productInfo.Name)
			end
		end)
	end
	return info
end
local function MakeDraggable(obj)
	local dragging, dragStart, startPos
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = obj.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	obj.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local function ApplyRedWhiteGradient(guiObject, speed)
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(235, 65, 75)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 105, 115))
	})
	grad.Parent = guiObject

	local angle = 0
	RunService.RenderStepped:Connect(function(dt)
		if not grad.Parent then return end
		if MotionReduced then
			grad.Rotation = 0
			return
		end
		angle = (angle + dt * (speed or 45)) % 360
		grad.Rotation = angle
	end)
	return grad
end

local function CreateDrawnMegaphoneIcon(parent, pos, zIndex)
	local icon = Instance.new("Frame", parent)
	icon.Name = "DrawnMegaphone"
	icon.Size = UDim2.fromOffset(18, 14)
	icon.Position = pos
	icon.BackgroundTransparency = 1
	icon.ZIndex = zIndex or 6

	local handle = Instance.new("Frame", icon)
	handle.Size = UDim2.fromOffset(3, 6)
	handle.Position = UDim2.fromOffset(4, 7)
	handle.Rotation = -18
	handle.BackgroundColor3 = Config.TextPrimary
	handle.BorderSizePixel = 0
	handle.ZIndex = zIndex or 6
	Instance.new("UICorner", handle).CornerRadius = UDim.new(1, 0)

	local body = Instance.new("Frame", icon)
	body.Size = UDim2.fromOffset(6, 6)
	body.Position = UDim2.fromOffset(2, 4)
	body.BackgroundColor3 = Config.TextPrimary
	body.BorderSizePixel = 0
	body.ZIndex = zIndex or 6
	Instance.new("UICorner", body).CornerRadius = UDim.new(0, 2)

	local horn = Instance.new("Frame", icon)
	horn.Size = UDim2.fromOffset(5, 10)
	horn.Position = UDim2.fromOffset(7, 2)
	horn.BackgroundColor3 = Config.RedGlow
	horn.BorderSizePixel = 0
	horn.ZIndex = zIndex or 6
	Instance.new("UICorner", horn).CornerRadius = UDim.new(0, 2)

	local wave1 = Instance.new("Frame", icon)
	wave1.Size = UDim2.fromOffset(2, 6)
	wave1.Position = UDim2.fromOffset(14, 4)
	wave1.BackgroundColor3 = Config.TextPrimary
	wave1.BorderSizePixel = 0
	wave1.ZIndex = zIndex or 6
	Instance.new("UICorner", wave1).CornerRadius = UDim.new(1, 0)

	local wave2 = Instance.new("Frame", icon)
	wave2.Size = UDim2.fromOffset(2, 10)
	wave2.Position = UDim2.fromOffset(17, 2)
	wave2.BackgroundColor3 = Config.RedGlow
	wave2.BorderSizePixel = 0
	wave2.ZIndex = zIndex or 6
	Instance.new("UICorner", wave2).CornerRadius = UDim.new(1, 0)

	return icon
end
local function CreateDrawnDiscordIcon(parent, pos, zIndex)
	local icon = Instance.new("Frame", parent)
	icon.Name = "DrawnDiscordIcon"
	icon.Size = UDim2.fromOffset(20, 16)
	icon.Position = pos
	icon.BackgroundColor3 = Config.RedGlow
	icon.BorderSizePixel = 0
	icon.ZIndex = zIndex or 6
	Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 6)

	local innerShell = Instance.new("Frame", icon)
	innerShell.Size = UDim2.new(1, -2, 1, -2)
	innerShell.Position = UDim2.fromOffset(1, 1)
	innerShell.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	innerShell.BorderSizePixel = 0
	innerShell.ZIndex = (zIndex or 6) + 1
	Instance.new("UICorner", innerShell).CornerRadius = UDim.new(0, 5)

	local leftEye = Instance.new("Frame", innerShell)
	leftEye.Size = UDim2.fromOffset(4, 4)
	leftEye.Position = UDim2.fromOffset(4, 5)
	leftEye.BackgroundColor3 = Config.TextPrimary
	leftEye.BorderSizePixel = 0
	leftEye.ZIndex = (zIndex or 6) + 2
	Instance.new("UICorner", leftEye).CornerRadius = UDim.new(1, 0)

	local rightEye = Instance.new("Frame", innerShell)
	rightEye.Size = UDim2.fromOffset(4, 4)
	rightEye.Position = UDim2.fromOffset(10, 5)
	rightEye.BackgroundColor3 = Config.TextPrimary
	rightEye.BorderSizePixel = 0
	rightEye.ZIndex = (zIndex or 6) + 2
	Instance.new("UICorner", rightEye).CornerRadius = UDim.new(1, 0)

	local footLeft = Instance.new("Frame", icon)
	footLeft.Size = UDim2.fromOffset(4, 2)
	footLeft.Position = UDim2.fromOffset(3, 15)
	footLeft.Rotation = -12
	footLeft.BackgroundColor3 = Config.RedGlow
	footLeft.BorderSizePixel = 0
	footLeft.ZIndex = (zIndex or 6) + 1
	Instance.new("UICorner", footLeft).CornerRadius = UDim.new(1, 0)

	local footRight = Instance.new("Frame", icon)
	footRight.Size = UDim2.fromOffset(4, 2)
	footRight.Position = UDim2.fromOffset(13, 15)
	footRight.Rotation = 12
	footRight.BackgroundColor3 = Config.RedGlow
	footRight.BorderSizePixel = 0
	footRight.ZIndex = (zIndex or 6) + 1
	Instance.new("UICorner", footRight).CornerRadius = UDim.new(1, 0)

	return icon
end

local function CreateDrawnTikTokIcon(parent, pos, zIndex)
	local z = zIndex or 6
	local icon = Instance.new("Frame", parent)
	icon.Name = "DrawnTikTokIcon"
	icon.Size = UDim2.fromOffset(18, 18)
	icon.Position = pos
	icon.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	icon.BorderSizePixel = 0
	icon.ZIndex = z
	Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 5)

	local stroke = Instance.new("UIStroke", icon)
	stroke.Thickness = 1
	stroke.Transparency = 0.45
	ApplyRedWhiteGradient(stroke, 70)

	local stem = Instance.new("Frame", icon)
	stem.Size = UDim2.fromOffset(2.5, 9)
	stem.Position = UDim2.fromOffset(9, 4)
	stem.BackgroundColor3 = Config.TextPrimary
	stem.BorderSizePixel = 0
	stem.ZIndex = z + 2
	Instance.new("UICorner", stem).CornerRadius = UDim.new(1, 0)

	local topCurve = Instance.new("Frame", icon)
	topCurve.Size = UDim2.fromOffset(5, 2.5)
	topCurve.Position = UDim2.fromOffset(10, 4)
	topCurve.Rotation = 18
	topCurve.BackgroundColor3 = Config.RedGlow
	topCurve.BorderSizePixel = 0
	topCurve.ZIndex = z + 2
	Instance.new("UICorner", topCurve).CornerRadius = UDim.new(1, 0)

	local noteHead = Instance.new("Frame", icon)
	noteHead.Size = UDim2.fromOffset(6, 6)
	noteHead.Position = UDim2.fromOffset(5, 10)
	noteHead.BackgroundColor3 = Config.TextPrimary
	noteHead.BorderSizePixel = 0
	noteHead.ZIndex = z + 2
	Instance.new("UICorner", noteHead).CornerRadius = UDim.new(1, 0)

	return icon
end
local function CreateDrawnYouTubeIcon(parent, pos, zIndex)
	local z = zIndex or 6
	local icon = Instance.new("Frame", parent)
	icon.Name = "DrawnYouTubeIcon"
	icon.Size = UDim2.fromOffset(20, 15)
	icon.Position = pos
	icon.BackgroundColor3 = Color3.fromRGB(22, 26, 36)
	icon.BorderSizePixel = 0
	icon.ZIndex = z
	Instance.new("UICorner", icon).CornerRadius = UDim.new(0, 4)

	local stroke = Instance.new("UIStroke", icon)
	stroke.Thickness = 1
	stroke.Transparency = 0.4
	ApplyRedWhiteGradient(stroke, 70)

	local playBase = Instance.new("Frame", icon)
	playBase.Size = UDim2.fromOffset(3, 7)
	playBase.Position = UDim2.fromOffset(8, 4)
	playBase.BackgroundColor3 = Config.RedGlow
	playBase.BorderSizePixel = 0
	playBase.ZIndex = z + 2
	Instance.new("UICorner", playBase).CornerRadius = UDim.new(1, 0)

	local playTip = Instance.new("Frame", icon)
	playTip.Size = UDim2.fromOffset(5, 4)
	playTip.Position = UDim2.fromOffset(9.5, 5.5)
	playTip.BackgroundColor3 = Config.TextPrimary
	playTip.BorderSizePixel = 0
	playTip.ZIndex = z + 2
	Instance.new("UICorner", playTip).CornerRadius = UDim.new(0, 2)

	return icon
end

local function BuildRivalsHub()
	HubUserClosed = false
	for _, guiName in ipairs({ "RivalsHubUI", "InfStaminaUI", "BLR_BallHitbox" }) do
		local existing = PlayerGui:FindFirstChild(guiName)
		if existing then
			existing:Destroy()
		end
	end

	local MainGui = Instance.new("ScreenGui")
	local RHWidgets = {} -- shared UI references; keeps this builder below Luau local limits
	MainGui.Name = "RivalsHubUI"
	MainGui.ResetOnSpawn = false
	MainGui.IgnoreGuiInset = true
	MainGui.DisplayOrder = 100
	MainGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	MainGui.Parent = PlayerGui
	local TopPill = Instance.new("TextButton", MainGui)
	TopPill.Name = "TopPill"
	TopPill.Size = UDim2.new(0, 156, 0, 32)
	TopPill.Position = UDim2.new(0.5, 0, 0, 10)
	TopPill.AnchorPoint = Vector2.new(0.5, 0)
	TopPill.BackgroundColor3 = Config.SidebarColor
	TopPill.BackgroundTransparency = 0.08
	TopPill.Text = "Rivals Hub"
	TopPill.TextColor3 = Config.TextPrimary
	TopPill.Font = Enum.Font.GothamBold
	TopPill.TextSize = 13
	TopPill.Visible = false
	Instance.new("UICorner", TopPill).CornerRadius = UDim.new(0, 8)
	ApplyRedWhiteGradient(TopPill, 55)

	local PillStroke = Instance.new("UIStroke", TopPill)
	PillStroke.Thickness = 1.4
	PillStroke.Transparency = 0.25
	ApplyRedWhiteGradient(PillStroke, 70)

	local MainFrame = Instance.new("Frame", MainGui)
	MainFrame.Name = "MainFrame"
	MainFrame.Size = Config.WindowSize
	MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
	MainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	MainFrame.BackgroundColor3 = Config.BgColor
	MainFrame.BackgroundTransparency = 0.06
	MainFrame.BorderSizePixel = 0
	MainFrame.ClipsDescendants = true
	MainFrame.Visible = false
	Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 10)

	local MainScale = Instance.new("UIScale", MainFrame)
	MainScale.Scale = 1.0

	local MainStroke = Instance.new("UIStroke", MainFrame)
	MainStroke.Thickness = 1.6
	MainStroke.Transparency = 0.2
	ApplyRedWhiteGradient(MainStroke, 40)

	local SparkleHolder = Instance.new("Frame", MainFrame)
	SparkleHolder.Name = "FallingDots"
	SparkleHolder.Size = UDim2.new(1, 0, 1, 0)
	SparkleHolder.BackgroundTransparency = 1
	SparkleHolder.BorderSizePixel = 0
	SparkleHolder.ZIndex = 1
	SparkleHolder.ClipsDescendants = true

	local rng = Random.new()
	for i = 1, 24 do
		local dot = Instance.new("Frame", SparkleHolder)
		local size = rng:NextInteger(2, 4)
		dot.Size = UDim2.fromOffset(size, size)
		dot.Position = UDim2.new(rng:NextNumber(0.03, 0.97), 0, rng:NextNumber(0, 1), 0)
		dot.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 105, 115)
		dot.BackgroundTransparency = rng:NextNumber(0.55, 0.82)
		dot.BorderSizePixel = 0
		dot.ZIndex = 1
		Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)

		local speed = rng:NextNumber(14, 28)
		local driftX = rng:NextNumber(-8, 8)
		task.spawn(function()
			while dot.Parent and MainGui.Parent do
				local startX = dot.Position.X.Scale
				local startY = dot.Position.Y.Scale
				if startY >= 1.03 then
					startX = rng:NextNumber(0.03, 0.97)
					startY = -0.03
					dot.Position = UDim2.new(startX, 0, startY, 0)
					dot.BackgroundTransparency = rng:NextNumber(0.55, 0.82)
				end
				local dt = RunService.RenderStepped:Wait()
				if dot.Parent then
					local nextY = startY + (speed * 0.015) * dt
					local nextXOffset = math.sin(os.clock() * 1.5 + i) * (driftX * 0.15)
					dot.Position = UDim2.new(startX, nextXOffset, nextY, 0)
				end
			end
		end)
	end
	local TopBar = Instance.new("Frame", MainFrame)
	TopBar.Size = UDim2.new(1, 0, 0, 36)
	TopBar.BackgroundTransparency = 1
	TopBar.ZIndex = 3

	local Title = Instance.new("TextLabel", TopBar)
	Title.Text = "Rivals Hub"
	Title.Size = UDim2.new(0, 220, 1, 0)
	Title.Position = UDim2.new(0, 14, 0, 0)
	Title.BackgroundTransparency = 1
	Title.TextColor3 = Config.TextPrimary
	Title.Font = Enum.Font.GothamBlack
	Title.TextSize = 15
	Title.TextXAlignment = Enum.TextXAlignment.Left
	ApplyRedWhiteGradient(Title, 50)

	local CloseBtn = Instance.new("TextButton", TopBar)
	CloseBtn.Size = UDim2.new(0, 28, 0, 28)
	CloseBtn.Position = UDim2.new(1, -34, 0, 4)
	CloseBtn.BackgroundTransparency = 1
	CloseBtn.Text = "×"
	CloseBtn.TextColor3 = Config.CloseRed
	CloseBtn.Font = Enum.Font.GothamBold
	CloseBtn.TextSize = 21

	local MinimizeBtn = Instance.new("TextButton", TopBar)
	MinimizeBtn.Size = UDim2.new(0, 28, 0, 28)
	MinimizeBtn.Position = UDim2.new(1, -62, 0, 4)
	MinimizeBtn.BackgroundTransparency = 1
	MinimizeBtn.Text = "-"
	MinimizeBtn.TextColor3 = Config.TextSecondary
	MinimizeBtn.Font = Enum.Font.GothamBold
	MinimizeBtn.TextSize = 20

	local Sidebar = Instance.new("Frame", MainFrame)
	Sidebar.Size = UDim2.new(0, 150, 0, 280)
	Sidebar.Position = UDim2.new(0, 10, 0, 46)
	Sidebar.BackgroundColor3 = Config.SidebarColor
	Sidebar.BackgroundTransparency = 0.15
	Sidebar.ZIndex = 2
	Instance.new("UICorner", Sidebar).CornerRadius = UDim.new(0, 8)

	local SidebarStroke = Instance.new("UIStroke", Sidebar)
	SidebarStroke.Thickness = 1
	SidebarStroke.Transparency = 0.65
	ApplyRedWhiteGradient(SidebarStroke, 60)

	local TabContainer = Instance.new("Frame", Sidebar)
	TabContainer.Size = UDim2.new(1, -12, 1, -12)
	TabContainer.Position = UDim2.new(0, 6, 0, 6)
	TabContainer.BackgroundTransparency = 1
	TabContainer.ZIndex = 3

	local TabList = Instance.new("UIListLayout", TabContainer)
	TabList.SortOrder = Enum.SortOrder.LayoutOrder
	TabList.Padding = UDim.new(0, 5)

	local PagesContainer = Instance.new("Frame", MainFrame)
	PagesContainer.Size = UDim2.new(1, -184, 1, -56)
	PagesContainer.Position = UDim2.new(0, 174, 0, 46)
	PagesContainer.BackgroundTransparency = 1
	PagesContainer.ZIndex = 2

	local Tabs, Pages = {}, {}
	local function CreateTab(name, layoutOrder)
		local TabBtn = Instance.new("TextButton", TabContainer)
		TabBtn.Size = UDim2.new(1, 0, 0, 34)
		TabBtn.BackgroundColor3 = (layoutOrder == 1) and Config.ContainerActive or Config.ContainerColor
		TabBtn.BackgroundTransparency = 0.15
		TabBtn.Text = "  " .. name
		TabBtn.TextColor3 = Config.TextPrimary
		TabBtn.Font = Enum.Font.GothamBold
		TabBtn.TextSize = 11
		TabBtn.TextXAlignment = Enum.TextXAlignment.Left
		TabBtn.LayoutOrder = layoutOrder
		TabBtn.AutoButtonColor = false
		TabBtn.ZIndex = 4
		Instance.new("UICorner", TabBtn).CornerRadius = UDim.new(0, 6)

		local tabScale = Instance.new("UIScale", TabBtn)
		tabScale.Scale = 1
		ApplyRedWhiteGradient(TabBtn, 50)

		local tabStroke = Instance.new("UIStroke", TabBtn)
		tabStroke.Thickness = 1
		tabStroke.Transparency = (layoutOrder == 1) and 0.35 or 0.85
		ApplyRedWhiteGradient(tabStroke, 65)

		local Page = Instance.new("ScrollingFrame", PagesContainer)
		Page.Size = UDim2.new(1, 0, 1, 0)
		Page.BackgroundTransparency = 1
		Page.ScrollBarThickness = 2
		Page.AutomaticCanvasSize = Enum.AutomaticSize.None
		Page.CanvasSize = UDim2.new(0, 0, 0, 0)
		Page.Visible = (layoutOrder == 1)
		Page.ClipsDescendants = true
		Page.ZIndex = 3

		local PageLayout = Instance.new("UIListLayout", Page)
		PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
		PageLayout.Padding = UDim.new(0, 6)

		local function UpdatePageCanvas()
			Page.CanvasSize = UDim2.new(0, 0, 0, math.ceil(PageLayout.AbsoluteContentSize.Y + 8))
		end
		PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdatePageCanvas)
		task.defer(UpdatePageCanvas)

		Tabs[name] = {Button = TabBtn, Stroke = tabStroke, Scale = tabScale}
		Pages[name] = Page

		TabBtn.MouseEnter:Connect(function()
			TweenService:Create(tabScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.03}):Play()
		end)
		TabBtn.MouseLeave:Connect(function()
			TweenService:Create(tabScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
		end)
		TabBtn.MouseButton1Click:Connect(function()
			TweenService:Create(tabScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 0.96}):Play()
			task.delay(0.08, function()
				if tabScale and tabScale.Parent then
					TweenService:Create(tabScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
				end
			end)
			for _, item in pairs(Tabs) do
				TweenService:Create(item.Button, TweenInfo.new(0.22), {BackgroundColor3 = Config.ContainerColor}):Play()
				TweenService:Create(item.Stroke, TweenInfo.new(0.22), {Transparency = 0.85}):Play()
			end
			for _, p in pairs(Pages) do
				p.Visible = false
			end
			TweenService:Create(TabBtn, TweenInfo.new(0.22), {BackgroundColor3 = Config.ContainerActive}):Play()
			TweenService:Create(tabStroke, TweenInfo.new(0.22), {Transparency = 0.35}):Play()
			Page.Visible = true
			Page.CanvasPosition = Vector2.zero
		end)

		return Page
	end
	local function CreateSectionHeader(parent, text)
		local Header = Instance.new("TextLabel", parent)
		Header.Size = UDim2.new(1, -6, 0, 18)
		Header.BackgroundTransparency = 1
		Header.Text = string.upper(text)
		Header.TextColor3 = Config.TextPrimary
		Header.Font = Enum.Font.GothamBold
		Header.TextSize = 9.5
		Header.TextXAlignment = Enum.TextXAlignment.Left
		Header.ZIndex = 4
		ApplyRedWhiteGradient(Header, 55)
		return Header
	end

	local function CreateStatBox(parent, titleText, valueText)
		local Box = Instance.new("Frame", parent)
		Box.BackgroundColor3 = Config.ContainerColor
		Box.BackgroundTransparency = 0.14
		Box.BorderSizePixel = 0
		Box.ZIndex = 4
		Instance.new("UICorner", Box).CornerRadius = UDim.new(0, 7)

		local stroke = Instance.new("UIStroke", Box)
		stroke.Thickness = 1
		stroke.Transparency = 0.76
		ApplyRedWhiteGradient(stroke, 75)

		local Tbl = Instance.new("TextLabel", Box)
		Tbl.Size = UDim2.new(1, -14, 0, 13)
		Tbl.Position = UDim2.fromOffset(8, 5)
		Tbl.BackgroundTransparency = 1
		Tbl.Text = string.upper(titleText)
		Tbl.TextColor3 = Config.TextSecondary
		Tbl.Font = Enum.Font.GothamBold
		Tbl.TextSize = 8
		Tbl.TextXAlignment = Enum.TextXAlignment.Left
		Tbl.ZIndex = 5

		local Vbl = Instance.new("TextLabel", Box)
		Vbl.Size = UDim2.new(1, -14, 0, 18)
		Vbl.Position = UDim2.fromOffset(8, 20)
		Vbl.BackgroundTransparency = 1
		Vbl.Text = valueText
		Vbl.TextColor3 = Config.TextPrimary
		Vbl.Font = Enum.Font.GothamBold
		Vbl.TextSize = 11
		Vbl.TextXAlignment = Enum.TextXAlignment.Left
		Vbl.TextTruncate = Enum.TextTruncate.AtEnd
		Vbl.ZIndex = 5

		return Box, Vbl
	end

	local function CreateButton(parent, text, callback)
		local Btn = Instance.new("TextButton", parent)
		Btn.Size = UDim2.new(1, -6, 0, 30)
		Btn.BackgroundColor3 = Config.ContainerColor
		Btn.BackgroundTransparency = 0.15
		Btn.Text = text
		Btn.TextColor3 = Config.TextPrimary
		Btn.Font = Enum.Font.GothamBold
		Btn.TextSize = 10.5
		Btn.AutoButtonColor = false
		Btn.ZIndex = 4
		Instance.new("UICorner", Btn).CornerRadius = UDim.new(0, 6)

		local btnScale = Instance.new("UIScale", Btn)
		btnScale.Scale = 1

		local stroke = Instance.new("UIStroke", Btn)
		stroke.Thickness = 1
		stroke.Transparency = 0.72
		ApplyRedWhiteGradient(stroke, 75)

		Btn.MouseEnter:Connect(function()
			TweenService:Create(btnScale, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1.02}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.15), {Transparency = 0.35}):Play()
		end)
		Btn.MouseLeave:Connect(function()
			TweenService:Create(btnScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 1}):Play()
			TweenService:Create(stroke, TweenInfo.new(0.18), {Transparency = 0.72}):Play()
		end)
		Btn.MouseButton1Click:Connect(function()
			TweenService:Create(btnScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 0.96}):Play()
			task.delay(0.08, function()
				if btnScale and btnScale.Parent then
					TweenService:Create(btnScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
				end
			end)
			if callback then callback() end
		end)
		return Btn
	end
	local function CreateToggle(parent, text, defaultState, callback)
		local state = defaultState
		local Frame = Instance.new("Frame", parent)
		Frame.Size = UDim2.new(1, -6, 0, 30)
		Frame.BackgroundColor3 = Config.ContainerColor
		Frame.BackgroundTransparency = 0.15
		Frame.ZIndex = 4
		Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

		local stroke = Instance.new("UIStroke", Frame)
		stroke.Thickness = 1
		stroke.Transparency = 0.78
		ApplyRedWhiteGradient(stroke, 75)

		local Label = Instance.new("TextLabel", Frame)
		Label.Size = UDim2.new(0.76, 0, 1, 0)
		Label.Position = UDim2.fromOffset(10, 0)
		Label.BackgroundTransparency = 1
		Label.Text = text
		Label.TextColor3 = Config.TextPrimary
		Label.Font = Enum.Font.GothamMedium
		Label.TextSize = 10.5
		Label.TextXAlignment = Enum.TextXAlignment.Left
		Label.TextTruncate = Enum.TextTruncate.AtEnd
		Label.ZIndex = 5

		local Ind = Instance.new("TextButton", Frame)
		Ind.Size = UDim2.fromOffset(36, 18)
		Ind.Position = UDim2.new(1, -44, 0.5, -9)
		Ind.BackgroundColor3 = state and Color3.fromRGB(235, 65, 75) or Color3.fromRGB(40, 43, 50)
		Ind.Text = state and "ON" or "OFF"
		Ind.TextColor3 = Config.Accent
		Ind.Font = Enum.Font.GothamBold
		Ind.TextSize = 9
		Ind.AutoButtonColor = false
		Ind.ZIndex = 5
		Instance.new("UICorner", Ind).CornerRadius = UDim.new(0, 9)

		local indScale = Instance.new("UIScale", Ind)
		indScale.Scale = 1

		local function setState(v, silent)
			state = v
			TweenService:Create(indScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Scale = 0.88}):Play()
			task.delay(0.08, function()
				if indScale and indScale.Parent then
					TweenService:Create(indScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1}):Play()
				end
			end)
			TweenService:Create(Ind, TweenInfo.new(0.18), {
				BackgroundColor3 = state and Color3.fromRGB(235, 65, 75) or Color3.fromRGB(40, 43, 50)
			}):Play()
			Ind.Text = state and "ON" or "OFF"
			if not silent and callback then callback(state) end
		end

		Ind.MouseButton1Click:Connect(function()
			setState(not state, false)
		end)

		return Frame, setState
	end

	local function CreateStepper(parent, labelText, initialText, onMinus, onPlus)
		local Frame = Instance.new("Frame", parent)
		Frame.Size = UDim2.new(1, -6, 0, 32)
		Frame.BackgroundColor3 = Config.ContainerColor
		Frame.BackgroundTransparency = 0.15
		Frame.ZIndex = 4
		Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 6)

		local stroke = Instance.new("UIStroke", Frame)
		stroke.Thickness = 1
		stroke.Transparency = 0.78
		ApplyRedWhiteGradient(stroke, 75)

		local Lbl = Instance.new("TextLabel", Frame)
		Lbl.Size = UDim2.new(1, -78, 1, 0)
		Lbl.Position = UDim2.fromOffset(10, 0)
		Lbl.BackgroundTransparency = 1
		Lbl.Text = labelText .. ": " .. initialText
		Lbl.TextColor3 = Config.TextPrimary
		Lbl.Font = Enum.Font.GothamMedium
		Lbl.TextSize = 10.5
		Lbl.TextXAlignment = Enum.TextXAlignment.Left
		Lbl.TextTruncate = Enum.TextTruncate.AtEnd
		Lbl.ZIndex = 5

		local minusBtn = Instance.new("TextButton", Frame)
		minusBtn.Size = UDim2.fromOffset(24, 22)
		minusBtn.Position = UDim2.new(1, -58, 0.5, -11)
		minusBtn.BackgroundColor3 = Config.SidebarColor
		minusBtn.Text = "-"
		minusBtn.TextColor3 = Config.TextPrimary
		minusBtn.Font = Enum.Font.GothamBold
		minusBtn.TextSize = 12
		minusBtn.AutoButtonColor = false
		minusBtn.ZIndex = 6
		Instance.new("UICorner", minusBtn).CornerRadius = UDim.new(0, 5)

		local plusBtn = Instance.new("TextButton", Frame)
		plusBtn.Size = UDim2.fromOffset(24, 22)
		plusBtn.Position = UDim2.new(1, -30, 0.5, -11)
		plusBtn.BackgroundColor3 = Config.ContainerActive
		plusBtn.Text = "+"
		plusBtn.TextColor3 = Config.TextPrimary
		plusBtn.Font = Enum.Font.GothamBold
		plusBtn.TextSize = 12
		plusBtn.AutoButtonColor = false
		plusBtn.ZIndex = 6
		Instance.new("UICorner", plusBtn).CornerRadius = UDim.new(0, 5)
		ApplyRedWhiteGradient(plusBtn, 60)

		minusBtn.MouseButton1Click:Connect(function()
			if onMinus then
				local newVal = onMinus()
				if newVal then Lbl.Text = labelText .. ": " .. tostring(newVal) end
			end
		end)
		plusBtn.MouseButton1Click:Connect(function()
			if onPlus then
				local newVal = onPlus()
				if newVal then Lbl.Text = labelText .. ": " .. tostring(newVal) end
			end
		end)

		return Frame, Lbl
	end
	local DashboardPage = CreateTab("Dashboard", 1)
	local MainPage      = CreateTab("Main", 2)
	local KillerPage    = CreateTab("Killer", 3)
	local EspPage       = CreateTab("Visual", 4)
	local CameraPage    = CreateTab("Camera", 5)
	local SettingsPage  = CreateTab("Settings", 6)
	local ConfigPage    = CreateTab("Config", 7)

	-- KILLER: smooth camera assist with visibility check
	CreateSectionHeader(KillerPage, "Target Assistance")
	CreateSectionHeader(KillerPage, "Aim Controls")

	local AimState = {
		Enabled = false,
		FOV = 120,
		ShowFOV = false,
		Smoothness = 0.18,
		MaxDistance = 1200,
		TargetPart = "Head",
		Connection = nil
	}

	local AimCircle = Instance.new("Frame")
	AimCircle.Name = "RivalsHubAimFOV"
	AimCircle.AnchorPoint = Vector2.new(0.5, 0.5)
	AimCircle.Position = UDim2.fromScale(0.5, 0.5)
	AimCircle.Size = UDim2.fromOffset(AimState.FOV * 2, AimState.FOV * 2)
	AimCircle.BackgroundTransparency = 1
	AimCircle.BorderSizePixel = 0
	AimCircle.Visible = AimState.ShowFOV
	AimCircle.ZIndex = 100
	AimCircle.Parent = MainGui
	Instance.new("UICorner", AimCircle).CornerRadius = UDim.new(1, 0)
	local AimCircleStroke = Instance.new("UIStroke", AimCircle)
	AimCircleStroke.Thickness = 1.5
	AimCircleStroke.Transparency = 0.12
	AimCircleStroke.Color = Color3.fromRGB(255, 255, 255)

	local function isKillerForAim(player)
		if not player then return false end
		if player.Team then
			local teamName = string.lower(player.Team.Name)
			if string.find(teamName, "killer", 1, true) or string.find(teamName, "katil", 1, true) then
				return true
			end
		end
		local role = player:GetAttribute("Role")
		return role == "Killer" or player:GetAttribute("IsKiller") == true
	end

	local function isEnemySurvivor(player)
		if not player or player == LocalPlayer then return false end

		-- The user enables Smooth Aim manually after becoming the Killer.
		-- Prefer team comparison because the exact Killer team label can vary.
		if LocalPlayer.Team and player.Team then
			return player.Team ~= LocalPlayer.Team
		end

		return not isKillerForAim(player)
	end

	local function hasClearAimLine(camera, targetPart, targetCharacter)
		if not camera or not targetPart or not targetCharacter then return false end

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {
			LocalPlayer.Character,
			MainGui
		}
		rayParams.IgnoreWater = true

		local origin = camera.CFrame.Position
		local direction = targetPart.Position - origin
		local result = Workspace:Raycast(origin, direction, rayParams)

		-- No obstruction, or the first thing hit belongs to the selected survivor.
		return result == nil or result.Instance:IsDescendantOf(targetCharacter)
	end

	local function setSmoothAim(enabled)
		AimState.Enabled = enabled
		AimCircle.Visible = AimState.ShowFOV

		if AimState.Connection then
			AimState.Connection:Disconnect()
			AimState.Connection = nil
		end
		if not enabled then return end

		AimState.Connection = RunService.RenderStepped:Connect(function()
			if not AimState.Enabled or not MainGui.Parent then return end
			local camera = Workspace.CurrentCamera
			if not camera then return end

			local viewport = camera.ViewportSize
			local screenCenter = Vector2.new(viewport.X * 0.5, viewport.Y * 0.5)
			local bestPart = nil
			local bestScreenDistance = AimState.FOV

			for _, player in ipairs(Players:GetPlayers()) do
				if isEnemySurvivor(player) and player.Character then
					local character = player.Character
					local humanoid = character:FindFirstChildOfClass("Humanoid")
					local targetPart = character:FindFirstChild(AimState.TargetPart)
						or character:FindFirstChild("HumanoidRootPart")

					if humanoid and humanoid.Health > 0
						and targetPart and targetPart:IsA("BasePart") then

						local worldDistance = (targetPart.Position - camera.CFrame.Position).Magnitude
						if worldDistance <= AimState.MaxDistance then
							local screenPoint, onScreen = camera:WorldToViewportPoint(targetPart.Position)
							if onScreen and screenPoint.Z > 0 then
								local distanceFromCenter =
									(Vector2.new(screenPoint.X, screenPoint.Y) - screenCenter).Magnitude

								if distanceFromCenter <= bestScreenDistance
									and hasClearAimLine(camera, targetPart, character) then
									bestScreenDistance = distanceFromCenter
									bestPart = targetPart
								end
							end
						end
					end
				end
			end

			if bestPart and bestPart.Parent then
				local desired = CFrame.lookAt(camera.CFrame.Position, bestPart.Position)
				-- Lower percentage = slower/smoother camera movement.
				local alpha = math.clamp(AimState.Smoothness, 0.02, 0.50)
				camera.CFrame = camera.CFrame:Lerp(desired, alpha)
			end
		end)
	end

	CreateToggle(KillerPage, "Smooth Aim (Survivors)", false, setSmoothAim)
	CreateToggle(KillerPage, "Show FOV Circle", false, function(value)
		AimState.ShowFOV = value
		AimCircle.Visible = value
	end)

	CreateStepper(KillerPage, "FOV Radius", tostring(AimState.FOV) .. "px", function()
		AimState.FOV = math.clamp(AimState.FOV - 10, 40, 300)
		AimCircle.Size = UDim2.fromOffset(AimState.FOV * 2, AimState.FOV * 2)
		return tostring(AimState.FOV) .. "px"
	end, function()
		AimState.FOV = math.clamp(AimState.FOV + 10, 40, 300)
		AimCircle.Size = UDim2.fromOffset(AimState.FOV * 2, AimState.FOV * 2)
		return tostring(AimState.FOV) .. "px"
	end)

	CreateStepper(KillerPage, "Aim Smoothness", tostring(math.floor(AimState.Smoothness * 100)) .. "%", function()
		AimState.Smoothness = math.clamp(AimState.Smoothness - 0.02, 0.02, 0.50)
		return tostring(math.floor(AimState.Smoothness * 100)) .. "%"
	end, function()
		AimState.Smoothness = math.clamp(AimState.Smoothness + 0.02, 0.02, 0.50)
		return tostring(math.floor(AimState.Smoothness * 100)) .. "%"
	end)

	CreateStepper(KillerPage, "Max Target Distance", tostring(AimState.MaxDistance) .. " studs", function()
		AimState.MaxDistance = math.clamp(AimState.MaxDistance - 100, 100, 2000)
		return tostring(AimState.MaxDistance) .. " studs"
	end, function()
		AimState.MaxDistance = math.clamp(AimState.MaxDistance + 100, 100, 2000)
		return tostring(AimState.MaxDistance) .. " studs"
	end)

	CreateStepper(KillerPage, "Target Part", AimState.TargetPart, function()
		AimState.TargetPart = AimState.TargetPart == "Head" and "HumanoidRootPart" or "Head"
		return AimState.TargetPart
	end, function()
		AimState.TargetPart = AimState.TargetPart == "Head" and "HumanoidRootPart" or "Head"
		return AimState.TargetPart
	end)

	local AimInfo = Instance.new("TextLabel", KillerPage)
	AimInfo.Size = UDim2.new(1, -6, 0, 42)
	AimInfo.BackgroundTransparency = 1
	AimInfo.Text = "Enable manually when you are the Killer. Selects living players on the other team inside the FOV. Wall check is enabled: targets behind obstacles are ignored."
	AimInfo.TextColor3 = Config.TextSecondary
	AimInfo.Font = Enum.Font.Gotham
	AimInfo.TextSize = 8.5
	AimInfo.TextWrapped = true
	AimInfo.TextXAlignment = Enum.TextXAlignment.Left
	AimInfo.ZIndex = 4

	MainGui.Destroying:Connect(function()
		AimState.Enabled = false
		if AimState.Connection then
			AimState.Connection:Disconnect()
			AimState.Connection = nil
		end
		if AimCircle then AimCircle:Destroy() end
	end)

	-- MAIN: player options
	CreateSectionHeader(MainPage, "Player")

	local MainState = {
		InfiniteStamina = false,
		Noclip = false,
		LegitSpeed = false,
		BaseWalkSpeed = nil,
		NoclipConnection = nil,
		NoclipOriginal = {},
		StaminaConnection = nil,
		SpeedConnection = nil
	}
	local MainToggleSetters = {}

	local function getCharacterHumanoid()
		local character = LocalPlayer.Character
		return character and character:FindFirstChildOfClass("Humanoid")
	end

	local function findStaminaValues()
		local found = {}
		local roots = {LocalPlayer.Character, PlayerGui}
		for _, root in ipairs(roots) do
			if root then
				for _, obj in ipairs(root:GetDescendants()) do
					if (obj:IsA("NumberValue") or obj:IsA("IntValue")) then
						local n = string.lower(obj.Name)
						if string.find(n, "stamina", 1, true) or string.find(n, "energy", 1, true) then
							table.insert(found, obj)
						end
					end
				end
			end
		end
		return found
	end

	local function setNoclip(enabled)
		MainState.Noclip = enabled
		if MainState.NoclipConnection then
			MainState.NoclipConnection:Disconnect()
			MainState.NoclipConnection = nil
		end
		if not enabled then
			for part, originalCanCollide in pairs(MainState.NoclipOriginal) do
				if part and part.Parent then part.CanCollide = originalCanCollide end
			end
			table.clear(MainState.NoclipOriginal)
			return
		end
		MainState.NoclipConnection = RunService.Stepped:Connect(function()
			local character = LocalPlayer.Character
			if not character then return end
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") then
					if MainState.NoclipOriginal[part] == nil then
						MainState.NoclipOriginal[part] = part.CanCollide
					end
					part.CanCollide = false
				end
			end
		end)
	end

	local function setLegitSpeed(enabled)
		MainState.LegitSpeed = enabled
		if MainState.SpeedConnection then
			MainState.SpeedConnection:Disconnect()
			MainState.SpeedConnection = nil
		end
		if not enabled then
			local humanoid = getCharacterHumanoid()
			if humanoid and MainState.BaseWalkSpeed then
				humanoid.WalkSpeed = MainState.BaseWalkSpeed
			end
			MainState.BaseWalkSpeed = nil
			return
		end
		local humanoid = getCharacterHumanoid()
		if not humanoid then return end
		MainState.BaseWalkSpeed = humanoid.WalkSpeed
		local lastAppliedSpeed = nil
		MainState.SpeedConnection = humanoid:GetPropertyChangedSignal("WalkSpeed"):Connect(function()
			if MainState.LegitSpeed and humanoid.Parent then
				local current = humanoid.WalkSpeed
				if lastAppliedSpeed ~= nil and math.abs(current - lastAppliedSpeed) < 0.001 then return end
				MainState.BaseWalkSpeed = current
				lastAppliedSpeed = MainState.BaseWalkSpeed + 2
				humanoid.WalkSpeed = lastAppliedSpeed
			end
		end)
		lastAppliedSpeed = MainState.BaseWalkSpeed + 2
		humanoid.WalkSpeed = lastAppliedSpeed
	end

	local _, setStaminaToggle = CreateToggle(MainPage, "Infinite Stamina", false, function(enabled)
		MainState.InfiniteStamina = enabled
		if MainState.StaminaConnection then
			MainState.StaminaConnection:Disconnect()
			MainState.StaminaConnection = nil
		end
		if enabled then
			local lastStaminaUpdate = 0
			MainState.StaminaConnection = RunService.Heartbeat:Connect(function()
				local now = os.clock()
				if now - lastStaminaUpdate < 0.25 then return end
				lastStaminaUpdate = now
				for _, value in ipairs(findStaminaValues()) do
					if value.Parent then
						local maxValue = value:GetAttribute("Max") or value:GetAttribute("MaxValue")
						if typeof(maxValue) == "number" then
							value.Value = maxValue
						elseif value.Value < 100 then
							value.Value = 100
						end
					end
				end
			end)
		end
	end)
	MainToggleSetters.InfiniteStamina = setStaminaToggle

	local riskFrame, setNoclipToggle = CreateToggle(MainPage, "Noclip [RISK]", false, setNoclip)
	local riskLabel = riskFrame and riskFrame:FindFirstChildOfClass("TextLabel")
	if riskLabel then
		riskLabel.RichText = true
		riskLabel.Text = "Noclip <font color='#FFD34E'>[RISK]</font>"
	end
	local _, setSpeedToggle = CreateToggle(MainPage, "Legit Speed (+2 Max)", false, setLegitSpeed)
	MainToggleSetters.Noclip = setNoclipToggle
	MainToggleSetters.LegitSpeed = setSpeedToggle
	local speedInfo = Instance.new("TextLabel", MainPage)
	speedInfo.Size = UDim2.new(1, -8, 0, 28)
	speedInfo.BackgroundTransparency = 1
	speedInfo.Text = "Adds up to 2 studs to the current in-game walk speed."
	speedInfo.TextColor3 = Config.TextSecondary
	speedInfo.Font = Enum.Font.Gotham
	speedInfo.TextSize = 9
	speedInfo.TextWrapped = true
	speedInfo.TextXAlignment = Enum.TextXAlignment.Left
	speedInfo.ZIndex = 4

	local performanceInfo = Instance.new("TextLabel", MainPage)
	performanceInfo.Size = UDim2.new(1, -8, 0, 34)
	performanceInfo.BackgroundTransparency = 1
	performanceInfo.Text = "PERFORMANCE  •  Player + HP: continuous  |  Other ESP: 0.50s  |  World scans: 5s"
	performanceInfo.TextColor3 = Config.TextSecondary
	performanceInfo.Font = Enum.Font.GothamMedium
	performanceInfo.TextSize = 8
	performanceInfo.TextWrapped = true
	performanceInfo.TextXAlignment = Enum.TextXAlignment.Left
	performanceInfo.ZIndex = 4

	CreateSectionHeader(MainPage, "Janitor")

	RHWidgets.JanitorCard = Instance.new("Frame", MainPage)
	RHWidgets.JanitorCard.Name = "JanitorCommunityCard"
	RHWidgets.JanitorCard.Size = UDim2.new(1, -6, 0, 86)
	RHWidgets.JanitorCard.BackgroundColor3 = Config.ContainerColor
	RHWidgets.JanitorCard.BackgroundTransparency = 0.08
	RHWidgets.JanitorCard.BorderSizePixel = 0
	RHWidgets.JanitorCard.ZIndex = 4
	Instance.new("UICorner", RHWidgets.JanitorCard).CornerRadius = UDim.new(0, 8)
	RHWidgets.JanitorStroke = Instance.new("UIStroke", RHWidgets.JanitorCard)
	RHWidgets.JanitorStroke.Thickness = 1
	RHWidgets.JanitorStroke.Transparency = 0.58
	ApplyRedWhiteGradient(RHWidgets.JanitorStroke, 55)

	RHWidgets.JanitorTitle = Instance.new("TextLabel", RHWidgets.JanitorCard)
	RHWidgets.JanitorTitle.Size = UDim2.new(1, -18, 0, 18)
	RHWidgets.JanitorTitle.Position = UDim2.fromOffset(9, 7)
	RHWidgets.JanitorTitle.BackgroundTransparency = 1
	RHWidgets.JanitorTitle.Text = "RIVALS HUB COMMUNITY"
	RHWidgets.JanitorTitle.TextColor3 = Config.TextPrimary
	RHWidgets.JanitorTitle.Font = Enum.Font.GothamBold
	RHWidgets.JanitorTitle.TextSize = 9
	RHWidgets.JanitorTitle.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.JanitorTitle.ZIndex = 5

	RHWidgets.JanitorMessage = Instance.new("TextLabel", RHWidgets.JanitorCard)
	RHWidgets.JanitorMessage.Size = UDim2.new(1, -18, 0, 30)
	RHWidgets.JanitorMessage.Position = UDim2.fromOffset(9, 25)
	RHWidgets.JanitorMessage.BackgroundTransparency = 1
	RHWidgets.JanitorMessage.Text = "With the 1.0.1 update, we're continuing to improve Rivals Hub. For suggestions, feedback, and more, join our Discord server."
	RHWidgets.JanitorMessage.TextColor3 = Config.TextSecondary
	RHWidgets.JanitorMessage.Font = Enum.Font.Gotham
	RHWidgets.JanitorMessage.TextSize = 8
	RHWidgets.JanitorMessage.TextWrapped = true
	RHWidgets.JanitorMessage.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.JanitorMessage.TextYAlignment = Enum.TextYAlignment.Top
	RHWidgets.JanitorMessage.ZIndex = 5

	RHWidgets.DiscordButton = Instance.new("TextButton", RHWidgets.JanitorCard)
	RHWidgets.DiscordButton.Size = UDim2.new(1, -18, 0, 22)
	RHWidgets.DiscordButton.Position = UDim2.new(0, 9, 1, -27)
	RHWidgets.DiscordButton.BackgroundColor3 = Config.ContainerActive
	RHWidgets.DiscordButton.BackgroundTransparency = 0.05
	RHWidgets.DiscordButton.BorderSizePixel = 0
	RHWidgets.DiscordButton.Text = "JOIN OUR DISCORD"
	RHWidgets.DiscordButton.TextColor3 = Config.TextPrimary
	RHWidgets.DiscordButton.Font = Enum.Font.GothamBold
	RHWidgets.DiscordButton.TextSize = 8.5
	RHWidgets.DiscordButton.AutoButtonColor = true
	RHWidgets.DiscordButton.ZIndex = 6
	Instance.new("UICorner", RHWidgets.DiscordButton).CornerRadius = UDim.new(0, 5)
	RHWidgets.DiscordButton.MouseButton1Click:Connect(function()
		local opened = false
		pcall(function()
			game:GetService("GuiService"):OpenBrowserWindow(Config.DiscordInviteUrl)
			opened = true
		end)
		if not opened and type(setclipboard) == "function" then
			pcall(function() setclipboard(Config.DiscordInviteUrl) end)
			RHWidgets.DiscordButton.Text = "INVITE COPIED"
			task.delay(1.5, function()
				if RHWidgets.DiscordButton and RHWidgets.DiscordButton.Parent then
					RHWidgets.DiscordButton.Text = "JOIN OUR DISCORD"
				end
			end)
		end
	end)


	-- VISUAL ESP
	CreateSectionHeader(EspPage, "Visual Preview")
	local ESPState = {
		Killer = false, KillerTracker = false, Player = false, Generator = false, Pallet = false,
		ShowProfile = false, ShowHealth = false, ShowDistance = false,
		ShowCard = false, KillerColorIndex = 1, PlayerColorIndex = 1, PalletColorIndex = 3,
		CardScale = 0.45, CardTransparency = 0.12
	}
	local KillerPalette = {
		{name = "Red", color = Color3.fromRGB(245, 55, 65)},
		{name = "Blue", color = Color3.fromRGB(70, 145, 255)},
		{name = "Purple", color = Color3.fromRGB(175, 105, 255)},
		{name = "Orange", color = Color3.fromRGB(255, 145, 55)},
		{name = "Pink", color = Color3.fromRGB(255, 105, 170)}
	}
	local PlayerPalette = {
		{name = "Mint", color = Color3.fromRGB(85, 225, 165)},
		{name = "Cyan", color = Color3.fromRGB(65, 205, 235)},
		{name = "Blue", color = Color3.fromRGB(85, 145, 255)},
		{name = "Violet", color = Color3.fromRGB(175, 125, 255)},
		{name = "Gold", color = Color3.fromRGB(255, 195, 75)},
		{name = "Rose", color = Color3.fromRGB(255, 115, 155)}
	}
	local PalletPalette = {
		{name = "Purple", color = Color3.fromRGB(170, 85, 255)},
		{name = "Cyan", color = Color3.fromRGB(65, 205, 235)},
		{name = "White", color = Color3.fromRGB(245, 245, 255)},
		{name = "Rose", color = Color3.fromRGB(255, 105, 155)},
		{name = "Mint", color = Color3.fromRGB(85, 225, 165)},
		{name = "Gold", color = Color3.fromRGB(255, 195, 75)}
	}
	local function getKillerColor()
		return KillerPalette[ESPState.KillerColorIndex].color
	end
	local function getPlayerColor()
		return PlayerPalette[ESPState.PlayerColorIndex].color
	end
	local trackedGenerators = {}
	local GENERATOR_KEYS = {"generator", "jenerator", "jenerat"}
	local avatarCache = {}

	local function getESPPart(target)
		if not target then return nil end
		if target:IsA("BasePart") then return target end
		if target:IsA("Model") then
			return target:FindFirstChild("Head") or target.PrimaryPart
				or target:FindFirstChild("HumanoidRootPart")
				or target:FindFirstChildWhichIsA("BasePart", true)
		end
		return nil
	end

	local function getLocalRoot()
		local character = LocalPlayer.Character
		return character and (character:FindFirstChild("HumanoidRootPart") or character:FindFirstChildWhichIsA("BasePart"))
	end

	local function isGeneratorCandidate(obj)
		if not obj or not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
		local collectionService = game:GetService("CollectionService")
		if collectionService:HasTag(obj, "GameGen") or obj:GetAttribute("IsGenerator") == true then
			return true
		end
		local lowerName = string.lower(obj.Name)
		for _, key in ipairs(GENERATOR_KEYS) do
			if string.find(lowerName, key, 1, true) then return true end
		end
		return false
	end

	-- A generator often contains several named parts/models. Always choose one
	-- outer generator model so only one progress card is created per machine.
	local function getGeneratorRoot(obj)
		if not obj or not obj.Parent then return nil end
		local current = obj
		local selected = nil
		while current and current ~= Workspace do
			if current:IsA("Model") and isGeneratorCandidate(current) then
				selected = current
			end
			current = current.Parent
		end
		if selected then return selected end
		if obj:IsA("Model") and isGeneratorCandidate(obj) then return obj end
		return nil
	end

	local function isGenerator(obj)
		return getGeneratorRoot(obj) ~= nil
	end

	-- Reads common replicated progress attributes/value objects without assuming
	-- one specific game implementation. Returns nil when the game exposes none.
	local function getGeneratorProgress(obj)
		local progressNames = {
			"RepairProgress", "GeneratorProgress", "Progress",
			"RepairPercentage", "Completion", "Percent"
		}
		local maxNames = {"MaxProgress", "MaxValue", "Max", "RequiredProgress"}

		local function normalize(value, maxValue)
			if typeof(value) ~= "number" then return nil end
			if typeof(maxValue) == "number" and maxValue > 0 then
				return math.clamp(value / maxValue, 0, 1)
			end
			if value > 1 then return math.clamp(value / 100, 0, 1) end
			return math.clamp(value, 0, 1)
		end

		for _, name in ipairs(progressNames) do
			local value = obj:GetAttribute(name)
			if typeof(value) == "number" then
				local maxValue
				for _, maxName in ipairs(maxNames) do
					local candidate = obj:GetAttribute(maxName)
					if typeof(candidate) == "number" and candidate > 0 then
						maxValue = candidate
						break
					end
				end
				return normalize(value, maxValue)
			end
		end

		for _, descendant in ipairs(obj:GetDescendants()) do
			if descendant:IsA("NumberValue") or descendant:IsA("IntValue") then
				local valueName = string.lower(descendant.Name)
				if string.find(valueName, "progress", 1, true)
					or string.find(valueName, "repair", 1, true)
					or string.find(valueName, "percent", 1, true)
					or valueName == "completion" then
					local maxValue = descendant:GetAttribute("Max")
					if typeof(maxValue) ~= "number" or maxValue <= 0 then
						local parent = descendant.Parent
						if parent then
							maxValue = parent:GetAttribute("MaxProgress") or parent:GetAttribute("MaxValue")
						end
					end
					return normalize(descendant.Value, maxValue)
				end
			end
		end
		return nil
	end

	local function isKillerPlayer(player)
		if player.Team then
			local teamName = string.lower(player.Team.Name)
			if string.find(teamName, "killer", 1, true) or string.find(teamName, "katil", 1, true) then return true end
		end
		return player:GetAttribute("Role") == "Killer" or player:GetAttribute("IsKiller") == true
	end

	-- Ignore pallets that the game marks as broken, consumed or inactive.
	local function isPalletAvailable(obj)
		if not obj or not obj.Parent or not (obj:IsA("Model") or obj:IsA("BasePart")) then return false end
		local lowerName = string.lower(obj.Name)
		for _, token in ipairs({"broken", "destroyed", "used", "consumed", "disabled", "inactive"}) do
			if string.find(lowerName, token, 1, true) then return false end
		end
		for _, attr in ipairs({"Broken", "IsBroken", "Destroyed", "IsDestroyed", "Used", "IsUsed", "Consumed", "Disabled", "IsDisabled"}) do
			if obj:GetAttribute(attr) == true then return false end
		end
		return true
	end

	local function getAvatar(userId)
		if avatarCache[userId] then return avatarCache[userId] end
		local image = ""
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok then image = content end
		avatarCache[userId] = image
		return image
	end

	local function removeESP(target, key)
		if not target then return end
		local highlight = target:FindFirstChild("RivalsHub_" .. key .. "_Highlight")
		if highlight then highlight:Destroy() end
		local billboard = target:FindFirstChild("RivalsHub_" .. key .. "_Card")
		if billboard then billboard:Destroy() end
		local oldLabel = target:FindFirstChild("RivalsHub_" .. key .. "_Label")
		if oldLabel then oldLabel:Destroy() end
		local tracker = target:FindFirstChild("RivalsHub_KillerTracker")
		if key == "KillerTracker" and tracker then tracker:Destroy() end
	end

	local function makeRound(parent, radius)
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, radius or 8)
		corner.Parent = parent
		return corner
	end

	local function applyPlayerCard(player, character, roleName, roleColor, distance)
		if not ESPState.ShowCard then
			local existingCard = character:FindFirstChild("RivalsHub_" .. roleName .. "_Card")
			if existingCard then existingCard:Destroy() end
			return
		end
		local adornee = character:FindFirstChild("Head") or getESPPart(character)
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not adornee or not humanoid then return end

		local card = character:FindFirstChild("RivalsHub_" .. roleName .. "_Card")
		if not card then
			card = Instance.new("BillboardGui")
			card.Name = "RivalsHub_" .. roleName .. "_Card"
			card.Size = UDim2.fromOffset(176, 58)
			card.StudsOffset = Vector3.new(0, 2.85, 0)
			card.AlwaysOnTop = true
			card.LightInfluence = 0
			card.MaxDistance = 1000
			card.Parent = character

			local shell = Instance.new("Frame")
			shell.Name = "Shell"
			shell.Size = UDim2.fromScale(1, 1)
			shell.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
			shell.BackgroundTransparency = ESPState.CardTransparency
			shell.BorderSizePixel = 0
			shell.Parent = card
			makeRound(shell, 10)
			local cardScale = Instance.new("UIScale")
			cardScale.Name = "CardScale"
			cardScale.Scale = ESPState.CardScale
			cardScale.Parent = shell

			local shellStroke = Instance.new("UIStroke")
			shellStroke.Name = "RoleStroke"
			shellStroke.Thickness = 1.25
			shellStroke.Transparency = 0.12
			shellStroke.Parent = shell

			local avatar = Instance.new("ImageLabel")
			avatar.Name = "Avatar"
			avatar.Size = UDim2.fromOffset(38, 38)
			avatar.Position = UDim2.fromOffset(8, 10)
			avatar.BackgroundColor3 = Color3.fromRGB(38, 41, 49)
			avatar.BorderSizePixel = 0
			avatar.ScaleType = Enum.ScaleType.Crop
			avatar.Parent = shell
			makeRound(avatar, 19)
			local avatarStroke = Instance.new("UIStroke")
			avatarStroke.Thickness = 1
			avatarStroke.Transparency = 0.18
			avatarStroke.Parent = avatar

			local nameLabel = Instance.new("TextLabel")
			nameLabel.Name = "PlayerName"
			nameLabel.Size = UDim2.new(1, -58, 0, 16)
			nameLabel.Position = UDim2.fromOffset(54, 7)
			nameLabel.BackgroundTransparency = 1
			nameLabel.Font = Enum.Font.GothamBold
			nameLabel.TextSize = 10
			nameLabel.TextXAlignment = Enum.TextXAlignment.Left
			nameLabel.TextTruncate = Enum.TextTruncate.AtEnd
			nameLabel.TextColor3 = Color3.fromRGB(245, 247, 250)
			nameLabel.Parent = shell

			local roleLabel = Instance.new("TextLabel")
			roleLabel.Name = "Role"
			roleLabel.Size = UDim2.new(1, -58, 0, 12)
			roleLabel.Position = UDim2.fromOffset(54, 23)
			roleLabel.BackgroundTransparency = 1
			roleLabel.Font = Enum.Font.GothamBold
			roleLabel.TextSize = 8
			roleLabel.TextXAlignment = Enum.TextXAlignment.Left
			roleLabel.Parent = shell

			local healthBack = Instance.new("Frame")
			healthBack.Name = "HealthBack"
			healthBack.Size = UDim2.new(1, -64, 0, 5)
			healthBack.Position = UDim2.fromOffset(54, 40)
			healthBack.BackgroundColor3 = Color3.fromRGB(55, 58, 65)
			healthBack.BorderSizePixel = 0
			healthBack.Parent = shell
			makeRound(healthBack, 4)

			local healthFill = Instance.new("Frame")
			healthFill.Name = "HealthFill"
			healthFill.Size = UDim2.fromScale(1, 1)
			healthFill.BackgroundColor3 = Color3.fromRGB(90, 220, 135)
			healthFill.BorderSizePixel = 0
			healthFill.Parent = healthBack
			makeRound(healthFill, 4)

			local hpLabel = Instance.new("TextLabel")
			hpLabel.Name = "HP"
			hpLabel.Size = UDim2.new(1, -64, 0, 10)
			hpLabel.Position = UDim2.fromOffset(54, 46)
			hpLabel.BackgroundTransparency = 1
			hpLabel.Font = Enum.Font.GothamMedium
			hpLabel.TextSize = 7.5
			hpLabel.TextColor3 = Color3.fromRGB(190, 196, 207)
			hpLabel.TextXAlignment = Enum.TextXAlignment.Left
			hpLabel.Parent = shell
		end

		card.Adornee = adornee
		local shell = card:FindFirstChild("Shell")
		if not shell then return end
		local avatar = shell:FindFirstChild("Avatar")
		local nameLabel = shell:FindFirstChild("PlayerName")
		local roleLabel = shell:FindFirstChild("Role")
		local healthBack = shell:FindFirstChild("HealthBack")
		local hpLabel = shell:FindFirstChild("HP")
		local stroke = shell:FindFirstChild("RoleStroke")
		local cardScale = shell:FindFirstChild("CardScale")
		if cardScale then cardScale.Scale = ESPState.CardScale end
		shell.BackgroundTransparency = ESPState.CardTransparency
		local health = math.max(0, humanoid.Health)
		local maxHealth = math.max(1, humanoid.MaxHealth)
		local ratio = math.clamp(health / maxHealth, 0, 1)

		if avatar then
			avatar.Visible = ESPState.ShowProfile
			if ESPState.ShowProfile and avatar.Image == "" then
				task.spawn(function()
					local image = getAvatar(player.UserId)
					if avatar and avatar.Parent then avatar.Image = image end
				end)
			end
		end
		if nameLabel then
			nameLabel.Text = player.DisplayName ~= player.Name and (player.DisplayName .. "  @" .. player.Name) or player.Name
			nameLabel.Position = ESPState.ShowProfile and UDim2.fromOffset(54, 7) or UDim2.fromOffset(9, 7)
			nameLabel.Size = ESPState.ShowProfile and UDim2.new(1, -58, 0, 16) or UDim2.new(1, -18, 0, 16)
		end
		if roleLabel then
			roleLabel.Text = roleName == "Killer" and "KILLER" or "PLAYER"
			roleLabel.TextColor3 = roleColor
			roleLabel.Position = ESPState.ShowProfile and UDim2.fromOffset(54, 23) or UDim2.fromOffset(9, 23)
			roleLabel.Size = ESPState.ShowProfile and UDim2.new(1, -58, 0, 12) or UDim2.new(1, -18, 0, 12)
		end
		if stroke then
			stroke.Color = roleColor
			stroke.Transparency = math.clamp(0.08 + (ESPState.CardTransparency * 0.35), 0.08, 0.42)
		end
		if avatar then
			local avatarStroke = avatar:FindFirstChildOfClass("UIStroke")
			if avatarStroke then avatarStroke.Color = roleColor end
		end
		if healthBack then
			healthBack.Visible = ESPState.ShowHealth
			healthBack.Position = ESPState.ShowProfile and UDim2.fromOffset(54, 40) or UDim2.fromOffset(9, 40)
			healthBack.Size = ESPState.ShowProfile and UDim2.new(1, -64, 0, 5) or UDim2.new(1, -18, 0, 5)
			local fill = healthBack:FindFirstChild("HealthFill")
			if fill then
				fill.Size = UDim2.new(ratio, 0, 1, 0)
				fill.BackgroundColor3 = ratio > 0.55 and Color3.fromRGB(85, 215, 130) or (ratio > 0.25 and Color3.fromRGB(255, 190, 75) or Color3.fromRGB(245, 75, 80))
			end
		end
		if hpLabel then
			hpLabel.Visible = ESPState.ShowHealth
			hpLabel.Text = string.format("HP  %d / %d", math.floor(health), math.floor(maxHealth))
			hpLabel.Position = ESPState.ShowProfile and UDim2.fromOffset(54, 46) or UDim2.fromOffset(9, 46)
			hpLabel.Size = ESPState.ShowProfile and UDim2.new(1, -58, 0, 10) or UDim2.new(1, -18, 0, 10)
		end
		local distanceLabel = shell:FindFirstChild("Distance")
		if not distanceLabel then
			distanceLabel = Instance.new("TextLabel")
			distanceLabel.Name = "Distance"
			distanceLabel.Size = UDim2.fromOffset(42, 12)
			distanceLabel.Position = UDim2.new(1, -48, 0, 7)
			distanceLabel.BackgroundTransparency = 1
			distanceLabel.Font = Enum.Font.GothamBold
			distanceLabel.TextSize = 8
			distanceLabel.TextXAlignment = Enum.TextXAlignment.Right
			distanceLabel.TextColor3 = Color3.fromRGB(210, 215, 225)
			distanceLabel.Parent = shell
		end
		distanceLabel.Visible = ESPState.ShowDistance and distance ~= nil
		if distanceLabel.Visible then distanceLabel.Text = tostring(distance) .. "m" end
	end

	local function applyHighlight(target, key, color)
		if not target or not target.Parent then return end
		local highlight = target:FindFirstChild("RivalsHub_" .. key .. "_Highlight")
		if not highlight then
			highlight = Instance.new("Highlight")
			highlight.Name = "RivalsHub_" .. key .. "_Highlight"
			highlight.Adornee = target
			highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			highlight.Parent = target
		end
		highlight.FillColor = color
		highlight.OutlineColor = color:Lerp(Color3.new(1, 1, 1), 0.55)
		highlight.FillTransparency = 0.78
		highlight.OutlineTransparency = 0.08
	end


	local function createTrackerPart(parent, name, size, shape)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Shape = shape or Enum.PartType.Block
		part.Anchored = true
		part.CanCollide = false
		part.CanTouch = false
		part.CanQuery = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = Color3.fromRGB(255, 205, 55)
		part.Parent = parent
		return part
	end

	local function applyKillerTracker(character)
		local head = character:FindFirstChild("Head")
		local root = character:FindFirstChild("HumanoidRootPart") or getESPPart(character)
		if not root then return end

		local tracker = character:FindFirstChild("RivalsHub_KillerTracker")
		if tracker and not tracker:FindFirstChild("Ring40") then
			tracker:Destroy()
			tracker = nil
		end
		if not tracker then
			tracker = Instance.new("Folder")
			tracker.Name = "RivalsHub_KillerTracker"
			tracker.Parent = character

			-- Closely fitted flat segments create a visually continuous ground ring.
			for i = 1, 40 do
				createTrackerPart(tracker, "Ring" .. i, Vector3.new(0.14, 0.10, 0.72))
			end
			createTrackerPart(tracker, "ArrowShaft", Vector3.new(0.16, 0.16, 5.0))
			createTrackerPart(tracker, "ArrowWingL", Vector3.new(0.16, 0.16, 1.65))
			createTrackerPart(tracker, "ArrowWingR", Vector3.new(0.16, 0.16, 1.65))
		end

		local flatDirection = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
		if head then
			flatDirection = Vector3.new(head.CFrame.LookVector.X, 0, head.CFrame.LookVector.Z)
		end
		if flatDirection.Magnitude < 0.001 then return end
		flatDirection = flatDirection.Unit
		local sideDirection = Vector3.new(-flatDirection.Z, 0, flatDirection.X)

		local rayParams = RaycastParams.new()
		rayParams.FilterType = Enum.RaycastFilterType.Exclude
		rayParams.FilterDescendantsInstances = {character}
		local groundHit = Workspace:Raycast(root.Position, Vector3.new(0, -12, 0), rayParams)
		local groundY = groundHit and groundHit.Position.Y or (root.Position.Y - 3.2)
		local ringCenter = Vector3.new(root.Position.X, groundY + 0.10, root.Position.Z)

		for i = 1, 40 do
			local ringPart = tracker:FindFirstChild("Ring" .. i)
			if ringPart then
				local angle = ((i - 1) / 40) * math.pi * 2
				local radial = Vector3.new(math.cos(angle), 0, math.sin(angle))
				local tangent = Vector3.new(-math.sin(angle), 0, math.cos(angle))
				local position = ringCenter + radial * 4.2
				ringPart.CFrame = CFrame.lookAt(position, position + tangent)
			end
		end

		-- The direction line begins at the killer's head, not at the floor.
		local origin = head and head.Position or (root.Position + Vector3.new(0, 2.2, 0))
		local arrowDirection = flatDirection
		local tip = origin + arrowDirection * 6.2
		local shaft = tracker:FindFirstChild("ArrowShaft")
		local wingL = tracker:FindFirstChild("ArrowWingL")
		local wingR = tracker:FindFirstChild("ArrowWingR")

		if shaft then
			local midpoint = origin + arrowDirection * 2.9
			shaft.CFrame = CFrame.lookAt(midpoint, midpoint + arrowDirection)
		end
		if wingL then
			local wingDirection = (-arrowDirection * math.cos(math.rad(38))) + (sideDirection * math.sin(math.rad(38)))
			local midpoint = tip - arrowDirection * 0.72 + sideDirection * 0.46
			wingL.CFrame = CFrame.lookAt(midpoint, midpoint + wingDirection)
		end
		if wingR then
			local wingDirection = (-arrowDirection * math.cos(math.rad(38))) - (sideDirection * math.sin(math.rad(38)))
			local midpoint = tip - arrowDirection * 0.72 - sideDirection * 0.46
			wingR.CFrame = CFrame.lookAt(midpoint, midpoint + wingDirection)
		end
	end

	local function applyGeneratorMarker(obj)
		local part = getESPPart(obj)
		if not part then return end

		local progress = getGeneratorProgress(obj)
		local complete = progress ~= nil and progress >= 0.999
		local markerColor = complete and Color3.fromRGB(65, 230, 125)
			or Color3.fromRGB(255, 205, 55)

		-- Glow highlight is kept separate from the progress card.
		local glow = obj:FindFirstChild("RivalsHub_Generator_Highlight")
		if not glow then
			glow = Instance.new("Highlight")
			glow.Name = "RivalsHub_Generator_Highlight"
			glow.Adornee = obj
			glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			glow.Parent = obj
		end
		glow.FillColor = markerColor
		glow.OutlineColor = markerColor
		glow.FillTransparency = 0.78
		glow.OutlineTransparency = 0.05

		local marker = obj:FindFirstChild("RivalsHub_Generator_Card")
		if not marker then
			marker = Instance.new("BillboardGui")
			marker.Name = "RivalsHub_Generator_Card"
			marker.Size = UDim2.fromOffset(112, 34)
			marker.StudsOffset = Vector3.new(0, 3, 0)
			marker.AlwaysOnTop = true
			marker.LightInfluence = 0
			marker.MaxDistance = 1200
			marker.Parent = obj

			local panel = Instance.new("Frame")
			panel.Name = "Panel"
			panel.Size = UDim2.fromScale(1, 1)
			panel.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
			panel.BackgroundTransparency = 0.12
			panel.BorderSizePixel = 0
			panel.Parent = marker
			makeRound(panel, 6)

			local outline = Instance.new("UIStroke")
			outline.Name = "Outline"
			outline.Thickness = 1.25
			outline.Parent = panel

			local title = Instance.new("TextLabel")
			title.Name = "Title"
			title.Size = UDim2.new(1, -10, 0, 12)
			title.Position = UDim2.fromOffset(5, 3)
			title.BackgroundTransparency = 1
			title.Text = "GENERATOR"
			title.TextColor3 = Color3.fromRGB(245, 247, 250)
			title.Font = Enum.Font.GothamBold
			title.TextSize = 8
			title.TextXAlignment = Enum.TextXAlignment.Left
			title.Parent = panel

			local percent = Instance.new("TextLabel")
			percent.Name = "Percent"
			percent.Size = UDim2.fromOffset(38, 12)
			percent.Position = UDim2.new(1, -43, 0, 3)
			percent.BackgroundTransparency = 1
			percent.Text = "--%"
			percent.TextColor3 = Color3.fromRGB(255, 205, 55)
			percent.Font = Enum.Font.GothamBold
			percent.TextSize = 8
			percent.TextXAlignment = Enum.TextXAlignment.Right
			percent.Parent = panel

			local barBack = Instance.new("Frame")
			barBack.Name = "BarBack"
			barBack.Size = UDim2.new(1, -10, 0, 6)
			barBack.Position = UDim2.fromOffset(5, 21)
			barBack.BackgroundColor3 = Color3.fromRGB(55, 58, 65)
			barBack.BorderSizePixel = 0
			barBack.Parent = panel
			makeRound(barBack, 4)

			local barFill = Instance.new("Frame")
			barFill.Name = "BarFill"
			barFill.Size = UDim2.fromScale(0, 1)
			barFill.BackgroundColor3 = Color3.fromRGB(255, 205, 55)
			barFill.BorderSizePixel = 0
			barFill.Parent = barBack
			makeRound(barFill, 4)
		end

		marker.Adornee = part
		local panel = marker:FindFirstChild("Panel")
		if not panel then return end
		local outline = panel:FindFirstChild("Outline")
		local percentLabel = panel:FindFirstChild("Percent")
		local barBack = panel:FindFirstChild("BarBack")
		local barFill = barBack and barBack:FindFirstChild("BarFill")

		if outline then outline.Color = markerColor end
		if percentLabel then
			percentLabel.Text = progress ~= nil and (tostring(math.floor(progress * 100 + 0.5)) .. "%") or "--%"
			percentLabel.TextColor3 = markerColor
		end
		if barFill then
			barFill.Size = UDim2.new(progress or 0, 0, 1, 0)
			barFill.BackgroundColor3 = markerColor
		end
	end

	local function clearAllESP(key)
		for _, player in ipairs(Players:GetPlayers()) do
			if player.Character then removeESP(player.Character, key) end
		end
		for _, obj in ipairs(Workspace:GetDescendants()) do
			if obj:IsA("Model") or obj:IsA("BasePart") then removeESP(obj, key) end
		end
	end

	-- Preview card: settings can be checked before turning an ESP type on.
	RHWidgets.PreviewCard = Instance.new("Frame", EspPage)
	RHWidgets.PreviewCard.Name = "ESPPreviewCard"
	RHWidgets.PreviewCard.Size = UDim2.new(1, -6, 0, 78)
	RHWidgets.PreviewCard.BackgroundColor3 = Color3.fromRGB(17, 19, 24)
	RHWidgets.PreviewCard.BorderSizePixel = 0
	RHWidgets.PreviewCard.ZIndex = 4
	makeRound(RHWidgets.PreviewCard, 9)
	RHWidgets.previewScale = Instance.new("UIScale")
	RHWidgets.previewScale.Scale = 0.45
	RHWidgets.previewScale.Parent = RHWidgets.PreviewCard
	RHWidgets.previewStroke = Instance.new("UIStroke", RHWidgets.PreviewCard)
	RHWidgets.previewStroke.Color = getKillerColor()
	RHWidgets.previewStroke.Transparency = 0.15
	RHWidgets.previewAvatar = Instance.new("ImageLabel", RHWidgets.PreviewCard)
	RHWidgets.previewAvatar.Size = UDim2.fromOffset(42, 42)
	RHWidgets.previewAvatar.Position = UDim2.fromOffset(10, 18)
	RHWidgets.previewAvatar.BackgroundColor3 = Config.ContainerActive
	RHWidgets.previewAvatar.Image = getAvatar(LocalPlayer.UserId)
	RHWidgets.previewAvatar.ScaleType = Enum.ScaleType.Crop
	RHWidgets.previewAvatar.ZIndex = 5
	makeRound(RHWidgets.previewAvatar, 21)
	RHWidgets.previewName = Instance.new("TextLabel", RHWidgets.PreviewCard)
	RHWidgets.previewName.Size = UDim2.new(1, -68, 0, 16)
	RHWidgets.previewName.Position = UDim2.fromOffset(62, 12)
	RHWidgets.previewName.BackgroundTransparency = 1
	RHWidgets.previewName.Text = "SamplePlayer"
	RHWidgets.previewName.TextColor3 = Config.TextPrimary
	RHWidgets.previewName.Font = Enum.Font.GothamBold
	RHWidgets.previewName.TextSize = 10
	RHWidgets.previewName.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.previewName.ZIndex = 5
	RHWidgets.previewRole = Instance.new("TextLabel", RHWidgets.PreviewCard)
	RHWidgets.previewRole.Size = UDim2.new(1, -68, 0, 12)
	RHWidgets.previewRole.Position = UDim2.fromOffset(62, 29)
	RHWidgets.previewRole.BackgroundTransparency = 1
	RHWidgets.previewRole.Text = "KILLER  •  24m"
	RHWidgets.previewRole.TextColor3 = getKillerColor()
	RHWidgets.previewRole.Font = Enum.Font.GothamBold
	RHWidgets.previewRole.TextSize = 8
	RHWidgets.previewRole.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.previewRole.ZIndex = 5
	RHWidgets.previewHealthBack = Instance.new("Frame", RHWidgets.PreviewCard)
	RHWidgets.previewHealthBack.Size = UDim2.new(1, -78, 0, 5)
	RHWidgets.previewHealthBack.Position = UDim2.fromOffset(62, 47)
	RHWidgets.previewHealthBack.BackgroundColor3 = Color3.fromRGB(55, 58, 65)
	RHWidgets.previewHealthBack.BorderSizePixel = 0
	RHWidgets.previewHealthBack.ZIndex = 5
	makeRound(RHWidgets.previewHealthBack, 4)
	RHWidgets.previewHealthFill = Instance.new("Frame", RHWidgets.previewHealthBack)
	RHWidgets.previewHealthFill.Size = UDim2.new(0.72, 0, 1, 0)
	RHWidgets.previewHealthFill.BackgroundColor3 = Color3.fromRGB(90, 220, 135)
	RHWidgets.previewHealthFill.BorderSizePixel = 0
	RHWidgets.previewHealthFill.ZIndex = 6
	makeRound(RHWidgets.previewHealthFill, 4)
	RHWidgets.previewHP = Instance.new("TextLabel", RHWidgets.PreviewCard)
	RHWidgets.previewHP.Size = UDim2.new(1, -78, 0, 10)
	RHWidgets.previewHP.Position = UDim2.fromOffset(62, 55)
	RHWidgets.previewHP.BackgroundTransparency = 1
	RHWidgets.previewHP.Text = "HP  72 / 100"
	RHWidgets.previewHP.TextColor3 = Config.TextSecondary
	RHWidgets.previewHP.Font = Enum.Font.GothamMedium
	RHWidgets.previewHP.TextSize = 7.5
	RHWidgets.previewHP.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.previewHP.ZIndex = 5

	local function updatePreview()
		RHWidgets.previewAvatar.Visible = ESPState.ShowProfile
		RHWidgets.previewName.Position = ESPState.ShowProfile and UDim2.fromOffset(62, 12) or UDim2.fromOffset(10, 12)
		RHWidgets.previewName.Size = ESPState.ShowProfile and UDim2.new(1, -68, 0, 16) or UDim2.new(1, -20, 0, 16)
		RHWidgets.previewRole.Position = ESPState.ShowProfile and UDim2.fromOffset(62, 29) or UDim2.fromOffset(10, 29)
		RHWidgets.previewRole.Size = ESPState.ShowProfile and UDim2.new(1, -68, 0, 12) or UDim2.new(1, -20, 0, 12)
		RHWidgets.previewRole.TextColor3 = getKillerColor()
		RHWidgets.previewScale.Scale = ESPState.CardScale
		RHWidgets.PreviewCard.BackgroundTransparency = ESPState.CardTransparency
		RHWidgets.previewHealthBack.Visible = ESPState.ShowHealth
		RHWidgets.previewHP.Visible = ESPState.ShowHealth
		RHWidgets.previewHealthBack.Position = ESPState.ShowProfile and UDim2.fromOffset(62, 47) or UDim2.fromOffset(10, 47)
		RHWidgets.previewHealthBack.Size = ESPState.ShowProfile and UDim2.new(1, -78, 0, 5) or UDim2.new(1, -20, 0, 5)
		RHWidgets.previewHP.Position = ESPState.ShowProfile and UDim2.fromOffset(62, 55) or UDim2.fromOffset(10, 55)
		RHWidgets.previewHP.Size = ESPState.ShowProfile and UDim2.new(1, -78, 0, 10) or UDim2.new(1, -20, 0, 10)
		RHWidgets.previewRole.Text = "KILLER" .. (ESPState.ShowDistance and "  •  24m" or "")
		RHWidgets.previewStroke.Color = getKillerColor()
	end
	updatePreview()

	CreateSectionHeader(EspPage, "Player Card Customization")
	local ESPOptionSetters = {}
	local _, setProfileOption = CreateToggle(EspPage, "Show Profile Picture", false, function(v) ESPState.ShowProfile = v; updatePreview() end)
	local _, setHealthOption = CreateToggle(EspPage, "Show Health Bar & HP", false, function(v) ESPState.ShowHealth = v; updatePreview() end)
	local _, setDistanceOption = CreateToggle(EspPage, "Show Distance", false, function(v) ESPState.ShowDistance = v; updatePreview() end)
	local _, setCardOption = CreateToggle(EspPage, "Show Player Card", false, function(v) ESPState.ShowCard = v; updatePreview() end)
	ESPOptionSetters.ShowProfile = setProfileOption
	ESPOptionSetters.ShowHealth = setHealthOption
	ESPOptionSetters.ShowDistance = setDistanceOption
	ESPOptionSetters.ShowCard = setCardOption

	local previewScaleValue = ESPState.CardScale
	CreateStepper(EspPage, "Player Card Size", "45%", function()
		ESPState.CardScale = math.clamp(ESPState.CardScale - 0.05, 0.30, 0.60)
		previewScaleValue = ESPState.CardScale
		updatePreview()
		return math.floor(ESPState.CardScale * 100 + 0.5) .. "%"
	end, function()
		ESPState.CardScale = math.clamp(ESPState.CardScale + 0.05, 0.30, 0.60)
		previewScaleValue = ESPState.CardScale
		updatePreview()
		return math.floor(ESPState.CardScale * 100 + 0.5) .. "%"
	end)
	CreateStepper(EspPage, "Card Transparency", "12%", function()
		ESPState.CardTransparency = math.clamp(ESPState.CardTransparency - 0.05, 0, 0.70)
		updatePreview()
		return math.floor(ESPState.CardTransparency * 100 + 0.5) .. "%"
	end, function()
		ESPState.CardTransparency = math.clamp(ESPState.CardTransparency + 0.05, 0, 0.70)
		updatePreview()
		return math.floor(ESPState.CardTransparency * 100 + 0.5) .. "%"
	end)

	local colorButton
	colorButton = CreateButton(EspPage, "Killer Color: Red  •  Change", function()
		ESPState.KillerColorIndex = (ESPState.KillerColorIndex % #KillerPalette) + 1
		local selected = KillerPalette[ESPState.KillerColorIndex]
		colorButton.Text = "Killer Color: " .. selected.name .. "  (Click to Change)"
		colorButton.TextColor3 = selected.color
		updatePreview()
	end)
	colorButton.TextColor3 = getKillerColor()
	local playerColorButton
	playerColorButton = CreateButton(EspPage, "Player Color: Mint  •  Change", function()
		ESPState.PlayerColorIndex = (ESPState.PlayerColorIndex % #PlayerPalette) + 1
		local selected = PlayerPalette[ESPState.PlayerColorIndex]
		playerColorButton.Text = "Player Color: " .. selected.name .. "  •  Change"
		playerColorButton.TextColor3 = selected.color
	end)
	playerColorButton.TextColor3 = getPlayerColor()
	CreateSectionHeader(EspPage, "Visual Controls")
	local ESPToggleSetters = {}
	local _, setKillerToggle = CreateToggle(EspPage, "Killer ESP", false, function(v)
		ESPState.Killer = v
		if not v then clearAllESP("Killer") end
	end)
	local _, setKillerTrackerToggle = CreateToggle(EspPage, "Killer Tracker", false, function(v)
		ESPState.KillerTracker = v
		if not v then clearAllESP("KillerTracker") end
	end)
	local _, setPlayerToggle = CreateToggle(EspPage, "Player ESP", false, function(v)
		ESPState.Player = v
		if not v then clearAllESP("Player") end
	end)
	local _, setGeneratorToggle = CreateToggle(EspPage, "Generator Glow ESP", false, function(v)
		ESPState.Generator = v
		if not v then clearAllESP("Generator") end
	end)
	local _, setPalletToggle = CreateToggle(EspPage, "Pallet ESP", false, function(v)
		ESPState.Pallet = v
		if not v then clearAllESP("Pallet") end
	end)

	local palletColorButton
	palletColorButton = CreateButton(EspPage, "Pallet Color: Purple  •  Change", function()
		ESPState.PalletColorIndex = (ESPState.PalletColorIndex % #PalletPalette) + 1
		local selected = PalletPalette[ESPState.PalletColorIndex]
		palletColorButton.Text = "Pallet Color: " .. selected.name .. "  •  Change"
		palletColorButton.TextColor3 = selected.color
		for _, obj in ipairs(ESPState.PalletObjects or {}) do
			if obj and obj.Parent then
				local highlight = obj:FindFirstChild("RivalsHub_Pallet_Highlight")
				if highlight and highlight:IsA("Highlight") then
					highlight.FillColor = selected.color
					highlight.OutlineColor = selected.color:Lerp(Color3.new(1, 1, 1), 0.55)
				end
			end
		end
	end)
	palletColorButton.TextColor3 = PalletPalette[ESPState.PalletColorIndex].color
	ESPToggleSetters.Killer = setKillerToggle
	ESPToggleSetters.Player = setPlayerToggle
	ESPToggleSetters.Generator = setGeneratorToggle

	task.spawn(function()
		while MainGui.Parent do
			if ESPState.Generator then
				table.clear(trackedGenerators)
				local seenGenerators = {}
				for _, obj in ipairs(Workspace:GetDescendants()) do
					local generatorRoot = getGeneratorRoot(obj)
					if generatorRoot and not seenGenerators[generatorRoot] then
						seenGenerators[generatorRoot] = true
						table.insert(trackedGenerators, generatorRoot)
					end
				end
			end
			task.wait(5)
		end
	end)

	local lastWorldESPUpdate = 0
	local espConnection = RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if not (ESPState.Killer or ESPState.KillerTracker or ESPState.Player or ESPState.Generator or ESPState.Pallet) then return end

		-- Player cards, role data and health bars update every Heartbeat.
		-- This keeps player information responsive without delaying it with world scans.
		local myRoot = getLocalRoot()
		for _, player in ipairs(Players:GetPlayers()) do
			if player ~= LocalPlayer and player.Character and player.Character.Parent then
				local character = player.Character
				local root = getESPPart(character)
				local killer = isKillerPlayer(player)
				local distance = nil
				if myRoot and root then distance = math.floor((myRoot.Position - root.Position).Magnitude) end
				if killer then
					removeESP(character, "Player")
					if ESPState.Killer then
						applyHighlight(character, "Killer", getKillerColor())
						applyPlayerCard(player, character, "Killer", getKillerColor(), distance)
					else
						removeESP(character, "Killer")
					end
					if ESPState.KillerTracker then
						applyKillerTracker(character)
					else
						removeESP(character, "KillerTracker")
					end
				else
					removeESP(character, "Killer")
					removeESP(character, "KillerTracker")
					if ESPState.Player then
						applyHighlight(character, "Player", getPlayerColor())
						applyPlayerCard(player, character, "Player", getPlayerColor(), distance)
					else
						removeESP(character, "Player")
					end
				end
			end
		end

		-- World markers are deliberately refreshed at 0.5-second intervals.
		if now - lastWorldESPUpdate < 0.5 then return end
		lastWorldESPUpdate = now

		if ESPState.Generator then
			for _, obj in ipairs(trackedGenerators) do
				if obj and obj.Parent then applyGeneratorMarker(obj) end
			end
		end

		-- Full pallet discovery remains at 5 seconds to avoid expensive Workspace scans.
		if ESPState.Pallet and now - (ESPState.LastPalletScan or 0) >= 5 then
			ESPState.LastPalletScan = now
			local previous = ESPState.PalletObjects or {}
			local found = {}
			for _, obj in ipairs(Workspace:GetDescendants()) do
				if string.find(string.lower(obj.Name), "pallet", 1, true) and isPalletAvailable(obj) then
					found[obj] = true
					applyHighlight(obj, "Pallet", PalletPalette[ESPState.PalletColorIndex].color)
				end
			end
			for _, oldObj in ipairs(previous) do
				if oldObj and oldObj.Parent and not found[oldObj] then
					removeESP(oldObj, "Pallet")
				end
			end
			ESPState.PalletObjects = {}
			for obj in pairs(found) do table.insert(ESPState.PalletObjects, obj) end
		end
	end)

	local function cleanupMainFeatures()
		if MainState.Noclip then setNoclip(false) end
		if MainState.LegitSpeed then setLegitSpeed(false) end
		if MainState.StaminaConnection then MainState.StaminaConnection:Disconnect(); MainState.StaminaConnection = nil end
		if espConnection then espConnection:Disconnect() end
		clearAllESP("Killer")
		clearAllESP("Player")
		clearAllESP("Generator")
		clearAllESP("Pallet")
	end


	-- CAMERA: local third-person framing controls (no gameplay automation)
	CreateSectionHeader(CameraPage, "Custom Camera")
	local CameraState = {
		Enabled = false, OffsetX = 0, OffsetY = 2, OffsetZ = 0,
		Zoom = 12, FOV = 70, Aspect43 = false, Original = nil,
		BarsGui = nil
	}
	local function getCameraHumanoid()
		local character = LocalPlayer.Character
		return character and character:FindFirstChildOfClass("Humanoid")
	end
	local function applyCameraSettings()
		local humanoid = getCameraHumanoid()
		local camera = Workspace.CurrentCamera
		if humanoid then
			humanoid.CameraOffset = Vector3.new(CameraState.OffsetX, CameraState.OffsetY, CameraState.OffsetZ)
		end
		if camera then
			camera.FieldOfView = CameraState.FOV
		end
		LocalPlayer.CameraMode = Enum.CameraMode.Classic
		LocalPlayer.CameraMinZoomDistance = math.max(0.5, CameraState.Zoom)
		LocalPlayer.CameraMaxZoomDistance = math.max(0.5, CameraState.Zoom)
	end
	local function setAspect43(enabled)
		CameraState.Aspect43 = enabled
		if CameraState.BarsGui then CameraState.BarsGui:Destroy(); CameraState.BarsGui = nil end
		if not enabled then return end
		local bars = Instance.new("ScreenGui")
		bars.Name = "RivalsHub_Camera43Bars"
		bars.IgnoreGuiInset = true
		bars.ResetOnSpawn = false
		bars.DisplayOrder = 90
		bars.Parent = PlayerGui
		local top = Instance.new("Frame", bars)
		top.Name = "TopBar"; top.BorderSizePixel = 0; top.BackgroundColor3 = Color3.new(0,0,0)
		top.Size = UDim2.new(1,0,0,0); top.Position = UDim2.new(0,0,0,0)
		local bottom = Instance.new("Frame", bars)
		bottom.Name = "BottomBar"; bottom.BorderSizePixel = 0; bottom.BackgroundColor3 = Color3.new(0,0,0)
		bottom.Size = UDim2.new(1,0,0,0); bottom.AnchorPoint = Vector2.new(0,1); bottom.Position = UDim2.new(0,0,1,0)
		local function updateBars()
			local camera = Workspace.CurrentCamera
			if not camera or not bars.Parent then return end
			local v = camera.ViewportSize
			local targetHeight = math.max(0, math.floor((v.Y - v.X * 3/4) / 2))
			local h = math.min(targetHeight, math.floor(v.Y * 0.25))
			top.Size = UDim2.new(1,0,0,h)
			bottom.Size = UDim2.new(1,0,0,h)
		end
		updateBars()
		Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(updateBars)
		if Workspace.CurrentCamera then Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateBars) end
		CameraState.BarsGui = bars
	end
	local _, setCustomCamera = CreateToggle(CameraPage, "Enable Custom 3rd-Person Camera", false, function(enabled)
		CameraState.Enabled = enabled
		if enabled then
			applyCameraSettings()
		else
			local humanoid = getCameraHumanoid()
			if humanoid then humanoid.CameraOffset = Vector3.zero end
			LocalPlayer.CameraMinZoomDistance = 0.5
			LocalPlayer.CameraMaxZoomDistance = 128
		end
	end)
	CreateSectionHeader(CameraPage, "Camera Position")
	CreateStepper(CameraPage, "X Offset", "0", function() CameraState.OffsetX = math.clamp(CameraState.OffsetX-0.5,-8,8); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetX) end, function() CameraState.OffsetX = math.clamp(CameraState.OffsetX+0.5,-8,8); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetX) end)
	CreateStepper(CameraPage, "Y Offset", "2", function() CameraState.OffsetY = math.clamp(CameraState.OffsetY-0.5,-4,10); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetY) end, function() CameraState.OffsetY = math.clamp(CameraState.OffsetY+0.5,-4,10); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetY) end)
	CreateStepper(CameraPage, "Z Offset", "0", function() CameraState.OffsetZ = math.clamp(CameraState.OffsetZ-0.5,-10,10); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetZ) end, function() CameraState.OffsetZ = math.clamp(CameraState.OffsetZ+0.5,-10,10); if CameraState.Enabled then applyCameraSettings() end; return string.format("%.1f",CameraState.OffsetZ) end)
	CreateStepper(CameraPage, "Camera Distance", "12", function() CameraState.Zoom = math.clamp(CameraState.Zoom-1,4,30); if CameraState.Enabled then applyCameraSettings() end; return tostring(CameraState.Zoom) end, function() CameraState.Zoom = math.clamp(CameraState.Zoom+1,4,30); if CameraState.Enabled then applyCameraSettings() end; return tostring(CameraState.Zoom) end)
	CreateStepper(CameraPage, "Field of View", "70°", function() CameraState.FOV = math.clamp(CameraState.FOV-2,50,100); if CameraState.Enabled then applyCameraSettings() else if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView=CameraState.FOV end end; return tostring(CameraState.FOV).."°" end, function() CameraState.FOV = math.clamp(CameraState.FOV+2,50,100); if CameraState.Enabled then applyCameraSettings() else if Workspace.CurrentCamera then Workspace.CurrentCamera.FieldOfView=CameraState.FOV end end; return tostring(CameraState.FOV).."°" end)
	CreateSectionHeader(CameraPage, "Aspect & Collision")
	CreateToggle(CameraPage, "4:3 Cinematic Letterbox", false, setAspect43)
	local cameraInfo = Instance.new("TextLabel", CameraPage)
	cameraInfo.Size = UDim2.new(1,-6,0,38); cameraInfo.BackgroundTransparency = 1
	cameraInfo.Text = "Wall collision is retained through Roblox's default third-person camera. 4:3 mode adds cinematic bars; it does not change the device's actual render resolution."
	cameraInfo.TextColor3 = Config.TextSecondary; cameraInfo.Font = Enum.Font.Gotham; cameraInfo.TextSize = 8.5
	cameraInfo.TextWrapped = true; cameraInfo.TextXAlignment = Enum.TextXAlignment.Left; cameraInfo.ZIndex = 4
	LocalPlayer.CharacterAdded:Connect(function() task.wait(0.25); if CameraState.Enabled then applyCameraSettings() end end)
	MainGui.Destroying:Connect(function()
		local humanoid = getCameraHumanoid()
		if humanoid then humanoid.CameraOffset = Vector3.zero end
		if CameraState.BarsGui then CameraState.BarsGui:Destroy() end
		LocalPlayer.CameraMinZoomDistance = 0.5; LocalPlayer.CameraMaxZoomDistance = 128
	end)

	-- SETTINGS & CONFIGURATION
	local HttpService = game:GetService("HttpService")
	local ConfigFolder = "RivalsHub/Configs"
	local PreferencesFile = "RivalsHub/Preferences.json"
	local uiScaleValue = 1
	local autoExecutePreference = false

	local function ensureConfigFolder()
		if type(isfolder) == "function" and type(makefolder) == "function" then
			pcall(function()
				if not isfolder("RivalsHub") then makefolder("RivalsHub") end
				if not isfolder(ConfigFolder) then makefolder(ConfigFolder) end
			end)
		end
	end

	local function setStatus(parent, message, isError)
		local status = parent:FindFirstChild("RivalsHubStatus")
		if not status then
			status = Instance.new("TextLabel")
			status.Name = "RivalsHubStatus"
			status.LayoutOrder = 999
			status.Size = UDim2.new(1, -8, 0, 24)
			status.BackgroundTransparency = 1
			status.TextXAlignment = Enum.TextXAlignment.Left
			status.Font = Enum.Font.GothamMedium
			status.TextSize = 9
			status.Parent = parent
		end
		status.Text = message
		status.TextColor3 = isError and Color3.fromRGB(255, 105, 110) or Color3.fromRGB(125, 220, 155)
	end

	CreateSectionHeader(SettingsPage, "Interface & Scaling")
	CreateStepper(SettingsPage, "UI Scale", "100%", function()
		uiScaleValue = math.clamp(uiScaleValue - 0.05, 0.75, 1.25)
		MainScale.Scale = uiScaleValue
		return math.floor(uiScaleValue * 100) .. "%"
	end, function()
		uiScaleValue = math.clamp(uiScaleValue + 0.05, 0.75, 1.25)
		MainScale.Scale = uiScaleValue
		return math.floor(uiScaleValue * 100) .. "%"
	end)
	CreateButton(SettingsPage, "Reset UI Scale", function()
		uiScaleValue = 1
		MainScale.Scale = 1
	end)

	CreateSectionHeader(SettingsPage, "Display")
	local compactMode = false
	local reducedMotion = false
	local _, setCompactToggle = CreateToggle(SettingsPage, "Compact Sidebar", false, function(enabled)
		compactMode = enabled
		Sidebar.Size = enabled and UDim2.new(0, 128, 0, 250) or UDim2.new(0, 150, 0, 250)
		PagesContainer.Position = enabled and UDim2.new(0, 152, 0, 46) or UDim2.new(0, 174, 0, 46)
		PagesContainer.Size = enabled and UDim2.new(1, -162, 1, -56) or UDim2.new(1, -184, 1, -56)
	end)
	local _, setReducedMotionToggle = CreateToggle(SettingsPage, "Reduced UI Motion", false, function(enabled)
		reducedMotion = enabled
		MotionReduced = enabled
	end)

	CreateSectionHeader(SettingsPage, "Startup")
	local _, setAutoExecuteToggle = CreateToggle(SettingsPage, "Auto Execute Preference", false, function(enabled)
		autoExecutePreference = enabled
		if type(writefile) == "function" then
			pcall(function()
				ensureConfigFolder()
				writefile(PreferencesFile, HttpService:JSONEncode({AutoExecute = enabled}))
			end)
		end
	end)
	local autoInfo = Instance.new("TextLabel", SettingsPage)
	autoInfo.Size = UDim2.new(1, -8, 0, 38)
	autoInfo.BackgroundTransparency = 1
	autoInfo.Text = "Auto-start requires your executor's AutoExec folder and a hosted script URL. This toggle stores your preference only; it cannot install a loader without that URL."
	autoInfo.TextColor3 = Config.TextSecondary
	autoInfo.Font = Enum.Font.Gotham
	autoInfo.TextSize = 8.5
	autoInfo.TextWrapped = true
	autoInfo.TextXAlignment = Enum.TextXAlignment.Left
	autoInfo.ZIndex = 4

	-- Restore saved startup preference when the executor file APIs are available.
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function()
			if isfile(PreferencesFile) then
				local pref = HttpService:JSONDecode(readfile(PreferencesFile))
				autoExecutePreference = pref.AutoExecute == true
				setAutoExecuteToggle(autoExecutePreference, true)
			end
		end)
	end

	CreateSectionHeader(ConfigPage, "CONFIGURATION")
	local configIntro = Instance.new("TextLabel", ConfigPage)
	configIntro.Size = UDim2.new(1, -8, 0, 32)
	configIntro.BackgroundTransparency = 1
	configIntro.Text = "Three quick slots. Save, load or clear your visual setup with one tap."
	configIntro.TextColor3 = Config.TextSecondary
	configIntro.Font = Enum.Font.GothamMedium
	configIntro.TextSize = 9
	configIntro.TextWrapped = true
	configIntro.TextXAlignment = Enum.TextXAlignment.Left
	configIntro.ZIndex = 4

	local function buildConfigData()
		return {
			Version = Config.Version,
			Main = {
				InfiniteStamina = MainState.InfiniteStamina,
				Noclip = MainState.Noclip,
				LegitSpeed = MainState.LegitSpeed
			},
			ESP = {
				Killer = ESPState.Killer,
				KillerTracker = ESPState.KillerTracker,
				Player = ESPState.Player,
				Generator = ESPState.Generator,
				Pallet = ESPState.Pallet,
				ShowProfile = ESPState.ShowProfile,
				ShowHealth = ESPState.ShowHealth,
				ShowDistance = ESPState.ShowDistance,
				ShowCard = ESPState.ShowCard,
				KillerColorIndex = ESPState.KillerColorIndex,
				PlayerColorIndex = ESPState.PlayerColorIndex,
				CardScale = ESPState.CardScale,
				CardTransparency = ESPState.CardTransparency
			},
			UI = {Scale = uiScaleValue, CompactMode = compactMode, ReducedMotion = reducedMotion}
		}
	end

	local function configFile(slot)
		return ConfigFolder .. "/Slot" .. tostring(slot) .. ".json"
	end

	local slotTitles = {}
	local function refreshConfigSlotTitle(slot)
		local title = slotTitles[slot]
		if not title then return end
		local saved = false
		if type(isfile) == "function" then
			local ok, result = pcall(function() return isfile(configFile(slot)) end)
			saved = ok and result == true
		end
		title.Text = string.format("PRESET 0%d  •  %s", slot, saved and "SAVED" or "EMPTY")
		title.TextColor3 = saved and Color3.fromRGB(145, 220, 175) or Config.TextSecondary
	end

	local function loadConfigSlot(slot)
		if type(isfile) ~= "function" or type(readfile) ~= "function" then
			setStatus(ConfigPage, "Executor file API is unavailable.", true)
			return
		end
		local ok, data = pcall(function()
			return HttpService:JSONDecode(readfile(configFile(slot)))
		end)
		if not ok or type(data) ~= "table" then
			setStatus(ConfigPage, "Slot " .. slot .. " is empty or invalid.", true)
			return
		end
		if data.Main then
			if data.Main.InfiniteStamina ~= nil then MainToggleSetters.InfiniteStamina(data.Main.InfiniteStamina, false) end
			if data.Main.Noclip ~= nil then MainToggleSetters.Noclip(data.Main.Noclip, false) end
			if data.Main.LegitSpeed ~= nil then MainToggleSetters.LegitSpeed(data.Main.LegitSpeed, false) end
		end
		if data.ESP then
			local e = data.ESP
			if e.Killer ~= nil then ESPToggleSetters.Killer(e.Killer, false) end
			if e.KillerTracker ~= nil then setKillerTrackerToggle(e.KillerTracker) end
			if e.Player ~= nil then ESPToggleSetters.Player(e.Player, false) end
			if e.Generator ~= nil then ESPToggleSetters.Generator(e.Generator, false) end
			if e.Pallet ~= nil then setPalletToggle(e.Pallet, false) end
			if e.ShowProfile ~= nil then ESPOptionSetters.ShowProfile(e.ShowProfile, false) end
			if e.ShowHealth ~= nil then ESPOptionSetters.ShowHealth(e.ShowHealth, false) end
			if e.ShowDistance ~= nil then ESPOptionSetters.ShowDistance(e.ShowDistance, false) end
			if e.ShowCard ~= nil then ESPOptionSetters.ShowCard(e.ShowCard, false) end
			if e.KillerColorIndex then ESPState.KillerColorIndex = math.clamp(tonumber(e.KillerColorIndex) or 1, 1, #KillerPalette) end
			if e.PlayerColorIndex then ESPState.PlayerColorIndex = math.clamp(tonumber(e.PlayerColorIndex) or 1, 1, #PlayerPalette) end
			if e.CardScale then ESPState.CardScale = math.clamp(tonumber(e.CardScale) or 0.45, 0.30, 0.60) end
			if e.CardTransparency ~= nil then ESPState.CardTransparency = math.clamp(tonumber(e.CardTransparency) or 0.12, 0, 0.70) end
			updatePreview()
			colorButton.Text = "Killer Color: " .. KillerPalette[ESPState.KillerColorIndex].name .. "  •  Change"
			colorButton.TextColor3 = getKillerColor()
			playerColorButton.Text = "Player Color: " .. PlayerPalette[ESPState.PlayerColorIndex].name .. "  •  Change"
			playerColorButton.TextColor3 = getPlayerColor()
		end
		if data.UI and tonumber(data.UI.Scale) then
			uiScaleValue = math.clamp(tonumber(data.UI.Scale), 0.75, 1.25)
			MainScale.Scale = uiScaleValue
		end
		if data.UI and data.UI.CompactMode ~= nil then
			compactMode = data.UI.CompactMode == true
			Sidebar.Size = compactMode and UDim2.new(0, 128, 0, 250) or UDim2.new(0, 150, 0, 250)
			PagesContainer.Position = compactMode and UDim2.new(0, 152, 0, 46) or UDim2.new(0, 174, 0, 46)
			PagesContainer.Size = compactMode and UDim2.new(1, -162, 1, -56) or UDim2.new(1, -184, 1, -56)
			setCompactToggle(compactMode, true)
		end
		if data.UI and data.UI.ReducedMotion ~= nil then
			reducedMotion = data.UI.ReducedMotion == true
			MotionReduced = reducedMotion
			setReducedMotionToggle(reducedMotion, true)
		end
		setStatus(ConfigPage, "Loaded configuration slot " .. slot .. ".", false)
		refreshConfigSlotTitle(slot)
	end

	for slot = 1, 3 do
		local slotCard = Instance.new("Frame", ConfigPage)
		slotCard.Name = "ConfigSlot" .. slot
		slotCard.Size = UDim2.new(1, -8, 0, 86)
		slotCard.BackgroundColor3 = Config.ContainerColor
		slotCard.BackgroundTransparency = 0.08
		slotCard.BorderSizePixel = 0
		slotCard.ZIndex = 4
		Instance.new("UICorner", slotCard).CornerRadius = UDim.new(0, 8)
		local slotStroke = Instance.new("UIStroke", slotCard)
		slotStroke.Thickness = 1
		slotStroke.Transparency = 0.72
		slotStroke.Color = Config.ContainerActive

		local slotTitle = Instance.new("TextLabel", slotCard)
		slotTitle.Size = UDim2.new(1, -14, 0, 22)
		slotTitle.Position = UDim2.fromOffset(8, 3)
		slotTitle.BackgroundTransparency = 1
		slotTitle.Text = "PRESET 0" .. slot .. "  •  EMPTY"
		slotTitle.TextColor3 = Config.TextSecondary
		slotTitles[slot] = slotTitle
		slotTitle.Font = Enum.Font.GothamBold
		slotTitle.TextSize = 10
		slotTitle.TextXAlignment = Enum.TextXAlignment.Left
		slotTitle.ZIndex = 5

		local function slotAction(label, x, callback)
			local button = Instance.new("TextButton", slotCard)
			button.Size = UDim2.new(0.31, 0, 0, 30)
			button.Position = UDim2.new(x, 0, 0, 43)
			button.BackgroundColor3 = Config.SidebarColor
			button.BorderSizePixel = 0
			button.Text = label
			button.TextColor3 = Config.TextPrimary
			button.Font = Enum.Font.GothamBold
			button.TextSize = 9
			button.AutoButtonColor = true
			button.ZIndex = 5
			Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
			button.MouseButton1Click:Connect(callback)
		end

		slotAction("SAVE", 0.02, function()
			if type(writefile) ~= "function" then
				setStatus(ConfigPage, "Executor file API is unavailable.", true)
				return
			end
			local ok = pcall(function()
				ensureConfigFolder()
				writefile(configFile(slot), HttpService:JSONEncode(buildConfigData()))
			end)
			setStatus(ConfigPage, ok and ("Saved to slot " .. slot .. ".") or "Could not save this slot.", not ok)
			refreshConfigSlotTitle(slot)
		end)
		slotAction("LOAD", 0.345, function()
			loadConfigSlot(slot)
		end)
		slotAction("CLEAR", 0.67, function()
			if type(isfile) ~= "function" or type(delfile) ~= "function" then
				setStatus(ConfigPage, "Executor file API is unavailable.", true)
				return
			end
			local ok = pcall(function()
				if isfile(configFile(slot)) then delfile(configFile(slot)) else error("empty") end
			end)
			setStatus(ConfigPage, ok and ("Cleared slot " .. slot .. ".") or ("Slot " .. slot .. " is already empty."), not ok)
			refreshConfigSlotTitle(slot)
		end)
		refreshConfigSlotTitle(slot)
	end

	local BottomRightToast = Instance.new("Frame", MainGui)
	BottomRightToast.Name = "BottomRightLoaderToast"
	BottomRightToast.Size = UDim2.fromOffset(268, 74)
	BottomRightToast.Position = UDim2.new(1, 290, 1, -18)
	BottomRightToast.AnchorPoint = Vector2.new(1, 1)
	BottomRightToast.BackgroundColor3 = Config.BgColor
	BottomRightToast.BackgroundTransparency = 1
	BottomRightToast.BorderSizePixel = 0
	BottomRightToast.ZIndex = 120
	Instance.new("UICorner", BottomRightToast).CornerRadius = UDim.new(0, 10)

	local toastScale = Instance.new("UIScale", BottomRightToast)
	toastScale.Scale = 0.88

	local toastStroke = Instance.new("UIStroke", BottomRightToast)
	toastStroke.Thickness = 1.6
	toastStroke.Transparency = 1
	ApplyRedWhiteGradient(toastStroke, 55)

	local ToastRBox = Instance.new("Frame", BottomRightToast)
	ToastRBox.Size = UDim2.fromOffset(42, 42)
	ToastRBox.Position = UDim2.fromOffset(11, 14)
	ToastRBox.BackgroundColor3 = Config.ContainerColor
	ToastRBox.BackgroundTransparency = 1
	ToastRBox.BorderSizePixel = 0
	ToastRBox.ZIndex = 121
	Instance.new("UICorner", ToastRBox).CornerRadius = UDim.new(0, 9)

	local toastRStroke = Instance.new("UIStroke", ToastRBox)
	toastRStroke.Thickness = 1.5
	toastRStroke.Transparency = 1
	ApplyRedWhiteGradient(toastRStroke, 150)

	local ToastRLetter = Instance.new("TextLabel", ToastRBox)
	ToastRLetter.Size = UDim2.fromScale(1, 1)
	ToastRLetter.BackgroundTransparency = 1
	ToastRLetter.Text = "R"
	ToastRLetter.TextColor3 = Config.TextPrimary
	ToastRLetter.TextTransparency = 1
	ToastRLetter.Font = Enum.Font.GothamBlack
	ToastRLetter.TextSize = 21
	ToastRLetter.ZIndex = 122
	ApplyRedWhiteGradient(ToastRLetter, 80)

	local ToastTitle = Instance.new("TextLabel", BottomRightToast)
	ToastTitle.Size = UDim2.new(1, -68, 0, 18)
	ToastTitle.Position = UDim2.fromOffset(61, 12)
	ToastTitle.BackgroundTransparency = 1
	ToastTitle.Text = "Rivals Hub • v" .. Config.Version
	ToastTitle.TextColor3 = Config.TextPrimary
	ToastTitle.TextTransparency = 1
	ToastTitle.Font = Enum.Font.GothamBold
	ToastTitle.TextSize = 11.5
	ToastTitle.TextXAlignment = Enum.TextXAlignment.Left
	ToastTitle.ZIndex = 122
	ApplyRedWhiteGradient(ToastTitle, 60)

	local ToastSub = Instance.new("TextLabel", BottomRightToast)
	ToastSub.Size = UDim2.new(1, -68, 0, 18)
	ToastSub.Position = UDim2.fromOffset(61, 32)
	ToastSub.BackgroundTransparency = 1
	ToastSub.Text = "Verifying game and place data..."
	ToastSub.TextColor3 = Config.TextSecondary
	ToastSub.TextTransparency = 1
	ToastSub.Font = Enum.Font.GothamMedium
	ToastSub.TextSize = 9
	ToastSub.TextXAlignment = Enum.TextXAlignment.Left
	ToastSub.TextTruncate = Enum.TextTruncate.AtEnd
	ToastSub.ZIndex = 122

	local ToastStageLbl = Instance.new("TextLabel", BottomRightToast)
	ToastStageLbl.Size = UDim2.new(1, -68, 0, 12)
	ToastStageLbl.Position = UDim2.fromOffset(61, 48)
	ToastStageLbl.BackgroundTransparency = 1
	ToastStageLbl.Text = "STAGE 1/4"
	ToastStageLbl.TextColor3 = Config.RedGlow
	ToastStageLbl.TextTransparency = 1
	ToastStageLbl.Font = Enum.Font.GothamBold
	ToastStageLbl.TextSize = 7.5
	ToastStageLbl.TextXAlignment = Enum.TextXAlignment.Left
	ToastStageLbl.ZIndex = 122

	local ToastProgressTrack = Instance.new("Frame", BottomRightToast)
	ToastProgressTrack.Size = UDim2.new(1, -18, 0, 4)
	ToastProgressTrack.Position = UDim2.new(0, 9, 1, -8)
	ToastProgressTrack.BackgroundColor3 = Config.SidebarColor
	ToastProgressTrack.BackgroundTransparency = 1
	ToastProgressTrack.BorderSizePixel = 0
	ToastProgressTrack.ZIndex = 121
	Instance.new("UICorner", ToastProgressTrack).CornerRadius = UDim.new(1, 0)

	local ToastProgressFill = Instance.new("Frame", ToastProgressTrack)
	ToastProgressFill.Size = UDim2.new(0.08, 0, 1, 0)
	ToastProgressFill.BackgroundColor3 = Config.RedGlow
	ToastProgressFill.BackgroundTransparency = 1
	ToastProgressFill.BorderSizePixel = 0
	ToastProgressFill.ZIndex = 122
	Instance.new("UICorner", ToastProgressFill).CornerRadius = UDim.new(1, 0)
	ApplyRedWhiteGradient(ToastProgressFill, 90)
	local BannerCard = Instance.new("Frame", DashboardPage)
	BannerCard.Size = UDim2.new(1, -6, 0, 56)
	BannerCard.BackgroundColor3 = Config.ContainerColor
	BannerCard.BackgroundTransparency = 0.12
	BannerCard.ZIndex = 4
	Instance.new("UICorner", BannerCard).CornerRadius = UDim.new(0, 8)
	local bStroke = Instance.new("UIStroke", BannerCard)
	bStroke.Thickness = 1.1
	bStroke.Transparency = 0.62
	ApplyRedWhiteGradient(bStroke, 60)

	local AvatarImg = Instance.new("ImageLabel", BannerCard)
	AvatarImg.Size = UDim2.fromOffset(40, 40)
	AvatarImg.Position = UDim2.fromOffset(8, 8)
	AvatarImg.BackgroundColor3 = Config.SidebarColor
	AvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
	AvatarImg.ZIndex = 5
	Instance.new("UICorner", AvatarImg).CornerRadius = UDim.new(1, 0)

	local PlayerTitle = Instance.new("TextLabel", BannerCard)
	PlayerTitle.Size = UDim2.new(1, -138, 0, 17)
	PlayerTitle.Position = UDim2.fromOffset(55, 9)
	PlayerTitle.BackgroundTransparency = 1
	PlayerTitle.Text = LocalPlayer.DisplayName .. " (@" .. LocalPlayer.Name .. ")"
	PlayerTitle.TextColor3 = Config.TextPrimary
	PlayerTitle.Font = Enum.Font.GothamBold
	PlayerTitle.TextSize = 11
	PlayerTitle.TextXAlignment = Enum.TextXAlignment.Left
	PlayerTitle.TextTruncate = Enum.TextTruncate.AtEnd
	PlayerTitle.ZIndex = 5

	local MatchInfoLbl = Instance.new("TextLabel", BannerCard)
	MatchInfoLbl.Size = UDim2.new(1, -138, 0, 15)
	MatchInfoLbl.Position = UDim2.fromOffset(55, 29)
	MatchInfoLbl.BackgroundTransparency = 1
	MatchInfoLbl.Text = "Match / Team: " .. (LocalPlayer.Team and LocalPlayer.Team.Name or "Lobby / None")
	MatchInfoLbl.TextColor3 = Config.TextSecondary
	MatchInfoLbl.Font = Enum.Font.GothamMedium
	MatchInfoLbl.TextSize = 9
	MatchInfoLbl.TextXAlignment = Enum.TextXAlignment.Left
	MatchInfoLbl.TextTruncate = Enum.TextTruncate.AtEnd
	MatchInfoLbl.ZIndex = 5

	local RejoinBtn = Instance.new("TextButton", BannerCard)
	RejoinBtn.Size = UDim2.fromOffset(68, 22)
	RejoinBtn.Position = UDim2.new(1, -76, 0, 7)
	RejoinBtn.BackgroundColor3 = Config.ContainerActive
	RejoinBtn.Text = "Rejoin"
	RejoinBtn.TextColor3 = Config.TextPrimary
	RejoinBtn.Font = Enum.Font.GothamBold
	RejoinBtn.TextSize = 9.5
	RejoinBtn.ZIndex = 5
	Instance.new("UICorner", RejoinBtn).CornerRadius = UDim.new(0, 6)
	ApplyRedWhiteGradient(RejoinBtn, 65)
	RejoinBtn.MouseButton1Click:Connect(function()
		RejoinBtn.Text = "Joining..."
		pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
	end)

	local CopyJobBtn = Instance.new("TextButton", BannerCard)
	CopyJobBtn.Size = UDim2.fromOffset(68, 18)
	CopyJobBtn.Position = UDim2.new(1, -76, 0, 31)
	CopyJobBtn.BackgroundColor3 = Config.SidebarColor
	CopyJobBtn.Text = "Copy JobId"
	CopyJobBtn.TextColor3 = Config.TextSecondary
	CopyJobBtn.Font = Enum.Font.GothamBold
	CopyJobBtn.TextSize = 8
	CopyJobBtn.ZIndex = 5
	Instance.new("UICorner", CopyJobBtn).CornerRadius = UDim.new(0, 5)
	CopyJobBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(function() setclipboard(tostring(game.JobId)) end)
			CopyJobBtn.Text = "Copied"
			task.delay(1.2, function()
				if CopyJobBtn and CopyJobBtn.Parent then CopyJobBtn.Text = "Copy JobId" end
			end)
		end
	end)

	RHWidgets.VersionCard = Instance.new("Frame", DashboardPage)
	RHWidgets.VersionCard.Name = "ScriptVersionCard"
	RHWidgets.VersionCard.Size = UDim2.new(1, -6, 0, 62)
	RHWidgets.VersionCard.BackgroundColor3 = Config.ContainerColor
	RHWidgets.VersionCard.BackgroundTransparency = 0.12
	RHWidgets.VersionCard.ZIndex = 4
	Instance.new("UICorner", RHWidgets.VersionCard).CornerRadius = UDim.new(0, 8)
	RHWidgets.verStroke = Instance.new("UIStroke", RHWidgets.VersionCard)
	RHWidgets.verStroke.Thickness = 1.1
	RHWidgets.verStroke.Transparency = 0.62
	ApplyRedWhiteGradient(RHWidgets.verStroke, 60)

	RHWidgets.verBadge = Instance.new("TextLabel", RHWidgets.VersionCard)
	RHWidgets.verBadge.Size = UDim2.fromOffset(62, 24)
	RHWidgets.verBadge.Position = UDim2.fromOffset(9, 19)
	RHWidgets.verBadge.BackgroundColor3 = Config.ContainerActive
	RHWidgets.verBadge.Text = "v" .. Config.Version
	RHWidgets.verBadge.TextColor3 = Config.TextPrimary
	RHWidgets.verBadge.Font = Enum.Font.GothamBlack
	RHWidgets.verBadge.TextSize = 12
	RHWidgets.verBadge.ZIndex = 5
	Instance.new("UICorner", RHWidgets.verBadge).CornerRadius = UDim.new(0, 6)
	ApplyRedWhiteGradient(RHWidgets.verBadge, 70)

	RHWidgets.verHeader = Instance.new("TextLabel", RHWidgets.VersionCard)
	RHWidgets.verHeader.Size = UDim2.new(1, -86, 0, 16)
	RHWidgets.verHeader.Position = UDim2.fromOffset(78, 8)
	RHWidgets.verHeader.BackgroundTransparency = 1
	RHWidgets.verHeader.Text = "SCRIPT VERSION  •  " .. Config.Version
	RHWidgets.verHeader.TextColor3 = Config.TextPrimary
	RHWidgets.verHeader.Font = Enum.Font.GothamBold
	RHWidgets.verHeader.TextSize = 10
	RHWidgets.verHeader.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.verHeader.ZIndex = 5
	ApplyRedWhiteGradient(RHWidgets.verHeader, 50)

	RHWidgets.verDesc = Instance.new("TextLabel", RHWidgets.VersionCard)
	RHWidgets.verDesc.Size = UDim2.new(1, -86, 0, 28)
	RHWidgets.verDesc.Position = UDim2.fromOffset(78, 25)
	RHWidgets.verDesc.BackgroundTransparency = 1
	RHWidgets.verDesc.Text = "With the 1.0.1 update, player and health data stay live while world markers refresh every 0.5s."
	RHWidgets.verDesc.TextColor3 = Config.TextSecondary
	RHWidgets.verDesc.Font = Enum.Font.GothamMedium
	RHWidgets.verDesc.TextSize = 8.5
	RHWidgets.verDesc.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.verDesc.TextWrapped = true
	RHWidgets.verDesc.ZIndex = 5
	RHWidgets.GameExecCard = Instance.new("Frame", DashboardPage)
	RHWidgets.GameExecCard.Name = "GameAndExecutorCard"
	RHWidgets.GameExecCard.Size = UDim2.new(1, -6, 0, 58)
	RHWidgets.GameExecCard.BackgroundColor3 = Config.ContainerColor
	RHWidgets.GameExecCard.BackgroundTransparency = 0.12
	RHWidgets.GameExecCard.ZIndex = 4
	Instance.new("UICorner", RHWidgets.GameExecCard).CornerRadius = UDim.new(0, 8)
	RHWidgets.geStroke = Instance.new("UIStroke", RHWidgets.GameExecCard)
	RHWidgets.geStroke.Thickness = 1.1
	RHWidgets.geStroke.Transparency = 0.65
	ApplyRedWhiteGradient(RHWidgets.geStroke, 62)

	RHWidgets.GameThumb = Instance.new("ImageLabel", RHWidgets.GameExecCard)
	RHWidgets.GameThumb.Size = UDim2.fromOffset(42, 42)
	RHWidgets.GameThumb.Position = UDim2.fromOffset(8, 8)
	RHWidgets.GameThumb.BackgroundColor3 = Config.SidebarColor
	RHWidgets.GameThumb.Image = "rbxthumb://type=GameIcon&id=" .. tostring(game.GameId) .. "&w=256&h=256"
	RHWidgets.GameThumb.ZIndex = 5
	Instance.new("UICorner", RHWidgets.GameThumb).CornerRadius = UDim.new(0, 8)

	RHWidgets.GameNameLbl = Instance.new("TextLabel", RHWidgets.GameExecCard)
	RHWidgets.GameNameLbl.Size = UDim2.new(1, -62, 0, 17)
	RHWidgets.GameNameLbl.Position = UDim2.fromOffset(56, 9)
	RHWidgets.GameNameLbl.BackgroundTransparency = 1
	RHWidgets.GameNameLbl.Text = "GAME  •  Detecting..."
	RHWidgets.GameNameLbl.TextColor3 = Config.TextPrimary
	RHWidgets.GameNameLbl.Font = Enum.Font.GothamBold
	RHWidgets.GameNameLbl.TextSize = 10.5
	RHWidgets.GameNameLbl.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.GameNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	RHWidgets.GameNameLbl.ZIndex = 5
	ApplyRedWhiteGradient(RHWidgets.GameNameLbl, 50)

	RHWidgets.ExecutorLbl = Instance.new("TextLabel", RHWidgets.GameExecCard)
	RHWidgets.ExecutorLbl.Size = UDim2.new(1, -62, 0, 16)
	RHWidgets.ExecutorLbl.Position = UDim2.fromOffset(56, 28)
	RHWidgets.ExecutorLbl.BackgroundTransparency = 1
	RHWidgets.ExecutorLbl.Text = "EXECUTOR  •  Detecting..."
	RHWidgets.ExecutorLbl.TextColor3 = Config.TextSecondary
	RHWidgets.ExecutorLbl.Font = Enum.Font.GothamMedium
	RHWidgets.ExecutorLbl.TextSize = 9
	RHWidgets.ExecutorLbl.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.ExecutorLbl.TextTruncate = Enum.TextTruncate.AtEnd
	RHWidgets.ExecutorLbl.ZIndex = 5

	local StatsGrid = Instance.new("Frame", DashboardPage)
	StatsGrid.Size = UDim2.new(1, -6, 0, 92)
	StatsGrid.BackgroundTransparency = 1
	StatsGrid.ZIndex = 4
	local GridLayout = Instance.new("UIGridLayout", StatsGrid)
	GridLayout.CellSize = UDim2.new(0.494, 0, 0, 43)
	GridLayout.CellPadding = UDim2.new(0.012, 0, 0, 6)
	GridLayout.SortOrder = Enum.SortOrder.LayoutOrder

	local _, PlayersVal = CreateStatBox(StatsGrid, "Players / Match", "0 / 0")
	local _, FriendsVal = CreateStatBox(StatsGrid, "Friends in Server", "0")
	local _, PingVal    = CreateStatBox(StatsGrid, "Ping / FPS", "0 ms | 0")
	local _, TimeVal    = CreateStatBox(StatsGrid, "Server / Session", "00:00")

	RHWidgets.DiscordCard = Instance.new("Frame", DashboardPage)
	RHWidgets.DiscordCard.Name = "CommunityServerCard"
	RHWidgets.DiscordCard.Size = UDim2.new(1, -6, 0, 48)
	RHWidgets.DiscordCard.BackgroundColor3 = Config.ContainerColor
	RHWidgets.DiscordCard.BackgroundTransparency = 0.12
	RHWidgets.DiscordCard.ZIndex = 4
	Instance.new("UICorner", RHWidgets.DiscordCard).CornerRadius = UDim.new(0, 8)
	RHWidgets.dStroke = Instance.new("UIStroke", RHWidgets.DiscordCard)
	RHWidgets.dStroke.Thickness = 1.1
	RHWidgets.dStroke.Transparency = 0.68
	ApplyRedWhiteGradient(RHWidgets.dStroke, 70)

	CreateDrawnDiscordIcon(RHWidgets.DiscordCard, UDim2.fromOffset(9, 16), 6)

	RHWidgets.DiscordTitle = Instance.new("TextLabel", RHWidgets.DiscordCard)
	RHWidgets.DiscordTitle.Size = UDim2.new(1, -124, 0, 16)
	RHWidgets.DiscordTitle.Position = UDim2.fromOffset(36, 6)
	RHWidgets.DiscordTitle.BackgroundTransparency = 1
	RHWidgets.DiscordTitle.Text = "Community Server  •  Discord"
	RHWidgets.DiscordTitle.TextColor3 = Config.TextPrimary
	RHWidgets.DiscordTitle.Font = Enum.Font.GothamBold
	RHWidgets.DiscordTitle.TextSize = 10.5
	RHWidgets.DiscordTitle.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.DiscordTitle.ZIndex = 5
	ApplyRedWhiteGradient(RHWidgets.DiscordTitle, 55)

	RHWidgets.DiscordSub = Instance.new("TextLabel", RHWidgets.DiscordCard)
	RHWidgets.DiscordSub.Size = UDim2.new(1, -124, 0, 15)
	RHWidgets.DiscordSub.Position = UDim2.fromOffset(36, 25)
	RHWidgets.DiscordSub.BackgroundTransparency = 1
	RHWidgets.DiscordSub.Text = Config.DiscordInviteUrl
	RHWidgets.DiscordSub.TextColor3 = Config.RedGlow
	RHWidgets.DiscordSub.Font = Enum.Font.GothamMedium
	RHWidgets.DiscordSub.TextSize = 8.5
	RHWidgets.DiscordSub.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.DiscordSub.TextTruncate = Enum.TextTruncate.AtEnd
	RHWidgets.DiscordSub.ZIndex = 5

	RHWidgets.CopyDiscordBtn = Instance.new("TextButton", RHWidgets.DiscordCard)
	RHWidgets.CopyDiscordBtn.Size = UDim2.fromOffset(74, 24)
	RHWidgets.CopyDiscordBtn.Position = UDim2.new(1, -82, 0.5, -12)
	RHWidgets.CopyDiscordBtn.BackgroundColor3 = Config.ContainerActive
	RHWidgets.CopyDiscordBtn.Text = "Copy Invite"
	RHWidgets.CopyDiscordBtn.TextColor3 = Config.TextPrimary
	RHWidgets.CopyDiscordBtn.Font = Enum.Font.GothamBold
	RHWidgets.CopyDiscordBtn.TextSize = 9
	RHWidgets.CopyDiscordBtn.AutoButtonColor = false
	RHWidgets.CopyDiscordBtn.ZIndex = 6
	Instance.new("UICorner", RHWidgets.CopyDiscordBtn).CornerRadius = UDim.new(0, 6)
	ApplyRedWhiteGradient(RHWidgets.CopyDiscordBtn, 65)
	RHWidgets.CopyDiscordBtn.MouseButton1Click:Connect(function()
		if setclipboard then
			pcall(function() setclipboard(Config.DiscordInviteUrl) end)
		end
		RHWidgets.CopyDiscordBtn.Text = "Copied!"
		task.delay(1.2, function()
			if RHWidgets.CopyDiscordBtn and RHWidgets.CopyDiscordBtn.Parent then
				RHWidgets.CopyDiscordBtn.Text = "Copy Invite"
			end
		end)
	end)
	RHWidgets.SocialCard = Instance.new("Frame", DashboardPage)
	RHWidgets.SocialCard.Name = "SocialMediaAccountsCard"
	RHWidgets.SocialCard.Size = UDim2.new(1, -6, 0, 86)
	RHWidgets.SocialCard.BackgroundColor3 = Config.ContainerColor
	RHWidgets.SocialCard.BackgroundTransparency = 0.12
	RHWidgets.SocialCard.ZIndex = 4
	Instance.new("UICorner", RHWidgets.SocialCard).CornerRadius = UDim.new(0, 8)
	RHWidgets.socStroke = Instance.new("UIStroke", RHWidgets.SocialCard)
	RHWidgets.socStroke.Thickness = 1.1
	RHWidgets.socStroke.Transparency = 0.68
	ApplyRedWhiteGradient(RHWidgets.socStroke, 68)

	RHWidgets.SocialHeader = Instance.new("TextLabel", RHWidgets.SocialCard)
	RHWidgets.SocialHeader.Size = UDim2.new(1, -16, 0, 16)
	RHWidgets.SocialHeader.Position = UDim2.fromOffset(9, 6)
	RHWidgets.SocialHeader.BackgroundTransparency = 1
	RHWidgets.SocialHeader.Text = "OUR SOCIAL MEDIA ACCOUNTS"
	RHWidgets.SocialHeader.TextColor3 = Config.TextPrimary
	RHWidgets.SocialHeader.Font = Enum.Font.GothamBold
	RHWidgets.SocialHeader.TextSize = 9.5
	RHWidgets.SocialHeader.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.SocialHeader.ZIndex = 5
	ApplyRedWhiteGradient(RHWidgets.SocialHeader, 55)

	RHWidgets.TikTokRow = Instance.new("Frame", RHWidgets.SocialCard)
	RHWidgets.TikTokRow.Size = UDim2.new(1, -16, 0, 27)
	RHWidgets.TikTokRow.Position = UDim2.fromOffset(8, 24)
	RHWidgets.TikTokRow.BackgroundColor3 = Config.SidebarColor
	RHWidgets.TikTokRow.BackgroundTransparency = 0.2
	RHWidgets.TikTokRow.BorderSizePixel = 0
	RHWidgets.TikTokRow.ZIndex = 5
	Instance.new("UICorner", RHWidgets.TikTokRow).CornerRadius = UDim.new(0, 6)

	CreateDrawnTikTokIcon(RHWidgets.TikTokRow, UDim2.fromOffset(7, 4.5), 6)

	RHWidgets.TikTokLbl = Instance.new("TextLabel", RHWidgets.TikTokRow)
	RHWidgets.TikTokLbl.Size = UDim2.new(1, -110, 1, 0)
	RHWidgets.TikTokLbl.Position = UDim2.fromOffset(32, 0)
	RHWidgets.TikTokLbl.BackgroundTransparency = 1
	RHWidgets.TikTokLbl.Text = "TikTok  •  Link not added yet"
	RHWidgets.TikTokLbl.TextColor3 = Config.TextPrimary
	RHWidgets.TikTokLbl.Font = Enum.Font.GothamBold
	RHWidgets.TikTokLbl.TextSize = 9.5
	RHWidgets.TikTokLbl.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.TikTokLbl.TextTruncate = Enum.TextTruncate.AtEnd
	RHWidgets.TikTokLbl.ZIndex = 6

	RHWidgets.TikTokStatus = Instance.new("TextLabel", RHWidgets.TikTokRow)
	RHWidgets.TikTokStatus.Size = UDim2.fromOffset(64, 18)
	RHWidgets.TikTokStatus.Position = UDim2.new(1, -70, 0.5, -9)
	RHWidgets.TikTokStatus.BackgroundColor3 = Config.ContainerColor
	RHWidgets.TikTokStatus.Text = "SOON"
	RHWidgets.TikTokStatus.TextColor3 = Config.TextSecondary
	RHWidgets.TikTokStatus.Font = Enum.Font.GothamBold
	RHWidgets.TikTokStatus.TextSize = 8.5
	RHWidgets.TikTokStatus.ZIndex = 6
	Instance.new("UICorner", RHWidgets.TikTokStatus).CornerRadius = UDim.new(0, 5)

	RHWidgets.YouTubeRow = Instance.new("Frame", RHWidgets.SocialCard)
	RHWidgets.YouTubeRow.Size = UDim2.new(1, -16, 0, 27)
	RHWidgets.YouTubeRow.Position = UDim2.fromOffset(8, 54)
	RHWidgets.YouTubeRow.BackgroundColor3 = Config.SidebarColor
	RHWidgets.YouTubeRow.BackgroundTransparency = 0.2
	RHWidgets.YouTubeRow.BorderSizePixel = 0
	RHWidgets.YouTubeRow.ZIndex = 5
	Instance.new("UICorner", RHWidgets.YouTubeRow).CornerRadius = UDim.new(0, 6)

	CreateDrawnYouTubeIcon(RHWidgets.YouTubeRow, UDim2.fromOffset(6, 6), 6)

	RHWidgets.YouTubeLbl = Instance.new("TextLabel", RHWidgets.YouTubeRow)
	RHWidgets.YouTubeLbl.Size = UDim2.new(1, -110, 1, 0)
	RHWidgets.YouTubeLbl.Position = UDim2.fromOffset(32, 0)
	RHWidgets.YouTubeLbl.BackgroundTransparency = 1
	RHWidgets.YouTubeLbl.Text = "YouTube  •  Link not added yet"
	RHWidgets.YouTubeLbl.TextColor3 = Config.TextPrimary
	RHWidgets.YouTubeLbl.Font = Enum.Font.GothamBold
	RHWidgets.YouTubeLbl.TextSize = 9.5
	RHWidgets.YouTubeLbl.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.YouTubeLbl.TextTruncate = Enum.TextTruncate.AtEnd
	RHWidgets.YouTubeLbl.ZIndex = 6

	RHWidgets.YouTubeStatus = Instance.new("TextLabel", RHWidgets.YouTubeRow)
	RHWidgets.YouTubeStatus.Size = UDim2.fromOffset(64, 18)
	RHWidgets.YouTubeStatus.Position = UDim2.new(1, -70, 0.5, -9)
	RHWidgets.YouTubeStatus.BackgroundColor3 = Config.ContainerColor
	RHWidgets.YouTubeStatus.Text = "SOON"
	RHWidgets.YouTubeStatus.TextColor3 = Config.TextSecondary
	RHWidgets.YouTubeStatus.Font = Enum.Font.GothamBold
	RHWidgets.YouTubeStatus.TextSize = 8.5
	RHWidgets.YouTubeStatus.ZIndex = 6
	Instance.new("UICorner", RHWidgets.YouTubeStatus).CornerRadius = UDim.new(0, 5)

	RHWidgets.InformPanel = Instance.new("Frame", DashboardPage)
	RHWidgets.InformPanel.Name = "AnnouncementPanel"
	RHWidgets.InformPanel.Size = UDim2.new(1, -6, 0, 54)
	RHWidgets.InformPanel.BackgroundColor3 = Config.ContainerColor
	RHWidgets.InformPanel.BackgroundTransparency = 0.12
	RHWidgets.InformPanel.ZIndex = 4
	Instance.new("UICorner", RHWidgets.InformPanel).CornerRadius = UDim.new(0, 8)
	RHWidgets.infStroke = Instance.new("UIStroke", RHWidgets.InformPanel)
	RHWidgets.infStroke.Thickness = 1.1
	RHWidgets.infStroke.Transparency = 0.65
	ApplyRedWhiteGradient(RHWidgets.infStroke, 70)

	CreateDrawnMegaphoneIcon(RHWidgets.InformPanel, UDim2.fromOffset(8, 8), 6)

	RHWidgets.InformHeader = Instance.new("TextLabel", RHWidgets.InformPanel)
	RHWidgets.InformHeader.Size = UDim2.new(1, -40, 0, 16)
	RHWidgets.InformHeader.Position = UDim2.fromOffset(32, 7)
	RHWidgets.InformHeader.BackgroundTransparency = 1
	RHWidgets.InformHeader.Text = "ANNOUNCEMENT"
	RHWidgets.InformHeader.TextColor3 = Config.TextPrimary
	RHWidgets.InformHeader.Font = Enum.Font.GothamBold
	RHWidgets.InformHeader.TextSize = 9.5
	RHWidgets.InformHeader.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.InformHeader.ZIndex = 5
	ApplyRedWhiteGradient(RHWidgets.InformHeader, 55)

	RHWidgets.InformBody = Instance.new("TextLabel", RHWidgets.InformPanel)
	RHWidgets.InformBody.Size = UDim2.new(1, -18, 0, 18)
	RHWidgets.InformBody.Position = UDim2.fromOffset(10, 27)
	RHWidgets.InformBody.BackgroundTransparency = 1
	RHWidgets.InformBody.Text = "Welcome to Rivals Hub 1.0.0. Personalize your interface and visual settings below."
	RHWidgets.InformBody.TextColor3 = Config.TextSecondary
	RHWidgets.InformBody.Font = Enum.Font.GothamMedium
	RHWidgets.InformBody.TextSize = 9.5
	RHWidgets.InformBody.TextXAlignment = Enum.TextXAlignment.Left
	RHWidgets.InformBody.ZIndex = 5

	-- Developer profile panel removed from the public build.
	local lastResetClick = 0
	local ResetScriptBtn = CreateButton(DashboardPage, "Reset Script (Double Click)", function()
		local now = os.clock()
		if now - lastResetClick <= 0.65 then
			lastResetClick = 0
			BuildRivalsHub()
		else
			lastResetClick = now
			task.delay(0.7, function()
				if lastResetClick ~= 0 then
					lastResetClick = 0
				end
			end)
		end
	end)
	ResetScriptBtn.MouseButton1Click:Connect(function()
		if os.clock() - lastResetClick <= 0.7 then
			ResetScriptBtn.Text = "Click Again to Reset"
			task.delay(0.7, function()
				if ResetScriptBtn and ResetScriptBtn.Parent then
					ResetScriptBtn.Text = "Reset Script (Double Click)"
				end
			end)
		end
	end)



	-- COMPACT PAGE FLOW
	-- Keep the same two-column compact control layout across gameplay categories.
	local function applyCompactRows(page)
		if not page or not page.Parent then return end

		local pageLayout = page:FindFirstChildOfClass("UIListLayout")
		if not pageLayout then return end

		local children = {}
		for _, child in ipairs(page:GetChildren()) do
			if child ~= pageLayout and child:IsA("GuiObject") then
				table.insert(children, child)
			end
		end

		local function isCompactControl(object)
			if not object:IsA("GuiObject") then return false end
			local height = object.Size.Y.Offset
			if height < 28 or height > 34 then return false end
			if object:IsA("TextLabel") then return false end
			if object.Name == "RivalsHubStatus" then return false end
			return true
		end

		local ordered = {}
		for _, child in ipairs(children) do
			table.insert(ordered, child)
		end

		local index, order = 1, 1
		while index <= #ordered do
			local current = ordered[index]
			local nextObject = ordered[index + 1]

			if isCompactControl(current) and nextObject and isCompactControl(nextObject) then
				local row = Instance.new("Frame")
				row.Name = "CompactControlRow"
				row.Size = UDim2.new(1, -6, 0, math.max(current.Size.Y.Offset, nextObject.Size.Y.Offset))
				row.BackgroundTransparency = 1
				row.BorderSizePixel = 0
				row.LayoutOrder = order
				row.ZIndex = 3
				row.Parent = page

				current.Parent = row
				nextObject.Parent = row
				current.Size = UDim2.new(0.5, -3, 1, 0)
				current.Position = UDim2.new(0, 0, 0, 0)
				nextObject.Size = UDim2.new(0.5, -3, 1, 0)
				nextObject.Position = UDim2.new(0.5, 3, 0, 0)

				order += 1
				index += 2
			else
				current.LayoutOrder = order
				current.Size = UDim2.new(1, -6, 0, current.Size.Y.Offset)
				order += 1
				index += 1
			end
		end

		-- Re-apply a stable order after wrapping controls into rows.
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("GuiObject") and child ~= pageLayout and child.Name ~= "CompactControlRow" then
				if child.LayoutOrder == 0 then
					child.LayoutOrder = order
					order += 1
				end
			end
		end
		pageLayout.Padding = UDim.new(0, 5)
	end

	applyCompactRows(MainPage)
	applyCompactRows(KillerPage)
	applyCompactRows(EspPage)
	applyCompactRows(CameraPage)
	applyCompactRows(SettingsPage)

	-- Keep Dashboard's existing stat grid and full-width cards, while tightening spacing.
	local dashboardLayout = DashboardPage:FindFirstChildOfClass("UIListLayout")
	if dashboardLayout then dashboardLayout.Padding = UDim.new(0, 5) end
	local configLayout = ConfigPage:FindFirstChildOfClass("UIListLayout")
	if configLayout then configLayout.Padding = UDim.new(0, 5) end

	local startClock = os.clock()
	local fpsCounter, fpsTick = 0, os.clock()
	local currentFps = 60

	RunService.RenderStepped:Connect(function()
		fpsCounter += 1
		local now = os.clock()
		if now - fpsTick >= 1 then
			currentFps = fpsCounter
			fpsCounter = 0
			fpsTick = now
		end
	end)

	task.spawn(function()
		while MainGui.Parent do
			task.wait(1)
			local allPlrs = Players:GetPlayers()
			local friendCount = 0
			for _, p in ipairs(allPlrs) do
				if p ~= LocalPlayer then
					local ok, isFriend = pcall(function() return LocalPlayer:IsFriendsWith(p.UserId) end)
					if ok and isFriend then friendCount += 1 end
				end
			end

			local ping = 0
			pcall(function() ping = math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue()) end)

			local elapsed = math.floor(os.clock() - startClock)
			local mins = math.floor(elapsed / 60)
			local secs = elapsed % 60

			PlayersVal.Text = tostring(#allPlrs) .. " / " .. tostring(Players.MaxPlayers)
			FriendsVal.Text = tostring(friendCount)
			PingVal.Text = tostring(ping) .. " ms | " .. tostring(currentFps) .. " FPS"
			TimeVal.Text = string.format("%02d:%02d", mins, secs)
			MatchInfoLbl.Text = "Match / Team: " .. (LocalPlayer.Team and LocalPlayer.Team.Name or "Lobby / None") .. "  •  PlaceId: " .. tostring(game.PlaceId)
		end
	end)

	task.spawn(function()
		local spinActive = true
		task.spawn(function()
			while spinActive and ToastRBox.Parent do
				local t = TweenService:Create(ToastRBox, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {
					Rotation = ToastRBox.Rotation + 360
				})
				t:Play()
				t.Completed:Wait()
			end
		end)

		TweenService:Create(BottomRightToast, TweenInfo.new(0.55, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
			Position = UDim2.new(1, -16, 1, -18),
			BackgroundTransparency = 0.06
		}):Play()
		TweenService:Create(toastScale, TweenInfo.new(0.55, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0
		}):Play()
		TweenService:Create(toastStroke, TweenInfo.new(0.5), { Transparency = 0.2 }):Play()
		TweenService:Create(ToastRBox, TweenInfo.new(0.5), { BackgroundTransparency = 0.1 }):Play()
		TweenService:Create(toastRStroke, TweenInfo.new(0.5), { Transparency = 0.15 }):Play()
		TweenService:Create(ToastRLetter, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		TweenService:Create(ToastTitle, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		TweenService:Create(ToastSub, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		TweenService:Create(ToastStageLbl, TweenInfo.new(0.5), { TextTransparency = 0 }):Play()
		TweenService:Create(ToastProgressTrack, TweenInfo.new(0.5), { BackgroundTransparency = 0.1 }):Play()
		TweenService:Create(ToastProgressFill, TweenInfo.new(0.5), { BackgroundTransparency = 0 }):Play()

		ToastStageLbl.Text = "STAGE 1/6  •  EXPERIENCE CHECK"
		ToastSub.Text = "Checking the current experience and place identifier..."
		TweenService:Create(ToastProgressFill, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.16, 0, 1, 0)
		}):Play()
		task.wait(1.05)

		local gameInfo = FetchGameInfo()
		RHWidgets.GameNameLbl.Text = "GAME  •  " .. gameInfo.Name
		RHWidgets.GameThumb.Image = gameInfo.Thumbnail

		ToastStageLbl.Text = "STAGE 2/6  •  MODULE PREPARATION"
		ToastSub.Text = "Preparing interface and visual components..."
		TweenService:Create(ToastProgressFill, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.32, 0, 1, 0)
		}):Play()
		task.wait(1.05)

		ToastStageLbl.Text = "STAGE 3/6  •  ENVIRONMENT CHECK"
		ToastSub.Text = "Checking available runtime capabilities..."
		local execName = DetectExecutor()
		RHWidgets.ExecutorLbl.Text = "EXECUTOR  •  " .. execName
		TweenService:Create(ToastProgressFill, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.49, 0, 1, 0)
		}):Play()
		task.wait(1.05)

		ToastStageLbl.Text = "STAGE 4/6  •  UI CONSTRUCTION"
		ToastSub.Text = "Building panels, controls and layout..."
		TweenService:Create(ToastProgressFill, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.67, 0, 1, 0)
		}):Play()
		task.wait(1.05)

		ToastStageLbl.Text = "STAGE 5/6  •  FEATURE INITIALIZATION"
		ToastSub.Text = "Initializing visual systems and settings..."
		TweenService:Create(ToastProgressFill, TweenInfo.new(1.0, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(0.84, 0, 1, 0)
		}):Play()
		task.wait(1.05)

		ToastStageLbl.Text = "STAGE 6/6  •  FINALIZING"
		ToastSub.Text = "Final checks complete. Opening Rivals Hub..."
		TweenService:Create(ToastProgressFill, TweenInfo.new(0.85, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
			Size = UDim2.new(1, 0, 1, 0)
		}):Play()
		task.wait(0.95)

		spinActive = false
		TweenService:Create(toastScale, TweenInfo.new(0.4, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Scale = 0.9
		}):Play()
		local hideToast = TweenService:Create(BottomRightToast, TweenInfo.new(0.42, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
			Position = UDim2.new(1, 290, 1, -18),
			BackgroundTransparency = 1
		})
		hideToast:Play()
		hideToast.Completed:Wait()
		if BottomRightToast and BottomRightToast.Parent then BottomRightToast:Destroy() end

		MainFrame.Visible = true
		MainScale.Scale = 0.78
		TweenService:Create(MainScale, TweenInfo.new(0.58, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Scale = 1.0
		}):Play()
	end)

	MinimizeBtn.MouseButton1Click:Connect(function()
		local shrink = TweenService:Create(MainScale, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.88})
		shrink:Play()
		shrink.Completed:Connect(function()
			MainFrame.Visible = false
			TopPill.Visible = true
		end)
	end)

	TopPill.MouseButton1Click:Connect(function()
		MainFrame.Visible = true
		TopPill.Visible = false
		MainScale.Scale = 0.88
		TweenService:Create(MainScale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = 1.0}):Play()
	end)

	CloseBtn.MouseButton1Click:Connect(function()
		HubUserClosed = true
		cleanupMainFeatures()
		local closeAnim = TweenService:Create(MainScale, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {Scale = 0.8})
		closeAnim:Play()
		closeAnim.Completed:Connect(function() MainGui:Destroy() end)
	end)

	MakeDraggable(MainFrame)
	MakeDraggable(TopPill)
end

local ALLOWED_PLACE_ID = 93978595733734

local function ShowGameCheckFailure()
	local oldGui = PlayerGui:FindFirstChild("RivalsHubGameCheck")
	if oldGui then oldGui:Destroy() end

	local failureGui = Instance.new("ScreenGui")
	failureGui.Name = "RivalsHubGameCheck"
	failureGui.ResetOnSpawn = false
	failureGui.IgnoreGuiInset = true
	failureGui.DisplayOrder = 200
	failureGui.Parent = PlayerGui

	local card = Instance.new("Frame")
	card.Name = "GameCheckCard"
	card.Size = UDim2.fromOffset(292, 88)
	card.Position = UDim2.new(1, 320, 1, -18)
	card.AnchorPoint = Vector2.new(1, 1)
	card.BackgroundColor3 = Config.BgColor
	card.BorderSizePixel = 0
	card.Parent = failureGui
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", card)
	stroke.Color = Color3.fromRGB(235, 65, 75)
	stroke.Thickness = 1.5

	local title = Instance.new("TextLabel", card)
	title.Size = UDim2.new(1, -20, 0, 20)
	title.Position = UDim2.fromOffset(10, 10)
	title.BackgroundTransparency = 1
	title.Text = "GAME CHECK FAILED"
	title.TextColor3 = Color3.fromRGB(255, 95, 105)
	title.Font = Enum.Font.GothamBold
	title.TextSize = 12
	title.TextXAlignment = Enum.TextXAlignment.Left

	local message = Instance.new("TextLabel", card)
	message.Size = UDim2.new(1, -20, 0, 34)
	message.Position = UDim2.fromOffset(10, 34)
	message.BackgroundTransparency = 1
	message.Text = "Rivals Hub is only available in Violence District. This experience is not supported."
	message.TextColor3 = Config.TextPrimary
	message.Font = Enum.Font.Gotham
	message.TextSize = 9
	message.TextWrapped = true
	message.TextXAlignment = Enum.TextXAlignment.Left
	message.TextYAlignment = Enum.TextYAlignment.Top

	local idLine = Instance.new("TextLabel", card)
	idLine.Size = UDim2.new(1, -20, 0, 12)
	idLine.Position = UDim2.fromOffset(10, 70)
	idLine.BackgroundTransparency = 1
	idLine.Text = "EXPECTED PLACE ID: " .. tostring(ALLOWED_PLACE_ID)
	idLine.TextColor3 = Config.TextSecondary
	idLine.Font = Enum.Font.GothamMedium
	idLine.TextSize = 8
	idLine.TextXAlignment = Enum.TextXAlignment.Left

	TweenService:Create(card, TweenInfo.new(0.45, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
		Position = UDim2.new(1, -16, 1, -18)
	}):Play()
	task.delay(5.5, function()
		if failureGui and failureGui.Parent then
			local fade = TweenService:Create(card, TweenInfo.new(0.35), {BackgroundTransparency = 1})
			fade:Play()
			fade.Completed:Wait()
			if failureGui and failureGui.Parent then failureGui:Destroy() end
		end
	end)
end

if game.PlaceId ~= ALLOWED_PLACE_ID then
	warn("Rivals Hub blocked: unsupported place ID " .. tostring(game.PlaceId))
	ShowGameCheckFailure()
else
	local buildOk, buildErr = pcall(BuildRivalsHub)
	if not buildOk then warn("Rivals Hub UI build error: " .. tostring(buildErr)) end

	task.spawn(function()
		while not HubUserClosed do
			task.wait(2)
			if HubUserClosed then break end
			local existing = PlayerGui:FindFirstChild("RivalsHubUI")
			if not existing then
				local ok, err = pcall(BuildRivalsHub)
				if not ok then warn("Rivals Hub UI recovery error: " .. tostring(err)) end
			end
		end
	end)
end
