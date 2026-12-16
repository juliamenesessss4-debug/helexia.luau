-- Helexia Hub V 0.0.2 | Hecho por Polot (Christmas Edition)
-- Compatible con Delta Executor (Touch) y PC

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

-- Elegir contenedor UI seguro en Delta / ejecutores
local function getUiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then
		return hui
	end
	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then
		return core
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local uiParent = getUiParent()

-- Limpiar ejecución anterior
pcall(function()
	if uiParent:FindFirstChild("HelexiaHub_V002") then
		uiParent.HelexiaHub_V002:Destroy()
	end
end)

-- Paleta Navideña + Estilo de la referencia
local Theme = {
	BgMain = Color3.fromRGB(16, 22, 34),
	BgSide = Color3.fromRGB(12, 17, 27),
	BgCard = Color3.fromRGB(22, 31, 48),
	Stroke = Color3.fromRGB(78, 120, 175),
	Red = Color3.fromRGB(218, 45, 55),
	Green = Color3.fromRGB(36, 168, 92),
	Snow = Color3.fromRGB(242, 249, 255),
	Gold = Color3.fromRGB(255, 204, 77),
	TextMain = Color3.fromRGB(245, 248, 252),
	TextMuted = Color3.fromRGB(155, 172, 198),
}

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thick, trans)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Stroke
	s.Thickness = thick or 1.2
	s.Transparency = trans or 0.3
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Arrastrar en Touch y Mouse sin bloquear el clic/toque
local function makeDraggable(dragHandle, target, onTap)
	local dragging = false
	local moved = false
	local startInput
	local startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			moved = false
			startInput = input.Position
			startPos = target.Position
		end
	end)

	dragHandle.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if dragging then
				dragging = false
				if not moved and onTap then
					onTap()
				end
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - startInput
			if delta.Magnitude > 7 then
				moved = true
			end
			target.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ScreenGui
local gui = Instance.new("ScreenGui")
gui.Name = "HelexiaHub_V002"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = uiParent

-- ==========================================
-- 1. ANIMACIÓN NAVIDEÑA DE 5 SEGUNDOS (NO TAPA TODA LA PANTALLA)
-- ==========================================
local intro = Instance.new("Frame")
intro.Name = "IntroBanner"
intro.Size = UDim2.new(0, 320, 0, 142)
intro.Position = UDim2.new(0.5, -160, 0.2, -71)
intro.BackgroundColor3 = Theme.BgMain
intro.BackgroundTransparency = 1
intro.ClipsDescendants = true
intro.Parent = gui
addCorner(intro, 16)
addStroke(intro, Theme.Red, 2, 0.1)

local introGrad = Instance.new("UIGradient")
introGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(25, 52, 40)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 26, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(62, 22, 30)),
})
introGrad.Rotation = 30
introGrad.Parent = intro

-- Luces navideñas arriba
local topLights = Instance.new("Frame")
topLights.Size = UDim2.new(1, 0, 0, 14)
topLights.BackgroundColor3 = Theme.Green
topLights.BorderSizePixel = 0
topLights.Parent = intro

for i = 1, 10 do
	local bulb = Instance.new("Frame")
	bulb.Size = UDim2.new(0, 8, 0, 8)
	bulb.Position = UDim2.new(i / 11, -4, 0.5, -4)
	bulb.BackgroundColor3 = (i % 2 == 0) and Theme.Red or Theme.Gold
	bulb.Parent = topLights
	addCorner(bulb, 99)
end

-- Nieve cayendo dentro del banner
for i = 1, 9 do
	local flake = Instance.new("TextLabel")
	flake.Text = "❄"
	flake.TextSize = math.random(12, 17)
	flake.TextColor3 = Theme.Snow
	flake.TextTransparency = 0.25
	flake.BackgroundTransparency = 1
	flake.Size = UDim2.new(0, 18, 0, 18)
	flake.Position = UDim2.new(math.random(8, 90) / 100, 0, -0.2, 0)
	flake.Parent = intro

	task.spawn(function()
		task.wait(math.random() * 1.2)
		while intro.Parent do
			flake.Position = UDim2.new(flake.Position.X.Scale, 0, -0.15, 0)
			local tw = TweenService:Create(flake, TweenInfo.new(2.2, Enum.EasingStyle.Linear), {
				Position = UDim2.new(flake.Position.X.Scale, 0, 1.05, 0)
			})
			tw:Play()
			tw.Completed:Wait()
		end
	end)
