-- ==========================================
-- HELEXIA HUB V 0.0.2 - Hecho por Polot
-- Sin "Cargando... 0%" + Curvas TPS / Touch en Jugador
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("HelexiaHub_V002")
if oldGui then
	oldGui:Destroy()
end

local Theme = {
	BgMain = Color3.fromRGB(20, 24, 34),
	BgSidebar = Color3.fromRGB(16, 20, 29),
	BgCard = Color3.fromRGB(26, 33, 47),
	BgItem = Color3.fromRGB(32, 40, 56),
	Stroke = Color3.fromRGB(62, 78, 106),
	RedXmas = Color3.fromRGB(215, 52, 62),
	GreenXmas = Color3.fromRGB(42, 168, 96),
	GoldXmas = Color3.fromRGB(245, 196, 81),
	IceBlue = Color3.fromRGB(125, 205, 255),
	TextMain = Color3.fromRGB(242, 246, 255),
	TextMuted = Color3.fromRGB(155, 168, 195),
}

local DISCORD_INVITE = "https://discord.gg/tu-invitacion-aqui"

local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function addStroke(inst, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or Theme.Stroke
	s.Thickness = th or 1
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

local function makeDraggable(handle, target, onTap)
	local activeInput = nil
	local startPosScreen = Vector2.zero
	local startFramePos = UDim2.new()
	local dragged = false

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			if activeInput == nil then
				activeInput = input
				startPosScreen = Vector2.new(input.Position.X, input.Position.Y)
				startFramePos = target.Position
				dragged = false
			end
		end
	end)

	handle.InputChanged:Connect(function(input)
		if input == activeInput and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - startPosScreen
			if delta.Magnitude > 10 then
				dragged = true
			end
			if dragged then
				target.Position = UDim2.new(
					startFramePos.X.Scale,
					startFramePos.X.Offset + delta.X,
					startFramePos.Y.Scale,
					startFramePos.Y.Offset + delta.Y
				)
			end
		end
	end)

	handle.InputEnded:Connect(function(input)
		if input == activeInput then
			local wasTap = not dragged
			activeInput = nil
			dragged = false
			if wasTap and onTap then
				onTap()
			end
		end
	end)
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HelexiaHub_V002"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.DisplayOrder = 999
screenGui.Parent = playerGui

-- ==========================================
-- 1. TARJETA NAVIDEÑA LIMPIA DE 5 SEGUNDOS
-- ==========================================
local introCard = Instance.new("Frame")
introCard.Name = "IntroCard"
introCard.Size = UDim2.new(0, 320, 0, 175)
introCard.Position = UDim2.new(0.5, -160, 0.5, -87)
introCard.BackgroundColor3 = Theme.BgMain
introCard.ClipsDescendants = true
introCard.ZIndex = 60
introCard.Parent = screenGui
addCorner(introCard, 16)
addStroke(introCard, Theme.GoldXmas, 2)

local topGarland = Instance.new("Frame")
topGarland.Size = UDim2.new(1, 0, 0, 12)
topGarland.BackgroundColor3 = Theme.GreenXmas
topGarland.BorderSizePixel = 0
topGarland.ZIndex = 62
topGarland.Parent = introCard

local lightsText = Instance.new("TextLabel")
lightsText.Text = "🔴  🟡  🟢  🔴  🟡  🟢  🔴  🟡"
lightsText.Font = Enum.Font.GothamBold
lightsText.TextSize = 11
lightsText.BackgroundTransparency = 1
lightsText.Size = UDim2.new(1, 0, 0, 14)
lightsText.Position = UDim2.new(0, 0, 0, 13)
lightsText.ZIndex = 62
lightsText.Parent = introCard

local titleLbl = Instance.new("TextLabel")
titleLbl.Text = "🎄 Helexia Hub 🎄"
titleLbl.Font = Enum.Font.GothamBlack
titleLbl.TextSize = 24
titleLbl.TextColor3 = Theme.TextMain
titleLbl.BackgroundTransparency = 1
titleLbl.Position = UDim2.new(0, 12, 0, 32)
titleLbl.Size = UDim2.new(1, -24, 0, 32)
titleLbl.ZIndex = 63
titleLbl.Parent = introCard

