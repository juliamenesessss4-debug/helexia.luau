-- HELEXIA HUB V 0.1.2 | Hecho por Polot (TPS Edition - Reach PvP, Auto Tiro Atrás & Potencia Real, Sin Lag)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local MarketplaceService = game:GetService("MarketplaceService")
local Lighting = game:GetService("Lighting")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera
local startTime = os.clock()

local guiParent = pcall(function() return CoreGui end) and CoreGui or player:WaitForChild("PlayerGui")
if guiParent:FindFirstChild("Helexia_Hub_V012") then
	guiParent.Helexia_Hub_V012:Destroy()
end

-- ================= NOMBRE DEL JUEGO =================
local gameName = "TPS Football"
task.spawn(function()
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfo(game.PlaceId)
	end)
	if ok and info and info.Name then
		gameName = info.Name
	end
end)

-- ================= CACHÉ DE BALONES TPS (SIN LAG, INCLUYE PVP Y CARGA TARDÍA) =================
local tpsBalls = {}
local function registerBall(obj)
	if obj:IsA("BasePart") and obj.Name == "TPS" then
		tpsBalls[obj] = true
	end
end
for _, obj in ipairs(workspace:GetDescendants()) do
	registerBall(obj)
end
workspace.DescendantAdded:Connect(registerBall)
workspace.DescendantRemoving:Connect(function(obj)
	tpsBalls[obj] = nil
end)

local function rescanBallsLight()
	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.Name == "TPS" then
			tpsBalls[obj] = true
		end
	end
end

-- ================= MÓDULOS DE TOOLS (SHOOT, PASE, GK, CABESITA, TACKLE) =================
local ToolManagment = nil
local Tweening = nil

local function getEquippedTool()
	local char = player.Character
	if not char then return nil end
	for _, item in ipairs(char:GetChildren()) do
		if item:IsA("Tool") then
			return item
		end
	end
	return nil
end

local function resolveGameModules()
	local char = player.Character
	local bp = player:FindFirstChild("Backpack")
	local refTool = getEquippedTool()
	if not refTool and char then
		refTool = char:FindFirstChildOfClass("Tool")
	end
	if not refTool and bp then
		refTool = bp:FindFirstChildOfClass("Tool")
	end

	pcall(function()
		local container = refTool and refTool.Parent
		if container then
			local tm = container:FindFirstChild("ToolManagment")
			if tm and tm:IsA("ModuleScript") then
				ToolManagment = require(tm)
			end
			local mm = container:FindFirstChild("Module_Management")
			local tw = mm and mm:FindFirstChild("Tweening")
			if tw and tw:IsA("ModuleScript") then
				Tweening = require(tw)
			end
		end
	end)
end
task.defer(resolveGameModules)

-- ================= ESTADOS =================
local state = {
	autoTimingON = false,
	autoClearON = false,
	autoPassON = false,
	autoBackShotON = false,

	passPower = 26,
	shotPower = 75,
	jumpVal = 50,
	speedVal = 20,
	fovVal = 70,
	hitboxEnabled = false,
	reachVal = 7,
	showReach = false,
	lowGraphicsON = false,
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
screenGui.Name = "Helexia_Hub_V012"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = guiParent

-- ================= ANIMACIÓN DE INICIO (2 SEGUNDOS, SIN FONDO QUE TAPE PANTALLA) =================
local introCard = Instance.new("Frame")
introCard.Name = "IntroBanner"
introCard.Size = UDim2.new(0, 290, 0, 128)
introCard.AnchorPoint = Vector2.new(0.5, 0.5)
introCard.Position = UDim2.new(0.5, 0, 0.36, 0)
introCard.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
introCard.ZIndex = 50
introCard.Parent = screenGui
addCorner(introCard, 14)
addStroke(introCard, Color3.fromRGB(84, 156, 255), 2)

local introGrad = Instance.new("UIGradient")
introGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 40, 66)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(14, 19, 30)),
})
introGrad.Rotation = 40
introGrad.Parent = introCard

local introTitle = Instance.new("TextLabel")
introTitle.Size = UDim2.new(1, -20, 0, 32)
introTitle.Position = UDim2.new(0, 10, 0, 14)
introTitle.BackgroundTransparency = 1
introTitle.Text = "Helexia Hub"
introTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
introTitle.Font = Enum.Font.GothamBlack
introTitle.TextSize = 23
introTitle.ZIndex = 51
introTitle.Parent = introCard

local introVer = Instance.new("TextLabel")
introVer.Size = UDim2.new(1, -20, 0, 20)
introVer.Position = UDim2.new(0, 10, 0, 48)
introVer.BackgroundTransparency = 1
introVer.Text = "V 0.1.2"
introVer.TextColor3 = Color3.fromRGB(96, 172, 255)
introVer.Font = Enum.Font.GothamBold
introVer.TextSize = 15
introVer.ZIndex = 51
introVer.Parent = introCard

local introAuthor = Instance.new("TextLabel")
introAuthor.Size = UDim2.new(1, -20, 0, 20)
introAuthor.Position = UDim2.new(0, 10, 0, 72)
introAuthor.BackgroundTransparency = 1
introAuthor.Text = "Hecho por Polot"
introAuthor.TextColor3 = Color3.fromRGB(120, 220, 160)
introAuthor.Font = Enum.Font.GothamSemibold
introAuthor.TextSize = 13
introAuthor.ZIndex = 51
introAuthor.Parent = introCard

local barTrack = Instance.new("Frame")
barTrack.Size = UDim2.new(1, -28, 0, 4)
barTrack.Position = UDim2.new(0, 14, 1, -14)
barTrack.BackgroundColor3 = Color3.fromRGB(34, 43, 62)
barTrack.ZIndex = 51
barTrack.Parent = introCard
addCorner(barTrack, 99)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0, 0, 1, 0)
barFill.BackgroundColor3 = Color3.fromRGB(84, 156, 255)
barFill.ZIndex = 52
barFill.Parent = barTrack
addCorner(barFill, 99)

