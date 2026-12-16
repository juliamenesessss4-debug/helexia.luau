-- Helexia Hub V 0.0.2 | Hecho por Polot
-- Compatible con Delta Executor (Roblox Luau)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer

-- Limpiar instancia previa si se re-ejecuta
local oldGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("HelexiaHub_V002")
if oldGui then
	oldGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HelexiaHub_V002"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local COLORS = {
	BgMain = Color3.fromRGB(22, 26, 36),
	BgSidebar = Color3.fromRGB(18, 21, 30),
	BgCard = Color3.fromRGB(30, 36, 50),
	Border = Color3.fromRGB(65, 78, 105),
	AccentRed = Color3.fromRGB(210, 52, 62),
	AccentGreen = Color3.fromRGB(46, 168, 98),
	AccentGold = Color3.fromRGB(245, 196, 66),
	AccentBlue = Color3.fromRGB(65, 145, 255),
	TextMain = Color3.fromRGB(242, 245, 252),
	TextMuted = Color3.fromRGB(155, 165, 188),
}

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or COLORS.Border
	s.Thickness = thickness or 1.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- ==========================================
-- 1. ANIMACIÓN DE INICIO (5 SEGUNDOS)
-- ==========================================
local IntroFrame = Instance.new("Frame")
IntroFrame.Name = "ChristmasIntro"
IntroFrame.Size = UDim2.new(0, 310, 0, 175)
IntroFrame.Position = UDim2.new(0.5, -155, 0.2, 0)
IntroFrame.BackgroundColor3 = COLORS.BgMain
IntroFrame.ClipsDescendants = true
IntroFrame.Parent = ScreenGui
addCorner(IntroFrame, 14)
addStroke(IntroFrame, COLORS.AccentGold, 2)

local IntroGradient = Instance.new("UIGradient")
IntroGradient.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(48, 18, 26)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 28, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 44, 32)),
})
IntroGradient.Rotation = 35
IntroGradient.Parent = IntroFrame

local GarlandBar = Instance.new("Frame")
GarlandBar.Size = UDim2.new(1, 0, 0, 6)
GarlandBar.BackgroundColor3 = COLORS.AccentRed
GarlandBar.BorderSizePixel = 0
GarlandBar.Parent = IntroFrame

local GarlandGrad = Instance.new("UIGradient")
GarlandGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, COLORS.AccentRed),
	ColorSequenceKeypoint.new(0.25, COLORS.AccentGold),
	ColorSequenceKeypoint.new(0.5, COLORS.AccentGreen),
	ColorSequenceKeypoint.new(0.75, COLORS.AccentGold),
	ColorSequenceKeypoint.new(1, COLORS.AccentRed),
})
GarlandGrad.Parent = GarlandBar

local snowRunning = true
task.spawn(function()
	while snowRunning and IntroFrame.Parent do
		local flake = Instance.new("TextLabel")
		flake.Text = "❄"
		flake.TextColor3 = Color3.fromRGB(220, 240, 255)
		flake.TextTransparency = 0.25
		flake.Font = Enum.Font.GothamBold
		flake.TextSize = math.random(12, 18)
		flake.BackgroundTransparency = 1
		flake.Size = UDim2.new(0, 20, 0, 20)
		flake.Position = UDim2.new(math.random(5, 92) / 100, 0, -0.1, 0)
		flake.Parent = IntroFrame

		local fallTime = math.random(18, 30) / 10
		local tween = TweenService:Create(
			flake,
			TweenInfo.new(fallTime, Enum.EasingStyle.Linear),
			{
				Position = UDim2.new(flake.Position.X.Scale + (math.random(-8, 8) / 100), 0, 1.05, 0),
				Rotation = math.random(-180, 180),
			}
		)
		tween:Play()
		tween.Completed:Connect(function()
			flake:Destroy()
		end)
		task.wait(0.22)
	end
end)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Size = UDim2.new(1, -20, 0, 36)
TitleLabel.Position = UDim2.new(0, 10, 0, 24)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Font = Enum.Font.GothamBlack
TitleLabel.TextSize = 24
TitleLabel.TextColor3 = COLORS.TextMain
TitleLabel.Text = "🎄 Helexia Hub 🎄"
TitleLabel.Parent = IntroFrame

local VersionLabel = Instance.new("TextLabel")
VersionLabel.Size = UDim2.new(1, -20, 0, 24)
VersionLabel.Position = UDim2.new(0, 10, 0, 62)
VersionLabel.BackgroundTransparency = 1
VersionLabel.Font = Enum.Font.GothamBold
VersionLabel.TextSize = 15
VersionLabel.TextColor3 = COLORS.AccentGold
VersionLabel.Text = "V 0.0.2"
VersionLabel.Parent = IntroFrame

local AuthorLabel = Instance.new("TextLabel")
AuthorLabel.Size = UDim2.new(1, -20, 0, 24)
AuthorLabel.Position = UDim2.new(0, 10, 0, 88)
AuthorLabel.BackgroundTransparency = 1
AuthorLabel.Font = Enum.Font.GothamSemibold
AuthorLabel.TextSize = 14
AuthorLabel.TextColor3 = Color3.fromRGB(160, 240, 195)
AuthorLabel.Text = "Hecho por Polot"
AuthorLabel.Parent = IntroFrame

