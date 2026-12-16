-- Helexia Hub V 0.0.2 | Hecho por Polot (Christmas Edition)
-- Compatible con Touch (Delta Executor) y PC

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Limpiar instancia previa si se re-ejecuta
if playerGui:FindFirstChild("HelexiaHub_V002") then
	playerGui.HelexiaHub_V002:Destroy()
end

-- Paleta Navideña + Estilo Oscuro de la referencia
local Theme = {
	BgMain = Color3.fromRGB(16, 22, 34),
	BgSide = Color3.fromRGB(12, 17, 27),
	BgCard = Color3.fromRGB(22, 31, 48),
	Stroke = Color3.fromRGB(75, 115, 165),
	ChristmasRed = Color3.fromRGB(215, 45, 55),
	ChristmasGreen = Color3.fromRGB(38, 166, 91),
	SnowWhite = Color3.fromRGB(240, 248, 255),
	Gold = Color3.fromRGB(255, 204, 77),
	TextMain = Color3.fromRGB(245, 248, 252),
	TextMuted = Color3.fromRGB(155, 170, 195),
}

local function addCorner(inst, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness, transparency)
	local s = Instance.new("UIStroke")
	s.Color = color or Theme.Stroke
	s.Thickness = thickness or 1.2
	s.Transparency = transparency or 0.35
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Función para hacer cualquier Frame/Button arrastrable en Touch y Mouse
local function makeDraggable(dragHandle, targetFrame, onTapCallback)
	local dragging = false
	local moved = false
	local dragStart
	local startPos

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			moved = false
			dragStart = input.Position
			startPos = targetFrame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and onTapCallback then
						onTapCallback()
					end
				end
			end)
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - dragStart
			if delta.Magnitude > 6 then
				moved = true
			end
			targetFrame.Position = UDim2.new(
				startPos.X.Scale,
				startPos.X.Offset + delta.X,
				startPos.Y.Scale,
				startPos.Y.Offset + delta.Y
			)
		end
	end)
end

-- ScreenGui principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "HelexiaHub_V002"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.IgnoreGuiInset = true
screenGui.Parent = playerGui

-- ==========================================
-- 1. ANIMACIÓN NAVIDEÑA DE 5 SEGUNDOS (NO TAPA TODA LA PANTALLA)
-- ==========================================
local introFrame = Instance.new("Frame")
introFrame.Name = "ChristmasIntro"
introFrame.Size = UDim2.new(0, 330, 0, 145)
introFrame.Position = UDim2.new(0.5, -165, 0.22, -72)
introFrame.BackgroundColor3 = Theme.BgMain
introFrame.BackgroundTransparency = 1
introFrame.ClipsDescendants = true
introFrame.Parent = screenGui
addCorner(introFrame, 16)

local introStroke = addStroke(introFrame, Theme.ChristmasRed, 2, 0.1)
local introGrad = Instance.new("UIGradient")
introGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 45, 40)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(20, 28, 44)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(52, 22, 28)),
})
introGrad.Rotation = 35
introGrad.Parent = introFrame

-- Guirnalda superior navideña
local garland = Instance.new("Frame")
garland.Size = UDim2.new(1, 0, 0, 14)
garland.BackgroundColor3 = Theme.ChristmasGreen
garland.BorderSizePixel = 0
garland.Parent = introFrame

for i = 1, 11 do
	local bulb = Instance.new("Frame")
	bulb.Size = UDim2.new(0, 8, 0, 8)
	bulb.Position = UDim2.new(i / 12, -4, 0.5, -4)
	bulb.BackgroundColor3 = (i % 2 == 0) and Theme.ChristmasRed or Theme.Gold
	bulb.Parent = garland
	addCorner(bulb, 99)
end

