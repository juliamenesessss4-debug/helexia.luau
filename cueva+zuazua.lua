-- HELEXIA HUB | TPS Edition (Botón HH + Reach sin jalar TPS + Botones Flotantes con Candado + TP a Jugadores)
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
if guiParent:FindFirstChild("Helexia_Hub_HH") then
	guiParent.Helexia_Hub_HH:Destroy()
end

-- ================= MÓDULOS OPCIONALES DEL JUEGO (SI EXISTEN) =================
local ToolManagment = nil
local Tweening = nil
pcall(function()
	local tool = player.Character and player.Character:FindFirstChildOfClass("Tool")
	if not tool then
		tool = player:FindFirstChild("Backpack") and player.Backpack:FindFirstChildOfClass("Tool")
	end
	if tool and tool.Parent then
		local tmMod = tool.Parent:FindFirstChild("ToolManagment")
		if tmMod and tmMod:IsA("ModuleScript") then
			ToolManagment = require(tmMod)
		end
		local mm = tool.Parent:FindFirstChild("Module_Management")
		local twMod = mm and mm:FindFirstChild("Tweening")
		if twMod and twMod:IsA("ModuleScript") then
			Tweening = require(twMod)
		end
	end
end)

-- ================= ESTADOS =================
local state = {
	autoTiming = false,
	autoClear = false,       -- Auto Despeje
	autoPass = false,        -- Auto Pase (toque despacito con animación)
	passPower = 28,          -- 1..100 (toque despacito)
	shotPower = 75,          -- 1..100
	jumpVal = 50,            -- 1..100
	speedVal = 20,           -- Inicial 20 (1..100)
	fovVal = 70,             -- 1..100
	hitboxEnabled = false,
	reachVal = 7,            -- Inicial 7 studs (1..100)
	showReach = false,
	tpMenuOpen = false,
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

local function makeDraggable(handle, target, canDragFn)
	local dragging = false
	local dragInput = nil
	local dragStart = nil
	local startPos = nil

	local function update(input)
		if canDragFn and not canDragFn() then return end
		local delta = input.Position - dragStart
		target.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end

	handle.InputBegan:Connect(function(input)
		if canDragFn and not canDragFn() then return end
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

-- ================= SCREEN GUI PRINCIPAL =================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "Helexia_Hub_HH"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- ================= BOTÓN DECORADO "HH" PARA ABRIR EL MENÚ =================
local hhBtn = Instance.new("TextButton")
hhBtn.Name = "HH_MenuButton"
hhBtn.Size = UDim2.new(0, 68, 0, 50)
hhBtn.Position = UDim2.new(0, 18, 0.5, -25)
hhBtn.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
hhBtn.Text = ""
hhBtn.AutoButtonColor = true
hhBtn.Parent = screenGui
addCorner(hhBtn, 14)

local hhStroke = addStroke(hhBtn, Color3.fromRGB(84, 156, 255), 2)
local hhGrad = Instance.new("UIGradient")
hhGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 34, 56)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 19, 30)),
})
hhGrad.Rotation = 45
hhGrad.Parent = hhBtn

local hhTitle = Instance.new("TextLabel")
hhTitle.Size = UDim2.new(1, 0, 0, 26)
hhTitle.Position = UDim2.new(0, 0, 0, 5)
hhTitle.BackgroundTransparency = 1
hhTitle.Text = "HH"
hhTitle.TextColor3 = Color3.fromRGB(96, 172, 255)
hhTitle.Font = Enum.Font.GothamBlack
hhTitle.TextSize = 20
hhTitle.Parent = hhBtn

local hhSub = Instance.new("TextLabel")
hhSub.Size = UDim2.new(1, 0, 0, 14)
hhSub.Position = UDim2.new(0, 0, 0, 30)
hhSub.BackgroundTransparency = 1
hhSub.Text = "HELEXIA"
hhSub.TextColor3 = Color3.fromRGB(165, 182, 212)
hhSub.Font = Enum.Font.GothamBold
hhSub.TextSize = 8
hhSub.Parent = hhBtn

makeDraggable(hhBtn, hhBtn)

