-- Helexia Hub V 0.0.2 | Hecho por Polot
-- Optimizado para PC y Móvil (Delta) | Sin lag

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Workspace = game:GetService("Workspace")
local VirtualInputManager = game:GetService("VirtualInputManager")

local LocalPlayer = Players.LocalPlayer

-- Evitar menús duplicados al re-ejecutar
local existingGui = LocalPlayer:FindFirstChild("PlayerGui") and LocalPlayer.PlayerGui:FindFirstChild("HelexiaHub_V002")
if existingGui then
	existingGui:Destroy()
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HelexiaHub_V002"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Colores navideños sobrios (oscuros + rojo, verde y dorado)
local PALETTE = {
	MainBg = Color3.fromRGB(22, 26, 36),
	SideBg = Color3.fromRGB(17, 20, 29),
	CardBg = Color3.fromRGB(29, 35, 49),
	Line = Color3.fromRGB(62, 75, 102),
	Red = Color3.fromRGB(212, 54, 64),
	Green = Color3.fromRGB(46, 170, 98),
	Gold = Color3.fromRGB(245, 196, 66),
	Blue = Color3.fromRGB(68, 148, 255),
	Text = Color3.fromRGB(242, 246, 252),
	SubText = Color3.fromRGB(154, 165, 188),
}

local function round(obj, px)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, px or 8)
	c.Parent = obj
	return c
end

local function border(obj, color, thick)
	local s = Instance.new("UIStroke")
	s.Color = color or PALETTE.Line
	s.Thickness = thick or 1.2
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
	return s
end

-- ==========================================
-- 1. ANIMACIÓN INICIAL (5 SEGUNDOS)
-- ==========================================
local IntroCard = Instance.new("Frame")
IntroCard.Name = "HelexiaIntro"
IntroCard.Size = UDim2.new(0, 305, 0, 170)
IntroCard.Position = UDim2.new(0.5, -152.5, 0.18, 0)
IntroCard.BackgroundColor3 = PALETTE.MainBg
IntroCard.ClipsDescendants = true
IntroCard.Parent = ScreenGui
round(IntroCard, 14)
border(IntroCard, PALETTE.Gold, 2)

local IntroGrad = Instance.new("UIGradient")
IntroGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 18, 26)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(22, 28, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 46, 32)),
})
IntroGrad.Rotation = 30
IntroGrad.Parent = IntroCard

local TopLights = Instance.new("Frame")
TopLights.Size = UDim2.new(1, 0, 0, 6)
TopLights.BorderSizePixel = 0
TopLights.Parent = IntroCard

local LightsGrad = Instance.new("UIGradient")
LightsGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, PALETTE.Red),
	ColorSequenceKeypoint.new(0.25, PALETTE.Gold),
	ColorSequenceKeypoint.new(0.5, PALETTE.Green),
	ColorSequenceKeypoint.new(0.75, PALETTE.Gold),
	ColorSequenceKeypoint.new(1, PALETTE.Red),
})
LightsGrad.Parent = TopLights

local IntroTitle = Instance.new("TextLabel")
IntroTitle.Size = UDim2.new(1, -16, 0, 34)
IntroTitle.Position = UDim2.new(0, 8, 0, 22)
IntroTitle.BackgroundTransparency = 1
IntroTitle.Font = Enum.Font.GothamBlack
IntroTitle.TextSize = 23
IntroTitle.TextColor3 = PALETTE.Text
IntroTitle.Text = "🎄 Helexia Hub 🎄"
IntroTitle.Parent = IntroCard

local IntroVersion = Instance.new("TextLabel")
IntroVersion.Size = UDim2.new(1, -16, 0, 22)
IntroVersion.Position = UDim2.new(0, 8, 0, 58)
IntroVersion.BackgroundTransparency = 1
IntroVersion.Font = Enum.Font.GothamBold
IntroVersion.TextSize = 15
IntroVersion.TextColor3 = PALETTE.Gold
IntroVersion.Text = "V 0.0.2"
IntroVersion.Parent = IntroCard

local IntroAuthor = Instance.new("TextLabel")
IntroAuthor.Size = UDim2.new(1, -16, 0, 22)
IntroAuthor.Position = UDim2.new(0, 8, 0, 82)
IntroAuthor.BackgroundTransparency = 1
IntroAuthor.Font = Enum.Font.GothamSemibold
IntroAuthor.TextSize = 14
IntroAuthor.TextColor3 = Color3.fromRGB(165, 242, 198)
IntroAuthor.Text = "Hecho por Polot"
IntroAuthor.Parent = IntroCard

local BarBack = Instance.new("Frame")
BarBack.Size = UDim2.new(0.84, 0, 0, 8)
BarBack.Position = UDim2.new(0.08, 0, 0, 128)
BarBack.BackgroundColor3 = PALETTE.CardBg
BarBack.Parent = IntroCard
round(BarBack, 99)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.BackgroundColor3 = PALETTE.Red
BarFill.Parent = BarBack
round(BarFill, 99)