-- ================= BOTÓN DECORADO "HH" PARA ABRIR EL MENÚ =================
local hhBtn = Instance.new("TextButton")
hhBtn.Name = "HH_MenuButton"
hhBtn.Size = UDim2.new(0, 68, 0, 50)
hhBtn.Position = UDim2.new(0, 18, 0.5, -25)
hhBtn.BackgroundColor3 = Color3.fromRGB(18, 24, 38)
hhBtn.Text = ""
hhBtn.AutoButtonColor = true
hhBtn.Visible = false
hhBtn.Parent = screenGui
addCorner(hhBtn, 14)
addStroke(hhBtn, Color3.fromRGB(84, 156, 255), 2)

local hhGrad = Instance.new("UIGradient")
hhGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(28, 40, 68)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(13, 18, 28)),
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

-- ================= BOTONES FLOTANTES CON CANDADO EN ESQUINA DERECHA =================
local function createToggleFloatingButton(cfg)
	local unlocked = true
	local isOn = false

	local holder = Instance.new("Frame")
	holder.Name = cfg.name
	holder.Size = UDim2.new(0, 148, 0, 46)
	holder.Position = cfg.defaultPos
	holder.BackgroundColor3 = Color3.fromRGB(20, 25, 36)
	holder.Visible = false
	holder.Parent = screenGui
	addCorner(holder, 10)
	local stroke = addStroke(holder, cfg.accent or Color3.fromRGB(84, 156, 255), 1.5)

	local toggleBtn = Instance.new("TextButton")
	toggleBtn.Size = UDim2.new(1, -26, 1, 0)
	toggleBtn.Position = UDim2.new(0, 0, 0, 0)
	toggleBtn.BackgroundTransparency = 1
	toggleBtn.Text = cfg.title .. "\n[OFF]"
	toggleBtn.TextColor3 = Color3.fromRGB(220, 228, 240)
	toggleBtn.Font = Enum.Font.GothamBold
	toggleBtn.TextSize = 11
	toggleBtn.Parent = holder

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

	makeDraggable(toggleBtn, holder, function()
		return unlocked
	end)

	local function setModeState(newState)
		isOn = newState
		if isOn then
			toggleBtn.Text = cfg.title .. "\n[ON]"
			toggleBtn.TextColor3 = Color3.fromRGB(115, 235, 155)
			stroke.Color = Color3.fromRGB(72, 198, 128)
		else
			toggleBtn.Text = cfg.title .. "\n[OFF]"
			toggleBtn.TextColor3 = Color3.fromRGB(220, 228, 240)
			stroke.Color = cfg.accent or Color3.fromRGB(84, 156, 255)
		end
		if cfg.onStateChanged then
			cfg.onStateChanged(isOn)
		end
	end

	toggleBtn.MouseButton1Click:Connect(function()
		setModeState(not isOn)
	end)

	return {
		Frame = holder,
		SetVisible = function(vis)
			holder.Visible = vis
			if not vis then
				setModeState(false)
			end
		end,
	}
end

local function createManualActionFloatingButton(cfg)
	local unlocked = true

	local holder = Instance.new("Frame")
	holder.Name = cfg.name
	holder.Size = UDim2.new(0, 148, 0, 44)
	holder.Position = cfg.defaultPos
	holder.BackgroundColor3 = Color3.fromRGB(20, 25, 36)
	holder.Visible = false
	holder.Parent = screenGui
	addCorner(holder, 10)
	addStroke(holder, cfg.accent or Color3.fromRGB(165, 125, 255), 1.5)

	local actionBtn = Instance.new("TextButton")
	actionBtn.Size = UDim2.new(1, -26, 1, 0)
	actionBtn.Position = UDim2.new(0, 0, 0, 0)
	actionBtn.BackgroundTransparency = 1
	actionBtn.Text = cfg.title
	actionBtn.TextColor3 = Color3.fromRGB(240, 245, 255)
	actionBtn.Font = Enum.Font.GothamBold
	actionBtn.TextSize = 11
	actionBtn.Parent = holder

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
			cfg.onTrigger()
		end
	end)

	return {
		Frame = holder,
		SetVisible = function(vis)
			holder.Visible = vis
		end,
	}
end

-- ================= MECÁNICAS DEL BALÓN TPS, POTENCIA, TIRO ATRÁS Y SOMBRERITO =================
local isKickAnimPlaying = false
local function playShootToolAnimation()
	if isKickAnimPlaying then return end
	isKickAnimPlaying = true
	resolveGameModules()

	task.spawn(function()
		local char = player.Character
		if Tweening and char and char:FindFirstChild("Torso") then
			local footSide = (ToolManagment and ToolManagment.check and ToolManagment.check() == "L") and "Left Leg" or "Right Leg"
			local base = (footSide == "Right Leg") and CFrame.new(0.5, -2, 0) or CFrame.new(-0.5, -2, 0)
			local wind = (footSide == "Right Leg")
				and (CFrame.new(0.5, -1.5, 1) * CFrame.fromEulerAnglesXYZ(-0.785, -0.5, 0))
				or (CFrame.new(-0.5, -1.5, 1) * CFrame.fromEulerAnglesXYZ(-0.785, 0.5, 0))
			local follow = (footSide == "Right Leg")
				and (CFrame.new(0.5, -1.5, -1) * CFrame.fromEulerAnglesXYZ(0.3490658503988659, 0, 0))
				or (CFrame.new(-0.5, -1.5, -1) * CFrame.fromEulerAnglesXYZ(0.3490658503988659, 0, 0))

			pcall(function()
				Tweening.TweenWeld(footSide, base, wind, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.08)
			end)
			task.wait(0.08)
			pcall(function()
				Tweening.TweenWeld(footSide, wind, follow, Enum.EasingDirection.Out, Enum.EasingStyle.Quad, 0.05)
			end)
			task.wait(0.14)
			pcall(function()
				Tweening.TweenWeld(footSide, follow, base, Enum.EasingDirection.InOut, Enum.EasingStyle.Linear, 0.1)
			end)
			task.wait(0.1)
			if ToolManagment and ToolManagment.ResetWelds then
				pcall(function() ToolManagment.ResetWelds() end)
			end
		else
			task.wait(0.12)
		end
		isKickAnimPlaying = false
	end)
end

local function claimBallOwner(ball)
	local remote = ReplicatedStorage:FindFirstChild("ChangeOwner")
	if remote and remote:IsA("RemoteEvent") then
		pcall(function()
			remote:FireServer(ball)
		end)
	end
end