end

local lblHub = Instance.new("TextLabel")
lblHub.Text = "🎄 Helexia Hub 🎄"
lblHub.Font = Enum.Font.GothamBold
lblHub.TextSize = 21
lblHub.TextColor3 = Theme.Snow
lblHub.TextTransparency = 1
lblHub.BackgroundTransparency = 1
lblHub.Size = UDim2.new(1, -16, 0, 32)
lblHub.Position = UDim2.new(0, 8, 0, 22)
lblHub.Parent = intro

local lblVer = Instance.new("TextLabel")
lblVer.Text = "V 0.0.2  •  ❄️ Navidad"
lblVer.Font = Enum.Font.GothamSemibold
lblVer.TextSize = 14
lblVer.TextColor3 = Theme.Gold
lblVer.TextTransparency = 1
lblVer.BackgroundTransparency = 1
lblVer.Size = UDim2.new(1, -16, 0, 22)
lblVer.Position = UDim2.new(0, 8, 0, 55)
lblVer.Parent = intro

local lblAuthor = Instance.new("TextLabel")
lblAuthor.Text = "Hecho por Polot"
lblAuthor.Font = Enum.Font.GothamMedium
lblAuthor.TextSize = 13
lblAuthor.TextColor3 = Color3.fromRGB(165, 245, 195)
lblAuthor.TextTransparency = 1
lblAuthor.BackgroundTransparency = 1
lblAuthor.Size = UDim2.new(1, -16, 0, 22)
lblAuthor.Position = UDim2.new(0, 8, 0, 81)
lblAuthor.Parent = intro

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(0.84, 0, 0, 6)
barBg.Position = UDim2.new(0.08, 0, 1, -15)
barBg.BackgroundColor3 = Color3.fromRGB(36, 48, 70)
barBg.BorderSizePixel = 0
barBg.Parent = intro
addCorner(barBg, 99)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Theme.Red
barFill.BorderSizePixel = 0
barFill.Parent = barBg
addCorner(barFill, 99)

-- ==========================================
-- 2. BOTÓN FLOTANTE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "HelexiaFloatBtn"
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Size = UDim2.new(0, 76, 0, 76)
floatBtn.Position = UDim2.new(0, 18, 0.5, -38)
floatBtn.BackgroundColor3 = Theme.BgMain
floatBtn.Visible = false
floatBtn.Parent = gui
addCorner(floatBtn, 18)
addStroke(floatBtn, Theme.Gold, 2, 0.1)

local floatGrad = Instance.new("UIGradient")
floatGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(185, 32, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 122, 68)),
})
floatGrad.Rotation = 135
floatGrad.Parent = floatBtn

local hhLbl = Instance.new("TextLabel")
hhLbl.Text = "HH"
hhLbl.Font = Enum.Font.GothamBlack
hhLbl.TextSize = 23
hhLbl.TextColor3 = Theme.Snow
hhLbl.BackgroundTransparency = 1
hhLbl.Size = UDim2.new(1, 0, 0, 32)
hhLbl.Position = UDim2.new(0, 0, 0, 12)
hhLbl.Parent = floatBtn

local hexLbl = Instance.new("TextLabel")
hexLbl.Text = "Helexia"
hexLbl.Font = Enum.Font.GothamBold
hexLbl.TextSize = 12
hexLbl.TextColor3 = Theme.Gold
hexLbl.BackgroundTransparency = 1
hexLbl.Size = UDim2.new(1, 0, 0, 18)
hexLbl.Position = UDim2.new(0, 0, 0, 44)
hexLbl.Parent = floatBtn

local santaTag = Instance.new("TextLabel")
santaTag.Text = "🎅"
santaTag.TextSize = 18
santaTag.BackgroundTransparency = 1
santaTag.Size = UDim2.new(0, 24, 0, 24)
santaTag.Position = UDim2.new(1, -15, 0, -8)
santaTag.Parent = floatBtn

