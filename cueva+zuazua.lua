-- HELEXIA HUB | TPS Edition (Speed inicial 20 + Reach inicial 7 funcional)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local startTime = os.clock()

local guiParent = pcall(function() return CoreGui end) and CoreGui or player:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("Helexia_Hub_UI") then
	guiParent.Helexia_Hub_UI:Destroy()
end

-- ================= ESTADOS Y CONFIGURACIÓN =================
local state = {
	autoPass = false,
	passPower = 45,       -- 1..100
	shotPower = 75,       -- 1..100
	jumpVal = 50,         -- 1..100
	speedVal = 20,        -- Speed inicial en 20 (1..100)
	fovVal = 70,          -- 1..100
	hitboxEnabled = false,
	reachVal = 7,         -- Reach inicial en 7 studs (1..100)
	showReach = false,
}

-- ================= UTILIDADES UI =================
local function addCorner(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 8)
	c.Parent = inst
	return c
end

local function addStroke(inst, color, thickness)
	local s = Instance.new("UIStroke")
	s.Color = color or Color3.fromRGB(45, 53, 68)
	s.Thickness = thickness or 1
	s.Parent = inst
	return s
end

local function makeDraggable(handle, target)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	local function update(input)
		local delta = input.Position - dragStart
		target.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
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
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

-- ================= SCREEN GUI Y BOTÓN FLOTANTE =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Helexia_Hub_UI"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

local floatBtn = Instance.new("TextButton")
floatBtn.Name = "FloatingToggle"
floatBtn.Size = UDim2.new(0, 134, 0, 38)
floatBtn.Position = UDim2.new(0, 20, 0.5, -19)
floatBtn.BackgroundColor3 = Color3.fromRGB(22, 27, 36)
floatBtn.TextColor3 = Color3.fromRGB(240, 244, 250)
floatBtn.Font = Enum.Font.GothamBold
floatBtn.TextSize = 13
floatBtn.Text = "⚽ Helexia Hub"
floatBtn.Parent = screenGui
addCorner(floatBtn, 10)
addStroke(floatBtn, Color3.fromRGB(74, 144, 255), 1.4)
makeDraggable(floatBtn, floatBtn)

-- ================= VENTANA PRINCIPAL FLOTANTE =================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 630, 0, 385)
mainFrame.Position = UDim2.new(0.5, -315, 0.5, -192)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
mainFrame.ClipsDescendants = true
mainFrame.Parent = screenGui
addCorner(mainFrame, 12)
addStroke(mainFrame, Color3.fromRGB(42, 50, 66), 1.2)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 40)
topBar.BackgroundColor3 = Color3.fromRGB(21, 26, 36)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(0, 14, 0.5, -4)
dot.BackgroundColor3 = Color3.fromRGB(74, 144, 255)
dot.Parent = topBar
addCorner(dot, 99)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0, 280, 1, 0)
titleLbl.Position = UDim2.new(0, 30, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Helexia Hub  V 2.89"
titleLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 28, 0, 24)
closeBtn.Position = UDim2.new(1, -36, 0.5, -12)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(215, 222, 232)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 24)
minBtn.Position = UDim2.new(1, -70, 0.5, -12)
minBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 50)
minBtn.Text = "□"
minBtn.TextColor3 = Color3.fromRGB(215, 222, 232)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.Parent = topBar
addCorner(minBtn, 6)

makeDraggable(topBar, mainFrame)

-- ================= SIDEBAR Y CONTENIDO =================
local bodyFrame = Instance.new("Frame")
bodyFrame.Size = UDim2.new(1, 0, 1, -40)
bodyFrame.Position = UDim2.new(0, 0, 0, 40)
bodyFrame.BackgroundTransparency = 1
bodyFrame.Parent = mainFrame

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 170, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(19, 23, 32)
sidebar.BorderSizePixel = 0
sidebar.Parent = bodyFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -20, 0, 30)
searchBox.Position = UDim2.new(0, 10, 0, 10)
searchBox.BackgroundColor3 = Color3.fromRGB(27, 33, 45)
searchBox.PlaceholderText = "Buscar opciones..."
searchBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 158)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(235, 240, 248)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 12
searchBox.ClearTextOnFocus = false
searchBox.Parent = sidebar
addCorner(searchBox, 7)
addStroke(searchBox, Color3.fromRGB(42, 50, 66), 1)