local function getActiveLegName()
	if ToolManagment and ToolManagment.check then
		local ok, side = pcall(function() return ToolManagment.check() end)
		if ok and side == "L" then
			return "Left Leg"
		end
	end
	return "Right Leg"
end

local function applyVelocityToBall(ball, vel)
	claimBallOwner(ball)
	if ToolManagment and ToolManagment.ApplyForce then
		local ok = pcall(function()
			ToolManagment.ApplyForce(ball, Vector3.new(1e9, 1e9, 1e9), vel, getActiveLegName(), true)
		end)
		if not ok then
			ball.AssemblyLinearVelocity = vel
		end
	else
		ball.AssemblyLinearVelocity = vel
	end
end

-- Usa Potencia de Disparo (Patear) real (1 - 100)
local function getShotSpeedFromSlider()
	return math.clamp(state.shotPower * 1.45, 10, 145)
end

local function pushBallDirection(ball, root, dirVec, speed, lift)
	local flat = Vector3.new(dirVec.X, 0, dirVec.Z)
	if flat.Magnitude < 0.01 then
		flat = Vector3.new(0, 0, -1)
	end
	local vel = (flat.Unit * speed) + Vector3.new(0, lift, 0)
	applyVelocityToBall(ball, vel)
end

-- Sombrerito manual con rebote más bajo y controlado (jugador + 0.5 studs con Shoot)
local function triggerManualSombrero()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not root then return end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local playerHeight = (hum and hum.HipHeight and hum.HipHeight > 0 and (hum.HipHeight * 2.2)) or 4.5
	local targetHeight = math.max(2.2, (playerHeight * 0.55) + 0.5)
	local gravity = workspace.Gravity > 0 and workspace.Gravity or 196.2
	local upVel = math.sqrt(math.max(2 * gravity * targetHeight, 24)) * 0.65

	local look = root.CFrame.LookVector
	local flat = Vector3.new(look.X, 0, look.Z)
	if flat.Magnitude < 0.01 then
		flat = Vector3.new(0, 0, -1)
	end

	local searchRadius = math.max(state.reachVal, 8)
	for ball in pairs(tpsBalls) do
		if ball and ball.Parent and (ball.Position - root.Position).Magnitude <= searchRadius then
			playShootToolAnimation()
			local vel = (flat.Unit * 8) + Vector3.new(0, upVel, 0)
			applyVelocityToBall(ball, vel)
		end
	end
end

-- ================= REACH / HITBOX DEL PIE HACIA ARRIBA (EN TODO LADO INCLUIDO PVP) =================
local hasFireTouch = (typeof(firetouchinterest) == "function")

local function getFootPosition(char, root)
	local rLeg = char:FindFirstChild("Right Leg") or char:FindFirstChild("RightFoot")
	local lLeg = char:FindFirstChild("Left Leg") or char:FindFirstChild("LeftFoot")
	if rLeg and lLeg then
		local avg = (rLeg.Position + lLeg.Position) * 0.5
		return Vector3.new(avg.X, avg.Y - 0.85, avg.Z)
	end
	return root.Position - Vector3.new(0, 2.7, 0)
end

-- Altura igual al valor puesto en Reach / Hitbox, medida desde el pie hacia arriba
local function getReachValue()
	return state.reachVal
end

local function isBallInsideReach(ballPos, char, root)
	local reachSize = getReachValue()
	local footPos = getFootPosition(char, root)

	if not state.hitboxEnabled then
		local dx = ballPos.X - footPos.X
		local dz = ballPos.Z - footPos.Z
		local dy = ballPos.Y - footPos.Y
		return ((dx * dx) + (dz * dz)) <= 25 and dy >= -2 and dy <= 6
	end

	local dx = ballPos.X - footPos.X
	local dz = ballPos.Z - footPos.Z
	local horizDistSq = (dx * dx) + (dz * dz)
	local heightAboveFoot = ballPos.Y - footPos.Y
	return horizDistSq <= (reachSize * reachSize) and heightAboveFoot >= -1.5 and heightAboveFoot <= reachSize
end

local function triggerNativeToolTouchOnBall(char, ball)
	if not hasFireTouch then return end
	local partsToTouch = {
		char:FindFirstChild("Right Leg"),
		char:FindFirstChild("Left Leg"),
		char:FindFirstChild("Right Arm"),
		char:FindFirstChild("Left Arm"),
		char:FindFirstChild("Head"),
		char:FindFirstChild("Torso"),
	}
	for _, limb in ipairs(partsToTouch) do
		if limb and limb:IsA("BasePart") then
			pcall(function()
				firetouchinterest(limb, ball, 0)
				firetouchinterest(limb, ball, 1)
			end)
		end
	end
end

-- Disparo real al soltar tool equipada (Shoot / Pase / GK / Cabesita) respetando Potencia de Disparo
local pendingToolCharge = false
local toolChargeStart = 0

local function onToolReleaseKick()
	if not state.hitboxEnabled then return end
	local tool = getEquippedTool()
	if not tool then return end

	resolveGameModules()
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not char or not root then return end

	local toolName = tool.Name:lower()
	local isPassTool = toolName:find("pass") or toolName:find("pase")
	local heldTime = pendingToolCharge and math.clamp(os.clock() - toolChargeStart, 0.15, 1.5) or 0.65
	local chargeFactor = math.clamp(heldTime / 1.0, 0.35, 1.25)

	for ball in pairs(tpsBalls) do
		if ball and ball.Parent and isBallInsideReach(ball.Position, char, root) then
			claimBallOwner(ball)
			triggerNativeToolTouchOnBall(char, ball)

			local look = root.CFrame.LookVector
			local flat = Vector3.new(look.X, 0, look.Z)
			if flat.Magnitude < 0.01 then
				flat = Vector3.new(0, 0, -1)
			end

			if isPassTool then
				local pSpeed = math.clamp(state.passPower * 0.75 * chargeFactor, 8, 95)
				pushBallDirection(ball, root, flat.Unit, pSpeed, math.clamp(state.passPower * 0.08, 2, 12))
			else
				local sSpeed = math.clamp(getShotSpeedFromSlider() * chargeFactor, 12, 165)
				pushBallDirection(ball, root, flat.Unit, sSpeed, math.clamp(state.shotPower * 0.18, 5, 28))
			end
		end
	end
	pendingToolCharge = false