local ProgressBg = Instance.new("Frame")
ProgressBg.Size = UDim2.new(0.84, 0, 0, 8)
ProgressBg.Position = UDim2.new(0.08, 0, 0, 132)
ProgressBg.BackgroundColor3 = COLORS.BgCard
ProgressBg.Parent = IntroFrame
addCorner(ProgressBg, 99)

local ProgressFill = Instance.new("Frame")
ProgressFill.Size = UDim2.new(0, 0, 1, 0)
ProgressFill.BackgroundColor3 = COLORS.AccentRed
ProgressFill.Parent = ProgressBg
addCorner(ProgressFill, 99)

local ProgressGrad = Instance.new("UIGradient")
ProgressGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, COLORS.AccentRed),
	ColorSequenceKeypoint.new(0.5, COLORS.AccentGold),
	ColorSequenceKeypoint.new(1, COLORS.AccentGreen),
})
ProgressGrad.Parent = ProgressFill

-- ==========================================
-- 2. BOTÓN FLOTANTE ("HH" / "Helexia")
-- ==========================================
local FloatingBtn = Instance.new("TextButton")
FloatingBtn.Name = "HelexiaFloatingButton"
FloatingBtn.Size = UDim2.new(0, 76, 0, 56)
FloatingBtn.Position = UDim2.new(0.04, 0, 0.55, 0)
FloatingBtn.BackgroundColor3 = COLORS.BgCard
FloatingBtn.Text = ""
FloatingBtn.AutoButtonColor = false
FloatingBtn.Visible = false
FloatingBtn.Parent = ScreenGui
addCorner(FloatingBtn, 12)
addStroke(FloatingBtn, COLORS.AccentGold, 1.8)

local HHLabel = Instance.new("TextLabel")
HHLabel.Size = UDim2.new(1, 0, 0, 28)
HHLabel.Position = UDim2.new(0, 0, 0, 3)
HHLabel.BackgroundTransparency = 1
HHLabel.Font = Enum.Font.GothamBlack
HHLabel.TextSize = 20
HHLabel.TextColor3 = COLORS.AccentRed
HHLabel.Text = "HH"
HHLabel.Parent = FloatingBtn

local SubHHLabel = Instance.new("TextLabel")
SubHHLabel.Size = UDim2.new(1, 0, 0, 18)
SubHHLabel.Position = UDim2.new(0, 0, 0, 30)
SubHHLabel.BackgroundTransparency = 1
SubHHLabel.Font = Enum.Font.GothamBold
SubHHLabel.TextSize = 11
SubHHLabel.TextColor3 = COLORS.TextMain
SubHHLabel.Text = "Helexia"
SubHHLabel.Parent = FloatingBtn

-- ==========================================
-- 3. MENÚ PRINCIPAL
-- ==========================================
local MainMenu = Instance.new("Frame")
MainMenu.Name = "MainMenu"
MainMenu.Size = UDim2.new(0, 570, 0, 340)
MainMenu.Position = UDim2.new(0.5, -285, 0.5, -170)
MainMenu.BackgroundColor3 = COLORS.BgMain
MainMenu.Visible = false
MainMenu.ClipsDescendants = true
MainMenu.Parent = ScreenGui
addCorner(MainMenu, 12)
addStroke(MainMenu, COLORS.Border, 1.5)

local UIScale = Instance.new("UIScale")
local vp = Workspace.CurrentCamera.ViewportSize
if vp.X < 620 or vp.Y < 400 then
	UIScale.Scale = math.clamp(math.min(vp.X / 620, vp.Y / 400), 0.65, 1)
end
UIScale.Parent = MainMenu

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = COLORS.BgSidebar
TopBar.BorderSizePixel = 0
TopBar.Parent = MainMenu

local StatusDot = Instance.new("Frame")
StatusDot.Size = UDim2.new(0, 8, 0, 8)
StatusDot.Position = UDim2.new(0, 14, 0.5, -4)
StatusDot.BackgroundColor3 = COLORS.AccentGreen
StatusDot.Parent = TopBar
addCorner(StatusDot, 99)

local TopTitle = Instance.new("TextLabel")
TopTitle.Size = UDim2.new(0, 300, 1, 0)
TopTitle.Position = UDim2.new(0, 30, 0, 0)
TopTitle.BackgroundTransparency = 1
TopTitle.Font = Enum.Font.GothamBold
TopTitle.TextSize = 13
TopTitle.TextXAlignment = Enum.TextXAlignment.Left
TopTitle.TextColor3 = COLORS.TextMain
TopTitle.Text = "HELEXIA HUB  V 0.0.2 🎄"
TopTitle.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -68, 0.5, -12)
MinBtn.BackgroundColor3 = COLORS.BgCard
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.TextColor3 = COLORS.TextMain
MinBtn.Text = "—"
MinBtn.Parent = TopBar
addCorner(MinBtn, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 24)
CloseBtn.Position = UDim2.new(1, -35, 0.5, -12)
CloseBtn.BackgroundColor3 = COLORS.BgCard
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.TextColor3 = COLORS.TextMain
CloseBtn.Text = "✕"
CloseBtn.Parent = TopBar
addCorner(CloseBtn, 6)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 160, 1, -38)
Sidebar.Position = UDim2.new(0, 0, 0, 38)
Sidebar.BackgroundColor3 = COLORS.BgSidebar
Sidebar.BorderSizePixel = 0
Sidebar.Parent = MainMenu

