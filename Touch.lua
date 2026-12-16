-- ==========================================
-- HELEXIA HUB V 0.0.2 - Hecho por Polot
-- Compatible con Delta (Touch / Móvil)
-- ==========================================

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

-- Evitar duplicados si se re-ejecuta
local existingGui = playerGui:FindFirstChild("HelexiaHub_V002")
if existingGui then
	existingGui:Destroy()
end

-- Paleta navideña oscura (inspirada en el diseño de referencia)
local Theme = {
	BgMain = Color3.fromRGB(20, 24, 34),
	BgSidebar = Color3.fromRGB(16, 20, 29),
	BgCard = Color3.fromRGB(26, 33, 47),
	BgItem = Color3.fromRGB(32, 40, 56),
	Stroke = Color3.fromRGB(58, 72, 98),
	RedXmas = Color3.fromRGB(210, 52, 62),
	GreenXmas = Color3.fromRGB(42, 168, 96),
	GoldXmas = Color3.fromRGB(245, 196, 81),
	IceBlue = Color3.fromRGB(125, 205, 255),
	TextMain = Color3.fromRGB(242, 246, 255),
	TextMuted = Color3.fromRGB(155, 168, 195),
}

local DISCORD_INVITE = "https://discord.gg/tu-invitacion-aqui"

-- Helper para redondear esquinas
local function addCorner(instance, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = instance
	return corner
end

-- Helper para bordes
local function addStroke(instance, color, thickness)
	local stroke = Instance.new("UIStroke")
	stroke.Color = color or Theme.Stroke
	stroke.Thickness = thickness or 1
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = instance
	return stroke
end

-- Helper para arrastrar con Touch o Mouse sin interferir con el scroll
local function makeDraggable(dragHandle, targetFrame, onClickCallback)
	local dragging = false
	local moved = false
	local dragInput = nil
	local dragStart = Vector2.zero
	local startPos = UDim2.new()

	dragHandle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			moved = false
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			startPos = targetFrame.Position
			dragInput = input

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
					if not moved and onClickCallback then
						onClickCallback()
					end
				end
			end)
		end
	end)

	dragHandle.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement then
			if dragging and input == dragInput then
				local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
				if delta.Magnitude > 8 then
					moved = true
				end
				targetFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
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
local introCard = Instance.new("Frame")
introCard.Name = "IntroCard"
introCard.Size = UDim2.new(0, 310, 0, 175)
introCard.Position = UDim2.new(0.5, -155, 0.5, -87)
introCard.BackgroundColor3 = Theme.BgMain
introCard.ClipsDescendants = true
introCard.ZIndex = 50
introCard.Parent = screenGui
addCorner(introCard, 16)
addStroke(introCard, Theme.GoldXmas, 2)

-- Franja superior navideña (rojo + dorado)
local topGarland = Instance.new("Frame")
topGarland.Size = UDim2.new(1, 0, 0, 8)
topGarland.BackgroundColor3 = Theme.RedXmas
topGarland.BorderSizePixel = 0
topGarland.ZIndex = 52
topGarland.Parent = introCard

local garlandGrad = Instance.new("UIGradient")
garlandGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Theme.RedXmas),
	ColorSequenceKeypoint.new(0.5, Theme.GoldXmas),
	ColorSequenceKeypoint.new(1, Theme.GreenXmas),
})
garlandGrad.Parent = topGarland

-- Copos de nieve animados dentro de la tarjeta de 5s
local snowActive = true
for i = 1, 14 do
	task.spawn(function()
		local flake = Instance.new("TextLabel")
		flake.Text = (i % 2 == 0) and "❄" or "✦"
		flake.TextColor3 = (i % 3 == 0) and Theme.GoldXmas or Theme.IceBlue
		flake.TextTransparency = 0.25
		flake.Font = Enum.Font.GothamBold
		flake.TextSize = math.random(12, 18)
		flake.BackgroundTransparency = 1
		flake.Size = UDim2.new(0, 20, 0, 20)
		flake.ZIndex = 51
		flake.Parent = introCard

		while snowActive and flake.Parent do
			local startX = math.random(10, 280)
			local fallTime = math.random(16, 28) / 10
			flake.Position = UDim2.new(0, startX, 0, -20)
			local tw = TweenService:Create(flake, TweenInfo.new(fallTime, Enum.EasingStyle.Linear), {
				Position = UDim2.new(0, startX + math.random(-18, 18), 1, 10),
				Rotation = math.random(-120, 120),
			})
			tw:Play()
			task.wait(fallTime)
		end
	end)