end

mouse.Button1Down:Connect(function()
	if getEquippedTool() then
		pendingToolCharge = true
		toolChargeStart = os.clock()
	end
end)

mouse.Button1Up:Connect(function()
	if pendingToolCharge then
		onToolReleaseKick()
	end
end)

UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.ButtonR2 and getEquippedTool() then
		pendingToolCharge = true
		toolChargeStart = os.clock()
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.KeyCode == Enum.KeyCode.ButtonR2 and pendingToolCharge then
		onToolReleaseKick()
	end
end)

-- ================= BOTONES FLOTANTES DE JUGABILIDAD =================
local timingFloat = createToggleFloatingButton({
	name = "FloatingAutoTiming",
	title = "Auto Timing",
	accent = Color3.fromRGB(255, 195, 65),
	defaultPos = UDim2.new(0.72, 0, 0.40, 0),
	onStateChanged = function(isOn)
		state.autoTimingON = isOn
	end,
})

local clearFloat = createToggleFloatingButton({
	name = "FloatingAutoDespeje",
	title = "Auto Despeje",
	accent = Color3.fromRGB(255, 95, 95),
	defaultPos = UDim2.new(0.72, 0, 0.51, 0),
	onStateChanged = function(isOn)
		state.autoClearON = isOn
	end,
})

local passFloat = createToggleFloatingButton({
	name = "FloatingAutoPase",
	title = "Auto Pase",
	accent = Color3.fromRGB(72, 198, 128),
	defaultPos = UDim2.new(0.72, 0, 0.62, 0),
	onStateChanged = function(isOn)
		state.autoPassON = isOn
	end,
})

local backShotFloat = createToggleFloatingButton({
	name = "FloatingAutoTiroAtras",
	title = "Auto Tiro atrás",
	accent = Color3.fromRGB(255, 130, 65),
	defaultPos = UDim2.new(0.72, 0, 0.73, 0),
	onStateChanged = function(isOn)
		state.autoBackShotON = isOn
	end,
})

local sombreroFloat = createManualActionFloatingButton({
	name = "FloatingSombrerito",
	title = "Sombrerito",
	accent = Color3.fromRGB(165, 125, 255),
	defaultPos = UDim2.new(0.72, 0, 0.84, 0),
	onTrigger = function()
		triggerManualSombrero()
	end,
})

-- ================= VENTANA PRINCIPAL HELEXIA HUB V 0.1.2 =================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainWindow"
mainFrame.Size = UDim2.new(0, 560, 0, 320)
mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
mainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
mainFrame.ClipsDescendants = true
mainFrame.Visible = false
mainFrame.Parent = screenGui
addCorner(mainFrame, 12)
addStroke(mainFrame, Color3.fromRGB(42, 50, 66), 1.2)

local uiScale = Instance.new("UIScale")
uiScale.Parent = mainFrame

local function updateResponsiveScale()
	local vp = camera and camera.ViewportSize or Vector2.new(1280, 720)
	local sx = (vp.X - 24) / 560
	local sy = (vp.Y - 24) / 320
	uiScale.Scale = math.clamp(math.min(sx, sy, 1), 0.65, 1)
end
updateResponsiveScale()
if camera then
	camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateResponsiveScale)
end

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 36)
topBar.BackgroundColor3 = Color3.fromRGB(21, 26, 36)
topBar.BorderSizePixel = 0
topBar.Parent = mainFrame

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(0, 12, 0.5, -4)
dot.BackgroundColor3 = Color3.fromRGB(84, 156, 255)
dot.Parent = topBar
addCorner(dot, 99)

local titleLbl = Instance.new("TextLabel")
titleLbl.Size = UDim2.new(0, 260, 1, 0)
titleLbl.Position = UDim2.new(0, 26, 0, 0)
titleLbl.BackgroundTransparency = 1
titleLbl.Text = "Helexia Hub  V 0.1.2"
titleLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
titleLbl.Font = Enum.Font.GothamBold
titleLbl.TextSize = 13
titleLbl.TextXAlignment = Enum.TextXAlignment.Left
titleLbl.Parent = topBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 26, 0, 22)
closeBtn.Position = UDim2.new(1, -34, 0.5, -11)
closeBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 50)
closeBtn.Text = "✕"
closeBtn.TextColor3 = Color3.fromRGB(215, 222, 232)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = topBar
addCorner(closeBtn, 6)

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 26, 0, 22)
minBtn.Position = UDim2.new(1, -66, 0.5, -11)
minBtn.BackgroundColor3 = Color3.fromRGB(32, 38, 50)
minBtn.Text = "□"
minBtn.TextColor3 = Color3.fromRGB(215, 222, 232)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 12
minBtn.Parent = topBar
addCorner(minBtn, 6)

makeDraggable(topBar, mainFrame)

-- ================= SIDEBAR Y PESTAÑAS =================
local bodyFrame = Instance.new("Frame")
bodyFrame.Size = UDim2.new(1, 0, 1, -36)
bodyFrame.Position = UDim2.new(0, 0, 0, 36)
bodyFrame.BackgroundTransparency = 1
bodyFrame.Parent = mainFrame

local sidebar = Instance.new("Frame")
sidebar.Size = UDim2.new(0, 152, 1, 0)
sidebar.BackgroundColor3 = Color3.fromRGB(19, 23, 32)
sidebar.BorderSizePixel = 0
sidebar.Parent = bodyFrame

local searchBox = Instance.new("TextBox")
searchBox.Size = UDim2.new(1, -16, 0, 28)
searchBox.Position = UDim2.new(0, 8, 0, 8)
searchBox.BackgroundColor3 = Color3.fromRGB(27, 33, 45)
searchBox.PlaceholderText = "Buscar..."
searchBox.PlaceholderColor3 = Color3.fromRGB(130, 140, 158)
searchBox.Text = ""
searchBox.TextColor3 = Color3.fromRGB(235, 240, 248)
searchBox.Font = Enum.Font.Gotham
searchBox.TextSize = 11
searchBox.ClearTextOnFocus = false
searchBox.Parent = sidebar
addCorner(searchBox, 7)
addStroke(searchBox, Color3.fromRGB(42, 50, 66), 1)