local verLbl = Instance.new("TextLabel")
verLbl.Text = "V 0.0.2"
verLbl.Font = Enum.Font.GothamBold
verLbl.TextSize = 16
verLbl.TextColor3 = Theme.GoldXmas
verLbl.BackgroundTransparency = 1
verLbl.Position = UDim2.new(0, 12, 0, 66)
verLbl.Size = UDim2.new(1, -24, 0, 24)
verLbl.ZIndex = 63
verLbl.Parent = introCard

local authLbl = Instance.new("TextLabel")
authLbl.Text = "Hecho por Polot  ❄️"
authLbl.Font = Enum.Font.GothamMedium
authLbl.TextSize = 13
authLbl.TextColor3 = Theme.IceBlue
authLbl.BackgroundTransparency = 1
authLbl.Position = UDim2.new(0, 12, 0, 92)
authLbl.Size = UDim2.new(1, -24, 0, 20)
authLbl.ZIndex = 63
authLbl.Parent = introCard

local barBg = Instance.new("Frame")
barBg.Size = UDim2.new(1, -32, 0, 14)
barBg.Position = UDim2.new(0, 16, 1, -30)
barBg.BackgroundColor3 = Theme.BgSidebar
barBg.ClipsDescendants = true
barBg.ZIndex = 63
barBg.Parent = introCard
addCorner(barBg, 6)
addStroke(barBg, Theme.GoldXmas, 1)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.Position = UDim2.new(0, 0, 0, 0)
barFill.BackgroundColor3 = Theme.RedXmas
barFill.BorderSizePixel = 0
barFill.ZIndex = 64
barFill.Parent = barBg

-- ==========================================
-- 2. BOTÓN FLOTANTE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("Frame")
floatBtn.Name = "FloatingHH"
floatBtn.Size = UDim2.new(0, 68, 0, 68)
floatBtn.Position = UDim2.new(0, 20, 0.35, 0)
floatBtn.BackgroundColor3 = Theme.BgCard
floatBtn.Visible = false
floatBtn.ZIndex = 50
floatBtn.Parent = screenGui
addCorner(floatBtn, 16)
addStroke(floatBtn, Theme.RedXmas, 2)

local hhLbl = Instance.new("TextLabel")
hhLbl.Text = "HH"
hhLbl.Font = Enum.Font.GothamBlack
hhLbl.TextSize = 22
hhLbl.TextColor3 = Theme.GoldXmas
hhLbl.BackgroundTransparency = 1
hhLbl.Size = UDim2.new(1, 0, 0, 32)
hhLbl.Position = UDim2.new(0, 0, 0, 7)
hhLbl.ZIndex = 51
hhLbl.Parent = floatBtn

local hexLbl = Instance.new("TextLabel")
hexLbl.Text = "Helexia"
hexLbl.Font = Enum.Font.GothamBold
hexLbl.TextSize = 11
hexLbl.TextColor3 = Theme.TextMain
hexLbl.BackgroundTransparency = 1
hexLbl.Size = UDim2.new(1, 0, 0, 18)
hexLbl.Position = UDim2.new(0, 0, 0, 40)
hexLbl.ZIndex = 51
hexLbl.Parent = floatBtn

-- ==========================================
-- 3. VENTANA PRINCIPAL DEL MENÚ
-- ==========================================
local mainWin = Instance.new("Frame")
mainWin.Name = "MainMenu"
mainWin.Size = UDim2.new(0, 540, 0, 315)
mainWin.Position = UDim2.new(0.5, -270, 0.5, -157)
mainWin.BackgroundColor3 = Theme.BgMain
mainWin.Visible = false
mainWin.ClipsDescendants = true
mainWin.ZIndex = 30
mainWin.Parent = screenGui
addCorner(mainWin, 14)
addStroke(mainWin, Theme.GoldXmas, 1.5)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Theme.BgSidebar
topBar.ZIndex = 32
topBar.Parent = mainWin