local SearchBox = Instance.new("TextBox")
SearchBox.Size = UDim2.new(1, -16, 0, 28)
SearchBox.Position = UDim2.new(0, 8, 0, 8)
SearchBox.BackgroundColor3 = COLORS.BgCard
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 12
SearchBox.TextColor3 = COLORS.TextMain
SearchBox.PlaceholderText = "Buscar opciones..."
SearchBox.PlaceholderColor3 = COLORS.TextMuted
SearchBox.Text = ""
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = Sidebar
addCorner(SearchBox, 7)
addStroke(SearchBox, COLORS.Border, 1)

-- Contenedor con scroll para pestañas (subir/bajar pestañas)
local TabsContainer = Instance.new("ScrollingFrame")
TabsContainer.Size = UDim2.new(1, -10, 1, -72)
TabsContainer.Position = UDim2.new(0, 6, 0, 42)
TabsContainer.BackgroundTransparency = 1
TabsContainer.ScrollBarThickness = 4
TabsContainer.ScrollBarImageColor3 = COLORS.AccentGold
TabsContainer.ElasticBehavior = Enum.ElasticBehavior.Always
TabsContainer.ScrollingDirection = Enum.ScrollingDirection.Y
TabsContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
TabsContainer.Parent = Sidebar

local TabsLayout = Instance.new("UIListLayout")
TabsLayout.Padding = UDim.new(0, 6)
TabsLayout.Parent = TabsContainer

TabsLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	TabsContainer.CanvasSize = UDim2.new(0, 0, 0, TabsLayout.AbsoluteContentSize.Y + 14)
end)

local FooterLabel = Instance.new("TextLabel")
FooterLabel.Size = UDim2.new(1, -12, 0, 24)
FooterLabel.Position = UDim2.new(0, 6, 1, -26)
FooterLabel.BackgroundTransparency = 1
FooterLabel.Font = Enum.Font.Gotham
FooterLabel.TextSize = 10.5
FooterLabel.TextXAlignment = Enum.TextXAlignment.Left
FooterLabel.TextColor3 = COLORS.TextMuted
FooterLabel.Text = "V 0.0.2 • Hecho por Polot"
FooterLabel.Parent = Sidebar

local ContentArea = Instance.new("Frame")
ContentArea.Size = UDim2.new(1, -170, 1, -46)
ContentArea.Position = UDim2.new(0, 165, 0, 42)
ContentArea.BackgroundColor3 = COLORS.BgMain
ContentArea.BorderSizePixel = 0
ContentArea.Parent = MainMenu

-- ==========================================
-- SISTEMA DE PESTAÑAS Y CONTROLES CON SCROLL
-- ==========================================
local pages = {}
local tabButtons = {}

local function selectTab(tabName)
	for name, page in pairs(pages) do
		page.Visible = (name == tabName)
		if name == tabName then
			page.CanvasPosition = Vector2.new(0, 0)
		end
	end
	for name, info in pairs(tabButtons) do
		local isSelected = (name == tabName)
		info.Button.BackgroundColor3 = isSelected and COLORS.BgCard or Color3.fromRGB(0, 0, 0)
		info.Button.BackgroundTransparency = isSelected and 0 or 1
		info.Label.TextColor3 = isSelected and COLORS.TextMain or COLORS.TextMuted
		info.Dot.Visible = isSelected
	end
end

local function createTab(tabName, iconText)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 34)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = TabsContainer
	addCorner(btn, 8)

	local icon = Instance.new("TextLabel")
	icon.Size = UDim2.new(0, 24, 1, 0)
	icon.Position = UDim2.new(0, 6, 0, 0)
	icon.BackgroundTransparency = 1
	icon.Font = Enum.Font.GothamBold
	icon.TextSize = 14
	icon.TextColor3 = COLORS.AccentGold
	icon.Text = iconText
	icon.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -44, 1, 0)
	lbl.Position = UDim2.new(0, 32, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12.5
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = COLORS.TextMuted
	lbl.Text = tabName
	lbl.Parent = btn

	local dot = Instance.new("Frame")
	dot.Size = UDim2.new(0, 6, 0, 6)
	dot.Position = UDim2.new(1, -12, 0.5, -3)
	dot.BackgroundColor3 = COLORS.AccentRed
	dot.Visible = false
	dot.Parent = btn
	addCorner(dot, 99)

	-- Contenedor con scroll para opciones de cada pestaña (subir/bajar opciones)
	local page = Instance.new("ScrollingFrame")
	page.Name = tabName .. "_Page"
	page.Size = UDim2.new(1, 0, 1, 0)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 5
	page.ScrollBarImageColor3 = COLORS.AccentGold
	page.ElasticBehavior = Enum.ElasticBehavior.Always
	page.ScrollingDirection = Enum.ScrollingDirection.Y
	page.Visible = false
	page.CanvasSize = UDim2.new(0, 0, 0, 0)
	page.Parent = ContentArea

	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 10)
	pad.Parent = page

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = page

	layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		page.CanvasSize = UDim2.new(0, 0, 0, layout.AbsoluteContentSize.Y + 24)
	end)

	btn.MouseButton1Click:Connect(function()
		selectTab(tabName)
	end)

	pages[tabName] = page
	tabButtons[tabName] = { Button = btn, Label = lbl, Dot = dot }

	return page