local navList = Instance.new("Frame")
navList.Size = UDim2.new(1, -14, 1, -66)
navList.Position = UDim2.new(0, 7, 0, 42)
navList.BackgroundTransparency = 1
navList.Parent = sidebar

local navLayout = Instance.new("UIListLayout")
navLayout.Padding = UDim.new(0, 5)
navLayout.SortOrder = Enum.SortOrder.LayoutOrder
navLayout.Parent = navList

local footerLbl = Instance.new("TextLabel")
footerLbl.Size = UDim2.new(1, -14, 0, 20)
footerLbl.Position = UDim2.new(0, 7, 1, -22)
footerLbl.BackgroundTransparency = 1
footerLbl.Text = "V 0.1.2 • Polot"
footerLbl.TextColor3 = Color3.fromRGB(115, 125, 145)
footerLbl.Font = Enum.Font.Gotham
footerLbl.TextSize = 10
footerLbl.TextXAlignment = Enum.TextXAlignment.Left
footerLbl.Parent = sidebar

local contentFrame = Instance.new("Frame")
contentFrame.Size = UDim2.new(1, -152, 1, 0)
contentFrame.Position = UDim2.new(0, 152, 0, 0)
contentFrame.BackgroundColor3 = Color3.fromRGB(16, 20, 28)
contentFrame.BorderSizePixel = 0
contentFrame.Parent = bodyFrame

local pages = {}
local navBtns = {}

local function createPage(id)
	local sf = Instance.new("ScrollingFrame")
	sf.Name = id .. "_Page"
	sf.Size = UDim2.new(1, -20, 1, -16)
	sf.Position = UDim2.new(0, 10, 0, 8)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 4
	sf.CanvasSize = UDim2.new(0, 0, 0, 0)
	sf.Visible = false
	sf.Parent = contentFrame

	local ul = Instance.new("UIListLayout")
	ul.Padding = UDim.new(0, 8)
	ul.SortOrder = Enum.SortOrder.LayoutOrder
	ul.Parent = sf

	ul:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		sf.CanvasSize = UDim2.new(0, 0, 0, ul.AbsoluteContentSize.Y + 10)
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

local function createNav(id, text, order)
	local b = Instance.new("TextButton")
	b.Name = id .. "_Btn"
	b.LayoutOrder = order
	b.Size = UDim2.new(1, 0, 0, 32)
	b.BackgroundColor3 = Color3.fromRGB(22, 27, 37)
	b.Text = "  " .. text
	b.TextColor3 = Color3.fromRGB(175, 185, 202)
	b.Font = Enum.Font.GothamSemibold
	b.TextSize = 12
	b.TextXAlignment = Enum.TextXAlignment.Left
	b.Parent = navList
	addCorner(b, 8)
	b.MouseButton1Click:Connect(function()
		openTab(id)
	end)
	navBtns[id] = b
end

createNav("Inicio", "🏠  Inicio", 1)
createNav("Jugabilidad", "🎮  Jugabilidad", 2)
createNav("Hitbox", "🎯  Hitbox", 3)
createNav("Jugador", "🏃  Jugador", 4)
createNav("Mapa", "🗺️  Mapa", 5)

local pInicio = createPage("Inicio")
local pJugabilidad = createPage("Jugabilidad")
local pHitbox = createPage("Hitbox")
local pJugador = createPage("Jugador")
local pMapa = createPage("Mapa")

-- ================= COMPONENTES REUTILIZABLES =================
local function createToggleCard(parent, title, desc, initial, onChanged)
	local card = Instance.new("Frame")
	card.Name = title
	card.Size = UDim2.new(1, 0, 0, 52)
	card.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	card.Parent = parent
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(40, 49, 66), 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -88, 0, 18)
	tLbl.Position = UDim2.new(0, 12, 0, 7)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 12
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -88, 0, 15)
	dLbl.Position = UDim2.new(0, 12, 0, 26)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = desc
	dLbl.TextColor3 = Color3.fromRGB(135, 146, 166)
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextSize = 10
	dLbl.TextTruncate = Enum.TextTruncate.AtEnd
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.Parent = card

	local active = initial
	local pill = Instance.new("TextButton")
	pill.Size = UDim2.new(0, 50, 0, 24)
	pill.Position = UDim2.new(1, -62, 0.5, -12)
	pill.BackgroundColor3 = active and Color3.fromRGB(72, 198, 128) or Color3.fromRGB(52, 60, 76)
	pill.Text = active and "ON" or "OFF"
	pill.TextColor3 = Color3.fromRGB(255, 255, 255)
	pill.Font = Enum.Font.GothamBold
	pill.TextSize = 10
	pill.Parent = card
	addCorner(pill, 99)

	pill.MouseButton1Click:Connect(function()
		active = not active
		pill.BackgroundColor3 = active and Color3.fromRGB(72, 198, 128) or Color3.fromRGB(52, 60, 76)
		pill.Text = active and "ON" or "OFF"
		onChanged(active)
	end)

	return card
end