-- ================= BOTÓN FLOTANTE CON CANDADO EN ESQUINA DERECHA =================
local function createActionFloatingButton(cfg)
	-- cfg = { name, label, accent, defaultPos, onTrigger }
	local unlocked = true -- candado abierto = se puede mover

	local holder = Instance.new("Frame")
	holder.Name = cfg.name
	holder.Size = UDim2.new(0, 142, 0, 44)
	holder.Position = cfg.defaultPos
	holder.BackgroundColor3 = Color3.fromRGB(20, 25, 36)
	holder.Visible = false
	holder.Parent = screenGui
	addCorner(holder, 10)
	addStroke(holder, cfg.accent or Color3.fromRGB(84, 156, 255), 1.5)

	local actionBtn = Instance.new("TextButton")
	actionBtn.Size = UDim2.new(1, -26, 1, 0)
	actionBtn.Position = UDim2.new(0, 0, 0, 0)
	actionBtn.BackgroundTransparency = 1
	actionBtn.Text = cfg.label
	actionBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
	actionBtn.Font = Enum.Font.GothamBold
	actionBtn.TextSize = 11
	actionBtn.Parent = holder

	-- Candado en esquina superior derecha
	local lockBtn = Instance.new("TextButton")
	lockBtn.Name = "LockButton"
	lockBtn.Size = UDim2.new(0, 22, 0, 22)
	lockBtn.Position = UDim2.new(1, -24, 0, 2)
	lockBtn.BackgroundColor3 = Color3.fromRGB(32, 39, 54)
	lockBtn.Text = "🔓"
	lockBtn.TextColor3 = Color3.fromRGB(120, 220, 160)
	lockBtn.Font = Enum.Font.GothamBold
	lockBtn.TextSize = 11
	lockBtn.ZIndex = 4
	lockBtn.Parent = holder
	addCorner(lockBtn, 6)

	lockBtn.MouseButton1Click:Connect(function()
		unlocked = not unlocked
		lockBtn.Text = unlocked and "🔓" or "🔒"
		lockBtn.TextColor3 = unlocked and Color3.fromRGB(120, 220, 160) or Color3.fromRGB(255, 110, 110)
	end)

	makeDraggable(actionBtn, holder, function()
		return unlocked
	end)

	actionBtn.MouseButton1Click:Connect(function()
		if cfg.onTrigger then
			cfg.onTrigger(actionBtn)
		end
	end)

	return holder
end

-- ================= LÓGICA DEL JUEGO (TPS) =================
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
	if not ball then return end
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

-- Animación de pateo del juego (welds de piernas/brazos si existe Tweening, o fallback suave)
local isAnimatingKick = false
local function playKickAnimation(isSoftPass)
	if isAnimatingKick then return end
	isAnimatingKick = true
	task.spawn(function()
		local char = player.Character
		if Tweening and char and char:FindFirstChild("Torso") then
			local rightLeg = (not ToolManagment) or (ToolManagment.check() ~= "L")
			local legName = rightLeg and "Right Leg" or "Left Leg"
			local baseLeg = rightLeg and CFrame.new(0.5, -2, 0) or CFrame.new(-0.5, -2, 0)
			local windLeg = rightLeg
				and (CFrame.new(0.5, -1.5, 1) * CFrame.fromEulerAnglesXYZ(-0.785, -0.5, 0))
				or (CFrame.new(-0.5, -1.5, 1) * CFrame.fromEulerAnglesXYZ(-0.785, 0.5, 0))
			local strikeLeg = rightLeg
				and (CFrame.new(0.5, -1.7, -1) * CFrame.fromEulerAnglesXYZ(0.78, 1, 0))
				or (CFrame.new(-0.5, -1.7, -1) * CFrame.fromEulerAnglesXYZ(0.78, -1, 0))

			pcall(function()
				Tweening.TweenWeld(legName, baseLeg, windLeg, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.08)
			end)
			task.wait(isSoftPass and 0.08 or 0.14)
			pcall(function()
				Tweening.TweenWeld(legName, windLeg, strikeLeg, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.06)
			end)
			task.wait(0.14)
			pcall(function()
				Tweening.TweenWeld(legName, strikeLeg, baseLeg, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.1)
			end)
			if ToolManagment and ToolManagment.ResetWelds then
				pcall(function() ToolManagment.ResetWelds() end)
			end
		else
			task.wait(0.14)
		end
		isAnimatingKick = false
	end)
end

local function applyBallImpulse(ball, root, speed, lift, useCameraAim)
	if not ball or not root then return end
	claimBallOwner(ball)
	local look = (useCameraAim and camera and camera.CFrame.LookVector) or root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then
		flat = Vector3.new(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z)
	end
	local vel = (flat.Unit * speed) + Vector3.new(0, lift, 0)
	if ToolManagment and ToolManagment.ApplyForce then
		local ok = pcall(function()
			ToolManagment.ApplyForce(ball, Vector3.new(1e9, 1e9, 1e9), vel, "Right Leg", true)
		end)
		if not ok then
			ball.AssemblyLinearVelocity = vel
		end
	else
		ball.AssemblyLinearVelocity = vel
	end