-- Copos decorativos dentro del banner
for i = 1, 10 do
	local flake = Instance.new("TextLabel")
	flake.Text = "❄"
	flake.TextColor3 = Theme.SnowWhite
	flake.TextTransparency = 0.25
	flake.TextSize = math.random(12, 18)
	flake.BackgroundTransparency = 1
	flake.Size = UDim2.new(0, 20, 0, 20)
	flake.Position = UDim2.new(math.random(5, 92) / 100, 0, -0.2, 0)
	flake.Parent = introFrame

	task.spawn(function()
		task.wait(math.random() * 1.2)
		while introFrame.Parent do
			flake.Position = UDim2.new(flake.Position.X.Scale, 0, -0.15, 0)
			local t = TweenService:Create(flake, TweenInfo.new(2.2, Enum.EasingStyle.Linear), {
				Position = UDim2.new(flake.Position.X.Scale, 0, 1.05, 0)
			})
			t:Play()
			t.Completed:Wait()
		end
	end)
end

local titleLbl = Instance.new("TextLabel")
titleLbl.Text = "🎄 Helexia Hub 🎄"
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 22
titleLbl.TextColor3 = Theme.SnowWhite
titleLbl.TextTransparency = 1
titleLbl.BackgroundTransparency = 1
titleLbl.Size = UDim2.new(1, -20, 0, 34)
titleLbl.Position = UDim2.new(0, 10, 0, 22)
titleLbl.Parent = introFrame

local verLbl = Instance.new("TextLabel")
verLbl.Text = "V 0.0.2  •  ❄️ Navidad Edition"
verLbl.Font = Enum.Font.GothamSemibold
verLbl.TextSize = 14
verLbl.TextColor3 = Theme.Gold
verLbl.TextTransparency = 1
verLbl.BackgroundTransparency = 1
verLbl.Size = UDim2.new(1, -20, 0, 24)
verLbl.Position = UDim2.new(0, 10, 0, 56)
verLbl.Parent = introFrame

local authorLbl = Instance.new("TextLabel")
authorLbl.Text = "Hecho por Polot"
authorLbl.Font = Enum.Font.GothamMedium
verLbl.TextSize = 14
authorLbl.TextSize = 13
authorLbl.TextColor3 = Color3.fromRGB(165, 245, 195)
authorLbl.TextTransparency = 1
authorLbl.BackgroundTransparency = 1
authorLbl.Size = UDim2.new(1, -20, 0, 22)
authorLbl.Position = UDim2.new(0, 10, 0, 84)
authorLbl.Parent = introFrame

-- Barra de progreso de 5 segundos
local progressBg = Instance.new("Frame")
progressBg.Size = UDim2.new(0.84, 0, 0, 6)
progressBg.Position = UDim2.new(0.08, 0, 1, -16)
progressBg.BackgroundColor3 = Color3.fromRGB(35, 45, 65)
progressBg.BorderSizePixel = 0
progressBg.Parent = introFrame
addCorner(progressBg, 99)

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Theme.ChristmasRed
progressFill.BorderSizePixel = 0
progressFill.Parent = progressBg
addCorner(progressFill, 99)

-- ==========================================
-- 2. BOTÓN FLOTANTE ARRASTRABLE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("Frame")
floatBtn.Name = "FloatingButton"
floatBtn.Size = UDim2.new(0, 74, 0, 74)
floatBtn.Position = UDim2.new(0, 20, 0.5, -37)
floatBtn.BackgroundColor3 = Theme.BgMain
floatBtn.Visible = false
floatBtn.Parent = screenGui
addCorner(floatBtn, 18)

local floatStroke = addStroke(floatBtn, Theme.ChristmasRed, 2.2, 0.1)
local floatGrad = Instance.new("UIGradient")
floatGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(165, 28, 38)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 110, 62)),
})
floatGrad.Rotation = 135
floatGrad.Parent = floatBtn

local hhText = Instance.new("TextLabel")
hhText.Text = "HH"
hhText.Font = Enum.Font.GothamBlack
hhText.TextSize = 22
hhText.TextColor3 = Theme.SnowWhite
hhText.BackgroundTransparency = 1
hhText.Size = UDim2.new(1, 0, 0, 32)
hhText.Position = UDim2.new(0, 0, 0, 11)
hhText.Parent = floatBtn