end

local titleLabel = Instance.new("TextLabel")
titleLabel.Text = "🎄 Helexia Hub"
titleLabel.Font = Enum.Font.GothamBlack
titleLabel.TextSize = 24
titleLabel.TextColor3 = Theme.TextMain
titleLabel.BackgroundTransparency = 1
titleLabel.Position = UDim2.new(0, 16, 0, 22)
titleLabel.Size = UDim2.new(1, -32, 0, 32)
titleLabel.ZIndex = 53
titleLabel.Parent = introCard

local versionLabel = Instance.new("TextLabel")
versionLabel.Text = "V 0.0.2  •  ❄️ Edición Navidad"
versionLabel.Font = Enum.Font.GothamBold
versionLabel.TextSize = 13
versionLabel.TextColor3 = Theme.GoldXmas
versionLabel.BackgroundTransparency = 1
versionLabel.Position = UDim2.new(0, 16, 0, 56)
versionLabel.Size = UDim2.new(1, -32, 0, 22)
versionLabel.ZIndex = 53
versionLabel.Parent = introCard

local authorLabel = Instance.new("TextLabel")
authorLabel.Text = "Hecho por Polot"
authorLabel.Font = Enum.Font.GothamMedium
authorLabel.TextSize = 13
authorLabel.TextColor3 = Theme.TextMuted
authorLabel.BackgroundTransparency = 1
authorLabel.Position = UDim2.new(0, 16, 0, 82)
authorLabel.Size = UDim2.new(1, -32, 0, 22)
authorLabel.ZIndex = 53
authorLabel.Parent = introCard

-- Barra de carga de exactamente 5 segundos
local progressBg = Instance.new("Frame")
progressBg.Size = UDim2.new(1, -36, 0, 10)
progressBg.Position = UDim2.new(0, 18, 1, -34)
progressBg.BackgroundColor3 = Theme.BgSidebar
progressBg.ZIndex = 53
progressBg.Parent = introCard
addCorner(progressBg, 6)

local progressFill = Instance.new("Frame")
progressFill.Size = UDim2.new(0, 0, 1, 0)
progressFill.BackgroundColor3 = Theme.GreenXmas
progressFill.ZIndex = 54
progressFill.Parent = progressBg
addCorner(progressFill, 6)

-- ==========================================
-- 2. BOTÓN FLOTANTE ARRASTRABLE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingButton"
floatBtn.Size = UDim2.new(0, 68, 0, 68)
floatBtn.Position = UDim2.new(0, 24, 0.35, 0)
floatBtn.BackgroundColor3 = Theme.BgCard
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Visible = false
floatBtn.ZIndex = 40
floatBtn.Parent = screenGui
addCorner(floatBtn, 18)
addStroke(floatBtn, Theme.RedXmas, 2)

local hhText = Instance.new("TextLabel")
hhText.Text = "HH"
hhText.Font = Enum.Font.GothamBlack
hhText.TextSize = 22
hhText.TextColor3 = Theme.GoldXmas
hhText.BackgroundTransparency = 1
hhText.Size = UDim2.new(1, 0, 0, 34)
hhText.Position = UDim2.new(0, 0, 0, 6)
hhText.ZIndex = 41
hhText.Parent = floatBtn

local helexiaText = Instance.new("TextLabel")
helexiaText.Text = "Helexia"
helexiaText.Font = Enum.Font.GothamBold
helexiaText.TextSize = 11
helexiaText.TextColor3 = Theme.TextMain
helexiaText.BackgroundTransparency = 1
helexiaText.Size = UDim2.new(1, 0, 0, 18)
helexiaText.Position = UDim2.new(0, 0, 0, 39)
helexiaText.ZIndex = 41
helexiaText.Parent = floatBtn

-- ==========================================
-- 3. VENTANA PRINCIPAL DEL MENÚ (ESTILO REFERENCIA)
-- ==========================================
local mainWindow = Instance.new("Frame")
mainWindow.Name = "MainWindow"
mainWindow.Size = UDim2.new(0, 560, 0, 330)
mainWindow.Position = UDim2.new(0.5, -280, 0.5, -165)
mainWindow.BackgroundColor3 = Theme.BgMain
mainWindow.Visible = false
mainWindow.ClipsDescendants = true
mainWindow.ZIndex = 20
mainWindow.Parent = screenGui
addCorner(mainWindow, 14)
addStroke(mainWindow, Theme.Stroke, 1.5)