-- ==========================================
-- 3. MENÚ PRINCIPAL (ESTILO REFERENCIA + NAVIDAD)
-- ==========================================
local winW = math.min(560, math.max(360, workspace.CurrentCamera.ViewportSize.X - 40))
local winH = math.min(340, math.max(250, workspace.CurrentCamera.ViewportSize.Y - 40))

local mainWin = Instance.new("Frame")
mainWin.Name = "MainMenu"
mainWin.Size = UDim2.new(0, winW, 0, winH)
mainWin.Position = UDim2.new(0.5, -winW / 2, 0.5, -winH / 2)
mainWin.BackgroundColor3 = Theme.BgMain
mainWin.Visible = false
mainWin.ClipsDescendants = true
mainWin.Parent = gui
addCorner(mainWin, 14)
addStroke(mainWin, Theme.Stroke, 1.5, 0.2)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Theme.BgSide
topBar.BorderSizePixel = 0
topBar.Parent = mainWin

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(0, 14, 0.5, -4)
dot.BackgroundColor3 = Theme.Green
dot.Parent = topBar
addCorner(dot, 99)

local topTitle = Instance.new("TextLabel")
topTitle.Text = "🎄 HELEXIA HUB  V 0.0.2"
topTitle.Font = Enum.Font.GothamBold
topTitle.TextSize = 13
topTitle.TextColor3 = Theme.TextMain
topTitle.TextXAlignment = Enum.TextXAlignment.Left
topTitle.BackgroundTransparency = 1
topTitle.Size = UDim2.new(0, 260, 1, 0)
topTitle.Position = UDim2.new(0, 30, 0, 0)
topTitle.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Theme.TextMuted
closeBtn.BackgroundColor3 = Theme.BgCard
closeBtn.Size = UDim2.new(0, 26, 0, 26)
closeBtn.Position = UDim2.new(1, -34, 0.5, -13)
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

makeDraggable(topBar, mainWin, nil)

local sideW = math.clamp(math.floor(winW * 0.27), 120, 160)
local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.new(0, sideW, 1, -38)
sideBar.Position = UDim2.new(0, 0, 0, 38)
sideBar.BackgroundColor3 = Theme.BgSide
sideBar.BorderSizePixel = 0
sideBar.Parent = mainWin

local searchBox = Instance.new("TextBox")
searchBox.PlaceholderText = "Buscar opciones..."
searchBox.PlaceholderColor3 = Theme.TextMuted
searchBox.Text = ""
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Theme.TextMain
searchBox.BackgroundColor3 = Theme.BgCard
searchBox.Size = UDim2.new(1, -16, 0, 28)
searchBox.Position = UDim2.new(0, 8, 0, 8)
searchBox.ClearTextOnFocus = false
searchBox.Parent = sideBar
addCorner(searchBox, 7)
addStroke(searchBox, Theme.Stroke, 1, 0.45)

local tabsScroll = Instance.new("ScrollingFrame")
tabsScroll.Size = UDim2.new(1, -10, 1, -68)
tabsScroll.Position = UDim2.new(0, 5, 0, 42)
tabsScroll.BackgroundTransparency = 1
tabsScroll.ScrollBarThickness = 2
tabsScroll.Parent = sideBar

local tabsLayout = Instance.new("UIListLayout")
tabsLayout.Padding = UDim.new(0, 4)
tabsLayout.Parent = tabsScroll

local sideFoot = Instance.new("TextLabel")
sideFoot.Text = "V 0.0.2 • Polot ❄️"
sideFoot.Font = Enum.Font.Gotham
sideFoot.TextSize = 11
sideFoot.TextColor3 = Theme.TextMuted
sideFoot.TextXAlignment = Enum.TextXAlignment.Left
sideFoot.BackgroundTransparency = 1
sideFoot.Size = UDim2.new(1, -14, 0, 20)
sideFoot.Position = UDim2.new(0, 8, 1, -24)
sideFoot.Parent = sideBar

local content = Instance.new("Frame")
content.Size = UDim2.new(1, -sideW, 1, -38)
content.Position = UDim2.new(0, sideW, 0, 38)
content.BackgroundColor3 = Theme.BgMain
content.BorderSizePixel = 0
content.Parent = mainWin