local winTitle = Instance.new("TextLabel")
winTitle.Text = "🎄 HELEXIA HUB  V 0.0.2"
winTitle.Font = Enum.Font.GothamBold
winTitle.TextSize = 13
winTitle.TextXAlignment = Enum.TextXAlignment.Left
winTitle.TextColor3 = Theme.TextMain
winTitle.BackgroundTransparency = 1
winTitle.Position = UDim2.new(0, 14, 0, 0)
winTitle.Size = UDim2.new(0.7, 0, 1, 0)
winTitle.ZIndex = 33
winTitle.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Text = "✕"
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 14
closeBtn.TextColor3 = Theme.TextMain
closeBtn.BackgroundColor3 = Theme.RedXmas
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0.5, -12)
closeBtn.ZIndex = 33
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 160, 1, -38)
sidebar.Position = UDim2.new(0, 0, 0, 38)
sidebar.BackgroundColor3 = Theme.BgSidebar
sidebar.ZIndex = 31
sidebar.Parent = mainWin

local searchBox = Instance.new("TextBox")
searchBox.PlaceholderText = "Buscar opciones..."
searchBox.PlaceholderColor3 = Theme.TextMuted
searchBox.Text = ""
searchBox.TextColor3 = Theme.TextMain
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.BackgroundColor3 = Theme.BgCard
searchBox.Size = UDim2.new(1, -18, 0, 30)
searchBox.Position = UDim2.new(0, 9, 0, 10)
searchBox.ZIndex = 32
searchBox.Parent = sidebar
addCorner(searchBox, 8)
addStroke(searchBox, Theme.Stroke, 1)

local tabHolder = Instance.new("ScrollingFrame")
tabHolder.Size = UDim2.new(1, -14, 1, -80)
tabHolder.Position = UDim2.new(0, 7, 0, 48)
tabHolder.BackgroundTransparency = 1
tabHolder.ScrollBarThickness = 2
tabHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
tabHolder.ZIndex = 32
tabHolder.Parent = sidebar

local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabHolder

local sideFooter = Instance.new("TextLabel")
sideFooter.Text = "V 0.0.2 • Hecho por Polot"
sideFooter.Font = Enum.Font.GothamMedium
sideFooter.TextSize = 10
sideFooter.TextXAlignment = Enum.TextXAlignment.Left
sideFooter.TextColor3 = Theme.TextMuted
sideFooter.BackgroundTransparency = 1
sideFooter.Position = UDim2.new(0, 10, 1, -24)
sideFooter.Size = UDim2.new(1, -16, 0, 18)
sideFooter.ZIndex = 32
sideFooter.Parent = sidebar

local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -160, 1, -38)
contentArea.Position = UDim2.new(0, 160, 0, 38)
contentArea.BackgroundColor3 = Theme.BgMain
contentArea.ZIndex = 31
contentArea.Parent = mainWin

local pages = {}
local tabBtns = {}

local function createPage(name)
	local p = Instance.new("ScrollingFrame")
	p.Name = name .. "_Page"
	p.Size = UDim2.new(1, -22, 1, -14)
	p.Position = UDim2.new(0, 11, 0, 7)
	p.BackgroundTransparency = 1
	p.ScrollBarThickness = 3
	p.Visible = false
	p.CanvasSize = UDim2.new(0, 0, 0, 420)
	p.ZIndex = 32
	p.Parent = contentArea

	local l = Instance.new("UIListLayout")
	l.Padding = UDim.new(0, 8)
	l.Parent = p

	pages[name] = p
	return p
end

local function selectTab(name)
	for n, p in pairs(pages) do
		p.Visible = (n == name)
	end
	for n, b in pairs(tabBtns) do
		local active = (n == name)
		b.BackgroundColor3 = active and Theme.BgItem or Theme.BgSidebar
		b.TextColor3 = active and Theme.TextMain or Theme.TextMuted
	end
end

local function addTab(icon, name)
	local b = Instance.new("TextButton")
	b.Text = "  " .. icon .. "  " .. name
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.TextColor3 = Theme.TextMuted
	b.BackgroundColor3 = Theme.BgSidebar
	b.Size = UDim2.new(1, 0, 0, 34)
	b.ZIndex = 33
	b.Parent = tabHolder
	addCorner(b, 8)

	tabBtns[name] = b
	local p = createPage(name)

	b.MouseButton1Click:Connect(function()
		selectTab(name)
	end)

	tabHolder.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 8)
	return p