-- Topbar
local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Theme.BgSidebar
topBar.ZIndex = 22
topBar.Parent = mainWindow

local topDot = Instance.new("Frame")
topDot.Size = UDim2.new(0, 8, 0, 8)
topDot.Position = UDim2.new(0, 14, 0.5, -4)
topDot.BackgroundColor3 = Theme.GoldXmas
topDot.ZIndex = 23
topDot.Parent = topBar
addCorner(topDot, 99)

local winTitle = Instance.new("TextLabel")
winTitle.Text = "🎄 HELEXIA HUB  V 0.0.2"
winTitle.Font = Enum.Font.GothamBold
winTitle.TextSize = 13
winTitle.TextXAlignment = Enum.TextXAlignment.Left
winTitle.TextColor3 = Theme.TextMain
winTitle.BackgroundTransparency = 1
winTitle.Position = UDim2.new(0, 30, 0, 0)
winTitle.Size = UDim2.new(0.6, 0, 1, 0)
winTitle.ZIndex = 23
winTitle.Parent = topBar

local closeWinBtn = Instance.new("TextButton")
closeWinBtn.Text = "✕"
closeWinBtn.Font = Enum.Font.GothamBold
closeWinBtn.TextSize = 14
closeWinBtn.TextColor3 = Theme.TextMuted
closeWinBtn.BackgroundColor3 = Theme.BgItem
closeWinBtn.Size = UDim2.new(0, 26, 0, 24)
closeWinBtn.Position = UDim2.new(1, -34, 0.5, -12)
closeWinBtn.ZIndex = 23
closeWinBtn.Parent = topBar
addCorner(closeWinBtn, 6)

-- Sidebar izquierda
local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 165, 1, -38)
sidebar.Position = UDim2.new(0, 0, 0, 38)
sidebar.BackgroundColor3 = Theme.BgSidebar
sidebar.ZIndex = 21
sidebar.Parent = mainWindow

local searchBox = Instance.new("TextBox")
searchBox.PlaceholderText = "Buscar opciones..."
searchBox.PlaceholderColor3 = Theme.TextMuted
searchBox.Text = ""
searchBox.TextColor3 = Theme.TextMain
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.BackgroundColor3 = Theme.BgCard
searchBox.Size = UDim2.new(1, -20, 0, 30)
searchBox.Position = UDim2.new(0, 10, 0, 10)
searchBox.ZIndex = 22
searchBox.Parent = sidebar
addCorner(searchBox, 8)
addStroke(searchBox, Theme.Stroke, 1)

local tabListHolder = Instance.new("ScrollingFrame")
tabListHolder.Size = UDim2.new(1, -16, 1, -82)
tabListHolder.Position = UDim2.new(0, 8, 0, 48)
tabListHolder.BackgroundTransparency = 1
tabListHolder.ScrollBarThickness = 2
tabListHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
tabListHolder.ZIndex = 22
tabListHolder.Parent = sidebar

local tabLayout = Instance.new("UIListLayout")
tabLayout.Padding = UDim.new(0, 6)
tabLayout.Parent = tabListHolder

local sideFooter = Instance.new("TextLabel")
sideFooter.Text = "V 0.0.2 • Hecho por Polot"
sideFooter.Font = Enum.Font.GothamMedium
sideFooter.TextSize = 10
sideFooter.TextXAlignment = Enum.TextXAlignment.Left
sideFooter.TextColor3 = Theme.TextMuted
sideFooter.BackgroundTransparency = 1
sideFooter.Position = UDim2.new(0, 12, 1, -24)
sideFooter.Size = UDim2.new(1, -20, 0, 18)
sideFooter.ZIndex = 22
sideFooter.Parent = sidebar

-- Área de contenido derecha
local contentArea = Instance.new("Frame")
contentArea.Size = UDim2.new(1, -165, 1, -38)
contentArea.Position = UDim2.new(0, 165, 0, 38)
contentArea.BackgroundColor3 = Theme.BgMain
contentArea.ZIndex = 21
contentArea.Parent = mainWindow

local pages = {}
local tabButtons = {}