local helexiaText = Instance.new("TextLabel")
helexiaText.Text = "Helexia"
helexiaText.Font = Enum.Font.GothamBold
helexiaText.TextSize = 12
helexiaText.TextColor3 = Theme.Gold
helexiaText.BackgroundTransparency = 1
helexiaText.Size = UDim2.new(1, 0, 0, 18)
helexiaText.Position = UDim2.new(0, 0, 0, 42)
helexiaText.Parent = floatBtn

-- Adorno de gorrito/estrella navideña arriba del botón
local hatBadge = Instance.new("TextLabel")
hatBadge.Text = "🎅"
hatBadge.TextSize = 18
hatBadge.BackgroundTransparency = 1
hatBadge.Size = UDim2.new(0, 24, 0, 24)
hatBadge.Position = UDim2.new(1, -16, 0, -8)
hatBadge.Parent = floatBtn

-- ==========================================
-- 3. MENÚ PRINCIPAL (ESTILO REFERENCIA + NAVIDAD)
-- ==========================================
local mainWindow = Instance.new("Frame")
mainWindow.Name = "MainMenu"
mainWindow.Size = UDim2.new(0, 560, 0, 340)
mainWindow.Position = UDim2.new(0.5, -280, 0.5, -170)
mainWindow.BackgroundColor3 = Theme.BgMain
mainWindow.Visible = false
mainWindow.ClipsDescendants = true
mainWindow.Parent = screenGui
addCorner(mainWindow, 14)
addStroke(mainWindow, Theme.Stroke, 1.5, 0.25)

-- TopBar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Theme.BgSide
topBar.BorderSizePixel = 0
topBar.Parent = mainWindow

local statusDot = Instance.new("Frame")
statusDot.Size = UDim2.new(0, 8, 0, 8)
statusDot.Position = UDim2.new(0, 14, 0.5, -4)
statusDot.BackgroundColor3 = Theme.ChristmasGreen
statusDot.Parent = topBar
addCorner(statusDot, 99)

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

-- Hacer la ventana arrastrable desde TopBar
makeDraggable(topBar, mainWindow, nil)

-- Sidebar izquierda
local sideBar = Instance.new("Frame")
sideBar.Size = UDim2.new(0, 155, 1, -38)
sideBar.Position = UDim2.new(0, 0, 0, 38)
sideBar.BackgroundColor3 = Theme.BgSide
sideBar.BorderSizePixel = 0
sideBar.Parent = mainWindow

local searchBox = Instance.new("TextBox")
searchBox.PlaceholderText = "Buscar opciones..."
searchBox.PlaceholderColor3 = Theme.TextMuted
searchBox.Text = ""
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.TextColor3 = Theme.TextMain
searchBox.BackgroundColor3 = Theme.BgCard
searchBox.Size = UDim2.new(1, -18, 0, 30)
searchBox.Position = UDim2.new(0, 9, 0, 10)
searchBox.ClearTextOnFocus = false
searchBox.Parent = sideBar
addCorner(searchBox, 7)
addStroke(searchBox, Theme.Stroke, 1, 0.5)

local tabsContainer = Instance.new("ScrollingFrame")
tabsContainer.Size = UDim2.new(1, -12, 1, -76)
tabsContainer.Position = UDim2.new(0, 6, 0, 48)
tabsContainer.BackgroundTransparency = 1
tabsContainer.ScrollBarThickness = 2
tabsContainer.Parent = sideBar

local tabsList = Instance.new("UIListLayout")
tabsList.Padding = UDim.new(0, 5)
tabsList.Parent = tabsContainer

local sideFooter = Instance.new("TextLabel")
sideFooter.Text = "V 0.0.2 • Polot ❄️"
sideFooter.Font = Enum.Font.Gotham
sideFooter.TextSize = 11
sideFooter.TextColor3 = Theme.TextMuted
sideFooter.TextXAlignment = Enum.TextXAlignment.Left
sideFooter.BackgroundTransparency = 1
sideFooter.Size = UDim2.new(1, -16, 0, 22)
sideFooter.Position = UDim2.new(0, 10, 1, -26)
sideFooter.Parent = sideBar