local BarGrad = Instance.new("UIGradient")
BarGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, PALETTE.Red),
	ColorSequenceKeypoint.new(0.5, PALETTE.Gold),
	ColorSequenceKeypoint.new(1, PALETTE.Green),
})
BarGrad.Parent = BarFill

-- ==========================================
-- 2. BOTÓN FLOTANTE ARRASTRABLE ("HH" / "Helexia")
-- ==========================================
local FloatBtn = Instance.new("TextButton")
FloatBtn.Name = "HelexiaFloatButton"
FloatBtn.Size = UDim2.new(0, 76, 0, 56)
FloatBtn.Position = UDim2.new(0.04, 0, 0.54, 0)
FloatBtn.BackgroundColor3 = PALETTE.CardBg
FloatBtn.Text = ""
FloatBtn.AutoButtonColor = false
FloatBtn.Visible = false
FloatBtn.Parent = ScreenGui
round(FloatBtn, 12)
border(FloatBtn, PALETTE.Gold, 1.8)

local HHText = Instance.new("TextLabel")
HHText.Size = UDim2.new(1, 0, 0, 28)
HHText.Position = UDim2.new(0, 0, 0, 3)
HHText.BackgroundTransparency = 1
HHText.Font = Enum.Font.GothamBlack
HHText.TextSize = 20
HHText.TextColor3 = PALETTE.Red
HHText.Text = "HH"
HHText.Parent = FloatBtn

local HelexiaText = Instance.new("TextLabel")
HelexiaText.Size = UDim2.new(1, 0, 0, 18)
HelexiaText.Position = UDim2.new(0, 0, 0, 30)
HelexiaText.BackgroundTransparency = 1
HelexiaText.Font = Enum.Font.GothamBold
HelexiaText.TextSize = 11
HelexiaText.TextColor3 = PALETTE.Text
HelexiaText.Text = "Helexia"
HelexiaText.Parent = FloatBtn

-- ==========================================
-- 3. VENTANA PRINCIPAL (ADAPTADA PC Y MÓVIL)
-- ==========================================
local Window = Instance.new("Frame")
Window.Name = "MainWindow"
Window.Size = UDim2.new(0, 565, 0, 335)
Window.Position = UDim2.new(0.5, -282.5, 0.5, -167.5)
Window.BackgroundColor3 = PALETTE.MainBg
Window.Visible = false
Window.ClipsDescendants = true
Window.Parent = ScreenGui
round(Window, 12)
border(Window, PALETTE.Line, 1.5)

local Scale = Instance.new("UIScale")
local function updateScale()
	local cam = Workspace.CurrentCamera
	if not cam then return end
	local vp = cam.ViewportSize
	local fitX = (vp.X - 24) / 565
	local fitY = (vp.Y - 24) / 335
	Scale.Scale = math.clamp(math.min(fitX, fitY, 1), 0.58, 1)
end
updateScale()
Scale.Parent = Window

local TopBar = Instance.new("Frame")
TopBar.Size = UDim2.new(1, 0, 0, 38)
TopBar.BackgroundColor3 = PALETTE.SideBg
TopBar.BorderSizePixel = 0
TopBar.Parent = Window

local Dot = Instance.new("Frame")
Dot.Size = UDim2.new(0, 8, 0, 8)
Dot.Position = UDim2.new(0, 14, 0.5, -4)
Dot.BackgroundColor3 = PALETTE.Green
Dot.Parent = TopBar
round(Dot, 99)

local TitleBarText = Instance.new("TextLabel")
TitleBarText.Size = UDim2.new(1, -110, 1, 0)
TitleBarText.Position = UDim2.new(0, 30, 0, 0)
TitleBarText.BackgroundTransparency = 1
TitleBarText.Font = Enum.Font.GothamBold
TitleBarText.TextSize = 13
TitleBarText.TextXAlignment = Enum.TextXAlignment.Left
TitleBarText.TextColor3 = PALETTE.Text
TitleBarText.Text = "HELEXIA HUB  V 0.0.2  🎄"
TitleBarText.Parent = TopBar

local MinBtn = Instance.new("TextButton")
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -68, 0.5, -12)
MinBtn.BackgroundColor3 = PALETTE.CardBg
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextSize = 13
MinBtn.TextColor3 = PALETTE.Text
MinBtn.Text = "—"
MinBtn.Parent = TopBar
round(MinBtn, 6)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 28, 0, 24)
CloseBtn.Position = UDim2.new(1, -35, 0.5, -12)
CloseBtn.BackgroundColor3 = PALETTE.CardBg
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextSize = 13
CloseBtn.TextColor3 = PALETTE.Text
CloseBtn.Text = "✕"
CloseBtn.Parent = TopBar
round(CloseBtn, 6)