end

local function createHeader(page, titleText, subtitleText)
	local header = Instance.new("Frame")
	header.Size = UDim2.new(1, 0, 0, 44)
	header.BackgroundTransparency = 1
	header.Parent = page

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, 22)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 17
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = COLORS.TextMain
	t.Text = titleText
	t.Parent = header

	local s = Instance.new("TextLabel")
	s.Size = UDim2.new(1, 0, 0, 18)
	s.Position = UDim2.new(0, 0, 0, 22)
	s.BackgroundTransparency = 1
	s.Font = Enum.Font.Gotham
	s.TextSize = 12
	s.TextXAlignment = Enum.TextXAlignment.Left
	s.TextColor3 = COLORS.TextMuted
	s.Text = subtitleText
	s.Parent = header
end

local function createToggle(page, labelText, defaultState, callback)
	local row = Instance.new("Frame")
	row.Name = labelText
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = COLORS.BgCard
	row.Parent = page
	addCorner(row, 8)
	addStroke(row, COLORS.Border, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -66, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12.5
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = COLORS.TextMain
	lbl.Text = labelText
	lbl.Parent = row

	local state = defaultState or false

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.new(0, 44, 0, 22)
	sw.Position = UDim2.new(1, -54, 0.5, -11)
	sw.BackgroundColor3 = state and COLORS.AccentGreen or Color3.fromRGB(60, 68, 88)
	sw.Text = ""
	sw.AutoButtonColor = false
	sw.Parent = row
	addCorner(sw, 99)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.Parent = sw
	addCorner(knob, 99)

	local function setVisual(val)
		state = val
		sw.BackgroundColor3 = state and COLORS.AccentGreen or Color3.fromRGB(60, 68, 88)
		knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	end

	sw.MouseButton1Click:Connect(function()
		setVisual(not state)
		if callback then
			callback(state)
		end
	end)

	return row
end

local function createButton(page, labelText, btnText, btnColor, callback)
	local row = Instance.new("Frame")
	row.Name = labelText
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = COLORS.BgCard
	row.Parent = page
	addCorner(row, 8)
	addStroke(row, COLORS.Border, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -135, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12.5
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = COLORS.TextMain
	lbl.Text = labelText
	lbl.Parent = row

	local action = Instance.new("TextButton")
	action.Size = UDim2.new(0, 115, 0, 26)
	action.Position = UDim2.new(1, -125, 0.5, -13)
	action.BackgroundColor3 = btnColor or COLORS.AccentRed
	action.Font = Enum.Font.GothamBold
	action.TextSize = 11.5
	action.TextColor3 = COLORS.TextMain
	action.Text = btnText
	action.Parent = row
	addCorner(action, 6)

	action.MouseButton1Click:Connect(function()
		if callback then
			callback()
		end
	end)

	return row
end

-- ==========================================
-- LÓGICA DE MURDER MYSTERY
-- ==========================================
local espRolesEnabled = false
local espGunEnabled = false
local autoTpGunEnabled = false

local sheriffAutoShootEnabled = false
local murderAutoKnifeEnabled = false
local roleAlertEnabled = false
local simulatedRole = "Auto" -- "Auto", "Sheriff", "Murderer"

local desiredWalkSpeed = 16
local desiredJumpPower = 50
local speedLoopEnabled = false
local noclipEnabled = false
local infJumpEnabled = false

local lastKnownRole = nil
local lastShotTime = 0
local lastThrowTime = 0

local function hasToolInContainer(container, mode)
	if not container then return nil end
	for _, item in ipairs(container:GetChildren()) do
		if item:IsA("Tool") then
			local n = string.lower(item.Name)
			if mode == "murder" and (n == "knife" or string.find(n, "murder")) then
				return item
			elseif mode == "sheriff" and (n == "gun" or n == "revolver" or string.find(n, "sheriff")) then
				return item
			end
		end
	end
	return nil
end

local function getPlayerRole(plr)
	if plr == LocalPlayer and simulatedRole ~= "Auto" then
		return simulatedRole
	end
	local char = plr.Character
	local backpack = plr:FindFirstChildOfClass("Backpack")
	if hasToolInContainer(char, "murder") or hasToolInContainer(backpack, "murder") then
		return "Murderer"
	elseif hasToolInContainer(char, "sheriff") or hasToolInContainer(backpack, "sheriff") then
		return "Sheriff"
	end
	return "Innocent"
end

local function findRolePlayer(targetRole)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and getPlayerRole(plr) == targetRole then
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hrp and hum and hum.Health > 0 then
				return plr, hrp
			end
		end
	end
	return nil, nil
end

local function clearRoleVisuals(char)
	if not char then return end
	local h = char:FindFirstChild("HelexiaRoleHighlight")
	if h then h:Destroy() end
	local head = char:FindFirstChild("Head")
	if head then
		local b = head:FindFirstChild("HelexiaRoleTag")
		if b then b:Destroy() end
	end
end

local function applyRoleVisuals(plr)
	if plr == LocalPlayer or not plr.Character then return end
	local char = plr.Character
	local head = char:FindFirstChild("Head")
	if not head then return end

	local role = getPlayerRole(plr)
	local color = Color3.fromRGB(70, 210, 110)
	if role == "Murderer" then
		color = Color3.fromRGB(235, 55, 65)
	elseif role == "Sheriff" then
		color = Color3.fromRGB(65, 145, 255)
	end

	local h = char:FindFirstChild("HelexiaRoleHighlight")
	if not h then
		h = Instance.new("Highlight")
		h.Name = "HelexiaRoleHighlight"
		h.FillTransparency = 0.65
		h.OutlineTransparency = 0.1
		h.Parent = char
	end
	h.FillColor = color
	h.OutlineColor = color

	local tag = head:FindFirstChild("HelexiaRoleTag")
	if not tag then
		tag = Instance.new("BillboardGui")
		tag.Name = "HelexiaRoleTag"
		tag.Size = UDim2.new(0, 130, 0, 26)
		tag.StudsOffset = Vector3.new(0, 2.4, 0)
		tag.AlwaysOnTop = true
		tag.Parent = head

		local txt = Instance.new("TextLabel")
		txt.Name = "Label"
		txt.Size = UDim2.new(1, 0, 1, 0)
		txt.BackgroundTransparency = 1
		txt.Font = Enum.Font.GothamBold
		txt.TextSize = 13
		txt.TextStrokeTransparency = 0.25
		txt.Parent = tag
	end
	local lbl = tag:FindFirstChild("Label")
	if lbl then
		lbl.Text = plr.Name .. " [" .. role .. "]"
		lbl.TextColor3 = color
	end
end

-- Detecta arma caída cuando el Sheriff muere o suelta el arma
local function findDroppedGun()
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("BasePart") and string.lower(obj.Name) == "gunrop" then
			return obj
		elseif obj:IsA("Tool") and string.lower(obj.Name) == "gun" and not obj:IsDescendantOf(Players) then
			return obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
		end
	end
	return nil
end

local function teleportToPart(part)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp and part then
		hrp.CFrame = part.CFrame + Vector3.new(0, 2.5, 0)
	end
end

local function hasLineOfSight(originPos, targetPos, ignoreChar)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filter = {}
	if ignoreChar then table.insert(filter, ignoreChar) end
	local gunEsp = Workspace:FindFirstChild("HelexiaGunESP")
	if gunEsp then table.insert(filter, gunEsp) end
	params.FilterDescendantsInstances = filter

	local dir = targetPos - originPos
	local result = Workspace:Raycast(originPos, dir, params)
	if not result then
		return true
	end
	return result.Instance:IsDescendantOf(Players)
end

local function aimAndTriggerTool(toolMode, targetHrp)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and hrp and hum and targetHrp) then return end

	local backpack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tool = hasToolInContainer(char, toolMode) or hasToolInContainer(backpack, toolMode)
	if not tool then return end

	if tool.Parent ~= char then
		hum:EquipTool(tool)
	end

	local flatTarget = Vector3.new(targetHrp.Position.X, hrp.Position.Y, targetHrp.Position.Z)
	hrp.CFrame = CFrame.lookAt(hrp.Position, flatTarget)

	local cam = Workspace.CurrentCamera
	if cam then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, targetHrp.Position)
	end

	pcall(function()
		tool:Activate()
	end)