end

local function addToggle(page, title, desc, cb)
	local card = Instance.new("Frame")
	card.Name = title
	card.Size = UDim2.new(1, -4, 0, 50)
	card.BackgroundColor3 = Theme.BgCard
	card.ZIndex = 33
	card.Parent = page
	addCorner(card, 10)
	addStroke(card, Theme.Stroke, 1)

	local l1 = Instance.new("TextLabel")
	l1.Text = title
	l1.Font = Enum.Font.GothamBold
	l1.TextSize = 12
	l1.TextXAlignment = Enum.TextXAlignment.Left
	l1.TextColor3 = Theme.TextMain
	l1.BackgroundTransparency = 1
	l1.Position = UDim2.new(0, 12, 0, 6)
	l1.Size = UDim2.new(0.65, 0, 0, 18)
	l1.ZIndex = 34
	l1.Parent = card

	local l2 = Instance.new("TextLabel")
	l2.Text = desc
	l2.Font = Enum.Font.Gotham
	l2.TextSize = 10
	l2.TextXAlignment = Enum.TextXAlignment.Left
	l2.TextColor3 = Theme.TextMuted
	l2.BackgroundTransparency = 1
	l2.Position = UDim2.new(0, 12, 0, 25)
	l2.Size = UDim2.new(0.65, 0, 0, 16)
	l2.ZIndex = 34
	l2.Parent = card

	local btn = Instance.new("TextButton")
	btn.Text = "Activar"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextColor3 = Theme.TextMain
	btn.BackgroundColor3 = Theme.GreenXmas
	btn.Size = UDim2.new(0, 80, 0, 28)
	btn.Position = UDim2.new(1, -92, 0.5, -14)
	btn.ZIndex = 34
	btn.Parent = card
	addCorner(btn, 8)

	local on = false
	btn.MouseButton1Click:Connect(function()
		on = not on
		btn.Text = on and "Activo" or "Activar"
		btn.BackgroundColor3 = on and Theme.RedXmas or Theme.GreenXmas
		if cb then
			pcall(cb, on)
		end
	end)
end

local inicioPage = addTab("🏠", "Inicio")
local jugadorPage = addTab("👤", "Jugador")
local mundoPage = addTab("❄️", "Mundo")

-- Inicio: Perfil + Stats + Discord
local hTitle = Instance.new("TextLabel")
hTitle.Text = "Inicio"
hTitle.Font = Enum.Font.GothamBlack
hTitle.TextSize = 17
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.TextColor3 = Theme.TextMain
hTitle.BackgroundTransparency = 1
hTitle.Size = UDim2.new(1, 0, 0, 22)
hTitle.ZIndex = 33
hTitle.Parent = inicioPage

local profCard = Instance.new("Frame")
profCard.Size = UDim2.new(1, -4, 0, 76)
profCard.BackgroundColor3 = Theme.BgCard
profCard.ZIndex = 33
profCard.Parent = inicioPage
addCorner(profCard, 10)
addStroke(profCard, Theme.GoldXmas, 1)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0, 54, 0, 54)
avatar.Position = UDim2.new(0, 10, 0.5, -27)
avatar.BackgroundColor3 = Theme.BgItem
avatar.ZIndex = 34
avatar.Parent = profCard
addCorner(avatar, 10)

task.spawn(function()
	local ok, url = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok and url and avatar.Parent then
		avatar.Image = url
	end
end)

local dName = Instance.new("TextLabel")
dName.Text = player.DisplayName
dName.Font = Enum.Font.GothamBold
dName.TextSize = 14
dName.TextXAlignment = Enum.TextXAlignment.Left
dName.TextColor3 = Theme.TextMain
dName.BackgroundTransparency = 1
dName.Position = UDim2.new(0, 74, 0, 13)
dName.Size = UDim2.new(1, -84, 0, 20)
dName.ZIndex = 34
dName.Parent = profCard