local LeftPanel = Instance.new("Frame")
LeftPanel.Size = UDim2.new(0, 158, 1, -38)
LeftPanel.Position = UDim2.new(0, 0, 0, 38)
LeftPanel.BackgroundColor3 = PALETTE.SideBg
LeftPanel.BorderSizePixel = 0
LeftPanel.Parent = Window

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -16, 0, 28)
SearchInput.Position = UDim2.new(0, 8, 0, 8)
SearchInput.BackgroundColor3 = PALETTE.CardBg
SearchInput.Font = Enum.Font.Gotham
SearchInput.TextSize = 12
SearchInput.TextColor3 = PALETTE.Text
SearchInput.PlaceholderText = "Buscar opciones..."
SearchInput.PlaceholderColor3 = PALETTE.SubText
SearchInput.Text = ""
SearchInput.ClearTextOnFocus = false
SearchInput.Parent = LeftPanel
round(SearchInput, 7)
border(SearchInput, PALETTE.Line, 1)

local TabScroll = Instance.new("ScrollingFrame")
TabScroll.Name = "TabsScroll"
TabScroll.Size = UDim2.new(1, -10, 1, -72)
TabScroll.Position = UDim2.new(0, 6, 0, 42)
TabScroll.BackgroundTransparency = 1
TabScroll.ScrollBarThickness = 4
TabScroll.ScrollBarImageColor3 = PALETTE.Gold
TabScroll.ScrollingDirection = Enum.ScrollingDirection.Y
TabScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
TabScroll.Parent = LeftPanel

local TabList = Instance.new("UIListLayout")
TabList.Padding = UDim.new(0, 5)
TabList.Parent = TabScroll

TabList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	TabScroll.CanvasSize = UDim2.new(0, 0, 0, TabList.AbsoluteContentSize.Y + 12)
end)

local FooterTag = Instance.new("TextLabel")
FooterTag.Size = UDim2.new(1, -12, 0, 24)
FooterTag.Position = UDim2.new(0, 6, 1, -26)
FooterTag.BackgroundTransparency = 1
FooterTag.Font = Enum.Font.Gotham
FooterTag.TextSize = 10.5
FooterTag.TextXAlignment = Enum.TextXAlignment.Left
FooterTag.TextColor3 = PALETTE.SubText
FooterTag.Text = "V 0.0.2 • Hecho por Polot"
FooterTag.Parent = LeftPanel

local RightPanel = Instance.new("Frame")
RightPanel.Size = UDim2.new(1, -168, 1, -46)
RightPanel.Position = UDim2.new(0, 163, 0, 42)
RightPanel.BackgroundColor3 = PALETTE.MainBg
RightPanel.BorderSizePixel = 0
RightPanel.Parent = Window

-- ==========================================
-- 4. CONSTRUCTORES DE UI (CON SCROLL)
-- ==========================================
local pages = {}
local tabItems = {}

local function openTab(name)
	for n, p in pairs(pages) do
		p.Visible = (n == name)
		if n == name then
			p.CanvasPosition = Vector2.new(0, 0)
		end
	end
	for n, item in pairs(tabItems) do
		local active = (n == name)
		item.Btn.BackgroundColor3 = active and PALETTE.CardBg or Color3.fromRGB(0, 0, 0)
		item.Btn.BackgroundTransparency = active and 0 or 1
		item.Lbl.TextColor3 = active and PALETTE.Text or PALETTE.SubText
		item.Ind.Visible = active
	end
end

local function makeTab(name, icon, accent)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -6, 0, 33)
	btn.BackgroundTransparency = 1
	btn.Text = ""
	btn.AutoButtonColor = false
	btn.Parent = TabScroll
	round(btn, 8)

	local ic = Instance.new("TextLabel")
	ic.Size = UDim2.new(0, 24, 1, 0)
	ic.Position = UDim2.new(0, 6, 0, 0)
	ic.BackgroundTransparency = 1
	ic.Font = Enum.Font.GothamBold
	ic.TextSize = 14
	ic.TextColor3 = accent or PALETTE.Gold
	ic.Text = icon
	ic.Parent = btn

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -42, 1, 0)
	lbl.Position = UDim2.new(0, 32, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12.5
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = PALETTE.SubText
	lbl.Text = name
	lbl.Parent = btn

	local ind = Instance.new("Frame")
	ind.Size = UDim2.new(0, 6, 0, 6)
	ind.Position = UDim2.new(1, -12, 0.5, -3)
	ind.BackgroundColor3 = accent or PALETTE.Red
	ind.Visible = false
	ind.Parent = btn
	round(ind, 99)

	local scroll = Instance.new("ScrollingFrame")
	scroll.Name = name .. "_Page"
	scroll.Size = UDim2.new(1, 0, 1, 0)
	scroll.BackgroundTransparency = 1
	scroll.ScrollBarThickness = 5
	scroll.ScrollBarImageColor3 = accent or PALETTE.Gold
	scroll.ScrollingDirection = Enum.ScrollingDirection.Y
	scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
	scroll.Visible = false
	scroll.Parent = RightPanel

	local pad = Instance.new("UIPadding")
	pad.PaddingRight = UDim.new(0, 8)
	pad.PaddingBottom = UDim.new(0, 12)
	pad.Parent = scroll

	local list = Instance.new("UIListLayout")
	list.Padding = UDim.new(0, 8)
	list.Parent = scroll

	list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		scroll.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 24)
	end)

	btn.MouseButton1Click:Connect(function()
		openTab(name)
	end)

	pages[name] = scroll
	tabItems[name] = { Btn = btn, Lbl = lbl, Ind = ind }
	return scroll