local function createPage(name)
	local page = Instance.new("ScrollingFrame")
	page.Name = name .. "_Page"
	page.Size = UDim2.new(1, -24, 1, -16)
	page.Position = UDim2.new(0, 12, 0, 8)
	page.BackgroundTransparency = 1
	page.ScrollBarThickness = 3
	page.Visible = false
	page.CanvasSize = UDim2.new(0, 0, 0, 420)
	page.ZIndex = 22
	page.Parent = contentArea

	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 10)
	layout.Parent = page

	pages[name] = page
	return page
end

local function selectTab(tabName)
	for name, page in pairs(pages) do
		page.Visible = (name == tabName)
	end
	for name, btn in pairs(tabButtons) do
		local active = (name == tabName)
		btn.BackgroundColor3 = active and Theme.BgItem or Theme.BgSidebar
		btn.TextColor3 = active and Theme.TextMain or Theme.TextMuted
	end
end

local function addTab(icon, labelText)
	local btn = Instance.new("TextButton")
	btn.Text = "  " .. icon .. "   " .. labelText
	btn.Font = Enum.Font.GothamBold
	btn.TextSize = 12
	btn.TextXAlignment = Enum.TextXAlignment.Left
	btn.TextColor3 = Theme.TextMuted
	btn.BackgroundColor3 = Theme.BgSidebar
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.ZIndex = 23
	btn.Parent = tabListHolder
	addCorner(btn, 8)

	tabButtons[labelText] = btn
	local page = createPage(labelText)

	btn.MouseButton1Click:Connect(function()
		selectTab(labelText)
	end)

	tabListHolder.CanvasSize = UDim2.new(0, 0, 0, tabLayout.AbsoluteContentSize.Y + 10)
	return page
end

-- Helper para agregar botones/toggles dentro de cualquier pestaña
local function addOptionButton(page, titleText, descText, callback)
	local card = Instance.new("Frame")
	card.Name = titleText
	card.Size = UDim2.new(1, -6, 0, 52)
	card.BackgroundColor3 = Theme.BgCard
	card.ZIndex = 23
	card.Parent = page
	addCorner(card, 10)
	addStroke(card, Theme.Stroke, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Text = titleText
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 13
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextColor3 = Theme.TextMain
	lbl.BackgroundTransparency = 1
	lbl.Position = UDim2.new(0, 12, 0, 6)
	lbl.Size = UDim2.new(0.65, 0, 0, 20)
	lbl.ZIndex = 24
	lbl.Parent = card

	local sub = Instance.new("TextLabel")
	sub.Text = descText
	sub.Font = Enum.Font.Gotham
	sub.TextSize = 11
	sub.TextXAlignment = Enum.TextXAlignment.Left
	sub.TextColor3 = Theme.TextMuted
	sub.BackgroundTransparency = 1
	sub.Position = UDim2.new(0, 12, 0, 26)
	sub.Size = UDim2.new(0.65, 0, 0, 18)
	sub.ZIndex = 24
	sub.Parent = card

	local actBtn = Instance.new("TextButton")
	actBtn.Text = "Activar"
	actBtn.Font = Enum.Font.GothamBold
	actBtn.TextSize = 12
	actBtn.TextColor3 = Theme.TextMain
	actBtn.BackgroundColor3 = Theme.GreenXmas
	actBtn.Size = UDim2.new(0, 82, 0, 30)
	actBtn.Position = UDim2.new(1, -94, 0.5, -15)
	actBtn.ZIndex = 24
	actBtn.Parent = card
	addCorner(actBtn, 8)

	local state = false
	actBtn.MouseButton1Click:Connect(function()
		state = not state
		actBtn.Text = state and "Activo" or "Activar"
		actBtn.BackgroundColor3 = state and Theme.RedXmas or Theme.GreenXmas
		if callback then
			callback(state)
		end
	end)
end

-- Pestañas
local inicioPage = addTab("🏠", "Inicio")
local jugadorPage = addTab("👤", "Jugador")
local mundoPage = addTab("❄️", "Mundo")

-- ==========================================
-- CONTENIDO DE "INICIO" (ESTILO REFERENCIA)
-- ==========================================
local headerTitle = Instance.new("TextLabel")
headerTitle.Text = "Inicio"
headerTitle.Font = Enum.Font.GothamBlack
headerTitle.TextSize = 18
headerTitle.TextXAlignment = Enum.TextXAlignment.Left
headerTitle.TextColor3 = Theme.TextMain
headerTitle.BackgroundTransparency = 1
headerTitle.Size = UDim2.new(1, 0, 0, 24)
headerTitle.ZIndex = 23
headerTitle.Parent = inicioPage

local headerSub = Instance.new("TextLabel")
headerSub.Text = "Resumen y estado del servidor • Helexia Hub V 0.0.2"
headerSub.Font = Enum.Font.Gotham
headerSub.TextSize = 11
headerSub.TextXAlignment = Enum.TextXAlignment.Left
headerSub.TextColor3 = Theme.TextMuted
headerSub.BackgroundTransparency = 1
headerSub.Size = UDim2.new(1, 0, 0, 16)
headerSub.ZIndex = 23
headerSub.Parent = inicioPage

-- Tarjeta de perfil del jugador
local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, -6, 0, 82)
profileCard.BackgroundColor3 = Theme.BgCard
profileCard.ZIndex = 23
profileCard.Parent = inicioPage
addCorner(profileCard, 10)
addStroke(profileCard, Theme.GoldXmas, 1)