local navList = Instance.new("Frame")
navList.Size = UDim2.new(1, -16, 1, -76)
navList.Position = UDim2.new(0, 8, 0, 48)
navList.BackgroundTransparency = 1
navList.Parent = sidebar

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 6)
navLayout.Parent = navList

local footerLbl = Instance.new("TextLabel")
footerLbl.Size = UDim2.new(1, -16, 0, 22)
footerLbl.Position = UDim2.new(0, 8, 1, -26)
footerLbl.BackgroundTransparency = 1
footerLbl.Text = "V 2.89 • Helexia Hub"
footerLbl.TextColor3 = Color3.fromRGB(115, 125, 145)
footerLbl.Font = Enum.Font.Gotham
footerLbl.TextSize = 11
footerLbl.TextXAlignment = Enum.TextXAlignment.Left
footerLbl.Parent = sidebar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -170, 1, 0)
contentFrame.Position = UDim2.new(0, 170, 0, 0)
contentFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = bodyFrame

local pages = {}
local navBtns = {}

local function createPage(id)
	local sf = Instance.new("ScrollingFrame")
	sf.Name = id .. "_Page"
	sf.Size = UDim2.new(1, -24, 1, -20)
	sf.Position = UDim2.new(0, 12, 0, 10)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 4
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Visible = false
	sf.Parent = contentFrame

	local ul = Instance.new("UIListLayout")
	ul.Padding = UDim.new(0, 10)
	ul.Parent = sf

	ul:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, ul.AbsoluteContentSize.Y + 12)
	end)

	pages[id] = sf
	return sf
end

local function openTab(id)
	for k, p in pairs(pages) do
		p.Visible = (k == id)
	end
	for k, b in pairs(navBtns) do
		local active = (k == id)
		b.BackgroundColor3 = active and Color3.fromRGB(33, 42, 58) or Color3.fromRGB(22, 27, 37)
		b.TextColor3 = active and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(175, 185, 202)
	end
end

local function createNav(id, text)
	local b = Instance.new("TextButton")
	b.Name = id .. "_Btn"
	b.Size = UDim2.new(1, 0, 0, 36)
	b.BackgroundColor3 = Color3.fromRGB(22, 27, 37)
	b.Text = "  " .. text
	b.TextColor3 = Color3.fromRGB(175, 185, 202)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 13
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Parent = navList
	addCorner(b, 8)
	b.MouseButton1Click:Connect(function()
		openTab(id)
	end)
	navBtns[id] = b
end

createNav("Inicio", "🏠  Inicio")
createNav("Jugabilidad", "🎮  Jugabilidad")
createNav("Hitbox", "🎯  Hitbox")
createNav("Jugador", "🏃  Jugador")
createNav("Mundo", "🌐  Mundo")

local pInicio = createPage("Inicio")
local pJugabilidad = createPage("Jugabilidad")
local pHitbox = createPage("Hitbox")
local pJugador = createPage("Jugador")
local pMundo = createPage("Mundo")

-- ================= COMPONENTES REUTILIZABLES =================
local function createToggleCard(parent, title, desc, initial, onChanged)
	local card = Instance.new("Frame")
	card.Name = title
	card.Size = UDim2.new(1, 0, 0, 56)
	card.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	card.Parent = parent
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(40, 49, 66), 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -90, 0, 20)
	tLbl.Position = UDim2.new(0, 14, 0, 8)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 13
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -90, 0, 16)
	dLbl.Position = UDim2.new(0, 14, 0, 28)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = desc
	dLbl.TextColor3 = Color3.fromRGB(135, 146, 166)
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextSize = 11
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.Parent = card

	local active = initial
	local pill = Instance.new("TextButton")
	pill.Size = UDim2.new(0, 48, 0, 26)
	pill.Position = UDim2.new(1, -62, 0.5, -13)
	pill.BackgroundColor3 = active and Color3.fromRGB(72, 198, 128) or Color3.fromRGB(52, 60, 76)
	pill.Text = ""
	pill.Parent = card
	addCorner(pill, 99)

	local knob = Instance.new("Frame")
	knob.Size = UDim2.new(0, 20, 0, 20)
	knob.Position = active and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
	knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	knob.Parent = pill
	addCorner(knob, 99)

	pill.MouseButton1Click:Connect(function()
		active = not active
		pill.BackgroundColor3 = active and Color3.fromRGB(72, 198, 128) or Color3.fromRGB(52, 60, 76)
		knob.Position = active and UDim2.new(1, -23, 0.5, -10) or UDim2.new(0, 3, 0.5, -10)
		onChanged(active)
	end)

	return card