local function createEditableCircleSlider100(parent, title, desc, defaultVal, onValueChanged)
	local card = Instance.new("Frame")
	card.Name = title
	card.Size = UDim2.new(1, 0, 0, 66)
	card.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	card.Parent = parent
	addCorner(card, 10)
	addStroke(card, Color3.fromRGB(40, 49, 66), 1)

	local tLbl = Instance.new("TextLabel")
	tLbl.Size = UDim2.new(1, -84, 0, 18)
	tLbl.Position = UDim2.new(0, 12, 0, 6)
	tLbl.BackgroundTransparency = 1
	tLbl.Text = title
	tLbl.TextColor3 = Color3.fromRGB(240, 244, 250)
	tLbl.Font = Enum.Font.GothamBold
	tLbl.TextSize = 12
	tLbl.TextXAlignment = Enum.TextXAlignment.Left
	tLbl.Parent = card

	local numBox = Instance.new("TextBox")
	numBox.Size = UDim2.new(0, 48, 0, 20)
	numBox.Position = UDim2.new(1, -60, 0, 5)
	numBox.BackgroundColor3 = Color3.fromRGB(30, 38, 54)
	numBox.Text = tostring(math.clamp(defaultVal, 1, 100))
	numBox.TextColor3 = Color3.fromRGB(84, 156, 255)
	numBox.Font = Enum.Font.GothamBold
	numBox.TextSize = 11
	numBox.ClearTextOnFocus = false
	numBox.Parent = card
	addCorner(numBox, 6)
	addStroke(numBox, Color3.fromRGB(52, 64, 88), 1)

	local dLbl = Instance.new("TextLabel")
	dLbl.Size = UDim2.new(1, -24, 0, 14)
	dLbl.Position = UDim2.new(0, 12, 0, 24)
	dLbl.BackgroundTransparency = 1
	dLbl.Text = desc
	dLbl.TextColor3 = Color3.fromRGB(135, 146, 166)
	dLbl.Font = Enum.Font.Gotham
	dLbl.TextSize = 10
	dLbl.TextTruncate = Enum.TextTruncate.AtEnd
	dLbl.TextXAlignment = Enum.TextXAlignment.Left
	dLbl.Parent = card

	local barBg = Instance.new("Frame")
	barBg.Size = UDim2.new(1, -24, 0, 6)
	barBg.Position = UDim2.new(0, 12, 0, 48)
	barBg.BackgroundColor3 = Color3.fromRGB(38, 46, 62)
	barBg.Parent = card
	addCorner(barBg, 99)

	local fill = Instance.new("Frame")
	fill.Size = UDim2.new(0, 0, 1, 0)
	fill.BackgroundColor3 = Color3.fromRGB(84, 156, 255)
	fill.Parent = barBg
	addCorner(fill, 99)

	local circle = Instance.new("TextButton")
	circle.Size = UDim2.new(0, 16, 0, 16)
	circle.AnchorPoint = Vector2.new(0.5, 0.5)
	circle.Position = UDim2.new(0, 0, 0.5, 0)
	circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	circle.Text = ""
	circle.Parent = barBg
	addCorner(circle, 99)
	addStroke(circle, Color3.fromRGB(84, 156, 255), 2)

	local currentVal = math.clamp(math.floor(defaultVal + 0.5), 1, 100)

	local function setVal(v)
		local clamped = math.clamp(math.floor(v + 0.5), 1, 100)
		currentVal = clamped
		local alpha = (clamped - 1) / 99
		fill.Size = UDim2.new(alpha, 0, 1, 0)
		circle.Position = UDim2.new(alpha, 0, 0.5, 0)
		numBox.Text = tostring(clamped)
		onValueChanged(clamped)
	end

	numBox.FocusLost:Connect(function()
		local parsed = tonumber(numBox.Text)
		if parsed then
			setVal(parsed)
		else
			numBox.Text = tostring(currentVal)
		end
	end)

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
secTitle.Size = UDim2.new(1, 0, 0, 20)
secTitle.BackgroundTransparency = 1
secTitle.Text = "Inicio"
secTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
secTitle.Font = Enum.Font.GothamBold
secTitle.TextSize = 15
secTitle.TextXAlignment = Enum.TextXAlignment.Left
secTitle.Parent = pInicio

local subTitle = Instance.new("TextLabel")
subTitle.Size = UDim2.new(1, 0, 0, 14)
subTitle.BackgroundTransparency = 1
subTitle.Text = "Resumen del jugador, juego y estado del servidor"
subTitle.TextColor3 = Color3.fromRGB(135, 146, 166)
subTitle.Font = Enum.Font.Gotham
subTitle.TextSize = 10
subTitle.TextXAlignment = Enum.TextXAlignment.Left
subTitle.Parent = pInicio

local profileCard = Instance.new("Frame")
profileCard.Size = UDim2.new(1, 0, 0, 84)
profileCard.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
profileCard.Parent = pInicio
addCorner(profileCard, 10)
addStroke(profileCard, Color3.fromRGB(40, 49, 66), 1)

local avatar = Instance.new("ImageLabel")
avatar.Size = UDim2.new(0, 56, 0, 56)
avatar.Position = UDim2.new(0, 14, 0.5, -28)
avatar.BackgroundColor3 = Color3.fromRGB(34, 42, 58)
avatar.Image = Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
avatar.Parent = profileCard
addCorner(avatar, 10)

local dispLbl = Instance.new("TextLabel")
dispLbl.Size = UDim2.new(1, -84, 0, 20)
dispLbl.Position = UDim2.new(0, 80, 0, 10)
dispLbl.BackgroundTransparency = 1
dispLbl.Text = player.DisplayName
dispLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
dispLbl.Font = Enum.Font.GothamBold
dispLbl.TextSize = 14
dispLbl.TextXAlignment = Enum.TextXAlignment.Left
dispLbl.Parent = profileCard

local userLbl = Instance.new("TextLabel")
userLbl.Size = UDim2.new(1, -84, 0, 16)
userLbl.Position = UDim2.new(0, 80, 0, 31)
userLbl.BackgroundTransparency = 1
userLbl.Text = "@" .. player.Name
userLbl.TextColor3 = Color3.fromRGB(145, 156, 176)
userLbl.Font = Enum.Font.Gotham
userLbl.TextSize = 11
userLbl.TextXAlignment = Enum.TextXAlignment.Left
userLbl.Parent = profileCard

local gameLbl = Instance.new("TextLabel")
gameLbl.Size = UDim2.new(1, -84, 0, 16)
gameLbl.Position = UDim2.new(0, 80, 0, 50)
gameLbl.BackgroundTransparency = 1
gameLbl.Text = gameName .. " • Supported"
gameLbl.TextColor3 = Color3.fromRGB(72, 198, 128)
gameLbl.Font = Enum.Font.GothamSemibold
gameLbl.TextSize = 11
gameLbl.TextTruncate = Enum.TextTruncate.AtEnd
gameLbl.TextXAlignment = Enum.TextXAlignment.Left
gameLbl.Parent = profileCard

local statsGridFrame = Instance.new("Frame")
statsGridFrame.Size = UDim2.new(1, 0, 0, 62)
statsGridFrame.BackgroundTransparency = 1
statsGridFrame.Parent = pInicio

local sGrid = Instance.new("UIGridLayout")
sGrid.CellSize = UDim2.new(0.25, -6, 1, 0)
sGrid.CellPadding = UDim2.new(0, 8, 0, 0)
sGrid.Parent = statsGridFrame