local pageTitle = Instance.new("TextLabel")
pageTitle.Text = "Inicio"
pageTitle.Font = Enum.Font.GothamBold
pageTitle.TextSize = 19
pageTitle.TextColor3 = Theme.TextMain
pageTitle.TextXAlignment = Enum.TextXAlignment.Left
pageTitle.BackgroundTransparency = 1
pageTitle.Size = UDim2.new(1, -24, 0, 26)
pageTitle.Position = UDim2.new(0, 14, 0, 8)
pageTitle.Parent = content

local pageSub = Instance.new("TextLabel")
pageSub.Text = "Resumen y estado del servidor"
pageSub.Font = Enum.Font.Gotham
pageSub.TextSize = 11
pageSub.TextColor3 = Theme.TextMuted
pageSub.TextXAlignment = Enum.TextXAlignment.Left
pageSub.BackgroundTransparency = 1
pageSub.Size = UDim2.new(1, -24, 0, 16)
pageSub.Position = UDim2.new(0, 14, 0, 33)
pageSub.Parent = content

-- Página Inicio (estilo de la imagen)
local homePage = Instance.new("Frame")
homePage.Size = UDim2.new(1, -28, 1, -58)
homePage.Position = UDim2.new(0, 14, 0, 52)
homePage.BackgroundTransparency = 1
homePage.Parent = content

local card = Instance.new("Frame")
card.Size = UDim2.new(1, 0, 0, 88)
card.BackgroundColor3 = Theme.BgCard
card.ClipsDescendants = true
card.Parent = homePage
addCorner(card, 10)
addStroke(card, Theme.Stroke, 1, 0.35)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0, 60, 0, 60)
avatar.Position = UDim2.new(0, 12, 0.5, -30)
avatar.BackgroundColor3 = Theme.BgSide
avatar.Parent = card
addCorner(avatar, 12)

task.spawn(function()
	pcall(function()
		local img = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if img then
			avatar.Image = img
		end
	end)
end)

local dispLbl = Instance.new("TextLabel")
dispLbl.Text = LocalPlayer.DisplayName
dispLbl.Font = Enum.Font.GothamBold
dispLbl.TextSize = 15
dispLbl.TextColor3 = Theme.TextMain
dispLbl.TextXAlignment = Enum.TextXAlignment.Left
dispLbl.BackgroundTransparency = 1
dispLbl.Size = UDim2.new(1, -86, 0, 20)
dispLbl.Position = UDim2.new(0, 82, 0, 14)
dispLbl.Parent = card

local userLbl = Instance.new("TextLabel")
userLbl.Text = "@" .. LocalPlayer.Name
userLbl.Font = Enum.Font.Gotham
userLbl.TextSize = 12
userLbl.TextColor3 = Theme.TextMuted
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.BackgroundTransparency = 1
userLbl.Size = UDim2.new(1, -86, 0, 18)
userLbl.Position = UDim2.new(0, 82, 0, 34)
userLbl.Parent = card

local supLbl = Instance.new("TextLabel")
supLbl.Text = "🎄 Helexia Christmas  •  Supported"
supLbl.Font = Enum.Font.GothamSemibold
supLbl.TextSize = 11
supLbl.TextColor3 = Color3.fromRGB(115, 238, 165)
supLbl.TextXAlignment = Enum.TextXAlignment.Left
supLbl.BackgroundTransparency = 1
supLbl.Size = UDim2.new(1, -86, 0, 18)
supLbl.Position = UDim2.new(0, 82, 0, 54)
supLbl.Parent = card

local statsRow = Instance.new("Frame")
statsRow.Size = UDim2.new(1, 0, 0, 60)
statsRow.Position = UDim2.new(0, 0, 0, 96)
statsRow.BackgroundTransparency = 1
statsRow.Parent = homePage

local statsGrid = Instance.new("UIListLayout")
statsGrid.FillDirection = Enum.EnumDirection.Horizontal
statsGrid.Padding = UDim.new(0, 7)
statsGrid.Parent = statsRow