end

local function createCircleSlider100(parent, title, desc, defaultVal, onValueChanged)
	local card = Instance.new("Frame")
	card.Name = title
	card.Size = UDim2.new(1, 0, 0, 70)
	card.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	card.Parent = parent
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(40, 49, 66), 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -80, 0, 20)
	tLbl.Position = UDim2.new(0, 14, 0, 7)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 13
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local numLbl = Instance.new("TextLabel")
	numLbl.Size = UDim2.new(0, 56, 0, 20)
	numLbl.Position = UDim2.new(1, -70, 0, 7)
	numLbl.BackgroundTransparency = 1
	numLbl.Text = tostring(math.clamp(defaultVal, 1, 100))
	numLbl.TextColor3 = Color3.fromRGB(84, 156, 255)
	numLbl.Font = Enum.Font.GothamBold
	numLbl.TextSize = 13
	numLbl.TextXAlignment = Enum.TextXAlignment.Right
	numLbl.Parent = card

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -28, 0, 14)
	dLbl.Position = UDim2.new(0, 14, 0, 25)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = desc
	dLbl.TextColor3 = Color3.fromRGB(135, 146, 166)
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextSize = 11
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.Parent = card

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -28, 0, 6)
	barBg.Position = UDim2.new(0, 14, 0, 50)
	barBg.BackgroundColor3 = Color3.fromRGB(38, 46, 62)
	barBg.Parent = card
	addCorner(barBg, 99)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(84, 156, 255)
	fill.Parent = barBg
	addCorner(fill, 99)

	local circle = Instance.new("TextButton")
	circle.Size = UDim2.new(0, 18, 0, 18)
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.new(0, 0, 0.5, 0)
	circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	circle.Text = ""
	circle.Parent = barBg
	addCorner(circle, 99)
	addStroke(circle, Color3.fromRGB(84, 156, 255), 2)

	local function setVal(v)
		local clamped = math.clamp(math.floor(v + 0.5), 1, 100)
		local alpha = (clamped - 1) / 99
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		circle.Position = UDim2.new(alpha, 0, 0.5, 0)
		numLbl.Text = tostring(clamped)
		onValueChanged(clamped)
	end

	local sliding = false
	local function updateFromX(xPos)
		local absPos = barBg.AbsolutePosition.X
		local absSize = math.max(barBg.AbsoluteSize.X, 1)
		local alpha = math.clamp((xPos - absPos) / absSize, 0, 1)
		setVal(1 + alpha * 99)
	end

	circle.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			sliding = true
		end
	end)

	barBg.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			sliding = true
			updateFromX(inp.Position.X)
		end
	end)

	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			sliding = false
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if sliding and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			updateFromX(inp.Position.X)
		end
	end)

	setVal(defaultVal)
	return card
end

-- ================= PESTAÑA 1: INICIO =================
local secTitle = Instance.new("TextLabel")
secTitle.Size = UDim2.new(1, 0, 0, 22)
secTitle.BackgroundTransparency = 1
secTitle.Text = "Inicio"
secTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
secTitle.Font = Enum.Font.GothamBold
secTitle.TextSize = 16
secTitle.TextXAlignment = Enum.TextXAlignment.Left
secTitle.Parent = pInicio

local subTitle = Instance.new("TextLabel")
subTitle.Size = UDim2.new(1, 0, 0, 16)
subTitle.BackgroundTransparency = 1
subTitle.Text = "Resumen y estado del servidor"
subTitle.TextColor3 = Color3.fromRGB(135, 146, 166)
subTitle.Font = Enum.Font.Gotham
subTitle.TextSize = 11
subTitle.TextXAlignment = Enum.TextXAlignment.Left
subTitle.Parent = pInicio

local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, 0, 0, 96)
profileCard.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
profileCard.Parent = pInicio
addCorner(profileCard, 10)
addStroke(profileCard, Color3.fromRGB(40, 49, 66), 1)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0, 64, 0, 64)
avatar.Position = UDim2.new(0, 16, 0.5, -32)
avatar.BackgroundColor3 = Color3.fromRGB(34, 42, 58)
avatar.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
avatar.Parent = profileCard
addCorner(avatar, 10)