local function makeMetric(label)
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(23, 29, 41)
	f.Parent = statsGridFrame
	addCorner(f, 10)
	addStroke(f, Color3.fromRGB(40, 49, 66), 1)

	local v = Instance.new("TextLabel")
	v.Size = UDim2.new(1, 0, 0, 24)
	v.Position = UDim2.new(0, 0, 0, 10)
	v.BackgroundTransparency = 1
	v.Text = "--"
	v.TextColor3 = Color3.fromRGB(84, 156, 255)
	v.Font = Enum.Font.GothamBold
	v.TextSize = 14
	v.Parent = f

	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(1, 0, 0, 14)
	l.Position = UDim2.new(0, 0, 0, 36)
	l.BackgroundTransparency = 1
	l.Text = label
	l.TextColor3 = Color3.fromRGB(130, 140, 158)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 9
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
	"Botón Auto Timing",
	"Activa/desactiva botón con candado; al apagarlo también desactiva su modo",
	false,
	function(visible)
		timingFloat.SetVisible(visible)
	end
)

createToggleCard(
	pJugabilidad,
	"Botón Auto Despeje",
	"Activa/desactiva botón con candado; al apagarlo también desactiva su modo",
	false,
	function(visible)
		clearFloat.SetVisible(visible)
	end
)

createToggleCard(
	pJugabilidad,
	"Botón Auto Pase",
	"Activa/desactiva botón con candado; al apagarlo también desactiva su modo",
	false,
	function(visible)
		passFloat.SetVisible(visible)
	end
)

createToggleCard(
	pJugabilidad,
	"Botón Auto Tiro atrás",
	"Activa/desactiva botón con candado para tirar el TPS hacia atrás con tu potencia",
	false,
	function(visible)
		backShotFloat.SetVisible(visible)
	end
)

createToggleCard(
	pJugabilidad,
	"Botón Sombrerito",
	"Activa/desactiva botón manual con candado (toque controlado + 0.5 studs)",
	false,
	function(visible)
		sombreroFloat.SetVisible(visible)
	end
)

-- ================= PESTAÑA 3: HITBOX / REACH DEL PIE HACIA ARRIBA =================
createToggleCard(
	pHitbox,
	"Activar Reach / Hitbox",
	"Funciona en todo lado (incluye PvP) desde el pie hacia arriba según el tamaño puesto",
	false,
	function(enabled)
		state.hitboxEnabled = enabled
		resolveGameModules()
		rescanBallsLight()
	end
)

createEditableCircleSlider100(
	pHitbox,
	"Reach / Hitbox",
	"Radio y altura desde el pie hacia arriba (1 - 100, inicial: 7)",
	7,
	function(val)
		state.reachVal = val
	end
)

createToggleCard(
	pHitbox,
	"Visualizar La Reach",
	"Muestra solo el disco plano y redondo debajo de tus pies (no estira su altura)",
	false,
	function(enabled)
		state.showReach = enabled
	end
)

local reachVisualizer = Instance.new("Part")
reachVisualizer.Name = "LocalFootReachDisk"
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

-- ================= PESTAÑA 4: JUGADOR + BAJAR GRÁFICOS RÁPIDO =================
local function applyFastLowGraphics(enabled)
	state.lowGraphicsON = enabled
	if not enabled then return end

	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.EnvironmentSpecularScale = 0
		Lighting.EnvironmentDiffuseScale = 0
		if settings and settings():FindFirstChild("Rendering") then
			settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
		end
	end)

	task.spawn(function()
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Beam") or obj:IsA("Fire") or obj:IsA("Smoke") then
				obj.Enabled = false
			elseif obj:IsA("Decal") or obj:IsA("Texture") then
				obj.Transparency = 1
			elseif obj:IsA("BasePart") then
				obj.CastShadow = false
				if obj.Material == Enum.Material.Glass or obj.Material == Enum.Material.Neon then
					obj.Material = Enum.Material.SmoothPlastic
				end
			end
		end
	end)
end

createToggleCard(
	pJugador,
	"Bajar Gráficos",
	"Quita sombras, efectos y texturas pesadas al instante para subir FPS sin lag",
	false,
	function(enabled)
		applyFastLowGraphics(enabled)
	end
)

createEditableCircleSlider100(
	pJugador,
	"Potencia de Disparo (Patear)",
	"Fuerza de disparo / despeje / tiro atrás al patear el TPS (1 - 100)",
	75,
	function(val)
		state.shotPower = val
	end
)

createEditableCircleSlider100(
	pJugador,
	"Potencia de Pase",
	"Fuerza del toque / pase despacito hacia adelante (1 - 100)",
	26,
	function(val)
		state.passPower = val
	end
)

createEditableCircleSlider100(
	pJugador,
	"Jump",
	"Altura de salto del personaje (1 - 100)",
	50,
	function(val)
		state.jumpVal = val
	end
)

createEditableCircleSlider100(
	pJugador,
	"Speed",
	"Velocidad WalkSpeed del jugador (1 - 100, inicial: 20)",
	20,
	function(val)
		state.speedVal = val
	end
)

createEditableCircleSlider100(
	pJugador,
	"FOV",
	"Campo de visión de la cámara (1 - 100)",
	70,
	function(val)
		state.fovVal = val
	end
)

-- ================= PESTAÑA 5: MAPA -> TP A JUGADORES =================
local tpMenuFrame = Instance.new("Frame")
tpMenuFrame.Name = "TP_Players_FloatMenu"
tpMenuFrame.Size = UDim2.new(0, 200, 0, 210)
tpMenuFrame.Position = UDim2.new(0.68, 0, 0.25, 0)
tpMenuFrame.BackgroundColor3 = Color3.fromRGB(18, 23, 33)
tpMenuFrame.Visible = false
tpMenuFrame.Parent = screenGui
addCorner(tpMenuFrame, 10)
addStroke(tpMenuFrame, Color3.fromRGB(84, 156, 255), 1.4)