local uName = Instance.new("TextLabel")
uName.Text = "@" .. player.Name .. " • Navidad V 0.0.2"
uName.Font = Enum.Font.GothamMedium
uName.TextSize = 11
uName.TextXAlignment = Enum.TextXAlignment.Left
uName.TextColor3 = Theme.GreenXmas
uName.BackgroundTransparency = 1
uName.Position = UDim2.new(0, 74, 0, 36)
uName.Size = UDim2.new(1, -84, 0, 18)
uName.ZIndex = 34
uName.Parent = profCard

local statsFrame = Instance.new("Frame")
statsFrame.Size = UDim2.new(1, -4, 0, 58)
statsFrame.BackgroundTransparency = 1
statsFrame.ZIndex = 33
statsFrame.Parent = inicioPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.242, 0, 1, 0)
grid.CellPadding = UDim2.new(0.01, 0, 0, 0)
grid.Parent = statsFrame

local function makeStat(cap)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Theme.BgCard
	f.ZIndex = 34
	f.Parent = statsFrame
	addCorner(f, 8)
	addStroke(f, Theme.Stroke, 1)

	local v = Instance.new("TextLabel")
	v.Text = "--"
	v.Font = Enum.Font.GothamBold
	v.TextSize = 13
	v.TextColor3 = Theme.TextMain
	v.BackgroundTransparency = 1
	v.Position = UDim2.new(0, 0, 0, 9)
	v.Size = UDim2.new(1, 0, 0, 20)
	v.ZIndex = 35
	v.Parent = f

	local c = Instance.new("TextLabel")
	c.Text = cap
	c.Font = Enum.Font.GothamBold
	c.TextSize = 9
	c.TextColor3 = Theme.TextMuted
	c.BackgroundTransparency = 1
	c.Position = UDim2.new(0, 0, 0, 32)
	c.Size = UDim2.new(1, 0, 0, 15)
	c.ZIndex = 35
	c.Parent = f
	return v
end

local fpsLbl = makeStat("FPS")
local pingLbl = makeStat("PING")
local plrLbl = makeStat("JUGADORES")
local sesLbl = makeStat("SESIÓN")

local discBtn = Instance.new("TextButton")
discBtn.Text = "📋  Copiar enlace del Discord"
discBtn.Font = Enum.Font.GothamBold
discBtn.TextSize = 12
discBtn.TextColor3 = Theme.TextMain
discBtn.BackgroundColor3 = Theme.BgCard
discBtn.Size = UDim2.new(1, -4, 0, 36)
discBtn.ZIndex = 34
discBtn.Parent = inicioPage
addCorner(discBtn, 10)
addStroke(discBtn, Theme.Stroke, 1)

discBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(DISCORD_INVITE)
		discBtn.Text = "✅  Enlace copiado"
	else
		discBtn.Text = "⚠️  No compatible en este ejecutor"
	end
	task.wait(1.8)
	if discBtn.Parent then
		discBtn.Text = "📋  Copiar enlace del Discord"
	end
end)

-- ==========================================
-- JUGADOR: CURVAS PARA EL BALÓN (TPS / TOUCH)
-- ==========================================
local curveEnabled = false
local curveModes = { "Derecha (Curva)", "Izquierda (Curva)", "Fuerte (Spin)" }
local curveModeIndex = 1
local touchedCooldown = {}

local function isLikelyBall(part)
	if not part or not part:IsA("BasePart") or part.Anchored then
		return false
	end
	local n = string.lower(part.Name)
	if string.find(n, "ball") or string.find(n, "balon") or string.find(n, "balón") or string.find(n, "football") or string.find(n, "soccer") or string.find(n, "tps") then
		return true
	end
	if part:GetAttribute("IsBall") or part:GetAttribute("Ball") then
		return true
	end
	local parent = part.Parent
	if parent then
		local pn = string.lower(parent.Name)
		if string.find(pn, "ball") or string.find(pn, "balon") or string.find(pn, "balón") or string.find(pn, "football") or string.find(pn, "soccer") then
			return true
		end
	end
	return false
end

