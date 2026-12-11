-- PURE UI - Rounded Redz Style (No Shadow + UI Scale + Toggle Size + Theme & Info Tabs)
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

pcall(function()
	local old = PlayerGui:FindFirstChild("PureUI_Hub")
	if old then old:Destroy() end
end)

-- ==========================================
-- 1. إعدادات الثيم والألوان والصورة
-- ==========================================
local Config = {
	Title = "PURE UI",
	Badge = "V4",
	ToggleIcon = "rbxassetid://7072718362", -- غيّر الصورة هنا أو عبر PureUI:SetToggleIcon(...)
	ToggleSize = 54,

	Bg = Color3.fromRGB(9, 9, 12),
	Header = Color3.fromRGB(13, 13, 17),
	Side = Color3.fromRGB(12, 12, 16),
	Card = Color3.fromRGB(18, 18, 23),
	CardHover = Color3.fromRGB(25, 25, 32),
	Stroke = Color3.fromRGB(40, 40, 50),

	-- ألوان قابلة للتلوين
	Accent = Color3.fromRGB(235, 235, 242),
	SliderFill = Color3.fromRGB(235, 235, 242),
	Text = Color3.fromRGB(242, 242, 248),
	Sub = Color3.fromRGB(135, 135, 150),
	Track = Color3.fromRGB(28, 28, 35),
	Off = Color3.fromRGB(36, 36, 44),
	Close = Color3.fromRGB(185, 48, 62)
}

local function normalizeAsset(idOrUrl)
	if type(idOrUrl) == "number" then
		return "rbxassetid://" .. tostring(idOrUrl)
	end
	if type(idOrUrl) == "string" and idOrUrl:match("^%d+$") then
		return "rbxassetid://" .. idOrUrl
	end
	return tostring(idOrUrl)
end

local function tween(obj, t, props)
	local tw = TweenService:Create(obj, TweenInfo.new(t or 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "PureUI_Hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = PlayerGui

-- ==========================================
-- 2. الزر العائم بالصورة (قابل للتغيير والحجم)
-- ==========================================
local FloatBtn = Instance.new("ImageButton")
FloatBtn.Name = "PureToggleIcon"
FloatBtn.Size = UDim2.fromOffset(Config.ToggleSize, Config.ToggleSize)
FloatBtn.Position = UDim2.new(0, 20, 0.5, -math.floor(Config.ToggleSize / 2))
FloatBtn.BackgroundColor3 = Config.Header
FloatBtn.Image = normalizeAsset(Config.ToggleIcon)
FloatBtn.ScaleType = Enum.ScaleType.Crop
FloatBtn.ZIndex = 40
FloatBtn.Parent = ScreenGui
Instance.new("UICorner", FloatBtn).CornerRadius = UDim.new(1, 0)
local floatStroke = Instance.new("UIStroke", FloatBtn)
floatStroke.Color = Config.Stroke
floatStroke.Thickness = 1.4

local Main -- يُعرّف بالأسفل

local function setFloatSize(px)
	px = math.clamp(math.floor(px), 32, 140)
	Config.ToggleSize = px
	local center = FloatBtn.Position
	FloatBtn.Size = UDim2.fromOffset(px, px)
	FloatBtn.Position = UDim2.new(center.X.Scale, center.X.Offset, center.Y.Scale, center.Y.Offset)
end

do
	local dragging, moved, dragStart, startPos = false, false, nil, nil
	FloatBtn.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = FloatBtn.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then moved = true end
			FloatBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging and not moved and Main then
				Main.Visible = not Main.Visible
			end
			dragging = false
		end
	end)
end

-- ==========================================
-- 3. النافذة الرئيسية (زوايا دائرية بالكامل بدون ظل)
-- ==========================================
local MIN_W, MIN_H = 540, 320
local MAX_W, MAX_H = 1060, 700
local DEFAULT_SIZE = UDim2.fromOffset(700, 415)

Main = Instance.new("Frame")
Main.Name = "MainWindow"
Main.Size = DEFAULT_SIZE
Main.Position = UDim2.new(0.5, -350, 0.5, -207)
Main.BackgroundColor3 = Config.Bg
Main.BorderSizePixel = 0
Main.ClipsDescendants = true
Main.ZIndex = 3
Main.Parent = ScreenGui
Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 20)
local mainStroke = Instance.new("UIStroke", Main)
mainStroke.Color = Config.Stroke
mainStroke.Thickness = 1.2