end

local function makeSection(page, title, desc)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(1, 0, 0, 44)
	box.BackgroundTransparency = 1
	box.Parent = page

	local t = Instance.new("TextLabel")
	t.Size = UDim2.new(1, 0, 0, 22)
	t.BackgroundTransparency = 1
	t.Font = Enum.Font.GothamBold
	t.TextSize = 16.5
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = PALETTE.Text
	t.Text = title
	t.Parent = box

	local d = Instance.new("TextLabel")
	d.Size = UDim2.new(1, 0, 0, 18)
	d.Position = UDim2.new(0, 0, 0, 22)
	d.BackgroundTransparency = 1
	d.Font = Enum.Font.Gotham
	d.TextSize = 11.5
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.TextColor3 = PALETTE.SubText
	d.Text = desc
	d.Parent = box
end

local function makeToggle(page, text, initial, onChanged)
	local card = Instance.new("Frame")
	card.Name = text
	card.Size = UDim2.new(1, 0, 0, 38)
	card.BackgroundColor3 = PALETTE.CardBg
	card.Parent = page
	round(card, 8)
	border(card, PALETTE.Line, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -66, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = PALETTE.Text
	lbl.Text = text
	lbl.Parent = card

	local state = initial or false

	local sw = Instance.new("TextButton")
	sw.Size = UDim2.new(0, 44, 0, 22)
	sw.Position = UDim2.new(1, -54, 0.5, -11)
	sw.BackgroundColor3 = state and PALETTE.Green or Color3.fromRGB(58, 66, 86)
	sw.Text = ""
	sw.AutoButtonColor = false
	sw.Parent = card
	round(sw, 99)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 18, 0, 18)
	knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.Parent = sw
	round(knob, 99)

	sw.MouseButton1Click:Connect(function()
		state = not state
		sw.BackgroundColor3 = state and PALETTE.Green or Color3.fromRGB(58, 66, 86)
		knob.Position = state and UDim2.new(1, -20, 0.5, -9) or UDim2.new(0, 2, 0.5, -9)
		if onChanged then
			onChanged(state)
		end
	end)

	return card
end

local function makeAction(page, text, btnLabel, btnColor, onClick)
	local card = Instance.new("Frame")
	card.Name = text
	card.Size = UDim2.new(1, 0, 0, 38)
	card.BackgroundColor3 = PALETTE.CardBg
	card.Parent = page
	round(card, 8)
	border(card, PALETTE.Line, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -134, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 12
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = PALETTE.Text
	lbl.Text = text
	lbl.Parent = card

	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 112, 0, 26)
	btn.Position = UDim2.new(1, -122, 0.5, -13)
	btn.BackgroundColor3 = btnColor or PALETTE.Red
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11.5
	btn.TextColor3 = PALETTE.Text
	btn.Text = btnLabel
	btn.Parent = card
	round(btn, 6)

	btn.MouseButton1Click:Connect(function()
		if onClick then
			onClick()
		end
	end)

	return card
end

-- ==========================================
-- 5. LÓGICA DEL JUEGO (MURDER MYSTERY)
-- ==========================================
local espPlayers = false
local espDroppedGun = false
local autoTpOnSheriffDeath = false

local murderAutoThrowAny = false
local murderSilentChase = false
local sheriffAutoShootAny = false
local sheriffAutoEquip = false

local walkSpeedVal = 16
local jumpPowerVal = 50
local keepSpeed = false
local noclipOn = false
local infJumpOn = false

local lastTpPosition = nil
local tpCooldown = 0
local lastAttackTime = 0

local function findRoleTool(container, roleKind)
	if not container then return nil end
	for _, item in ipairs(container:GetChildren()) do
		if item:IsA("Tool") then
			local n = string.lower(item.Name)
			if roleKind == "murder" and (n == "knife" or string.find(n, "knife") or string.find(n, "murder")) then
				return item
			elseif roleKind == "sheriff" and (n == "gun" or n == "revolver" or string.find(n, "gun") or string.find(n, "sheriff")) then
				return item
			end
		end
	end
	return nil
end

local function getRole(plr)
	local char = plr.Character
	local pack = plr:FindFirstChildOfClass("Backpack")
	if findRoleTool(char, "murder") or findRoleTool(pack, "murder") then
		return "Murderer"
	elseif findRoleTool(char, "sheriff") or findRoleTool(pack, "sheriff") then
		return "Sheriff"
	end
	return "Innocent"
end

local function getAliveTarget(targetRole)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and getRole(plr) == targetRole then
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

local function clearEsp(char)
	if not char then return end
	local h = char:FindFirstChild("HelexiaESP")
	if h then h:Destroy() end
	local head = char:FindFirstChild("Head")
	if head then
		local t = head:FindFirstChild("HelexiaTag")
		if t then t:Destroy() end
	end