local function makeStat(title, init)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(0.25, -5.5, 1, 0)
	f.BackgroundColor3 = Theme.BgCard
	f.Parent = statsRow
	addCorner(f, 8)
	addStroke(f, Theme.Stroke, 1, 0.45)

	local v = Instance.new("TextLabel")
	v.Text = init
	v.Font = Enum.Font.GothamBold
	v.TextSize = 13
	v.TextColor3 = Theme.TextMain
	v.BackgroundTransparency = 1
	v.Size = UDim2.new(1, -4, 0, 24)
	v.Position = UDim2.new(0, 2, 0, 7)
	v.Parent = f

	local t = Instance.new("TextLabel")
	t.Text = title
	t.Font = Enum.Font.GothamMedium
	t.TextSize = 10
	t.TextColor3 = Theme.TextMuted
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, -4, 0, 16)
	t.Position = UDim2.new(0, 2, 0, 32)
	t.Parent = f
	return v
end

local fpsTxt = makeStat("FPS", "60")
local pingTxt = makeStat("PING", "0 ms")
local plyTxt = makeStat("JUGADORES", "1/1")
local sesTxt = makeStat("SESIÓN", "00:00")

local discordBtn = Instance.new("TextButton")
discordBtn.Text = "🎁 Copiar enlace del Discord"
discordBtn.Font = Enum.Font.GothamBold
discordBtn.TextSize = 12
discordBtn.TextColor3 = Theme.TextMain
discordBtn.BackgroundColor3 = Theme.BgCard
discordBtn.Size = UDim2.new(1, 0, 0, 32)
discordBtn.Position = UDim2.new(0, 0, 1, -32)
discordBtn.Parent = homePage
addCorner(discordBtn, 8)
addStroke(discordBtn, Theme.Red, 1.2, 0.25)

discordBtn.MouseButton1Click:Connect(function()
	local copied = false
	pcall(function()
		if setclipboard then
			setclipboard("https://discord.gg/helexia")
			copied = true
		elseif toclipboard then
			toclipboard("https://discord.gg/helexia")
			copied = true
		end
	end)
	discordBtn.Text = copied and "✅ ¡Enlace copiado!" or "⚠️ Copia no soportada"
	task.wait(1.4)
	discordBtn.Text = "🎁 Copiar enlace del Discord"
end)

-- ==========================================
-- SISTEMA UNIVERSAL DE TOUCH (TODOS LOS TIPOS COMUNES)
-- ==========================================
local touchModes = {
	Interest = false, -- firetouchinterest en TouchTransmitter
	Proximity = false, -- fireproximityprompt cercano
	Click = false, -- fireclickdetector cercano
}

local function getRoot()
	local char = LocalPlayer.Character
	return char and (char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso"))
end

local function fireAllTouchInRadius(radius)
	local root = getRoot()
	if not root then return end

	for _, desc in ipairs(workspace:GetDescendants()) do
		if touchModes.Interest and desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			local part = desc.Parent
			if (part.Position - root.Position).Magnitude <= radius then
				pcall(function()
					if firetouchinterest then
						firetouchinterest(root, part, 0)
						firetouchinterest(root, part, 1)
					end
				end)
			end
		elseif touchModes.Proximity and desc:IsA("ProximityPrompt") then
			local parentPart = desc.Parent:IsA("BasePart") and desc.Parent or (desc.Parent and desc.Parent:FindFirstChildWhichIsA("BasePart"))
			if parentPart and (parentPart.Position - root.Position).Magnitude <= radius then
				pcall(function()
					if fireproximityprompt then
						fireproximityprompt(desc)
					end
				end)
			end
		elseif touchModes.Click and desc:IsA("ClickDetector") and desc.Parent and desc.Parent:IsA("BasePart") then
			if (desc.Parent.Position - root.Position).Magnitude <= radius then
				pcall(function()
					if fireclickdetector then
						fireclickdetector(desc)
					end
				end)
			end
		end
	end
end

local function fireAllTouchWorkspaceEverywhere()
	local root = getRoot()
	if not root then return end

	for _, desc in ipairs(workspace:GetDescendants()) do
		if desc:IsA("TouchTransmitter") and desc.Parent and desc.Parent:IsA("BasePart") then
			pcall(function()
				if firetouchinterest then
					firetouchinterest(root, desc.Parent, 0)
					firetouchinterest(root, desc.Parent, 1)
				end
			end)
		end
	end
end

task.spawn(function()
	while task.wait(0.2) do
		if touchModes.Interest or touchModes.Proximity or touchModes.Click then
			fireAllTouchInRadius(60)
		end
	end
end)

-- Páginas extra
local pages = {}
local function makePage(name, sub)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -28, 1, -58)
	sf.Position = UDim2.new(0, 14, 0, 52)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 3
	sf.Visible = false
	sf.Parent = content

	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 7)
	ll.Parent = sf

	local sLbl = Instance.new("TextLabel")
	sLbl.Text = sub
	sLbl.Font = Enum.Font.Gotham
	sLbl.TextSize = 11
	sLbl.TextColor3 = Theme.TextMuted
	sLbl.TextXAlignment = Enum.TextXAlignment.Left
	sLbl.BackgroundTransparency = 1
	sLbl.Size = UDim2.new(1, 0, 0, 18)
	sLbl.Parent = sf

	pages[name] = sf
	return sf