local MainScale = Instance.new("UIScale", Main)
MainScale.Scale = 1

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 48)
TopBar.BackgroundColor3 = Config.Header
TopBar.BackgroundTransparency = 0.25
TopBar.BorderSizePixel = 0
TopBar.ZIndex = 6
TopBar.Parent = Main
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 20)

local TopCover = Instance.new("Frame")
TopCover.Position = UDim2.new(0, 0, 0.5, 0)
TopCover.Size = UDim2.new(1, 0, 0.5, 0)
TopCover.BackgroundColor3 = Config.Header
TopCover.BackgroundTransparency = 0.25
TopCover.BorderSizePixel = 0
TopCover.ZIndex = 5
TopCover.Parent = TopBar

do
	local dragging, dragStart, startPos = false, nil, nil
	TopBar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = Main.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)
end

local Brand = Instance.new("TextLabel")
Brand.Position = UDim2.fromOffset(18, 0)
Brand.Size = UDim2.fromOffset(96, 48)
Brand.BackgroundTransparency = 1
Brand.Text = Config.Title
Brand.TextColor3 = Config.Text
Brand.Font = Enum.Font.GothamBold
Brand.TextSize = 15
Brand.TextXAlignment = Enum.TextXAlignment.Left
Brand.ZIndex = 7
Brand.Parent = TopBar

local Badge = Instance.new("TextLabel")
Badge.Position = UDim2.fromOffset(100, 13)
Badge.Size = UDim2.fromOffset(34, 22)
Badge.BackgroundColor3 = Config.Card
Badge.Text = Config.Badge
Badge.TextColor3 = Config.Accent
Badge.Font = Enum.Font.GothamBold
Badge.TextSize = 11
Badge.ZIndex = 7
Badge.Parent = TopBar
Instance.new("UICorner", Badge).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", Badge).Color = Config.Stroke

local PathLbl = Instance.new("TextLabel")
PathLbl.Position = UDim2.fromOffset(146, 0)
PathLbl.Size = UDim2.new(1, -240, 1, 0)
PathLbl.BackgroundTransparency = 1
PathLbl.Text = "/  Theme"
PathLbl.TextColor3 = Config.Sub
PathLbl.Font = Enum.Font.GothamMedium
PathLbl.TextSize = 12
PathLbl.TextXAlignment = Enum.TextXAlignment.Left
PathLbl.ZIndex = 7
PathLbl.Parent = TopBar

local CtrlHolder = Instance.new("Frame")
CtrlHolder.Position = UDim2.new(1, -86, 0.5, -14)
CtrlHolder.Size = UDim2.fromOffset(72, 28)
CtrlHolder.BackgroundTransparency = 1
CtrlHolder.ZIndex = 7
CtrlHolder.Parent = TopBar

local cLayout = Instance.new("UIListLayout", CtrlHolder)
cLayout.FillDirection = Enum.FillDirection.Horizontal
cLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
cLayout.Padding = UDim.new(0, 7)

local function makeCtrl(txt, hoverCol, fn)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(30, 28)
	b.BackgroundColor3 = Config.Card
	b.Text = txt
	b.TextColor3 = Config.Text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 13
	b.ZIndex = 8
	b.Parent = CtrlHolder
	Instance.new("UICorner", b).CornerRadius = UDim.new(1, 0)
	local s = Instance.new("UIStroke", b)
	s.Color = Config.Stroke
	b.MouseEnter:Connect(function() tween(b, 0.12, { BackgroundColor3 = hoverCol }) end)
	b.MouseLeave:Connect(function() tween(b, 0.12, { BackgroundColor3 = Config.Card }) end)
	b.MouseButton1Click:Connect(fn)
end