end

local function refreshPlayerEsp(plr)
	if plr == LocalPlayer or not plr.Character then return end
	local char = plr.Character
	local head = char:FindFirstChild("Head")
	if not head then return end

	local role = getRole(plr)
	local col = Color3.fromRGB(72, 210, 112)
	if role == "Murderer" then
		col = Color3.fromRGB(235, 55, 65)
	elseif role == "Sheriff" then
		col = Color3.fromRGB(68, 148, 255)
	end

	local h = char:FindFirstChild("HelexiaESP")
	if not h then
		h = Instance.new("Highlight")
		h.Name = "HelexiaESP"
		h.FillTransparency = 0.65
		h.OutlineTransparency = 0.1
		h.Parent = char
	end
	h.FillColor = col
	h.OutlineColor = col

	local tag = head:FindFirstChild("HelexiaTag")
	if not tag then
		tag = Instance.new("BillboardGui")
		tag.Name = "HelexiaTag"
		tag.Size = UDim2.new(0, 130, 0, 24)
		tag.StudsOffset = Vector3.new(0, 2.3, 0)
		tag.AlwaysOnTop = true
		tag.Parent = head

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Txt"
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 1
		lbl.Font = Enum.Font.GothamBold
		lbl.TextSize = 12.5
		lbl.TextStrokeTransparency = 0.25
		lbl.Parent = tag
	end
	local lbl = tag:FindFirstChild("Txt")
	if lbl then
		lbl.Text = plr.Name .. " [" .. role .. "]"
		lbl.TextColor3 = col
	end
end

-- Busca el arma caída del Sheriff con cualquier nombre común
local GUN_NAME_TOKENS = { "gun", "revolver", "pistol", "sheriff", "deagle", "blaster" }

local function nameMatchesGun(objName)
	local n = string.lower(objName)
	for _, token in ipairs(GUN_NAME_TOKENS) do
		if string.find(n, token, 1, true) then
			return true
		end
	end
	return false
end

local function extractPartFromGunObject(obj)
	if not obj then return nil end
	if obj:IsA("BasePart") then
		return obj
	elseif obj:IsA("Tool") or obj:IsA("Model") then
		return obj:FindFirstChild("Handle")
			or obj:FindFirstChild("Gun")
			or obj:FindFirstChildWhichIsA("BasePart", true)
	end
	return nil
end

local function isInsideAnyPlayer(inst)
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and inst:IsDescendantOf(plr.Character) then
			return true
		end
		local pack = plr:FindFirstChildOfClass("Backpack")
		if pack and inst:IsDescendantOf(pack) then
			return true
		end
	end
	return false
end

local function findDroppedGunPart()
	-- 1. Revisión rápida en hijos directos y contenedores comunes del mapa
	local containers = { Workspace }
	for _, child in ipairs(Workspace:GetChildren()) do
		if child:IsA("Folder") or child:IsA("Model") then
			table.insert(containers, child)
		end
	end

	for _, container in ipairs(containers) do
		for _, obj in ipairs(container:GetChildren()) do
			if not isInsideAnyPlayer(obj) and obj.Name ~= "HelexiaGunMarker" then
				if (obj:IsA("BasePart") or obj:IsA("Tool") or obj:IsA("Model")) and nameMatchesGun(obj.Name) then
					local p = extractPartFromGunObject(obj)
					if p then return p end
				end
			end
		end
	end

	-- 2. Respaldo en descendientes si está anidada en un sub-modelo
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if not isInsideAnyPlayer(obj) and obj.Name ~= "HelexiaGunMarker" then
			if (obj:IsA("BasePart") or obj:IsA("Tool") or obj:IsA("Model")) and nameMatchesGun(obj.Name) then
				local p = extractPartFromGunObject(obj)
				if p then return p end
			end
		end
	end

	return nil
end

local function tpToPart(part)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if hrp and part then
		hrp.CFrame = part.CFrame + Vector3.new(0, 2.5, 0)
	end
end

-- Disparo/lanzamiento hacia el objetivo sin bloquearse por paredes
local function triggerAttackToward(roleKind, targetHrp)
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not (char and hrp and hum and targetHrp) then return end

	local pack = LocalPlayer:FindFirstChildOfClass("Backpack")
	local tool = findRoleTool(char, roleKind) or findRoleTool(pack, roleKind)
	if not tool then return end

	if tool.Parent ~= char then
		hum:EquipTool(tool)
	end

	local aimPos = targetHrp.Position + Vector3.new(0, 0.6, 0)
	local flatLook = Vector3.new(aimPos.X, hrp.Position.Y, aimPos.Z)
	hrp.CFrame = CFrame.lookAt(hrp.Position, flatLook)

	local cam = Workspace.CurrentCamera
	if cam then
		cam.CFrame = CFrame.lookAt(cam.CFrame.Position, aimPos)
	end

	-- Disparar eventos remotos internos de la herramienta si existen (útil cuando la bala atraviesa o usa origen/destino)
	for _, desc in ipairs(tool:GetDescendants()) do
		if desc:IsA("RemoteEvent") then
			pcall(function()
				desc:FireServer(aimPos, targetHrp)
			end)
			pcall(function()
				desc:FireServer(targetHrp.Position)
			end)
		end
	end

	pcall(function()
		tool:Activate()
	end)

	if VirtualInputManager and cam then
		local cx = cam.ViewportSize.X * 0.5
		local cy = cam.ViewportSize.Y * 0.5
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, true, game, 1)
			task.delay(0.03, function()
				pcall(function()
					VirtualInputManager:SendMouseButtonEvent(cx, cy, 0, false, game, 1)
				end)
			end)
		end)
	end