local function applyCurveToBall(ballPart)
	if not curveEnabled or not ballPart or not ballPart:IsA("BasePart") then
		return
	end
	if touchedCooldown[ballPart] and (os.clock() - touchedCooldown[ballPart]) < 0.25 then
		return
	end
	touchedCooldown[ballPart] = os.clock()

	local char = player.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return
	end

	local mode = curveModes[curveModeIndex]
	local spinPower = (mode == "Fuerte (Spin)") and 65 or 38
	local sideDir = (mode == "Izquierda (Curva)") and 1 or -1

	-- Aplica efecto angular (curva / spin) y leve empuje lateral para doblar la trayectoria
	local oldSpin = ballPart:FindFirstChild("HelexiaCurveSpin")
	if oldSpin then
		oldSpin:Destroy()
	end

	local bav = Instance.new("BodyAngularVelocity")
	bav.Name = "HelexiaCurveSpin"
	bav.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
	bav.AngularVelocity = Vector3.new(0, sideDir * spinPower, (mode == "Fuerte (Spin)") and 18 or 8)
	bav.Parent = ballPart

	local lookDir = hrp.CFrame.LookVector
	local rightDir = hrp.CFrame.RightVector
	ballPart.AssemblyLinearVelocity = ballPart.AssemblyLinearVelocity + (lookDir * 12) + (rightDir * (-sideDir * 14))

	task.delay(1.1, function()
		if bav and bav.Parent then
			bav:Destroy()
		end
	end)
end

local function hookCharacterBalls(char)
	local hrp = char:WaitForChild("HumanoidRootPart", 5)
	if not hrp then
		return
	end
	hrp.Touched:Connect(function(hit)
		if curveEnabled and isLikelyBall(hit) then
			applyCurveToBall(hit)
		end
	end)
end

if player.Character then
	hookCharacterBalls(player.Character)
end
player.CharacterAdded:Connect(hookCharacterBalls)

-- Detección cercana por si el balón es pateado/tocado con hitbox o herramienta en TPS/Touch
task.spawn(function()
	while screenGui.Parent do
		if curveEnabled and player.Character then
			local hrp = player.Character:FindFirstChild("HumanoidRootPart")
			if hrp then
				for _, obj in ipairs(Workspace:GetDescendants()) do
					if isLikelyBall(obj) then
						local dist = (obj.Position - hrp.Position).Magnitude
						if dist <= 6.5 and obj.AssemblyLinearVelocity.Magnitude > 14 then
							applyCurveToBall(obj)
						end
					end
				end
			end
		end
		task.wait(0.08)
	end
end)

-- Card personalizada para Curvas para el balón (TPS / Touch)
local curveCard = Instance.new("Frame")
curveCard.Name = "Curvas para el balón (TPS / Touch)"
curveCard.Size = UDim2.new(1, -4, 0, 74)
curveCard.BackgroundColor3 = Theme.BgCard
curveCard.ZIndex = 33
curveCard.Parent = jugadorPage
addCorner(curveCard, 10)
addStroke(curveCard, Theme.GoldXmas, 1)

local cTitle = Instance.new("TextLabel")
cTitle.Text = "⚽ Curvas para el balón (TPS / Touch)"
cTitle.Font = Enum.Font.GothamBold
cTitle.TextSize = 12
cTitle.TextXAlignment = Enum.TextXAlignment.Left
cTitle.TextColor3 = Theme.TextMain
cTitle.BackgroundTransparency = 1
cTitle.Position = UDim2.new(0, 12, 0, 6)
cTitle.Size = UDim2.new(0.65, 0, 0, 18)
cTitle.ZIndex = 34
cTitle.Parent = curveCard

local cSub = Instance.new("TextLabel")
cSub.Text = "Efecto: " .. curveModes[curveModeIndex]
cSub.Font = Enum.Font.GothamMedium
cSub.TextSize = 10
cSub.TextXAlignment = Enum.TextXAlignment.Left
cSub.TextColor3 = Theme.IceBlue
cSub.BackgroundTransparency = 1
cSub.Position = UDim2.new(0, 12, 0, 25)
cSub.Size = UDim2.new(0.65, 0, 0, 16)
cSub.ZIndex = 34
cSub.Parent = curveCard