-- Área de contenido derecha
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -155, 1, -38)
contentArea.Position = UDim2.new(0, 155, 0, 38)
contentArea.BackgroundColor3 = Theme.BgMain
contentArea.BorderSizePixel = 0
contentArea.Parent = mainWindow

local pageHeader = Instance.new("TextLabel")
pageHeader.Text = "Inicio"
pageHeader.Font = Enum.Font.GothamBold
pageHeader.TextSize = 20
pageHeader.TextColor3 = Theme.TextMain
pageHeader.TextXAlignment = Enum.TextXAlignment.Left
pageHeader.BackgroundTransparency = 1
pageHeader.Size = UDim2.new(1, -24, 0, 28)
pageHeader.Position = UDim2.new(0, 14, 0, 10)
pageHeader.Parent = contentArea

local pageSub = Instance.new("TextLabel")
pageSub.Text = "Resumen y estado del servidor • Temporada Navideña"
pageSub.Font = Enum.Font.Gotham
pageSub.TextSize = 12
pageSub.TextColor3 = Theme.TextMuted
pageSub.TextXAlignment = Enum.TextXAlignment.Left
pageSub.BackgroundTransparency = 1
pageSub.Size = UDim2.new(1, -24, 0, 18)
pageSub.Position = UDim2.new(0, 14, 0, 36)
pageSub.Parent = contentArea

-- Página Inicio (inspirada en la imagen)
local homePage = Instance.new("Frame")
homePage.Size = UDim2.new(1, -28, 1, -64)
homePage.Position = UDim2.new(0, 14, 0, 58)
homePage.BackgroundTransparency = 1
homePage.Parent = contentArea

-- Tarjeta de Jugador
local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, 0, 0, 92)
profileCard.BackgroundColor3 = Theme.BgCard
profileCard.ClipsDescendants = true
profileCard.Parent = homePage
addCorner(profileCard, 10)
addStroke(profileCard, Theme.Stroke, 1, 0.4)

local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(0, 62, 0, 62)
avatarImg.Position = UDim2.new(0, 14, 0.5, -31)
avatarImg.BackgroundColor3 = Theme.BgSide
avatarImg.Parent = profileCard
addCorner(avatarImg, 12)

task.spawn(function()
	local ok, content = pcall(function()
		return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
	end)
	if ok and content then
		avatarImg.Image = content
	end
end)

local displayNameLbl = Instance.new("TextLabel")
displayNameLbl.Text = player.DisplayName
displayNameLbl.Font = Enum.Font.GothamBold
displayNameLbl.TextSize = 16
displayNameLbl.TextColor3 = Theme.TextMain
displayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
displayNameLbl.BackgroundTransparency = 1
displayNameLbl.Size = UDim2.new(1, -95, 0, 22)
displayNameLbl.Position = UDim2.new(0, 88, 0, 15)
displayNameLbl.Parent = profileCard

local handleLbl = Instance.new("TextLabel")
handleLbl.Text = "@" .. player.Name
handleLbl.Font = Enum.Font.Gotham
handleLbl.TextSize = 12
handleLbl.TextColor3 = Theme.TextMuted
handleLbl.TextXAlignment = Enum.TextXAlignment.Left
handleLbl.BackgroundTransparency = 1
handleLbl.Size = UDim2.new(1, -95, 0, 18)
handleLbl.Position = UDim2.new(0, 88, 0, 36)
handleLbl.Parent = profileCard

local badgeLbl = Instance.new("TextLabel")
badgeLbl.Text = "🎄 Helexia Christmas  •  Supported"
badgeLbl.Font = Enum.Font.GothamSemibold
badgeLbl.TextSize = 12
badgeLbl.TextColor3 = Color3.fromRGB(115, 235, 165)
badgeLbl.TextXAlignment = Enum.TextXAlignment.Left
badgeLbl.BackgroundTransparency = 1
badgeLbl.Size = UDim2.new(1, -95, 0, 18)
badgeLbl.Position = UDim2.new(0, 88, 0, 56)
badgeLbl.Parent = profileCard