end

-- ==========================================
-- 6. PESTAÑAS DEL MENÚ
-- ==========================================
local inicioPage = makeTab("Inicio", "🏠", PALETTE.Gold)
local murderPage = makeTab("Murder", "🔪", PALETTE.Red)
local sheriffPage = makeTab("Sheriff", "🔫", PALETTE.Blue)
local jugadorPage = makeTab("Jugador", "👤", PALETTE.Green)

-- Pestaña: Inicio
makeSection(inicioPage, "Inicio", "Estado del servidor • Edición Navidad 🎄")

local ProfileBox = Instance.new("Frame")
ProfileBox.Name = "Perfil"
ProfileBox.Size = UDim2.new(1, 0, 0, 80)
ProfileBox.BackgroundColor3 = PALETTE.CardBg
ProfileBox.Parent = inicioPage
round(ProfileBox, 10)
border(ProfileBox, PALETTE.Line, 1)

local Avatar = Instance.new("ImageLabel")
Avatar.Size = UDim2.new(0, 54, 0, 54)
Avatar.Position = UDim2.new(0, 12, 0.5, -27)
Avatar.BackgroundColor3 = PALETTE.SideBg
Avatar.Image = "rbxthumb://type=AvatarHeadShot&id=" .. LocalPlayer.UserId .. "&w=150&h=150"
Avatar.Parent = ProfileBox
round(Avatar, 99)

local DispName = Instance.new("TextLabel")
DispName.Size = UDim2.new(1, -82, 0, 22)
DispName.Position = UDim2.new(0, 76, 0, 13)
DispName.BackgroundTransparency = 1
DispName.Font = Enum.Font.GothamBold
DispName.TextSize = 15
DispName.TextXAlignment = Enum.TextXAlignment.Left
DispName.TextColor3 = PALETTE.Text
DispName.Text = LocalPlayer.DisplayName
DispName.Parent = ProfileBox

local UserHandle = Instance.new("TextLabel")
UserHandle.Size = UDim2.new(1, -82, 0, 18)
UserHandle.Position = UDim2.new(0, 76, 0, 34)
UserHandle.BackgroundTransparency = 1
UserHandle.Font = Enum.Font.Gotham
UserHandle.TextSize = 12
UserHandle.TextXAlignment = Enum.TextXAlignment.Left
UserHandle.TextColor3 = PALETTE.SubText
UserHandle.Text = "@" .. LocalPlayer.Name
UserHandle.Parent = ProfileBox

local HubInfo = Instance.new("TextLabel")
HubInfo.Size = UDim2.new(1, -82, 0, 18)
HubInfo.Position = UDim2.new(0, 76, 0, 52)
HubInfo.BackgroundTransparency = 1
HubInfo.Font = Enum.Font.GothamSemibold
HubInfo.TextSize = 11.5
HubInfo.TextXAlignment = Enum.TextXAlignment.Left
HubInfo.TextColor3 = PALETTE.Green
HubInfo.Text = "Helexia Hub V 0.0.2 • Hecho por Polot"
HubInfo.Parent = ProfileBox

local StatsRow = Instance.new("Frame")
StatsRow.Name = "Stats"
StatsRow.Size = UDim2.new(1, 0, 0, 60)
StatsRow.BackgroundTransparency = 1
StatsRow.Parent = inicioPage

local StatsLayout = Instance.new("UIListLayout")
StatsLayout.FillDirection = Enum.FillDirection.Horizontal
StatsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
StatsLayout.Padding = UDim.new(0, 8)
StatsLayout.Parent = StatsRow

local function makeStat(label)
	local frame = Instance.new("Frame")
	frame.Size = UDim2.new(0.32, 0, 1, 0)
	frame.BackgroundColor3 = PALETTE.CardBg
	frame.Parent = StatsRow
	round(frame, 8)
	border(frame, PALETTE.Line, 1)

	local val = Instance.new("TextLabel")
	val.Size = UDim2.new(1, 0, 0, 26)
	val.Position = UDim2.new(0, 0, 0, 6)
	val.BackgroundTransparency = 1
	val.Font = Enum.Font.GothamBold
	val.TextSize = 15
	val.TextColor3 = PALETTE.Text
	val.Text = "--"
	val.Parent = frame

	local cap = Instance.new("TextLabel")
	cap.Size = UDim2.new(1, 0, 0, 16)
	cap.Position = UDim2.new(0, 0, 0, 35)
	cap.BackgroundTransparency = 1
	cap.Font = Enum.Font.GothamBold
	cap.TextSize = 10
	cap.TextColor3 = PALETTE.SubText
	cap.Text = label
	cap.Parent = frame

	return val