end

local function addToggle(parent, label, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = Theme.BgCard
	row.Parent = parent
	addCorner(row, 8)
	addStroke(row, Theme.Stroke, 1, 0.45)

	local t = Instance.new("TextLabel")
	t.Text = label
	t.Font = Enum.Font.GothamSemibold
	t.TextSize = 12
	t.TextColor3 = Theme.TextMain
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.BackgroundTransparency = 1
	t.Size = UDim2.new(1, -72, 1, 0)
	t.Position = UDim2.new(0, 10, 0, 0)
	t.Parent = row

	local on = false
	local b = Instance.new("TextButton")
	b.Text = "OFF"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.TextColor3 = Theme.Snow
	b.BackgroundColor3 = Color3.fromRGB(70, 82, 105)
	b.Size = UDim2.new(0, 50, 0, 24)
	b.Position = UDim2.new(1, -58, 0.5, -12)
	b.Parent = row
	addCorner(b, 6)

	b.MouseButton1Click:Connect(function()
		on = not on
		b.Text = on and "ON" or "OFF"
		b.BackgroundColor3 = on and Theme.Green or Color3.fromRGB(70, 82, 105)
		if cb then cb(on) end
	end)
end

local function addActionBtn(parent, label, cb)
	local b = Instance.new("TextButton")
	b.Text = label
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = Theme.Snow
	b.BackgroundColor3 = Theme.BgCard
	b.Size = UDim2.new(1, 0, 0, 34)
	b.Parent = parent
	addCorner(b, 8)
	addStroke(b, Theme.Red, 1.1, 0.3)

	b.MouseButton1Click:Connect(function()
		if cb then cb(b) end
	end)
end

local pFutbol = makePage("Fútbol", "Auto-Touch para balones, arcos y zonas de toque")
addToggle(pFutbol, "TouchInterest Auto (60 studs)", function(v) touchModes.Interest = v end)
addToggle(pFutbol, "ProximityPrompt Auto (60 studs)", function(v) touchModes.Proximity = v end)
addToggle(pFutbol, "ClickDetector Auto (60 studs)", function(v) touchModes.Click = v end)
addActionBtn(pFutbol, "⚡ Disparar Todos los TouchInterest del Mapa", function(btn)
	fireAllTouchWorkspaceEverywhere()
	btn.Text = "✅ Touch disparados!"
	task.wait(1.1)
	btn.Text = "⚡ Disparar Todos los TouchInterest del Mapa"
end)

local pJugador = makePage("Jugador", "Controles rápidos para tu personaje")
addToggle(pJugador, "Velocidad Extra (WalkSpeed 30)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v and 30 or 16 end
end)
addToggle(pJugador, "Salto Alto (JumpPower 75)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = v and 75 or 50
	end
end)

local pMundo = makePage("Mundo", "Utilidades del servidor y entorno")
addActionBtn(pMundo, "❄ Pulso Touch en Radio Cercano", function(btn)
	fireAllTouchInRadius(100)
	btn.Text = "✅ Pulso enviado!"
	task.wait(1)
	btn.Text = "❄ Pulso Touch en Radio Cercano"
end)

-- Pestañas laterales
local tabList = {
	{Name = "Inicio", Icon = "🏠", Sub = "Resumen y estado del servidor • Navidad"},
	{Name = "Fútbol", Icon = "⚽", Sub = "Todos los tipos de Touch y activadores"},
	{Name = "Jugador", Icon = "👤", Sub = "Ajustes de movimiento del jugador"},
	{Name = "Mundo", Icon = "🌐", Sub = "Acciones rápidas del mapa"},
}

local tabBtns = {}
local function openTab(name)
	for _, info in ipairs(tabList) do
		local active = (info.Name == name)
		local tb = tabBtns[info.Name]
		if tb then
			tb.BackgroundTransparency = active and 0 or 1
			tb.BackgroundColor3 = Theme.BgCard
		end
		if active then
			pageTitle.Text = info.Name
			pageSub.Text = info.Sub
		end
	end
	homePage.Visible = (name == "Inicio")
	for pName, pFrame in pairs(pages) do
		pFrame.Visible = (pName == name)
	end
end

for _, info in ipairs(tabList) do
	local tb = Instance.new("TextButton")
	tb.Size = UDim2.new(1, 0, 0, 32)
	tb.BackgroundColor3 = Theme.BgCard
	tb.BackgroundTransparency = (info.Name == "Inicio") and 0 or 1
	tb.Text = ""
	tb.Parent = tabsScroll
	addCorner(tb, 8)

	local ic = Instance.new("TextLabel")
	ic.Text = info.Icon
	ic.TextSize = 13
	ic.BackgroundTransparency = 1
	ic.Size = UDim2.new(0, 22, 1, 0)
	ic.Position = UDim2.new(0, 5, 0, 0)
	ic.Parent = tb

	local nm = Instance.new("TextLabel")
	nm.Text = info.Name
	nm.Font = Enum.Font.GothamSemibold
	nm.TextSize = 12
	nm.TextColor3 = Theme.TextMain
	nm.TextXAlignment = Enum.TextXAlignment.Left
	nm.BackgroundTransparency = 1
	nm.Size = UDim2.new(1, -30, 1, 0)
	nm.Position = UDim2.new(0, 28, 0, 0)
	nm.Parent = tb

	tb.MouseButton1Click:Connect(function()
		openTab(info.Name)
	end)
	tabBtns[info.Name] = tb
end

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, info in ipairs(tabList) do
		local tb = tabBtns[info.Name]
		if tb then
			tb.Visible = (q == "" or string.find(string.lower(info.Name), q, 1, true) ~= nil)
		end
	end
end)