end

-- ==========================================
-- PESTAÑAS DEL MENÚ
-- ==========================================
local inicioPage = createTab("Inicio", "🏠")
local ventajasPage = createTab("Ventajas", "⚡")
local mm2Page = createTab("MM2", "🔪")
local jugadorPage = createTab("Jugador", "👤")
local mundoPage = createTab("Mundo", "🌐")

-- Pestaña: Inicio
createHeader(inicioPage, "Inicio", "Resumen y estado del servidor • Navidad 🎄")

local ProfileCard = Instance.new("Frame")
ProfileCard.Name = "Perfil"
ProfileCard.Size = UDim2.new(1, 0, 0, 82)
ProfileCard.BackgroundColor3 = COLORS.BgCard
ProfileCard.Parent = inicioPage
addCorner(ProfileCard, 10)
addStroke(ProfileCard, COLORS.Border, 1)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 56, 0, 56)
AvatarImg.Position = UDim2.new(0, 12, 0.5, -28)
AvatarImg.BackgroundColor3 = COLORS.BgSidebar
AvatarImg.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
AvatarImg.Parent = ProfileCard
addCorner(AvatarImg, 99)

local DisplayNameLbl = Instance.new("TextLabel")
DisplayNameLbl.Size = UDim2.new(1, -85, 0, 22)
DisplayNameLbl.Position = UDim2.new(0, 78, 0, 14)
DisplayNameLbl.BackgroundTransparency = 1
DisplayNameLbl.Font = Enum.Font.GothamBold
DisplayNameLbl.TextSize = 15
DisplayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
DisplayNameLbl.TextColor3 = COLORS.TextMain
DisplayNameLbl.Text = LocalPlayer.DisplayName
DisplayNameLbl.Parent = ProfileCard