end

local fpsLbl = makeStat("FPS")
local pingLbl = makeStat("PING")
local playersLbl = makeStat("JUGADORES")

-- Pestaña: Murder
makeSection(murderPage, "Ventajas Murder", "Lanzar cuchillo al Sheriff, seguimiento y ESP")

makeToggle(murderPage, "Lanzar Cuchillo al Sheriff (Sin Paredes)", false, function(on)
	murderAutoThrowAny = on
end)

makeToggle(murderPage, "Seguir al Sheriff Automáticamente", false, function(on)
	murderSilentChase = on
end)

makeToggle(murderPage, "ESP Roles (Ver dónde está el Sheriff)", false, function(on)
	espPlayers = on
	if not on then
		for _, p in ipairs(Players:GetPlayers()) do
			clearEsp(p.Character)
		end
	end
end)

makeAction(murderPage, "Teletransportarse al Sheriff", "TP Sheriff", PALETTE.Red, function()
	local _, hrp = getAliveTarget("Sheriff")
	if hrp then
		tpToPart(hrp)
	end
end)

-- Pestaña: Sheriff
makeSection(sheriffPage, "Ventajas Sheriff", "Disparo al Murderer y Auto TP al arma caída")

makeToggle(sheriffPage, "Disparar al Murderer (Sin Paredes)", false, function(on)
	sheriffAutoShootAny = on
end)

makeToggle(sheriffPage, "Auto Equipar Arma del Sheriff", false, function(on)
	sheriffAutoEquip = on
end)

makeToggle(sheriffPage, "Auto TP Arma Sheriff (Cualquier Nombre)", false, function(on)
	autoTpOnSheriffDeath = on
	lastTpPosition = nil
end)

makeToggle(sheriffPage, "ESP Arma Caída (Gun)", false, function(on)
	espDroppedGun = on
	if not on then
		local m = Workspace:FindFirstChild("HelexiaGunMarker")
		if m then m:Destroy() end
	end
end)

makeAction(sheriffPage, "Teletransportarse al Arma Caída", "TP Arma", PALETTE.Gold, function()
	local part = findDroppedGunPart()
	if part then
		tpToPart(part)
	end
end)

makeAction(sheriffPage, "Teletransportarse al Murderer", "TP Murder", PALETTE.Blue, function()
	local _, hrp = getAliveTarget("Murderer")
	if hrp then
		tpToPart(hrp)
	end
end)

-- Pestaña: Jugador
makeSection(jugadorPage, "Jugador", "Velocidad, salto y movimiento")

makeToggle(jugadorPage, "Velocidad Rápida (WalkSpeed 28)", false, function(on)
	keepSpeed = on
	walkSpeedVal = on and 28 or 16
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = walkSpeedVal end
end)

makeToggle(jugadorPage, "Salto Alto (JumpPower 72)", false, function(on)
	jumpPowerVal = on and 72 or 50
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = jumpPowerVal
	end
end)

makeToggle(jugadorPage, "Salto Infinito", false, function(on)
	infJumpOn = on
end)

makeToggle(jugadorPage, "Noclip (Atravesar paredes)", false, function(on)
	noclipOn = on
end)

-- Filtrado en buscador lateral
SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
	local query = string.lower(SearchInput.Text)
	for _, page in pairs(pages) do
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("Frame") and child.Name ~= "Perfil" and child.Name ~= "Stats" then
				if query == "" then
					child.Visible = true
				else
					child.Visible = string.find(string.lower(child.Name), query) ~= nil
				end
			end
		end
	end
end)

openTab("Inicio")

-- ==========================================
-- 7. ARRASTRAR BOTÓN FLOTANTE Y MENÚ
-- ==========================================
local function enableDrag(target, handle)
	local dragging = false
	local activeInput = nil
	local startMouse = nil
	local startTargetPos = nil

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			activeInput = input
			startMouse = input.Position
			startTargetPos = target.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			activeInput = input
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and input == activeInput then
			local delta = input.Position - startMouse
			target.Position = UDim2.new(
				startTargetPos.X.Scale,
				startTargetPos.X.Offset + delta.X,
				startTargetPos.Y.Scale,
				startTargetPos.Y.Offset + delta.Y
			)
		end
	end)
end

enableDrag(FloatBtn, FloatBtn)
enableDrag(Window, TopBar)

FloatBtn.MouseButton1Click:Connect(function()
	Window.Visible = not Window.Visible
end)

MinBtn.MouseButton1Click:Connect(function()
	Window.Visible = false
end)

CloseBtn.MouseButton1Click:Connect(function()
	Window.Visible = false
end)

UserInputService.JumpRequest:Connect(function()
	if infJumpOn and LocalPlayer.Character then
		local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		if hum then
			hum:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

if Workspace.CurrentCamera then
	Workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale)
end