local dispLbl = Instance.new("TextLabel")
dispLbl.Size = UDim2.new(1, -100, 0, 22)
dispLbl.Position = UDim2.new(0, 92, 0, 14)
dispLbl.BackgroundTransparency = 1
dispLbl.Text = player.DisplayName
dispLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
dispLbl.Font = Enum.Font.GothamBold
dispLbl.TextSize = 15
dispLbl.TextXAlignment = Enum.TextXAlignment.Left
dispLbl.Parent = profileCard

local userLbl = Instance.new("TextLabel")
userLbl.Size = UDim2.new(1, -100, 0, 18)
userLbl.Position = UDim2.new(0, 92, 0, 38)
userLbl.BackgroundTransparency = 1
userLbl.Text = "@" .. player.Name
userLbl.TextColor3 = Color3.fromRGB(145, 156, 176)
userLbl.Font = Enum.Font.Gotham
userLbl.TextSize = 12
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.Parent = profileCard

local supLbl = Instance.new("TextLabel")
supLbl.Size = UDim2.new(1, -100, 0, 18)
supLbl.Position = UDim2.new(0, 92, 0, 58)
supLbl.BackgroundTransparency = 1
supLbl.Text = "Helexia Hub • Supported"
supLbl.TextColor3 = Color3.fromRGB(72, 198, 128)
supLbl.Font = Enum.Font.GothamSemibold
supLbl.TextSize = 12
supLbl.TextXAlignment = Enum.TextXAlignment.Left
supLbl.Parent = profileCard

local statsGridFrame = Instance.new("Frame")
statsGridFrame.Size = UDim2.new(1, 0, 0, 72)
statsGridFrame.BackgroundTransparency = 1
statsGridFrame.Parent = pInicio

local sGrid = Instance.new("UIGridLayout")
sGrid.CellSize = UDim2.new(0.25, -8, 1, 0)
sGrid.CellPadding = UDim2.new(0, 10, 0, 0)
sGrid.Parent = statsGridFrame

local function makeMetric(label)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	f.Parent = statsGridFrame
	addCorner(f, 10)
	addStroke(f, Color3.fromRGB(40, 49, 66), 1)

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, 0, 0, 28)
	v.Position = UDim2.new(0, 0, 0, 12)
	v.BackgroundTransparency = 1
	v.Text = "--"
	v.TextColor3 = Color3.fromRGB(84, 156, 255)
	v.Font = Enum.Font.GothamBold
	v.TextSize = 16
	v.Parent = f

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 16)
	l.Position = UDim2.new(0, 0, 0, 42)
	l.BackgroundTransparency = 1
	l.Text = label
	l.TextColor3 = Color3.fromRGB(130, 140, 158)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 10
	l.Parent = f
	return v
end

local mFps = makeMetric("FPS")
local mPing = makeMetric("PING")
local mPlrs = makeMetric("JUGADORES")
local mSess = makeMetric("SESIÓN")

-- ================= PESTAÑA 2: JUGABILIDAD =================
createToggleCard(
	pJugabilidad,
	"Auto Pase / Toques Desprecios Adelante",
	"Da toques rápidos hacia adelante usando la Potencia de Pase",
	false,
	function(enabled)
		state.autoPass = enabled
	end
)

local kickPulseBtn = Instance.new("TextButton")
kickPulseBtn.Name = "Patear Balón TPS"
kickPulseBtn.Size = UDim2.new(1, 0, 0, 40)
kickPulseBtn.BackgroundColor3 = Color3.fromRGB(25, 32, 46)
kickPulseBtn.Text = "⚡  Patear Balón TPS (Usa Potencia de Disparo)"
kickPulseBtn.TextColor3 = Color3.fromRGB(240, 244, 250)
kickPulseBtn.Font = Enum.Font.GothamSemibold
kickPulseBtn.TextSize = 13
kickPulseBtn.Parent = pJugabilidad
addCorner(kickPulseBtn, 8)
addStroke(kickPulseBtn, Color3.fromRGB(46, 56, 76), 1)