-- Fila de métricas (FPS, PING, JUGADORES, SESIÓN)
local statsRow = Instance.new("Frame")
statsRow.Size = UDim2.new(1, 0, 0, 64)
statsRow.Position = UDim2.new(0, 0, 0, 102)
statsRow.BackgroundTransparency = 1
statsRow.Parent = homePage

local statsLayout = Instance.new("UIListLayout")
statsLayout.FillDirection = Enum.EnumDirection.Horizontal
statsLayout.Padding = UDim.new(0, 8)
statsLayout.Parent = statsRow

local function createStatBox(labelText, initVal)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.25, -6, 1, 0)
	box.BackgroundColor3 = Theme.BgCard
	box.Parent = statsRow
	addCorner(box, 8)
	addStroke(box, Theme.Stroke, 1, 0.5)

	local valLbl = Instance.new("TextLabel")
	valLbl.Text = initVal
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 14
	valLbl.TextColor3 = Theme.TextMain
	valLbl.BackgroundTransparency = 1
	valLbl.Size = UDim2.new(1, -4, 0, 26)
	valLbl.Position = UDim2.new(0, 2, 0, 8)
	valLbl.Parent = box

	local capLbl = Instance.new("TextLabel")
	capLbl.Text = labelText
	capLbl.Font = Enum.Font.GothamMedium
	capLbl.TextSize = 10
	capLbl.TextColor3 = Theme.TextMuted
	capLbl.BackgroundTransparency = 1
	capLbl.Size = UDim2.new(1, -4, 0, 16)
	capLbl.Position = UDim2.new(0, 2, 0, 34)
	capLbl.Parent = box

	return valLbl
end

local fpsVal = createStatBox("FPS", "60")
local pingVal = createStatBox("PING", "0 ms")
local playersVal = createStatBox("JUGADORES", "1/1")
local sessionVal = createStatBox("SESIÓN", "00:00")

-- Botón inferior estilo "Copiar enlace del Discord"
local copyBtn = Instance.new("TextButton")
copyBtn.Text = "🎁 Copiar enlace del Discord"
copyBtn.Font = Enum.Font.GothamBold
copyBtn.TextSize = 13
copyBtn.TextColor3 = Theme.TextMain
copyBtn.BackgroundColor3 = Theme.BgCard
copyBtn.Size = UDim2.new(1, 0, 0, 34)
copyBtn.Position = UDim2.new(0, 0, 1, -34)
copyBtn.Parent = homePage
addCorner(copyBtn, 8)
addStroke(copyBtn, Theme.ChristmasRed, 1.2, 0.3)

copyBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard("https://discord.gg/helexia") -- Cambia este enlace por el tuyo
		copyBtn.Text = "✅ ¡Enlace copiado!"
		task.wait(1.5)
		copyBtn.Text = "🎁 Copiar enlace del Discord"
	else
		copyBtn.Text = "⚠️ Clipboard no disponible"
		task.wait(1.5)
		copyBtn.Text = "🎁 Copiar enlace del Discord"
	end
end)

-- Otras pestañas (Fútbol, Jugador, Mundo)
local extraPages = {}
local function createExtraPage(name, desc)
	local p = Instance.new("ScrollingFrame")
	p.Size = UDim2.new(1, -28, 1, -64)
	p.Position = UDim2.new(0, 14, 0, 58)
	p.BackgroundTransparency = 1
	p.ScrollBarThickness = 3
	p.Visible = false
	p.Parent = contentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.Parent = p

	local info = Instance.new("TextLabel")
	info.Text = desc
	info.Font = Enum.Font.Gotham
	info.TextSize = 12
	info.TextColor3 = Theme.TextMuted
	info.TextXAlignment = Enum.TextXAlignment.Left
	info.BackgroundTransparency = 1
	info.Size = UDim2.new(1, 0, 0, 22)
	info.Parent = p

	extraPages[name] = p
	return p
end