local avatarImg = Instance.new("ImageLabel")
avatarImg.Size = UDim2.new(0, 58, 0, 58)
avatarImg.Position = UDim2.new(0, 12, 0.5, -29)
avatarImg.BackgroundColor3 = Theme.BgItem
avatarImg.ZIndex = 24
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
displayNameLbl.TextSize = 15
displayNameLbl.TextXAlignment = Enum.TextXAlignment.Left
displayNameLbl.TextColor3 = Theme.TextMain
displayNameLbl.BackgroundTransparency = 1
displayNameLbl.Position = UDim2.new(0, 80, 0, 14)
displayNameLbl.Size = UDim2.new(1, -92, 0, 22)
displayNameLbl.ZIndex = 24
displayNameLbl.Parent = profileCard

local userNameLbl = Instance.new("TextLabel")
userNameLbl.Text = "@" .. player.Name .. "  •  🎄 Navidad V 0.0.2"
userNameLbl.Font = Enum.Font.GothamMedium
userNameLbl.TextSize = 11
userNameLbl.TextXAlignment = Enum.TextXAlignment.Left
userNameLbl.TextColor3 = Theme.GreenXmas
userNameLbl.BackgroundTransparency = 1
userNameLbl.Position = UDim2.new(0, 80, 0, 38)
userNameLbl.Size = UDim2.new(1, -92, 0, 18)
userNameLbl.ZIndex = 24
userNameLbl.Parent = profileCard

-- Fila de métricas (FPS, PING, JUGADORES, SESIÓN)
local statsRow = Instance.new("Frame")
statsRow.Size = UDim2.new(1, -6, 0, 62)
statsRow.BackgroundTransparency = 1
statsRow.ZIndex = 23
statsRow.Parent = inicioPage

local grid = Instance.new("UIGridLayout")
grid.CellSize = UDim2.new(0.242, 0, 1, 0)
grid.CellPadding = UDim2.new(0.01, 0, 0, 0)
grid.Parent = statsRow

local function createStatBox(label)
	local box = Instance.new("Frame")
	box.BackgroundColor3 = Theme.BgCard
	box.ZIndex = 24
	box.Parent = statsRow
	addCorner(box, 8)
	addStroke(box, Theme.Stroke, 1)

	local valLbl = Instance.new("TextLabel")
	valLbl.Text = "--"
	valLbl.Font = Enum.Font.GothamBold
	valLbl.TextSize = 14
	valLbl.TextColor3 = Theme.TextMain
	valLbl.BackgroundTransparency = 1
	valLbl.Position = UDim2.new(0, 0, 0, 10)
	valLbl.Size = UDim2.new(1, 0, 0, 22)
	valLbl.ZIndex = 25
	valLbl.Parent = box

	local capLbl = Instance.new("TextLabel")
	capLbl.Text = label
	capLbl.Font = Enum.Font.GothamBold
	capLbl.TextSize = 9
	capLbl.TextColor3 = Theme.TextMuted
	capLbl.BackgroundTransparency = 1
	capLbl.Position = UDim2.new(0, 0, 0, 34)
	capLbl.Size = UDim2.new(1, 0, 0, 16)
	capLbl.ZIndex = 25
	capLbl.Parent = box

	return valLbl
end