end

-- Auto Timing: SIN animación; reclama dueño y anticipa/bloquea al rival dentro de tu reach
local function triggerAutoTiming()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 1.4, 10) then
			claimBallOwner(ball)
			-- Leve control/desvío defensivo sin animación de patada
			local away = (ball.Position - root.Position)
			local dir = away.Magnitude > 0.1 and away.Unit or root.CFrame.LookVector
			ball.AssemblyLinearVelocity = Vector3.new(dir.X * 18, 8, dir.Z * 18)
		end
	end
end

-- Auto Despeje: CON animación de pateo y despeje fuerte
local function triggerAutoClear()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 1.6, 12) then
			playKickAnimation(false)
			local power = math.max(55, state.shotPower * 1.4)
			applyBallImpulse(ball, root, power, 28, true)
		end
	end
end

-- Auto Pase: toque despacito hacia adelante CON animación de pateo
local function triggerAutoSoftPass()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= math.max(state.reachVal * 1.5, 11) then
			playKickAnimation(true)
			local softSpeed = math.max(14, state.passPower * 0.55)
			local softLift = math.max(4, state.passPower * 0.08)
			applyBallImpulse(ball, root, softSpeed, softLift, false)
		end
	end
end

-- Botones flotantes activables desde Jugabilidad
local timingFloat = createActionFloatingButton({
	name = "FloatingAutoTiming",
	label = "⏱️ Auto Timing",
	accent = Color3.fromRGB(255, 195, 65),
	defaultPos = UDim2.new(0.75, 0, 0.55, 0),
	onTrigger = function()
		triggerAutoTiming()
	end,
})

local clearFloat = createActionFloatingButton({
	name = "FloatingAutoDespeje",
	label = "💥 Auto Despeje",
	accent = Color3.fromRGB(255, 95, 95),
	defaultPos = UDim2.new(0.75, 0, 0.65, 0),
	onTrigger = function()
		triggerAutoClear()
	end,
})

local passFloat = createActionFloatingButton({
	name = "FloatingAutoPase",
	label = "👟 Auto Pase",
	accent = Color3.fromRGB(72, 198, 128),
	defaultPos = UDim2.new(0.75, 0, 0.75, 0),
	onTrigger = function()
		triggerAutoSoftPass()
	end,
})

-- ================= VENTANA PRINCIPAL HELEXIA HUB =================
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
dot.BackgroundColor3 = Color3.fromRGB(84, 156, 255)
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
createNav("Mapa", "🗺️  Mapa")

local pInicio = createPage("Inicio")
local pJugabilidad = createPage("Jugabilidad")
local pHitbox = createPage("Hitbox")
local pJugador = createPage("Jugador")
local pMapa = createPage("Mapa")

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
	"Auto Timing",
	"Activa botón flotante (sin animación) para anular reach rival y reclamar TPS",
	false,
	function(enabled)
		state.autoTiming = enabled
		timingFloat.Visible = enabled
	end
)

createToggleCard(
	pJugabilidad,
	"Auto Despeje",
	"Activa botón flotante con animación de pateo para despejar el TPS",
	false,
	function(enabled)
		state.autoClear = enabled
		clearFloat.Visible = enabled
	end
)

createToggleCard(
	pJugabilidad,
	"Auto Pase",
	"Activa botón flotante con animación de pateo para dar pase despacito",
	false,
	function(enabled)
		state.autoPass = enabled
		passFloat.Visible = enabled
	end
)

-- ================= PESTAÑA 3: HITBOX (REACH INICIAL 7, SIN MOVER TPS AL CAMINAR) =================
createToggleCard(
	pHitbox,
	"Activar Reach / Hitbox",
	"Habilita el alcance para patear/pase/despeje sin mover el TPS al caminar",
	false,
	function(enabled)
		state.hitboxEnabled = enabled
	end
)