local HandleLbl = Instance.new("TextLabel")
HandleLbl.Size = UDim2.new(1, -85, 0, 18)
HandleLbl.Position = UDim2.new(0, 78, 0, 35)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Font = Enum.Font.Gotham
HandleLbl.TextSize = 12
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.TextColor3 = COLORS.TextMuted
HandleLbl.Text = "@" .. LocalPlayer.Name
HandleLbl.Parent = ProfileCard

local BadgeLbl = Instance.new("TextLabel")
BadgeLbl.Size = UDim2.new(1, -85, 0, 18)
BadgeLbl.Position = UDim2.new(0, 78, 0, 53)
BadgeLbl.BackgroundTransparency = 1
BadgeLbl.Font = Enum.Font.GothamSemibold
BadgeLbl.TextSize = 11.5
BadgeLbl.TextXAlignment = Enum.TextXAlignment.Left
BadgeLbl.TextColor3 = COLORS.AccentGreen
BadgeLbl.Text = "Helexia Hub V 0.0.2 • Hecho por Polot"
BadgeLbl.Parent = ProfileCard

local StatsGrid = Instance.new("Frame")
StatsGrid.Name = "Estadisticas"
StatsGrid.Size = UDim2.new(1, 0, 0, 62)
StatsGrid.BackgroundTransparency = 1
StatsGrid.Parent = inicioPage

local gridLayout = Instance.new("UIListLayout")
gridLayout.FillDirection = Enum.FillDirection.Horizontal
gridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
gridLayout.Padding = UDim.new(0, 8)
gridLayout.Parent = StatsGrid

local function makeStatBox(title)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.32, 0, 1, 0)
	box.BackgroundColor3 = COLORS.BgCard
	box.Parent = StatsGrid
	addCorner(box, 8)
	addStroke(box, COLORS.Border, 1)

	local val = Instance.new("TextLabel")
	val.Name = "Value"
	val.Size = UDim2.new(1, 0, 0, 28)
	val.Position = UDim2.new(0, 0, 0, 6)
	val.BackgroundTransparency = 1
	val.Font = Enum.Font.GothamBold
	val.TextSize = 15
	val.TextColor3 = COLORS.TextMain
	val.Text = "--"
	val.Parent = box

	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(1, 0, 0, 16)
	cap.Position = UDim2.new(0, 0, 0, 36)
	cap.BackgroundTransparency = 1
	cap.Font = Enum.Font.GothamBold
	cap.TextSize = 10
	cap.TextColor3 = COLORS.TextMuted
	cap.Text = title
	cap.Parent = box

	return val
end

local fpsVal = makeStatBox("FPS")
local pingVal = makeStatBox("PING")
local playersVal = makeStatBox("JUGADORES")

-- Pestaña: Ventajas (Murder, Sheriff, Auto TP Arma Sheriff y Rol)
createHeader(ventajasPage, "Ventajas Murder y Sheriff", "Disparo a Murder, cuchillo a Sheriff y Auto TP Arma")

createToggle(ventajasPage, "Ventaja Sheriff: Disparo Auto al Murderer", false, function(enabled)
	sheriffAutoShootEnabled = enabled
end)

createToggle(ventajasPage, "Ventaja Murderer: Lanzar Cuchillo al Sheriff", false, function(enabled)
	murderAutoKnifeEnabled = enabled
end)

createToggle(ventajasPage, "Auto TP Arma Sheriff (Si pierde o muere)", false, function(enabled)
	autoTpGunEnabled = enabled
end)

createToggle(ventajasPage, "Aviso si te toca Murderer o Sheriff", false, function(enabled)
	roleAlertEnabled = enabled
end)

local roleStatusLbl = Instance.new("TextLabel")
roleStatusLbl.Name = "Estado Rol"
roleStatusLbl.Size = UDim2.new(1, 0, 0, 34)
roleStatusLbl.BackgroundColor3 = COLORS.BgCard
roleStatusLbl.Font = Enum.Font.GothamBold
roleStatusLbl.TextSize = 12
roleStatusLbl.TextColor3 = COLORS.AccentGold
roleStatusLbl.Text = "Modo de rol: Automático (el servidor asigna el rol)"
roleStatusLbl.Parent = ventajasPage
addCorner(roleStatusLbl, 8)
addStroke(roleStatusLbl, COLORS.Border, 1)

createButton(ventajasPage, "Priorizar Rol: Sheriff (Prueba/Local)", "Set Sheriff", COLORS.AccentBlue, function()
	simulatedRole = "Sheriff"
	roleStatusLbl.Text = "Modo de rol: Sheriff (Prueba/Local activa)"
end)