-- ================= PESTAÑA 3: HITBOX (REACH FUNCIONAL, INICIAL 7) =================
createToggleCard(
	pHitbox,
	"Activar Imán (Hitbox)",
	"Activa el alcance / reach para controlar y tocar el balón TPS",
	false,
	function(enabled)
		state.hitboxEnabled = enabled
	end
)

createCircleSlider100(
	pHitbox,
	"Rango del Imán (Hitbox / Reach)",
	"Distancia en studs del reach (1 - 100, inicial: 7)",
	7,
	function(val)
		state.reachVal = val
	end
)

createToggleCard(
	pHitbox,
	"Visualizar La Reach",
	"Muestra el área de reach solo para ti (cliente local)",
	false,
	function(enabled)
		state.showReach = enabled
	end
)

local reachVisualizer = Instance.new("Part")
reachVisualizer.Name = "LocalReachVisualizer"
reachVisualizer.Shape = Enum.PartType.Cylinder
reachVisualizer.Material = Enum.Material.ForceField
reachVisualizer.Color = Color3.fromRGB(84, 156, 255)
reachVisualizer.Transparency = 0.65
reachVisualizer.Anchored = true
reachVisualizer.CanCollide = false
reachVisualizer.CanQuery = false
reachVisualizer.CanTouch = false
reachVisualizer.CastShadow = false
reachVisualizer.Parent = nil

-- ================= PESTAÑA 4: JUGADOR (SPEED INICIAL 20) =================
createCircleSlider100(
	pJugador,
	"Potencia de Disparo (Patear)",
	"Fuerza al patear / disparar el balón TPS (1 - 100)",
	75,
	function(val)
		state.shotPower = val
	end
)

createCircleSlider100(
	pJugador,
	"Potencia de Pase",
	"Fuerza para dar pase y toques hacia adelante (1 - 100)",
	45,
	function(val)
		state.passPower = val
	end
)

createCircleSlider100(
	pJugador,
	"Jump",
	"Ajusta la altura de salto del personaje (1 - 100)",
	50,
	function(val)
		state.jumpVal = val
	end
)

createCircleSlider100(
	pJugador,
	"Speed",
	"Ajusta la velocidad WalkSpeed (1 - 100, inicial: 20)",
	20,
	function(val)
		state.speedVal = val
	end
)

createCircleSlider100(
	pJugador,
	"FOV",
	"Ajusta el campo de visión de la cámara (1 - 100)",
	70,
	function(val)
		state.fovVal = val
	end
)

-- ================= PESTAÑA 5: MUNDO =================
local tpBtn = Instance.new("TextButton")
tpBtn.Name = "Ir al Centro"
tpBtn.Size = UDim2.new(1, 0, 0, 40)
tpBtn.BackgroundColor3 = Color3.fromRGB(25, 32, 46)
tpBtn.Text = "📍  Ir al Centro del Campo"
tpBtn.TextColor3 = Color3.fromRGB(240, 244, 250)
tpBtn.Font = Enum.Font.GothamSemibold
tpBtn.TextSize = 13
tpBtn.Parent = pMundo
addCorner(tpBtn, 8)
addStroke(tpBtn, Color3.fromRGB(46, 56, 76), 1)
tpBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if root then
		root.CFrame = CFrame.new(0, 10, 0)
	end
end)

-- ================= LÓGICA DE BALÓN TPS, REACH, PASE Y DISPARO =================
local function getTPSBalls()
	local list = {}
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "TPS" then
			table.insert(list, obj)
		end
	end
	return list
end

local function claimBallOwner(ball)
	local ownerVal = ball:FindFirstChild("Owner")
	local remote = ReplicatedStorage:FindFirstChild("ChangeOwner")
	if remote and remote:IsA("RemoteEvent") then
		if not ownerVal or ownerVal.Value ~= player then
			pcall(function()
				remote:FireServer(ball)
			end)
		end
	end
end

local function shootBall(ball, root, power100)
	if not ball or not root then return end
	claimBallOwner(ball)
	local speed = power100 * 1.45
	local lift = power100 * 0.35
	local dir = (camera and camera.CFrame.LookVector or root.CFrame.LookVector)
	local flatDir = Vector3.new(dir.X, 0, dir.Z)
	if flatDir.Magnitude < 0.01 then
		flatDir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	ball.AssemblyLinearVelocity = (flatDir.Unit * speed) + Vector3.new(0, lift, 0)
end