createCircleSlider100(
	pHitbox,
	"Rango de Reach (Hitbox)",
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
reachVisualizer.Transparency = 0.68
reachVisualizer.Anchored = true
reachVisualizer.CanCollide = false
reachVisualizer.CanQuery = false
reachVisualizer.CanTouch = false
reachVisualizer.CastShadow = false
reachVisualizer.Parent = nil

-- ================= PESTAÑA 4: JUGADOR =================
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
	"Fuerza del pase / toque despacito hacia adelante (1 - 100)",
	28,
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

-- ================= PESTAÑA 5: MAPA -> TP A JUGADORES =================
local tpMenuFrame = Instance.new("Frame")
tpMenuFrame.Name = "TP_Players_FloatMenu"
tpMenuFrame.Size = UDim2.new(0, 210, 0, 230)
tpMenuFrame.Position = UDim2.new(0.5, 120, 0.5, -115)
tpMenuFrame.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
tpMenuFrame.Visible = false
tpMenuFrame.Parent = screenGui
addCorner(tpMenuFrame, 10)
addStroke(tpMenuFrame, Color3.fromRGB(84, 156, 255), 1.4)

local tpTop = Instance.new("Frame")
tpTop.Size = UDim2.new(1, 0, 0, 32)
tpTop.BackgroundColor3 = Color3.fromRGB(24, 30, 43)
tpTop.Parent = tpMenuFrame
addCorner(tpTop, 10)

local tpTitle = Instance.new("TextLabel")
tpTitle.Size = UDim2.new(1, -12, 1, 0)
tpTitle.Position = UDim2.new(0, 12, 0, 0)
tpTitle.BackgroundTransparency = 1
tpTitle.Text = "TP a jugadores"
tpTitle.TextColor3 = Color3.fromRGB(240, 245, 255)
tpTitle.Font = Enum.Font.GothamBold
tpTitle.TextSize = 12
tpTitle.TextXAlignment = Enum.TextXAlignment.Left
tpTitle.Parent = tpTop

makeDraggable(tpTop, tpMenuFrame)

local tpScroll = Instance.new("ScrollingFrame")
tpScroll.Size = UDim2.new(1, -12, 1, -42)
tpScroll.Position = UDim2.new(0, 6, 0, 36)
tpScroll.BackgroundTransparency = 1
tpScroll.ScrollBarThickness = 3
tpScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
tpScroll.Parent = tpMenuFrame

local tpLayout = Instance.new("UIListLayout")
tpLayout.Padding = UDim.new(0, 5)
tpLayout.Parent = tpScroll

tpLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
	tpScroll.CanvasSize = UDim2.new(0, 0, 0, tpLayout.AbsoluteContentSize.Y + 8)
end)

local function refreshPlayerTPList()
	for _, child in ipairs(tpScroll:GetChildren()) do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= player then
			local b = Instance.new("TextButton")
			b.Size = UDim2.new(1, 0, 0, 28)
			b.BackgroundColor3 = Color3.fromRGB(27, 34, 48)
			b.Text = "📍 " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.TextColor3 = Color3.fromRGB(230, 236, 246)
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 11
			b.TextTruncate = Enum.TextTruncate.AtEnd
			b.Parent = tpScroll
			addCorner(b, 6)

			b.MouseButton1Click:Connect(function()
				local myRoot = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
				local targetRoot = plr.Character and plr.Character:FindFirstChild("HumanoidRootPart")
				if myRoot and targetRoot then
					myRoot.CFrame = targetRoot.CFrame * CFrame.new(0, 0, -3)
				end
			end)
		end
	end
end

createToggleCard(
	pMapa,
	"TP a jugadores",
	"Activa o desactiva el menú flotante para teletransportarte a jugadores",
	false,
	function(enabled)
		state.tpMenuOpen = enabled
		tpMenuFrame.Visible = enabled
		if enabled then
			refreshPlayerTPList()
		end
	end
)

Players.PlayerAdded:Connect(function()
	if state.tpMenuOpen then refreshPlayerTPList() end
end)
Players.PlayerRemoving:Connect(function()
	if state.tpMenuOpen then refreshPlayerTPList() end
end)

-- ================= LOOP DE FÍSICA DE JUGADOR Y VISUALIZADOR DE REACH =================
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

	if root and state.showReach then
		reachVisualizer.Parent = camera
		local diam = state.reachVal * 2
		reachVisualizer.Size = Vector3.new(1.5, diam, diam)
		reachVisualizer.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, 0, math.rad(90))
	else
		reachVisualizer.Parent = nil
	end
end)

-- Patear con clic izquierdo dentro de la reach configurada (sin jalar TPS al caminar)
mouse.Button1Down:Connect(function()
	if not state.hitboxEnabled then return end
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	for _, ball in ipairs(getTPSBalls()) do
		if (ball.Position - root.Position).Magnitude <= state.reachVal then
			playKickAnimation(false)
			applyBallImpulse(ball, root, state.shotPower * 1.35, state.shotPower * 0.32, true)
		end
	end
end)

-- ================= BUSCADOR, CONTROLES HH Y MÉTRICAS =================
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

hhBtn.MouseButton1Click:Connect(function()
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