local Body = Instance.new("Frame")
Body.Position = UDim2.fromOffset(0, 48)
Body.Size = UDim2.new(1, 0, 1, -48)
Body.BackgroundTransparency = 1
Body.ZIndex = 4
Body.Parent = Main

-- الشريط الجانبي + بروفايل اللاعب
local SideWrap = Instance.new("Frame")
SideWrap.Position = UDim2.fromOffset(10, 10)
SideWrap.Size = UDim2.new(0, 162, 1, -20)
SideWrap.BackgroundColor3 = Config.Side
SideWrap.BorderSizePixel = 0
SideWrap.ZIndex = 5
SideWrap.Parent = Body
Instance.new("UICorner", SideWrap).CornerRadius = UDim.new(0, 16)
local sideStroke = Instance.new("UIStroke", SideWrap)
sideStroke.Color = Config.Stroke
sideStroke.Transparency = 0.35

local SideScroll = Instance.new("ScrollingFrame")
SideScroll.Position = UDim2.fromOffset(8, 8)
SideScroll.Size = UDim2.new(1, -16, 1, -66)
SideScroll.BackgroundTransparency = 1
SideScroll.ScrollBarThickness = 2
SideScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
SideScroll.ZIndex = 6
SideScroll.Parent = SideWrap

local sLayout = Instance.new("UIListLayout", SideScroll)
sLayout.Padding = UDim.new(0, 5)
sLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	SideScroll.CanvasSize = UDim2.new(0, 0, 0, sLayout.AbsoluteContentSize.Y + 10)
end)

local MiniProfile = Instance.new("Frame")
MiniProfile.Position = UDim2.new(0, 8, 1, -52)
MiniProfile.Size = UDim2.new(1, -16, 0, 44)
MiniProfile.BackgroundColor3 = Config.Card
MiniProfile.ZIndex = 6
MiniProfile.Parent = SideWrap
Instance.new("UICorner", MiniProfile).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", MiniProfile).Color = Config.Stroke

local Avatar = Instance.new("ImageLabel")
Avatar.Position = UDim2.fromOffset(6, 6)
Avatar.Size = UDim2.fromOffset(32, 32)
Avatar.BackgroundColor3 = Config.Bg
Avatar.ZIndex = 7
Avatar.Parent = MiniProfile
Instance.new("UICorner", Avatar).CornerRadius = UDim.new(1, 0)

task.spawn(function()
	local ok, img = pcall(function()
		return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
	end)
	if ok and img then Avatar.Image = img end
end)

local PName = Instance.new("TextLabel")
PName.Position = UDim2.fromOffset(44, 0)
PName.Size = UDim2.new(1, -52, 1, 0)
PName.BackgroundTransparency = 1
PName.Text = LocalPlayer.DisplayName
PName.TextColor3 = Config.Text
PName.Font = Enum.Font.GothamMedium
PName.TextSize = 12
PName.TextXAlignment = Enum.TextXAlignment.Left
PName.TextTruncate = Enum.TextTruncate.AtEnd
PName.ZIndex = 7
PName.Parent = MiniProfile

local Content = Instance.new("Frame")
Content.Position = UDim2.fromOffset(182, 10)
Content.Size = UDim2.new(1, -192, 1, -20)
Content.BackgroundColor3 = Config.Side
Content.BorderSizePixel = 0
Content.ZIndex = 5
Content.Parent = Body
Instance.new("UICorner", Content).CornerRadius = UDim.new(0, 16)
local contentStroke = Instance.new("UIStroke", Content)
contentStroke.Color = Config.Stroke
contentStroke.Transparency = 0.35

-- تصغير (-) وإطفاء (X)
local minimized = false
local savedSize = Main.Size
makeCtrl("-", Config.CardHover, function()
	minimized = not minimized
	if minimized then
		savedSize = Main.Size
		Body.Visible = false
		tween(Main, 0.16, { Size = UDim2.fromOffset(savedSize.X.Offset, 48) })
	else
		tween(Main, 0.16, { Size = savedSize })
		task.delay(0.07, function()
			if not minimized then Body.Visible = true end
		end)
	end
end)