local fpsVal = createStatBox("FPS")
local pingVal = createStatBox("PING")
local playersVal = createStatBox("JUGADORES")
local sessionVal = createStatBox("SESIÓN")

-- Botón copiar enlace de Discord
local discordBtn = Instance.new("TextButton")
discordBtn.Text = "📋  Copiar enlace del Discord"
discordBtn.Font = Enum.Font.GothamBold
discordBtn.TextSize = 12
discordBtn.TextColor3 = Theme.TextMain
discordBtn.BackgroundColor3 = Theme.BgCard
discordBtn.Size = UDim2.new(1, -6, 0, 38)
discordBtn.ZIndex = 24
discordBtn.Parent = inicioPage
addCorner(discordBtn, 10)
addStroke(discordBtn, Theme.Stroke, 1)

discordBtn.MouseButton1Click:Connect(function()
	if setclipboard then
		setclipboard(DISCORD_INVITE)
		discordBtn.Text = "✅  Enlace copiado al portapapeles"
		task.wait(2)
		discordBtn.Text = "📋  Copiar enlace del Discord"
	else
		discordBtn.Text = "⚠️  Portapapeles no soportado aquí"
		task.wait(2)
		discordBtn.Text = "📋  Copiar enlace del Discord"
	end
end)

-- ==========================================
-- CONTENIDO DE "JUGADOR" Y "MUNDO"
-- ==========================================
addOptionButton(jugadorPage, "Velocidad Extra (Navidad)", "Aumenta WalkSpeed de forma segura", function(enabled)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.WalkSpeed = enabled and 28 or 16
	end
end)

addOptionButton(jugadorPage, "Salto Alto", "Aumenta JumpPower / JumpHeight", function(enabled)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = enabled and 80 or 50
	end
end)

addOptionButton(mundoPage, "Clima Nevado Local", "Cambia la iluminación a un tono invernal", function(enabled)
	local lighting = game:GetService("Lighting")
	lighting.FogEnd = enabled and 350 or 100000
	lighting.FogColor = enabled and Color3.fromRGB(215, 235, 255) or Color3.fromRGB(255, 255, 255)
end)

-- Buscador funcional
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local query = string.lower(searchBox.Text)
	for _, page in pairs(pages) do
		for _, child in ipairs(page:GetChildren()) do
			if child:IsA("Frame") and child.Name ~= "" and child ~= profileCard and child ~= statsRow then
				child.Visible = (query == "" or string.find(string.lower(child.Name), query, 1, true) ~= nil)
			end
		end
	end
end)

-- Actualizar métricas en tiempo real
local startTime = os.clock()
local frameCount = 0
local lastFpsTick = os.clock()

RunService.RenderStepped:Connect(function()
	frameCount += 1
	local now = os.clock()
	if now - lastFpsTick >= 0.5 then
		fpsVal.Text = tostring(math.round(frameCount / (now - lastFpsTick)))
		frameCount = 0
		lastFpsTick = now

		local pingStat = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
		if pingStat then
			pingVal.Text = tostring(math.round(pingStat:GetValue())) .. " ms"
		else
			pingVal.Text = "N/A"
		end

		playersVal.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local elapsed = math.floor(now - startTime)
		local mins = math.floor(elapsed / 60)
		local secs = elapsed % 60
		sessionVal.Text = string.format("%02d:%02d", mins, secs)
	end
end)

-- Hacer arrastrables el botón flotante (con clic para abrir/cerrar menú) y la ventana
makeDraggable(floatBtn, floatBtn, function()
	mainWindow.Visible = not mainWindow.Visible
end)

makeDraggable(topBar, mainWindow, nil)

closeWinBtn.MouseButton1Click:Connect(function()
	mainWindow.Visible = false
end)

selectTab("Inicio")

-- ==========================================
-- EJECUTAR ANIMACIÓN DE 5 SEGUNDOS
-- ==========================================
local barTween = TweenService:Create(progressFill, TweenInfo.new(5, Enum.EasingStyle.Linear), {
	Size = UDim2.new(1, 0, 1, 0),
})
barTween:Play()

task.delay(5, function()
	snowActive = false
	local outTween = TweenService:Create(introCard, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Size = UDim2.new(0, 10, 0, 10),
		Position = UDim2.new(0.5, -5, 0.5, -5),
	})
	outTween:Play()
	outTween.Completed:Wait()
	introCard:Destroy()
	floatBtn.Visible = true
end)