-- ==========================================
-- 8. BUCLE LIGERO SIN LAG
-- ==========================================
local frames = 0
local lastStats = os.clock()
local lastSlowCheck = 0

RunService.RenderStepped:Connect(function()
	frames += 1
	local now = os.clock()

	if now - lastStats >= 0.6 then
		fpsLbl.Text = tostring(math.floor(frames / (now - lastStats)))
		playersLbl.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local ok, ping = pcall(function()
			return LocalPlayer:GetNetworkPing()
		end)
		pingLbl.Text = (ok and typeof(ping) == "number") and (tostring(math.floor(ping * 1000)) .. " ms") or "N/A"

		frames = 0
		lastStats = now
	end

	local myChar = LocalPlayer.Character
	local myHrp = myChar and myChar:FindFirstChild("HumanoidRootPart")
	local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")

	if sheriffAutoEquip and myChar and myHum and myHum.Health > 0 then
		local pack = LocalPlayer:FindFirstChildOfClass("Backpack")
		local gun = findRoleTool(pack, "sheriff")
		if gun and not findRoleTool(myChar, "sheriff") then
			myHum:EquipTool(gun)
		end
	end

	-- Disparo automático del Sheriff al Murderer sin filtro de pared
	if sheriffAutoShootAny and myChar and myHrp and (now - lastAttackTime) >= 0.35 then
		local _, murderHrp = getAliveTarget("Murderer")
		if murderHrp then
			lastAttackTime = now
			triggerAttackToward("sheriff", murderHrp)
		end
	end

	-- Lanzamiento automático del Murderer al Sheriff sin filtro de pared
	if murderAutoThrowAny and myChar and myHrp and (now - lastAttackTime) >= 0.4 then
		local _, sheriffHrp = getAliveTarget("Sheriff")
		if sheriffHrp then
			lastAttackTime = now
			triggerAttackToward("murder", sheriffHrp)
		end
	end

	if murderSilentChase and myHrp and myHum and myHum.Health > 0 then
		local _, sheriffHrp = getAliveTarget("Sheriff")
		if sheriffHrp and (sheriffHrp.Position - myHrp.Position).Magnitude > 4 then
			myHum:MoveTo(sheriffHrp.Position)
		end
	end

	if keepSpeed and myHum and myHum.WalkSpeed ~= walkSpeedVal then
		myHum.WalkSpeed = walkSpeedVal
	end

	-- Chequeo periódico cada 0.25s para mantener cero lag
	if now - lastSlowCheck >= 0.25 then
		lastSlowCheck = now

		local droppedGun = findDroppedGunPart()

		if autoTpOnSheriffDeath and droppedGun and myHrp and (now - tpCooldown) >= 1.2 then
			local movedOrNew = (not lastTpPosition) or ((droppedGun.Position - lastTpPosition).Magnitude > 2.5)
			if movedOrNew and (myHrp.Position - droppedGun.Position).Magnitude > 4.5 then
				tpCooldown = now
				lastTpPosition = droppedGun.Position
				tpToPart(droppedGun)
			end
		elseif not droppedGun then
			lastTpPosition = nil
		end

		if espPlayers then
			for _, p in ipairs(Players:GetPlayers()) do
				if p ~= LocalPlayer then
					refreshPlayerEsp(p)
				end
			end
		end

		if espDroppedGun then
			local marker = Workspace:FindFirstChild("HelexiaGunMarker")
			if droppedGun then
				if not marker then
					marker = Instance.new("BillboardGui")
					marker.Name = "HelexiaGunMarker"
					marker.Size = UDim2.new(0, 100, 0, 24)
					marker.AlwaysOnTop = true
					marker.Parent = Workspace

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 1, 0)
					lbl.BackgroundTransparency = 1
					lbl.Font = Enum.Font.GothamBold
					lbl.TextSize = 12.5
					lbl.TextColor3 = PALETTE.Gold
					lbl.TextStrokeTransparency = 0.2
					lbl.Text = "🔫 ARMA SHERIFF"
					lbl.Parent = marker
				end
				marker.Adornee = droppedGun
			elseif marker then
				marker.Adornee = nil
			end
		end
	end
end)

RunService.Stepped:Connect(function()
	if noclipOn and LocalPlayer.Character then
		for _, part in ipairs(LocalPlayer.Character:GetChildren()) do
			if part:IsA("BasePart") then
				part.CanCollide = false
			end
		end
	end
end)

-- ==========================================
-- 9. EJECUTAR INTRO DE 5 SEGUNDOS
-- ==========================================
task.spawn(function()
	local tween = TweenService:Create(
		BarFill,
		TweenInfo.new(5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
		{ Size = UDim2.new(1, 0, 1, 0) }
	)
	tween:Play()

	task.wait(5)

	local exitTween = TweenService:Create(
		IntroCard,
		TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.In),
		{ Position = UDim2.new(0.5, -152.5, -0.3, 0) }
	)
	exitTween:Play()
	exitTween.Completed:Wait()
	IntroCard:Destroy()

	FloatBtn.Visible = true
end)