makeCtrl("X", Config.Close, function()
	ScreenGui:Destroy()
end)

-- مقبض تغيير الحجم الدائري
local ResizeGrip = Instance.new("TextButton")
ResizeGrip.Name = "ResizeGrip"
ResizeGrip.AnchorPoint = Vector2.new(1, 1)
ResizeGrip.Position = UDim2.new(1, -8, 1, -8)
ResizeGrip.Size = UDim2.fromOffset(26, 26)
ResizeGrip.BackgroundColor3 = Config.Card
ResizeGrip.Text = "↘"
ResizeGrip.TextColor3 = Config.Sub
ResizeGrip.Font = Enum.Font.GothamBold
ResizeGrip.TextSize = 14
ResizeGrip.ZIndex = 30
ResizeGrip.Parent = Main
Instance.new("UICorner", ResizeGrip).CornerRadius = UDim.new(1, 0)
Instance.new("UIStroke", ResizeGrip).Color = Config.Stroke

do
	local resizing, resizeStart, startSize = false, nil, nil
	ResizeGrip.InputBegan:Connect(function(input)
		if minimized then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = true
			resizeStart = input.Position
			startSize = Main.Size
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if resizing and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - resizeStart
			Main.Size = UDim2.fromOffset(
				math.clamp(startSize.X.Offset + delta.X, MIN_W, MAX_W),
				math.clamp(startSize.Y.Offset + delta.Y, MIN_H, MAX_H)
			)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			resizing = false
		end
	end)
end

UserInputService.InputBegan:Connect(function(input, gp)
	if not gp and input.KeyCode == Enum.KeyCode.M then
		Main.Visible = not Main.Visible
	end
end)

-- ==========================================
-- 4. التلوين الديناميكي + عناصر Redz النظيفة
-- ==========================================
local Pages, TabRefs = {}, {}
local ToggleRegistry = {}
local SliderRegistry = {}
local ActiveTabName = "Theme"

local function applyAccentColors(accentColor, sliderColor)
	Config.Accent = accentColor
	Config.SliderFill = sliderColor or accentColor

	floatStroke.Color = Config.Accent
	Badge.TextColor3 = Config.Accent

	for _, s in ipairs(SliderRegistry) do
		tween(s.Fill, 0.16, { BackgroundColor3 = Config.SliderFill })
		tween(s.Knob, 0.16, { BackgroundColor3 = Config.SliderFill })
	end

	for _, item in ipairs(ToggleRegistry) do
		local on = item.GetState()
		tween(item.Pill, 0.16, { BackgroundColor3 = on and Config.Accent or Config.Off })
		tween(item.Stroke, 0.16, { Color = on and Config.Accent or Config.Stroke })
	end

	for k, r in pairs(TabRefs) do
		local active = (k == ActiveTabName)
		r.Bar.BackgroundColor3 = Config.Accent
		if active then
			tween(r.Btn, 0.16, { BackgroundColor3 = Config.CardHover })
			r.Lbl.TextColor3 = Config.Accent
		end
	end
end