createButton(ventajasPage, "Priorizar Rol: Murderer (Prueba/Local)", "Set Murder", COLORS.AccentRed, function()
	simulatedRole = "Murderer"
	roleStatusLbl.Text = "Modo de rol: Murderer (Prueba/Local activa)"
end)

createButton(ventajasPage, "Volver a Rol Real del Servidor", "Auto Rol", COLORS.AccentGreen, function()
	simulatedRole = "Auto"
	roleStatusLbl.Text = "Modo de rol: Automático (el servidor asigna el rol)"
end)

-- Pestaña: MM2
createHeader(mm2Page, "Murder Mystery", "ESP, teletransportes y utilidades")

createToggle(mm2Page, "ESP Roles (Murderer / Sheriff / Innocent)", false, function(enabled)
	espRolesEnabled = enabled
	if not enabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr.Character then
				clearRoleVisuals(plr.Character)
			end
		end
	end
end)

createToggle(mm2Page, "ESP Arma Caída (Gun)", false, function(enabled)
	espGunEnabled = enabled
	if not enabled then
		local existing = Workspace:FindFirstChild("HelexiaGunESP")
		if existing then existing:Destroy() end
	end
end)

createButton(mm2Page, "Ir al Arma Caída Ahora", "TP Arma", COLORS.AccentGold, function()
	local gunPart = findDroppedGun()
	if gunPart then
		teleportToPart(gunPart)
	end
end)

createButton(mm2Page, "Ir con el Sheriff", "TP Sheriff", COLORS.AccentBlue, function()
	local _, hrp = findRolePlayer("Sheriff")
	if hrp then
		teleportToPart(hrp)
	end
end)

createButton(mm2Page, "Ir con el Murderer", "TP Murder", COLORS.AccentRed, function()
	local _, hrp = findRolePlayer("Murderer")
	if hrp then
		teleportToPart(hrp)
	end
end)

-- Pestaña: Jugador
createHeader(jugadorPage, "Jugador", "Movimiento y personaje")

createToggle(jugadorPage, "Velocidad Rápida (WalkSpeed 28)", false, function(enabled)
	speedLoopEnabled = enabled
	desiredWalkSpeed = enabled and 28 or 16
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = desiredWalkSpeed
	end
end)

createToggle(jugadorPage, "Salto Alto (JumpPower 72)", false, function(enabled)
	desiredJumpPower = enabled and 72 or 50
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = desiredJumpPower
	end
end)

createToggle(jugadorPage, "Salto Infinito", false, function(enabled)
	infJumpEnabled = enabled
end)

createToggle(jugadorPage, "Noclip (Atravesar paredes)", false, function(enabled)
	noclipEnabled = enabled
end)

-- Pestaña: Mundo
createHeader(mundoPage, "Mundo", "Iluminación y ambiente navideño")

createToggle(mundoPage, "FullBright (Ver claro)", false, function(enabled)
	if enabled then
		Lighting.Brightness = 2.5
		Lighting.ClockTime = 14
		Lighting.GlobalShadows = false
	else
		Lighting.Brightness = 1
		Lighting.GlobalShadows = true
	end
end)

createButton(mundoPage, "Clima Nevado (Nieve en el mapa)", "Activar Nieve", COLORS.AccentGreen, function()
	local existing = Workspace:FindFirstChild("HelexiaWorldSnow")
	if existing then existing:Destroy() end

	local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
	local center = hrp and hrp.Position or Vector3.new(0, 30, 0)

	local emitterPart = Instance.new("Part")
	emitterPart.Name = "HelexiaWorldSnow"
	emitterPart.Anchored = true
	emitterPart.CanCollide = false
	emitterPart.Transparency = 1
	emitterPart.Size = Vector3.new(120, 2, 120)
	emitterPart.Position = center + Vector3.new(0, 45, 0)
	emitterPart.Parent = Workspace

	local pe = Instance.new("ParticleEmitter")
	pe.Rate = 45
	pe.Lifetime = NumberRange.new(4, 7)
	pe.Speed = NumberRange.new(6, 12)
	pe.SpreadAngle = Vector2.new(25, 25)
	pe.VelocityInheritance = 0
	pe.Size = NumberSequence.new(0.45)
	pe.Parent = emitterPart
end)

-- Buscador lateral
SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(SearchBox.Text)
	for _, page in pairs(pages) do
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("Frame") and child.Name ~= "Estadisticas" and child.Name ~= "Perfil" then
				if q == "" then
					child.Visible = true
				else
					child.Visible = string.find(string.lower(child.Name), q) ~= nil
				end
			end
		end
	end
end)

selectTab("Inicio")

-- ==========================================
-- 4. ARRASTRAR BOTÓN FLOTANTE Y MENÚ
-- ==========================================
local function makeDraggable(dragTarget, handle)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = dragTarget.Position
			dragInput = input

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			dragInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == dragInput then
			local delta = input.Position - dragStart
			dragTarget.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

makeDraggable(FloatingBtn, FloatingBtn)
makeDraggable(MainMenu, TopBar)