local function passBall(ball, root, power100)
	if not ball or not root then return end
	claimBallOwner(ball)
	local speed = power100 * 1.05
	local lift = power100 * 0.14
	local forwardDir = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	if forwardDir.Magnitude < 0.01 then
		forwardDir = Vector3.new(0, 0, -1)
	end
	ball.AssemblyLinearVelocity = (forwardDir.Unit * speed) + Vector3.new(0, lift, 0)
end

local function applyReachToBall(ball, root, reachStuds)
	claimBallOwner(ball)
	local toPlayer = root.Position - ball.Position
	local dist = toPlayer.Magnitude
	if dist <= reachStuds and dist > 0.01 then
		local desiredPos = root.Position + (root.CFrame.LookVector * math.min(3.5, reachStuds * 0.5))
		local pullVec = desiredPos - ball.Position
		ball.AssemblyLinearVelocity = (pullVec * 10) + (root.CFrame.LookVector * 6)
	end
end

kickPulseBtn.MouseButton1Click:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 2.5, 16) then
			shootBall(ball, root, state.shotPower)
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.G then
		local char = player.Character
		local root = char and char:FindFirstChild("HumanoidRootPart")
		if not root then return end
		for _, ball in ipairs(getTPSBalls()) do
			if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 1.6, 12) then
				passBall(ball, root, state.passPower)
			end
		end
	end
end)

mouse.Button1Down:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 1.5, 10) then
			shootBall(ball, root, state.shotPower)
		end
	end
end)

local lastAutoTap = 0

RunService.Heartbeat:Connect(function()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if hum then
		hum.WalkSpeed = state.speedVal
		if hum.UseJumpPower then
			hum.JumpPower = state.jumpVal
		else
			hum.JumpHeight = math.max(1, state.jumpVal * 0.25)
		end
	end

	if camera then
		camera.FieldOfView = math.clamp(state.fovVal, 1, 100)
	end

	if root then
		if state.showReach then
			reachVisualizer.Parent = camera
			local diam = state.reachVal * 2
			reachVisualizer.Size = Vector3.new(2, diam, diam)
			reachVisualizer.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, math.rad(90))
		else
			reachVisualizer.Parent = nil
		end

		local balls = getTPSBalls()
		for _, ball in ipairs(balls) do
			local dist = (ball.Position - root.Position).Magnitude

			if state.hitboxEnabled and dist <= state.reachVal then
				applyReachToBall(ball, root, state.reachVal)
			end

			if state.autoPass and dist <= math.max(state.reachVal, 10) then
				local now = os.clock()
				if now - lastAutoTap >= 0.14 then
					lastAutoTap = now
					passBall(ball, root, state.passPower)
				end
			end
		end
	else
		reachVisualizer.Parent = nil
	end
end)

-- ================= BUSCADOR, VENTANA Y MÉTRICAS =================
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	local q = searchBox.Text:lower()
	for _, p in pairs(pages) do
		for _, child in ipairs(p:GetChildren()) do
			if child:IsA("Frame") or child:IsA("TextButton") then
				if child ~= secTitle and child ~= subTitle and child ~= profileCard and child ~= statsGridFrame then
					child.Visible = (q == "" or child.Name:lower():find(q, 1, true) ~= nil)
				end
			end
		end
	end
end)

floatBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = not mainFrame.Visible
end)

closeBtn.MouseButton1Click:Connect(function()
	mainFrame.Visible = false
end)

minBtn.MouseButton1Click:Connect(function()
	bodyFrame.Visible = not bodyFrame.Visible
	mainFrame.Size = bodyFrame.Visible and UDim2.new(0, 630, 0, 385) or UDim2.new(0, 630, 0, 40)
end)

local frames = 0
local lastTick = os.clock()

RunService.RenderStepped:Connect(function()
	frames += 1
	local now = os.clock()
	if now - lastTick >= 0.5 then
		local fps = math.floor(frames / (now - lastTick))
		frames = 0
		lastTick = now

		mFps.Text = tostring(fps)
		local pingStat = Stats.Network.ServerStatsItem["Data Ping"]
		mPing.Text = pingStat and (math.floor(pingStat:GetValue()) .. " ms") or "--"
		mPlrs.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers

		local elapsed = math.floor(now - startTime)
		mSess.Text = string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60)
	end
end)

openTab("Inicio")