local function addToggleOption(parentPage, labelText, callback)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 38)
	row.BackgroundColor3 = Theme.BgCard
	row.Parent = parentPage
	addCorner(row, 8)
	addStroke(row, Theme.Stroke, 1, 0.5)

	local lbl = Instance.new("TextLabel")
	lbl.Text = labelText
	lbl.Font = Enum.Font.GothamSemibold
	lbl.TextSize = 13
	lbl.TextColor3 = Theme.TextMain
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.BackgroundTransparency = 1
	lbl.Size = UDim2.new(1, -75, 1, 0)
	lbl.Position = UDim2.new(0, 12, 0, 0)
	lbl.Parent = row

	local state = false
	local btn = Instance.new("TextButton")
	btn.Text = "OFF"
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 11
	btn.TextColor3 = Theme.SnowWhite
	btn.BackgroundColor3 = Color3.fromRGB(70, 80, 100)
	btn.Size = UDim2.new(0, 52, 0, 24)
	btn.Position = UDim2.new(1, -62, 0.5, -12)
	btn.Parent = row
	addCorner(btn, 6)

	btn.MouseButton1Click:Connect(function()
		state = not state
		btn.Text = state and "ON" or "OFF"
		btn.BackgroundColor3 = state and Theme.ChristmasGreen or Color3.fromRGB(70, 80, 100)
		if callback then
			callback(state)
		end
	end)
end

-- Helper Touch auxiliar (dispara TouchInterest en partes cercanas si existen)
local autoTouchEnabled = false
local function triggerNearbyTouches()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not firetouchinterest then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("TouchTransmitter") and obj.Parent and obj.Parent:IsA("BasePart") then
			local dist = (obj.Parent.Position - root.Position).Magnitude
			if dist <= 35 then
				pcall(function()
					firetouchinterest(root, obj.Parent, 0)
					firetouchinterest(root, obj.Parent, 1)
				end)
			end
		end
	end
end

task.spawn(function()
	while task.wait(0.25) do
		if autoTouchEnabled then
			triggerNearbyTouches()
		end
	end
end)

local futbolPage = createExtraPage("Fútbol", "Opciones de Fútbol y Touch")
addToggleOption(futbolPage, "Auto Touch Cercano (35 studs)", function(v)
	autoTouchEnabled = v
end)

local jugadorPage = createExtraPage("Jugador", "Ajustes del personaje")
addToggleOption(jugadorPage, "Velocidad Extra (WalkSpeed 28)", function(v)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = v and 28 or 16
	end
end)

local mundoPage = createExtraPage("Mundo", "Utilidades del entorno")
addToggleOption(mundoPage, "Activar Touch Ahora (Pulso único)", function(v)
	if v then
		triggerNearbyTouches()
	end
end)

-- Construcción de pestañas laterales
local tabButtons = {}
local tabData = {
	{Name = "Inicio", Icon = "🏠", Sub = "Resumen y estado del servidor • Temporada Navideña"},
	{Name = "Fútbol", Icon = "⚽", Sub = "Funciones de Fútbol y Touch"},
	{Name = "Jugador", Icon = "👤", Sub = "Configuración del jugador"},
	{Name = "Mundo", Icon = "🌐", Sub = "Opciones del mundo y entorno"},
}

local function selectTab(tabName)
	for _, info in ipairs(tabData) do
		local active = (info.Name == tabName)
		local b = tabButtons[info.Name]
		if b then
			b.BackgroundColor3 = active and Theme.BgCard or Color3.fromRGB(0, 0, 0)
			b.BackgroundTransparency = active and 0 or 1
		end
	end

	pageHeader.Text = tabName
	for _, info in ipairs(tabData) do
		if info.Name == tabName then
			pageSub.Text = info.Sub
		end
	end

	homePage.Visible = (tabName == "Inicio")
	for name, page in pairs(extraPages) do
		page.Visible = (name == tabName)
	end
end