FloatingBtn.MouseButton1Click:Connect(function()
	MainMenu.Visible = not MainMenu.Visible
end)

MinBtn.MouseButton1Click:Connect(function()
	MainMenu.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
	MainMenu.Visible = false
end)

UserInputService.JumpRequest:Connect(function()
	if infJumpEnabled and LocalPlayer.Character then
		local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

-- ==========================================
-- 5. BUCLE EN TIEMPO REAL
-- ==========================================
local frameCounter = 0
local lastTick = os.clock()

RunService.RenderStepped:Connect(function()
	frameCounter += 1
	local now = os.clock()
	if now - lastTick >= 0.5 then
		local fps = math.floor(frameCounter / (now - lastTick))
		fpsVal.Text = tostring(fps)
		playersVal.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local ok, pingSec = pcall(function()
			return LocalPlayer:GetNetworkPing()
		end)
		if ok and typeof(pingSec) == "number" then
			pingVal.Text = tostring(math.floor(pingSec * 1000)) .. " ms"
		else
			pingVal.Text = "N/A"
		end

		frameCounter = 0
		lastTick = now
	end

	-- Aviso al cambiar de rol
	local currentRole = getPlayerRole(LocalPlayer)
	if roleAlertEnabled and currentRole ~= lastKnownRole then
		lastKnownRole = currentRole
		if currentRole == "Murderer" or currentRole == "Sheriff" then
			pcall(function()
				game:GetService("StarterGui"):SetCore("SendNotification", {
					Title = "Helexia Hub V 0.0.2 🎄",
					Text = "¡Te tocó el rol de " .. currentRole .. "!",
					Duration = 4,
				})
			end)
		end
	end

	-- ESP roles
	if espRolesEnabled then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				applyRoleVisuals(plr)
			end
		end
	end

	-- Arma caída y Auto TP Arma Sheriff
	local droppedGun = findDroppedGun()
	if espGunEnabled then
		local marker = Workspace:FindFirstChild("HelexiaGunESP")
		if droppedGun then
			if not marker then
				marker = Instance.new("BillboardGui")
				marker.Name = "HelexiaGunESP"
				marker.Size = UDim2.new(0, 95, 0, 24)
				marker.AlwaysOnTop = true
				marker.Parent = Workspace

				local lbl = Instance.new("TextLabel")
				lbl.Size = UDim2.new(1, 0, 1, 0)
				lbl.BackgroundTransparency = 1
				lbl.Font = Enum.Font.GothamBold
				lbl.TextSize = 13
				lbl.TextColor3 = COLORS.AccentGold
				lbl.TextStrokeTransparency = 0.2
				lbl.Text = "🔫 ARMA SHERIFF"
				lbl.Parent = marker
			end
			marker.Adornee = droppedGun
		elseif marker then
			marker.Adornee = nil
		end
	end

	if autoTpGunEnabled and droppedGun then
		local char = LocalPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if hrp and (hrp.Position - droppedGun.Position).Magnitude > 4 then
			teleportToPart(droppedGun)
		end
	end

	-- Ventaja Sheriff: si ve al Murderer, apunta y dispara
	local myChar = LocalPlayer.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	if sheriffAutoShootEnabled and myHrp and (now - lastShotTime) >= 0.45 then
		local _, murderHrp = findRolePlayer("Murderer")
		if murderHrp and hasLineOfSight(myHrp.Position + Vector3.new(0, 1.5, 0), murderHrp.Position + Vector3.new(0, 1.2, 0), myChar) then
			lastShotTime = now
			aimAndTriggerTool("sheriff", murderHrp)
		end
	end

	-- Ventaja Murderer: si ve al Sheriff, apunta y lanza el cuchillo
	if murderAutoKnifeEnabled and myHrp and (now - lastThrowTime) >= 0.55 then
		local _, sheriffHrp = findRolePlayer("Sheriff")
		if sheriffHrp and hasLineOfSight(myHrp.Position + Vector3.new(0, 1.5, 0), sheriffHrp.Position + Vector3.new(0, 1.2, 0), myChar) then
			lastThrowTime = now
			aimAndTriggerTool("murder", sheriffHrp)
		end
	end

	-- Velocidad constante
	if speedLoopEnabled and myChar then
		local hum = myChar:FindFirstChildOfClass("Humanoid")
		if hum and hum.WalkSpeed ~= desiredWalkSpeed then
			hum.WalkSpeed = desiredWalkSpeed
		end
	end
end)

RunService.Stepped:Connect(function()
	if noclipEnabled and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

-- ==========================================
-- 6. EJECUTAR ANIMACIÓN DE 5 SEGUNDOS
-- ==========================================
task.spawn(function()
	local barTween = TweenService:Create(
		ProgressFill,
		TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)
	barTween:Play()

	task.wait(5)
	snowRunning = false

	local fadeTween = TweenService:Create(
		IntroFrame,
		TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = UDim2.new(0.5, -155, -0.3, 0) }
	)
	fadeTween:Play()
	fadeTween.Completed:Wait()
	IntroFrame:Destroy()

	FloatingBtn.Visible = true
end)