local modeBtn = Instance.new("TextButton")
modeBtn.Text = "Cambiar Curva"
modeBtn.Font = Enum.Font.GothamBold
modeBtn.TextSize = 10
modeBtn.TextColor3 = Theme.TextMain
modeBtn.BackgroundColor3 = Theme.BgItem
modeBtn.Size = UDim2.new(0, 96, 0, 22)
modeBtn.Position = UDim2.new(0, 12, 0, 45)
modeBtn.ZIndex = 34
modeBtn.Parent = curveCard
addCorner(modeBtn, 6)
addStroke(modeBtn, Theme.Stroke, 1)

modeBtn.MouseButton1Click:Connect(function()
	curveModeIndex += 1
	if curveModeIndex > #curveModes then
		curveModeIndex = 1
	end
	cSub.Text = "Efecto: " .. curveModes[curveModeIndex]
end)

local curveToggleBtn = Instance.new("TextButton")
curveToggleBtn.Text = "Activar"
curveToggleBtn.Font = Enum.Font.GothamBold
curveToggleBtn.TextSize = 11
curveToggleBtn.TextColor3 = Theme.TextMain
curveToggleBtn.BackgroundColor3 = Theme.GreenXmas
curveToggleBtn.Size = UDim2.new(0, 80, 0, 30)
curveToggleBtn.Position = UDim2.new(1, -92, 0.5, -15)
curveToggleBtn.ZIndex = 34
curveToggleBtn.Parent = curveCard
addCorner(curveToggleBtn, 8)

curveToggleBtn.MouseButton1Click:Connect(function()
	curveEnabled = not curveEnabled
	curveToggleBtn.Text = curveEnabled and "Activo" or "Activar"
	curveToggleBtn.BackgroundColor3 = curveEnabled and Theme.RedXmas or Theme.GreenXmas
end)

addToggle(jugadorPage, "Velocidad Extra", "Aumenta WalkSpeed a 28", function(on)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = on and 28 or 16
	end
end)

addToggle(jugadorPage, "Salto Alto", "Aumenta JumpPower a 80", function(on)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = on and 80 or 50
	end
end)

addToggle(mundoPage, "Niebla Invernal", "Agrega niebla navideña local", function(on)
	local l = game:GetService("Lighting")
	l.FogEnd = on and 350 or 100000
	l.FogColor = on and Color3.fromRGB(215, 235, 255) or Color3.fromRGB(255, 255, 255)
end)

searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, p in pairs(pages) do
		for _, child in ipairs(p:GetChildren()) do
			if child:IsA("Frame") and child.Name ~= "" and child ~= profCard and child ~= statsFrame then
				child.Visible = (q == "" or string.find(string.lower(child.Name), q, 1, true) ~= nil)
			end
		end
	end
end)

-- Stats en loop separado
task.spawn(function()
	local t0 = os.clock()
	while screenGui.Parent do
		local dt = RunService.RenderStepped:Wait()
		if dt > 0 then
			fpsLbl.Text = tostring(math.clamp(math.round(1 / dt), 1, 240))
		end
		local pingItem = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
		pingLbl.Text = pingItem and (tostring(math.round(pingItem:GetValue())) .. " ms") or "N/A"
		plrLbl.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
		local sec = math.floor(os.clock() - t0)
		sesLbl.Text = string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
		task.wait(0.5)
	end
end)

makeDraggable(floatBtn, floatBtn, function()
	mainWin.Visible = not mainWin.Visible
end)

makeDraggable(topBar, mainWin, nil)

closeBtn.MouseButton1Click:Connect(function()
	mainWin.Visible = false
end)

selectTab("Inicio")

-- ==========================================
-- ANIMACIÓN DE 5 SEGUNDOS (SIN PORCENTAJE EN TEXTO)
-- ==========================================
task.spawn(function()
	local duration = 5
	local startT = os.clock()

	while true do
		local elapsed = os.clock() - startT
		local alpha = math.clamp(elapsed / duration, 0, 1)
		barFill.Size = UDim2.new(alpha, 0, 1, 0)

		if alpha >= 1 then
			break
		end
		RunService.RenderStepped:Wait()
	end

	introCard.Visible = false
	introCard:Destroy()
	floatBtn.Visible = true
end)