local function createTab(name)
	local page = Instance.new("ScrollingFrame")
	page.Size = UDim2.new(1, -20, 1, -20)
	page.Position = UDim2.fromOffset(10, 10)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 2
	page.ScrollBarImageColor3 = Config.Stroke
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Visible = false
	page.ZIndex = 6
	page.Parent = Content

	local layout = Instance.new("UIListLayout", page)
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 14)
	end)
	Pages[name] = page

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 35)
	btn.BackgroundColor3 = Config.CardHover
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.ZIndex = 7
	btn.Parent = SideScroll
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 11)

	local bar = Instance.new("Frame")
	bar.Position = UDim2.new(0, 6, 0.5, -7)
	bar.Size = UDim2.fromOffset(3, 14)
	bar.BackgroundColor3 = Config.Accent
	bar.BackgroundTransparency = 1
	bar.BorderSizePixel = 0
	bar.ZIndex = 8
	bar.Parent = btn
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(16, 0)
	lbl.Size = UDim2.new(1, -22, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = name
	lbl.TextColor3 = Config.Sub
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = btn

	TabRefs[name] = { Btn = btn, Bar = bar, Lbl = lbl }

	btn.MouseButton1Click:Connect(function()
		ActiveTabName = name
		PathLbl.Text = "/  " .. name
		for k, p in pairs(Pages) do p.Visible = (k == name) end
		for k, r in pairs(TabRefs) do
			local active = (k == name)
			tween(r.Btn, 0.16, {
				BackgroundColor3 = Config.CardHover,
				BackgroundTransparency = active and 0.15 or 1
			})
			tween(r.Bar, 0.16, { BackgroundTransparency = active and 0 or 1 })
			r.Lbl.TextColor3 = active and Config.Accent or Config.Sub
		end
	end)

	return page
end

local function nextOrder(page)
	local n = 0
	for _, c in ipairs(page:GetChildren()) do
		if c:IsA("GuiObject") then n += 1 end
	end
	return n + 1
end

local function addSection(page, title)
	local lbl = Instance.new("TextLabel")
	lbl.LayoutOrder = nextOrder(page)
	lbl.Size = UDim2.new(1, 0, 0, 22)
	lbl.BackgroundTransparency = 1
	lbl.Text = string.upper(title)
	lbl.TextColor3 = Config.Sub
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 7
	lbl.Parent = page
end

local function addCardText(page, title, detail)
	local card = Instance.new("Frame")
	card.LayoutOrder = nextOrder(page)
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = Config.Card
	card.ZIndex = 7
	card.Parent = page
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", card).Color = Config.Stroke

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(14, 8)
	lbl.Size = UDim2.new(1, -28, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Config.Text
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = card

	local sub = Instance.new("TextLabel")
	sub.Position = UDim2.fromOffset(14, 28)
	sub.Size = UDim2.new(1, -28, 0, 20)
	sub.BackgroundTransparency = 1
	sub.Text = detail
	sub.TextColor3 = Config.Sub
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 12
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextTruncate = Enum.TextTruncate.AtEnd
	sub.ZIndex = 8
	sub.Parent = card
end

local function addToggle(page, title, def, cb)
	local card = Instance.new("Frame")
	card.LayoutOrder = nextOrder(page)
	card.Size = UDim2.new(1, 0, 0, 42)
	card.BackgroundColor3 = Config.Card
	card.ZIndex = 7
	card.Parent = page
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
	local st = Instance.new("UIStroke", card)
	st.Color = def and Config.Accent or Config.Stroke

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(14, 0)
	lbl.Size = UDim2.new(1, -76, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Config.Text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = card

	local pill = Instance.new("TextButton")
	pill.Size = UDim2.fromOffset(42, 22)
	pill.Position = UDim2.new(1, -54, 0.5, -11)
	pill.BackgroundColor3 = def and Config.Accent or Config.Off
	pill.Text = ""
	pill.ZIndex = 8
	pill.Parent = card
	Instance.new("UICorner", pill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.fromOffset(16, 16)
	knob.Position = def and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3)
	knob.BackgroundColor3 = def and Config.Bg or Config.Sub
	knob.ZIndex = 9
	knob.Parent = pill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	local state = def or false
	table.insert(ToggleRegistry, {
		Pill = pill,
		Stroke = st,
		GetState = function() return state end
	})

	pill.MouseButton1Click:Connect(function()
		state = not state
		tween(pill, 0.15, { BackgroundColor3 = state and Config.Accent or Config.Off })
		tween(knob, 0.15, {
			Position = state and UDim2.new(1, -19, 0.5, -8) or UDim2.fromOffset(3, 3),
			BackgroundColor3 = state and Config.Bg or Config.Sub
		})
		tween(st, 0.15, { Color = state and Config.Accent or Config.Stroke })
		if cb then cb(state) end
	end)
end

local function addSlider(page, title, minV, maxV, defV, cb)
	local card = Instance.new("Frame")
	card.LayoutOrder = nextOrder(page)
	card.Size = UDim2.new(1, 0, 0, 54)
	card.BackgroundColor3 = Config.Card
	card.ZIndex = 7
	card.Parent = page
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", card).Color = Config.Stroke

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(14, 7)
	lbl.Size = UDim2.new(1, -82, 0, 18)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Config.Text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = card

	local badge = Instance.new("TextLabel")
	badge.Position = UDim2.new(1, -66, 0, 7)
	badge.Size = UDim2.fromOffset(54, 19)
	badge.BackgroundColor3 = Config.Track
	badge.Text = tostring(defV)
	badge.TextColor3 = Config.Text
	badge.Font = Enum.Font.GothamMedium
	badge.TextSize = 11
	badge.ZIndex = 8
	badge.Parent = card
	Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)

	local bar = Instance.new("Frame")
	bar.Position = UDim2.fromOffset(14, 36)
	bar.Size = UDim2.new(1, -28, 0, 4)
	bar.BackgroundColor3 = Config.Track
	bar.ZIndex = 8
	bar.Parent = card
	Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

	local fill = Instance.new("Frame")
	local ratio = math.clamp((defV - minV) / (maxV - minV), 0, 1)
	fill.Size = UDim2.new(ratio, 0, 1, 0)
	fill.BackgroundColor3 = Config.SliderFill
	fill.ZIndex = 9
	fill.Parent = bar
	Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

	local knob = Instance.new("Frame")
	knob.AnchorPoint = Vector2.new(0.5, 0.5)
	knob.Position = UDim2.new(1, 0, 0.5, 0)
	knob.Size = UDim2.fromOffset(11, 11)
	knob.BackgroundColor3 = Config.SliderFill
	knob.ZIndex = 10
	knob.Parent = fill
	Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

	table.insert(SliderRegistry, { Fill = fill, Knob = knob })

	local sliding = false
	local function setFromX(x)
		local r = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
		local val = math.floor((minV + (maxV - minV) * r) * 100) / 100
		fill.Size = UDim2.new(r, 0, 1, 0)
		badge.Text = tostring(val)
		if cb then cb(val) end
	end

	bar.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			setFromX(input.Position.X)
		end
	end)
	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)