openTab("Inicio")

local function toggleMain()
	mainWin.Visible = not mainWin.Visible
end

makeDraggable(floatBtn, floatBtn, toggleMain)
closeBtn.MouseButton1Click:Connect(function()
	mainWin.Visible = false
end)

-- Stats en vivo
local t0 = os.clock()
local frames = 0
local accum = 0

RunService.RenderStepped:Connect(function(dt)
	frames += 1
	accum += dt
	if accum >= 0.5 then
		fpsTxt.Text = tostring(math.round(frames / accum))
		frames = 0
		accum = 0

		pcall(function()
			local ping = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
			if ping then
				pingTxt.Text = tostring(math.round(ping:GetValue())) .. " ms"
			end
		end)

		plyTxt.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local sec = math.floor(os.clock() - t0)
		sesTxt.Text = string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
	end
end)

-- Animación de 5 segundos y aparición del botón flotante
task.spawn(function()
	TweenService:Create(intro, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {BackgroundTransparency = 0.05}):Play()
	TweenService:Create(lblHub, TweenInfo.new(0.4), {TextTransparency = 0}):Play()
	TweenService:Create(lblVer, TweenInfo.new(0.5), {TextTransparency = 0}):Play()
	TweenService:Create(lblAuthor, TweenInfo.new(0.6), {TextTransparency = 0}):Play()
	TweenService:Create(barFill, TweenInfo.new(5, Enum.EasingStyle.Linear), {Size = UDim2.new(1, 0, 1, 0)}):Play()

	task.wait(5)

	local exitTw = TweenService:Create(intro, TweenInfo.new(0.35, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, -160, 0.13, -71)
	})
	TweenService:Create(lblHub, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
	TweenService:Create(lblVer, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
	TweenService:Create(lblAuthor, TweenInfo.new(0.3), {TextTransparency = 1}):Play()
	exitTw:Play()
	exitTw.Completed:Wait()

	intro:Destroy()
	floatBtn.Visible = true
end)