local tpTop = Instance.new("Frame")
tpTop.Size = UDim2.new(1, 0, 0, 30)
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
tpScroll.Size = UDim2.new(1, -12, 1, -38)
tpScroll.Position = UDim2.new(0, 6, 0, 34)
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
			b.Size = UDim2.new(1, 0, 0, 26)
			b.BackgroundColor3 = Color3.fromRGB(27, 34, 48)
			b.Text = "📍 " .. plr.DisplayName .. " (@" .. plr.Name .. ")"
			b.TextColor3 = Color3.fromRGB(230, 236, 246)
			b.Font = Enum.Font.GothamSemibold
			b.TextSize = 10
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
	"Activa o desactiva el menú flotante para tepear a un jugador",
	false,
	function(enabled)
		tpMenuFrame.Visible = enabled
		if enabled then
			refreshPlayerTPList()
		end
	end
)

Players.PlayerAdded:Connect(function()
	if tpMenuFrame.Visible then refreshPlayerTPList() end
end)
Players.PlayerRemoving:Connect(function()
	if tpMenuFrame.Visible then refreshPlayerTPList() end
end)

-- ================= LOOP PRINCIPAL LIGERO (PVP, REACH DEL PIE HACIA ARRIBA, TIRO ATRÁS) =================
local lastClearTick = 0
local lastPassTick = 0
local lastTimingTick = 0
local lastBackShotTick = 0
local lastNativeTouchTick = 0
local lastRescanTick = 0
local appliedSpeed, appliedJump, appliedFov = -1, -1, -1

RunService.Heartbeat:Connect(function()
	local now = os.clock()
	if now - lastRescanTick >= 2.5 then
		lastRescanTick = now
		resolveGameModules()
		rescanBallsLight()
	end

	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")

	if hum then
		if state.speedVal ~= appliedSpeed then
			appliedSpeed = state.speedVal
			hum.WalkSpeed = state.speedVal
		end
		if state.jumpVal ~= appliedJump then
			appliedJump = state.jumpVal
			if hum.UseJumpPower then
				hum.JumpPower = state.jumpVal
			else
				hum.JumpHeight = math.max(1, state.jumpVal * 0.25)
			end
		end
	end

	if camera and state.fovVal ~= appliedFov then
		appliedFov = state.fovVal
		camera.FieldOfView = math.clamp(state.fovVal, 1, 100)
	end

	if not root or not char then
		reachVisualizer.Parent = nil
		return
	end

	local footPos = getFootPosition(char, root)

	-- Visualización plana y redonda en los pies (no estira su altura)
	if state.showReach then
		reachVisualizer.Parent = camera
		local diam = getReachValue() * 2
		reachVisualizer.Size = Vector3.new(0.35, diam, diam)
		reachVisualizer.CFrame = CFrame.new(footPos) * CFrame.Angles(0, 0, math.rad(90))
	else
		reachVisualizer.Parent = nil
	end

	if not (state.hitboxEnabled or state.autoTimingON or state.autoClearON or state.autoPassON or state.autoBackShotON) then
		return
	end

	local equippedTool = getEquippedTool()
	local isToolActiveAction = pendingToolCharge or (hum and hum.PlatformStand) or false
	if not isToolActiveAction and ToolManagment and ToolManagment.GetUsing then
		local ok, using = pcall(function() return ToolManagment.GetUsing() end)
		isToolActiveAction = ok and using == true
	end

	local look = root.CFrame.LookVector
	local flatLook = Vector3.new(look.X, 0, look.Z)
	if flatLook.Magnitude < 0.01 then
		flatLook = Vector3.new(0, 0, -1)
	end
	flatLook = flatLook.Unit
	local backDir = -flatLook

	for ball in pairs(tpsBalls) do
		if ball and ball.Parent and isBallInsideReach(ball.Position, char, root) then
			if state.hitboxEnabled and equippedTool and isToolActiveAction and (now - lastNativeTouchTick >= 0.05) then
				lastNativeTouchTick = now
				claimBallOwner(ball)
				triggerNativeToolTouchOnBall(char, ball)
			end

			if state.autoTimingON and (now - lastTimingTick >= 0.08) then
				lastTimingTick = now
				claimBallOwner(ball)
			end

			if state.autoBackShotON and (now - lastBackShotTick >= 0.22) then
				lastBackShotTick = now
				playShootToolAnimation()
				local bSpeed = math.clamp(getShotSpeedFromSlider() * 0.85, 14, 130)
				pushBallDirection(ball, root, backDir, bSpeed, math.clamp(state.shotPower * 0.14, 4, 22))
			elseif state.autoClearON and (now - lastClearTick >= 0.22) then
				lastClearTick = now
				playShootToolAnimation()
				pushBallDirection(ball, root, flatLook, getShotSpeedFromSlider(), math.clamp(state.shotPower * 0.22, 8, 30))
			elseif state.autoPassON and (now - lastPassTick >= 0.20) then
				lastPassTick = now
				playShootToolAnimation()
				pushBallDirection(ball, root, flatLook, math.clamp(state.passPower * 0.65, 10, 80), math.clamp(state.passPower * 0.08, 2, 10))
			end
		end
	end
end)

-- ================= BUSCADOR, BOTÓN HH Y MÉTRICAS =================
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
	mainFrame.Size = bodyFrame.Visible and UDim2.new(0, 560, 0, 320) or UDim2.new(0, 560, 0, 36)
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

		gameLbl.Text = gameName .. " • Supported"
		mFps.Text = tostring(fps)
		local pingStat = Stats.Network.ServerStatsItem["Data Ping"]
		mPing.Text = pingStat and (math.floor(pingStat:GetValue()) .. " ms") or "--"
		mPlrs.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers

		local elapsed = math.floor(now - startTime)
		mSess.Text = string.format("%02d:%02d", math.floor(elapsed / 60), elapsed % 60)
	end
end)

openTab("Inicio")

-- ================= SECUENCIA DE ANIMACIÓN DE 2 SEGUNDOS AL EJECUTAR =================
task.spawn(function()
	TweenService:Create(introCard, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
		Position = UDim2.new(0.5, 0, 0.5, 0),
	}):Play()

	TweenService:Create(barFill, TweenInfo.new(1.75, Enum.EasingStyle.Linear), {
		Size = UDim2.new(1, 0, 1, 0),
	}):Play()

	task.wait(1.75)

	local outTween = TweenService:Create(introCard, TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
		Position = UDim2.new(0.5, 0, 0.35, 0),
	})
	outTween:Play()
	outTween.Completed:Wait()

	introCard:Destroy()
	hhBtn.Visible = true
	mainFrame.Visible = true
end)