end

local function addDropdown(page, title, options, defIndex, cb)
	local idx = defIndex or 1
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = nextOrder(page)
	btn.Size = UDim2.new(1, 0, 0, 42)
	btn.BackgroundColor3 = Config.Card
	btn.Text = ""
	btn.ZIndex = 7
	btn.Parent = page
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
	Instance.new("UIStroke", btn).Color = Config.Stroke

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(14, 0)
	lbl.Size = UDim2.new(0.54, 0, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = Config.Text
	lbl.Font = Enum.Font.Gotham
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = btn

	local val = Instance.new("TextLabel")
	val.Position = UDim2.new(0.54, 0, 0.5, -11)
	val.Size = UDim2.new(0.46, -14, 0, 22)
	val.BackgroundColor3 = Config.Track
	val.Text = options[idx] .. "  ▾"
	val.TextColor3 = Config.Text
	val.Font = Enum.Font.GothamMedium
	val.TextSize = 11
	val.ZIndex = 8
	val.Parent = btn
	Instance.new("UICorner", val).CornerRadius = UDim.new(1, 0)

	btn.MouseButton1Click:Connect(function()
		idx = (idx % #options) + 1
		val.Text = options[idx] .. "  ▾"
		if cb then cb(options[idx]) end
	end)
end

local function addButton(page, title, colorOverride, cb)
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = nextOrder(page)
	btn.Size = UDim2.new(1, 0, 0, 42)
	btn.BackgroundColor3 = colorOverride or Config.Card
	btn.Text = ""
	btn.ZIndex = 7
	btn.Parent = page
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 12)
	local s = Instance.new("UIStroke", btn)
	s.Color = colorOverride or Config.Stroke
	s.Transparency = colorOverride and 0.25 or 0

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(14, 0)
	lbl.Size = UDim2.new(1, -38, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Text = title
	lbl.TextColor3 = colorOverride and Config.Bg or Config.Text
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 8
	lbl.Parent = btn

	local arrow = Instance.new("TextLabel")
	arrow.Position = UDim2.new(1, -28, 0, 0)
	arrow.Size = UDim2.fromOffset(16, 42)
	arrow.BackgroundTransparency = 1
	arrow.Text = "›"
	arrow.TextColor3 = colorOverride and Config.Bg or Config.Sub
	arrow.Font = Enum.Font.GothamBold
	arrow.TextSize = 17
	arrow.ZIndex = 8
	arrow.Parent = btn

	btn.MouseEnter:Connect(function()
		if not colorOverride then tween(btn, 0.12, { BackgroundColor3 = Config.CardHover }) end
	end)
	btn.MouseLeave:Connect(function()
		if not colorOverride then tween(btn, 0.12, { BackgroundColor3 = Config.Card }) end
	end)
	btn.MouseButton1Click:Connect(function() if cb then cb() end end)
end

-- ==========================================
-- 5. التبويبات: Theme و Info فقط
-- ==========================================
local StylePage = createTab("Theme")
local InfoPage = createTab("Info")

addSection(StylePage, "UI & Floating Button Size")
addSlider(StylePage, "UI Scale %", 70, 130, 100, function(v)
	MainScale.Scale = v / 100
end)
addSlider(StylePage, "Toggle Icon Size", 32, 140, Config.ToggleSize, function(v)
	setFloatSize(v)
end)
addButton(StylePage, "Reset UI Size & Position", nil, function()
	MainScale.Scale = 1
	Main.Size = DEFAULT_SIZE
	Main.Position = UDim2.new(0.5, -350, 0.5, -207)
	setFloatSize(54)
end)

addSection(StylePage, "Button & Slider Colors")
addButton(StylePage, "Pure White (Redz)", Color3.fromRGB(235, 235, 242), function()
	applyAccentColors(Color3.fromRGB(235, 235, 242), Color3.fromRGB(235, 235, 242))
end)
addButton(StylePage, "Violet", Color3.fromRGB(145, 112, 255), function()
	applyAccentColors(Color3.fromRGB(145, 112, 255), Color3.fromRGB(145, 112, 255))
end)
addButton(StylePage, "Crimson", Color3.fromRGB(220, 62, 82), function()
	applyAccentColors(Color3.fromRGB(220, 62, 82), Color3.fromRGB(220, 62, 82))
end)
addButton(StylePage, "Emerald", Color3.fromRGB(52, 196, 132), function()
	applyAccentColors(Color3.fromRGB(52, 196, 132), Color3.fromRGB(52, 196, 132))
end)

addSection(InfoPage, "Credits & Copyright")
addCardText(InfoPage, "PURE UI V4 — Open Source", "© 2026 PURE UI • Built for Yahya | 15S • 0004")
addCardText(InfoPage, "License & Usage", "All UI rights reserved. Free to test & customize.")
addButton(InfoPage, "Copy Copyright Notice", nil, function()
	if typeof(setclipboard) == "function" then
		pcall(setclipboard, "© 2026 PURE UI V4 | Crafted for Yahya (15S • 0004)")
	end
end)

Pages["Theme"].Visible = true
TabRefs["Theme"].Btn.BackgroundTransparency = 0.15
TabRefs["Theme"].Bar.BackgroundTransparency = 0
TabRefs["Theme"].Lbl.TextColor3 = Config.Accent

getgenv().PureUI = {
	Config = Config,
	ScreenGui = ScreenGui,
	Main = Main,
	FloatBtn = FloatBtn,
	Pages = Pages,
	ThemePage = StylePage,
	InfoPage = InfoPage,
	CreateTab = createTab,
	AddSection = addSection,
	AddCardText = addCardText,
	AddToggle = addToggle,
	AddSlider = addSlider,
	AddDropdown = addDropdown,
	AddButton = addButton,
	SetColors = applyAccentColors,
	SetToggleIcon = function(idOrUrl)
		Config.ToggleIcon = normalizeAsset(idOrUrl)
		FloatBtn.Image = Config.ToggleIcon
	end,
	SetToggleSize = setFloatSize,
	SetScale = function(pct)
		MainScale.Scale = pct / 100
	end
}