for _, info in ipairs(tabData) do
	local tBtn = Instance.new("TextButton")
	tBtn.Name = "Tab_" .. info.Name
	tBtn.Size = UDim2.new(1, 0, 0, 34)
	tBtn.BackgroundColor3 = Theme.BgCard
	tBtn.BackgroundTransparency = (info.Name == "Inicio") and 0 or 1
	tBtn.Text = ""
	tBtn.Parent = tabsContainer
	addCorner(tBtn, 8)

	local iconLbl = Instance.new("TextLabel")
	iconLbl.Text = info.Icon
	iconLbl.TextSize = 14
	iconLbl.BackgroundTransparency = 1
	iconLbl.Size = UDim2.new(0, 24, 1, 0)
	iconLbl.Position = UDim2.new(0, 6, 0, 0)
	iconLbl.Parent = tBtn

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Text = info.Name
	nameLbl.Font = Enum.Font.GothamSemibold
	nameLbl.TextSize = 13
	nameLbl.TextColor3 = Theme.TextMain
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.BackgroundTransparency = 1
	nameLbl.Size = UDim2.new(1, -34, 1, 0)
	nameLbl.Position = UDim2.new(0, 32, 0, 0)
	nameLbl.Parent = tBtn

	tBtn.MouseButton1Click:Connect(function()
		selectTab(info.Name)
	end)

	tabButtons[info.Name] = tBtn
end

-- Filtro de búsqueda en sidebar
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchBox.Text)
	for _, info in ipairs(tabData) do
		local b = tabButtons[info.Name]
		if b then
			b.Visible = (q == "" or string.find(string.lower(info.Name), q, 1, true) ~= nil)
		end
	end
end)

selectTab("Inicio")

-- Abrir / Cerrar menú desde botón flotante o botón X
local function toggleMenu()
	mainWindow.Visible = not mainWindow.Visible
end

makeDraggable(floatBtn, floatBtn, toggleMenu)
closeBtn.MouseButton1Click:Connect(function()
	mainWindow.Visible = false
end)

-- Actualización en vivo de FPS, Ping, Jugadores y Sesión
local startTime = os.clock()
local frameCounter = 0
local fpsAccum = 0

RunService.RenderStepped:Connect(function(dt)
	frameCounter += 1
	fpsAccum += dt
	if fpsAccum >= 0.5 then
		local avgFps = math.round(frameCounter / fpsAccum)
		fpsVal.Text = tostring(avgFps)
		frameCounter = 0
		fpsAccum = 0

		local pingItem = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
		if pingItem then
			pingVal.Text = tostring(math.round(pingItem:GetValue())) .. " ms"
		end

		playersVal.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local elapsed = math.floor(os.clock() - startTime)
		local mins = math.floor(elapsed / 60)
		local secs = elapsed % 60
		sessionVal.Text = string.format("%02d:%02d", mins, secs)
	end
end)

-- ==========================================
-- EJECUCIÓN DE LA ANIMACIÓN DE 5 SEGUNDOS
-- ==========================================
task.spawn(function()
	TweenService:Create(introFrame, TweenInfo.new(0.45, Enum.EasingStyle.Quint), {BackgroundTransparency = 0.05}):Play()
	TweenService:Create(titleLbl, TweenInfo.new(0.45), {TextTransparency = 0}):Play()
	TweenService:Create(verLbl, TweenInfo.new(0.55), {TextTransparency = 0}):Play()
	TweenService:Create(authorLbl, TweenInfo.new(0.65), {TextTransparency = 0}):Play()

	TweenService:Create(progressFill, TweenInfo.new(5, Enum.EasingStyle.Linear), {Size = UDim2.new(1, 0, 1, 0)}):Play()

	task.wait(5)

	local outTween = TweenService:Create(introFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quad), {
		BackgroundTransparency = 1,
		Position = UDim2.new(0.5, -165, 0.14, -72)
	})
	TweenService:Create(titleLbl, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
	TweenService:Create(verLbl, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
	TweenService:Create(authorLbl, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
	outTween:Play()
	outTween.Completed:Wait()

	introFrame:Destroy()
	floatBtn.Visible = true
end)
