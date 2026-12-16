-- Helexia Hub V 0.0.2 | Hecho por Polot
-- Navidad Edition - Delta Touch (Fixed Progress Bar & Menu)

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function getUiParent()
	local ok, hui = pcall(function()
		return gethui and gethui()
	end)
	if ok and hui then return hui end
	local okCore, core = pcall(function()
		return CoreGui
	end)
	if okCore and core then return core end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local parentGui = getUiParent()

pcall(function()
	if parentGui:FindFirstChild("HelexiaHub_Polot_002") then
		parentGui.HelexiaHub_Polot_002:Destroy()
	end
end)

local Colors = {
	Bg = Color3.fromRGB(16, 22, 34),
	Side = Color3.fromRGB(12, 17, 27),
	Card = Color3.fromRGB(22, 31, 48),
	Border = Color3.fromRGB(82, 126, 182),
	Red = Color3.fromRGB(220, 42, 52),
	Green = Color3.fromRGB(36, 170, 92),
	Gold = Color3.fromRGB(255, 206, 76),
	White = Color3.fromRGB(246, 250, 255),
	Muted = Color3.fromRGB(162, 180, 208),
}

local function round(inst, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = inst
	return c
end

local function stroke(inst, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col or Colors.Border
	s.Thickness = th or 1.2
	s.Transparency = tr or 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = inst
	return s
end

-- Arrastrar en Touch sin interferir con el toque simple
local function enableDrag(handle, frameToMove, onTap)
	local holding = false
	local dragged = false
	local originInput
	local originPos

	handle.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
			holding = true
			dragged = false
			originInput = input.Position
			originPos = frameToMove.Position
		end
	end)

	handle.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType.MouseButton1 then
			if holding then
				holding = false
				if not dragged and onTap then
					onTap()
				end
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if holding and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
			local delta = input.Position - originInput
			if delta.Magnitude > 6 then
				dragged = true
			end
			frameToMove.Position = UDim2.new(
				originPos.X.Scale,
				originPos.X.Offset + delta.X,
				originPos.Y.Scale,
				originPos.Y.Offset + delta.Y
			)
		end
	end)
end

local screen = Instance.new("ScreenGui")
screen.Name = "HelexiaHub_Polot_002"
screen.ResetOnSpawn = false
screen.IgnoreGuiInset = false
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = parentGui

-- ==========================================
-- 1. ANIMACIÓN DE 5 SEGUNDOS (NO TAPA TODA LA PANTALLA)
-- ==========================================
local animBox = Instance.new("Frame")
animBox.Name = "ChristmasAnim5s"
animBox.Size = UDim2.new(0, 315, 0, 148)
animBox.Position = UDim2.new(0.5, -157.5, 0.25, -74)
animBox.BackgroundColor3 = Colors.Bg
animBox.BackgroundTransparency = 0.05
animBox.ClipsDescendants = true
animBox.ZIndex = 10
animBox.Parent = screen
round(animBox, 16)
stroke(animBox, Colors.Red, 2, 0.1)

local animGrad = Instance.new("UIGradient")
animGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 56, 42)),
	ColorSequenceKeypoint.new(0.5, Color3.fromRGB(18, 26, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(66, 22, 30)),
})
animGrad.Rotation = 35
animGrad.Parent = animBox

local lightsBar = Instance.new("Frame")
lightsBar.Size = UDim2.new(1, 0, 0, 14)
lightsBar.BackgroundColor3 = Colors.Green
lightsBar.BorderSizePixel = 0
lightsBar.ZIndex = 12
lightsBar.Parent = animBox

for i = 1, 10 do
	local lamp = Instance.new("Frame")
	lamp.Size = UDim2.new(0, 8, 0, 8)
	lamp.Position = UDim2.new(i / 11, -4, 0.5, -4)
	lamp.BackgroundColor3 = (i % 2 == 0) and Colors.Red or Colors.Gold
	lamp.ZIndex = 13
	lamp.Parent = lightsBar
	round(lamp, 99)
end

for i = 1, 8 do
	local snow = Instance.new("TextLabel")
	snow.Text = "❄"
	snow.TextSize = math.random(12, 16)
	snow.TextColor3 = Colors.White
	snow.TextTransparency = 0.35
	snow.BackgroundTransparency = 1
	snow.Size = UDim2.new(0, 18, 0, 18)
	snow.Position = UDim2.new(math.random(8, 90) / 100, 0, -0.15, 0)
	snow.ZIndex = 11
	snow.Parent = animBox

	task.spawn(function()
		task.wait(math.random() * 1.2)
		while animBox.Parent do
			snow.Position = UDim2.new(snow.Position.X.Scale, 0, -0.15, 0)
			local tw = TweenService:Create(snow, TweenInfo.new(2.2, Enum.EasingStyle.Linear), {
				Position = UDim2.new(snow.Position.X.Scale, 0, 1.05, 0)
			})
			tw:Play()
			tw.Completed:Wait()
		end
	end)
end

local t1 = Instance.new("TextLabel")
t1.Text = "🎄 Helexia Hub 🎄"
t1.Font = Enum.Font.GothamBold
t1.TextSize = 21
t1.TextColor3 = Colors.White
t1.BackgroundTransparency = 1
t1.Size = UDim2.new(1, -12, 0, 30)
t1.Position = UDim2.new(0, 6, 0, 22)
t1.ZIndex = 14
t1.Parent = animBox

local t2 = Instance.new("TextLabel")
t2.Text = "V 0.0.2"
t2.Font = Enum.Font.GothamBold
t2.TextSize = 15
t2.TextColor3 = Colors.Gold
t2.BackgroundTransparency = 1
t2.Size = UDim2.new(1, -12, 0, 22)
t2.Position = UDim2.new(0, 6, 0, 52)
t2.ZIndex = 14
t2.Parent = animBox

local t3 = Instance.new("TextLabel")
t3.Text = "Hecho por Polot"
t3.Font = Enum.Font.GothamSemibold
t3.TextSize = 13
t3.TextColor3 = Color3.fromRGB(165, 248, 198)
t3.BackgroundTransparency = 1
t3.Size = UDim2.new(1, -12, 0, 22)
t3.Position = UDim2.new(0, 6, 0, 76)
t3.ZIndex = 14
t3.Parent = animBox

local progBack = Instance.new("Frame")
progBack.Size = UDim2.new(0.84, 0, 0, 8)
progBack.Position = UDim2.new(0.08, 0, 1, -18)
progBack.BackgroundColor3 = Color3.fromRGB(36, 48, 70)
progBack.BorderSizePixel = 0
progBack.ClipsDescendants = true
progBack.ZIndex = 14
progBack.Parent = animBox
round(progBack, 99)

local progBar = Instance.new("Frame")
progBar.Size = UDim2.new(0, 0, 1, 0)
progBar.Position = UDim2.new(0, 0, 0, 0)
progBar.BackgroundColor3 = Colors.Red
progBar.BorderSizePixel = 0
progBar.ZIndex = 15
progBar.Parent = progBack
round(progBar, 99)

-- ==========================================
-- 2. BOTÓN FLOTANTE ARRASTRABLE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("TextButton")
floatBtn.Name = "HH_FloatButton"
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Size = UDim2.new(0, 76, 0, 76)
floatBtn.Position = UDim2.new(0, 18, 0.5, -38)
floatBtn.BackgroundColor3 = Colors.Bg
floatBtn.Visible = false
floatBtn.ZIndex = 20
floatBtn.Parent = screen
round(floatBtn, 18)
stroke(floatBtn, Colors.Gold, 2, 0.1)

local floatGrad = Instance.new("UIGradient")
floatGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromRGB(185, 32, 42)),
	ColorSequenceKeypoint.new(1, Color3.fromRGB(24, 122, 68)),
})
floatGrad.Rotation = 135
floatGrad.Parent = floatBtn

local hhTitle = Instance.new("TextLabel")
hhTitle.Text = "HH"
hhTitle.Font = Enum.Font.GothamBlack
hhTitle.TextSize = 23
hhTitle.TextColor3 = Colors.White
hhTitle.BackgroundTransparency = 1
hhTitle.Size = UDim2.new(1, 0, 0, 32)
hhTitle.Position = UDim2.new(0, 0, 0, 12)
hhTitle.ZIndex = 21
hhTitle.Parent = floatBtn

local hhSub = Instance.new("TextLabel")
hhSub.Text = "Helexia"
hhSub.Font = Enum.Font.GothamBold
hhSub.TextSize = 12
hhSub.TextColor3 = Colors.Gold
hhSub.BackgroundTransparency = 1
hhSub.Size = UDim2.new(1, 0, 0, 18)
hhSub.Position = UDim2.new(0, 0, 0, 44)
hhSub.ZIndex = 21
hhSub.Parent = floatBtn

local santaIcon = Instance.new("TextLabel")
santaIcon.Text = "🎅"
santaIcon.TextSize = 18
santaIcon.BackgroundTransparency = 1
santaIcon.Size = UDim2.new(0, 24, 0, 24)
santaIcon.Position = UDim2.new(1, -15, 0, -8)
santaIcon.ZIndex = 22
santaIcon.Parent = floatBtn

-- ==========================================
-- 3. MENÚ PRINCIPAL (ESTILO REFERENCIA + NAVIDAD)
-- ==========================================
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(854, 480)
local winW = math.min(560, math.max(350, vp.X - 40))
local winH = math.min(340, math.max(240, vp.Y - 40))

local menu = Instance.new("Frame")
menu.Name = "HelexiaMenu"
menu.Size = UDim2.new(0, winW, 0, winH)
menu.Position = UDim2.new(0.5, -winW / 2, 0.5, -winH / 2)
menu.BackgroundColor3 = Colors.Bg
menu.Visible = false
menu.ClipsDescendants = true
menu.ZIndex = 25
menu.Parent = screen
round(menu, 14)
stroke(menu, Colors.Border, 1.5, 0.2)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 38)
top.BackgroundColor3 = Colors.Side
top.BorderSizePixel = 0
top.ZIndex = 26
top.Parent = menu

local greenDot = Instance.new("Frame")
greenDot.Size = UDim2.new(0, 8, 0, 8)
greenDot.Position = UDim2.new(0, 14, 0.5, -4)
greenDot.BackgroundColor3 = Colors.Green
greenDot.ZIndex = 27
greenDot.Parent = top
round(greenDot, 99)

local topLbl = Instance.new("TextLabel")
topLbl.Text = "🎄 HELEXIA HUB  V 0.0.2"
topLbl.Font = Enum.Font.GothamBold
topLbl.TextSize = 13
topLbl.TextColor3 = Colors.White
topLbl.TextXAlignment = Enum.TextXAlignment.Left
topLbl.BackgroundTransparency = 1
topLbl.Size = UDim2.new(0, 260, 1, 0)
topLbl.Position = UDim2.new(0, 30, 0, 0)
topLbl.ZIndex = 27
topLbl.Parent = top

local xBtn = Instance.new("TextButton")
xBtn.Text = "✕"
xBtn.Font = Enum.Font.GothamBold
xBtn.TextSize = 14
xBtn.TextColor3 = Colors.Muted
xBtn.BackgroundColor3 = Colors.Card
xBtn.Size = UDim2.new(0, 26, 0, 26)
xBtn.Position = UDim2.new(1, -34, 0.5, -13)
xBtn.ZIndex = 27
xBtn.Parent = top
round(xBtn, 6)

enableDrag(top, menu, nil)

local sideW = math.clamp(math.floor(winW * 0.27), 120, 160)
local side = Instance.new("Frame")
side.Size = UDim2.new(0, sideW, 1, -38)
side.Position = UDim2.new(0, 0, 0, 38)
side.BackgroundColor3 = Colors.Side
side.BorderSizePixel = 0
side.ZIndex = 26
side.Parent = menu

local searchInput = Instance.new("TextBox")
searchInput.PlaceholderText = "Buscar opciones..."
searchInput.PlaceholderColor3 = Colors.Muted
searchInput.Text = ""
searchInput.Font = Enum.Font.Gotham
searchInput.TextSize = 12
searchInput.TextColor3 = Colors.White
searchInput.BackgroundColor3 = Colors.Card
searchInput.Size = UDim2.new(1, -16, 0, 28)
searchInput.Position = UDim2.new(0, 8, 0, 8)
searchInput.ClearTextOnFocus = false
searchInput.ZIndex = 27
searchInput.Parent = side
round(searchInput, 7)
stroke(searchInput, Colors.Border, 1, 0.45)

local navScroll = Instance.new("ScrollingFrame")
navScroll.Size = UDim2.new(1, -10, 1, -68)
navScroll.Position = UDim2.new(0, 5, 0, 42)
navScroll.BackgroundTransparency = 1
navScroll.ScrollBarThickness = 2
navScroll.ZIndex = 27
navScroll.Parent = side

local navList = Instance.new("UIListLayout")
navList.Padding = UDim.new(0, 4)
navList.Parent = navScroll

local footLbl = Instance.new("TextLabel")
footLbl.Text = "V 0.0.2 • Polot ❄️"
footLbl.Font = Enum.Font.Gotham
footLbl.TextSize = 11
footLbl.TextColor3 = Colors.Muted
footLbl.TextXAlignment = Enum.TextXAlignment.Left
footLbl.BackgroundTransparency = 1
footLbl.Size = UDim2.new(1, -14, 0, 20)
footLbl.Position = UDim2.new(0, 8, 1, -24)
footLbl.ZIndex = 27
footLbl.Parent = side

local body = Instance.new("Frame")
body.Size = UDim2.new(1, -sideW, 1, -38)
body.Position = UDim2.new(0, sideW, 0, 38)
body.BackgroundColor3 = Colors.Bg
body.BorderSizePixel = 0
body.ZIndex = 26
body.Parent = menu

local secTitle = Instance.new("TextLabel")
secTitle.Text = "Inicio"
secTitle.Font = Enum.Font.GothamBold
secTitle.TextSize = 19
secTitle.TextColor3 = Colors.White
secTitle.TextXAlignment = Enum.TextXAlignment.Left
secTitle.BackgroundTransparency = 1
secTitle.Size = UDim2.new(1, -24, 0, 26)
secTitle.Position = UDim2.new(0, 14, 0, 8)
secTitle.ZIndex = 27
secTitle.Parent = body

local secSub = Instance.new("TextLabel")
secSub.Text = "Resumen y estado del servidor"
secSub.Font = Enum.Font.Gotham
secSub.TextSize = 11
secSub.TextColor3 = Colors.Muted
secSub.TextXAlignment = Enum.TextXAlignment.Left
secSub.BackgroundTransparency = 1
secSub.Size = UDim2.new(1, -24, 0, 16)
secSub.Position = UDim2.new(0, 14, 0, 33)
secSub.ZIndex = 27
secSub.Parent = body

local homeFrame = Instance.new("Frame")
homeFrame.Size = UDim2.new(1, -28, 1, -58)
homeFrame.Position = UDim2.new(0, 14, 0, 52)
homeFrame.BackgroundTransparency = 1
homeFrame.ZIndex = 27
homeFrame.Parent = body

local userCard = Instance.new("Frame")
userCard.Size = UDim2.new(1, 0, 0, 88)
userCard.BackgroundColor3 = Colors.Card
userCard.ClipsDescendants = true
userCard.ZIndex = 28
userCard.Parent = homeFrame
round(userCard, 10)
stroke(userCard, Colors.Border, 1, 0.35)

local pic = Instance.new("ImageLabel")
pic.Size = UDim2.new(0, 60, 0, 60)
pic.Position = UDim2.new(0, 12, 0.5, -30)
pic.BackgroundColor3 = Colors.Side
pic.ZIndex = 29
pic.Parent = userCard
round(pic, 12)

task.spawn(function()
	pcall(function()
		local thumb = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if thumb then pic.Image = thumb end
	end)
end)

local dName = Instance.new("TextLabel")
dName.Text = LocalPlayer.DisplayName
dName.Font = Enum.Font.GothamBold
dName.TextSize = 15
dName.TextColor3 = Colors.White
dName.TextXAlignment = Enum.TextXAlignment.Left
dName.BackgroundTransparency = 1
dName.Size = UDim2.new(1, -86, 0, 20)
dName.Position = UDim2.new(0, 82, 0, 14)
dName.ZIndex = 29
dName.Parent = userCard

local hName = Instance.new("TextLabel")
hName.Text = "@" .. LocalPlayer.Name
hName.Font = Enum.Font.Gotham
hName.TextSize = 12
hName.TextColor3 = Colors.Muted
hName.TextXAlignment = Enum.TextXAlignment.Left
hName.BackgroundTransparency = 1
hName.Size = UDim2.new(1, -86, 0, 18)
hName.Position = UDim2.new(0, 82, 0, 34)
hName.ZIndex = 29
hName.Parent = userCard

local sTag = Instance.new("TextLabel")
sTag.Text = "🎄 Helexia Hub  •  Supported"
sTag.Font = Enum.Font.GothamSemibold
sTag.TextSize = 11
sTag.TextColor3 = Color3.fromRGB(115, 238, 165)
sTag.TextXAlignment = Enum.TextXAlignment.Left
sTag.BackgroundTransparency = 1
sTag.Size = UDim2.new(1, -86, 0, 18)
sTag.Position = UDim2.new(0, 82, 0, 54)
sTag.ZIndex = 29
sTag.Parent = userCard

local metricsRow = Instance.new("Frame")
metricsRow.Size = UDim2.new(1, 0, 0, 60)
metricsRow.Position = UDim2.new(0, 0, 0, 96)
metricsRow.BackgroundTransparency = 1
metricsRow.ZIndex = 28
metricsRow.Parent = homeFrame

local metricsList = Instance.new("UIListLayout")
metricsList.FillDirection = Enum.EnumDirection.Horizontal
metricsList.Padding = UDim.new(0, 7)
metricsList.Parent = metricsRow

local function addMetric(label, initial)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.25, -5.5, 1, 0)
	box.BackgroundColor3 = Colors.Card
	box.ZIndex = 29
	box.Parent = metricsRow
	round(box, 8)
	stroke(box, Colors.Border, 1, 0.45)

	local v = Instance.new("TextLabel")
	v.Text = initial
	v.Font = Enum.Font.GothamBold
	v.TextSize = 13
	v.TextColor3 = Colors.White
	v.BackgroundTransparency = 1
	v.Size = UDim2.new(1, -4, 0, 24)
	v.Position = UDim2.new(0, 2, 0, 7)
	v.ZIndex = 30
	v.Parent = box

	local l = Instance.new("TextLabel")
	l.Text = label
	l.Font = Enum.Font.GothamMedium
	l.TextSize = 10
	l.TextColor3 = Colors.Muted
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -4, 0, 16)
	l.Position = UDim2.new(0, 2, 0, 32)
	l.ZIndex = 30
	l.Parent = box
	return v
end

local mFps = addMetric("FPS", "60")
local mPing = addMetric("PING", "0 ms")
local mPly = addMetric("JUGADORES", "1/1")
local mSes = addMetric("SESIÓN", "00:00")

local copyDiscord = Instance.new("TextButton")
copyDiscord.Text = "🎁 Copiar enlace del Discord"
copyDiscord.Font = Enum.Font.GothamBold
copyDiscord.TextSize = 12
copyDiscord.TextColor3 = Colors.White
copyDiscord.BackgroundColor3 = Colors.Card
copyDiscord.Size = UDim2.new(1, 0, 0, 32)
copyDiscord.Position = UDim2.new(0, 0, 1, -32)
copyDiscord.ZIndex = 29
copyDiscord.Parent = homeFrame
round(copyDiscord, 8)
stroke(copyDiscord, Colors.Red, 1.2, 0.25)

copyDiscord.MouseButton1Click:Connect(function()
	local okCopy = false
	pcall(function()
		if setclipboard then
			setclipboard("https://discord.gg/helexia")
			okCopy = true
		elseif toclipboard then
			toclipboard("https://discord.gg/helexia")
			okCopy = true
		end
	end)
	copyDiscord.Text = okCopy and "✅ ¡Enlace copiado!" or "⚠️ Copia no soportada"
	task.wait(1.3)
	copyDiscord.Text = "🎁 Copiar enlace del Discord"
end)

-- ==========================================
-- TODOS LOS TIPOS DE TOUCH (PARTES, TOUCHINTEREST, PROMPTS, CLICKS)
-- ==========================================
local touchConfig = {
	TouchInterest = false,
	Proximity = false,
	Click = false,
	PhysicalPulse = false,
}

local function getCharPart()
	local ch = LocalPlayer.Character
	if not ch then return nil end
	return ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChildWhichIsA("BasePart")
end

local function triggerTouchOnPart(root, part)
	if not root or not part or not part:IsA("BasePart") then return end
	pcall(function()
		if firetouchinterest then
			firetouchinterest(root, part, 0)
			firetouchinterest(root, part, 1)
		end
	end)
end

local function runTouchSweep(maxDist)
	local root = getCharPart()
	if not root then return end

	for _, obj in ipairs(workspace:GetDescendants()) do
		if obj:IsA("BasePart") and obj.CanTouch then
			local dist = maxDist and (obj.Position - root.Position).Magnitude or 0
			if not maxDist or dist <= maxDist then
				if touchConfig.TouchInterest or obj:FindFirstChildOfClass("TouchTransmitter") then
					triggerTouchOnPart(root, obj)
				end
				if touchConfig.PhysicalPulse then
					pcall(function()
						for _, touching in ipairs(obj:GetTouchingParts()) do
							if touching:IsDescendantOf(LocalPlayer.Character) then
								triggerTouchOnPart(root, obj)
							end
						end
					end)
				end
			end
		elseif touchConfig.Proximity and obj:IsA("ProximityPrompt") then
			local p = obj.Parent:IsA("BasePart") and obj.Parent or (obj.Parent and obj.Parent:FindFirstChildWhichIsA("BasePart"))
			if p and (not maxDist or (p.Position - root.Position).Magnitude <= maxDist) then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(obj) end
				end)
			end
		elseif touchConfig.Click and obj:IsA("ClickDetector") and obj.Parent and obj.Parent:IsA("BasePart") then
			if not maxDist or (obj.Parent.Position - root.Position).Magnitude <= maxDist then
				pcall(function()
					if fireclickdetector then fireclickdetector(obj) end
				end)
			end
		end
	end
end

task.spawn(function()
	while task.wait(0.2) do
		if touchConfig.TouchInterest or touchConfig.Proximity or touchConfig.Click or touchConfig.PhysicalPulse then
			runTouchSweep(75)
		end
	end
end)

local tabPages = {}
local function newPage(name, desc)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -28, 1, -58)
	sf.Position = UDim2.new(0, 14, 0, 52)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 3
	sf.Visible = false
	sf.ZIndex = 27
	sf.Parent = body

	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 7)
	ll.Parent = sf

	local d = Instance.new("TextLabel")
	d.Text = desc
	d.Font = Enum.Font.Gotham
	d.TextSize = 11
	d.TextColor3 = Colors.Muted
	d.TextXAlignment = Enum.TextXAlignment.Left
	d.BackgroundTransparency = 1
	d.Size = UDim2.new(1, 0, 0, 18)
	d.ZIndex = 28
	d.Parent = sf

	tabPages[name] = sf
	return sf
end

local function newToggle(parent, text, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = Colors.Card
	row.ZIndex = 28
	row.Parent = parent
	round(row, 8)
	stroke(row, Colors.Border, 1, 0.45)

	local l = Instance.new("TextLabel")
	l.Text = text
	l.Font = Enum.Font.GothamSemibold
	l.TextSize = 12
	l.TextColor3 = Colors.White
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, -72, 1, 0)
	l.Position = UDim2.new(0, 10, 0, 0)
	l.ZIndex = 29
	l.Parent = row

	local state = false
	local b = Instance.new("TextButton")
	b.Text = "OFF"
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.TextColor3 = Colors.White
	b.BackgroundColor3 = Color3.fromRGB(70, 82, 105)
	b.Size = UDim2.new(0, 50, 0, 24)
	b.Position = UDim2.new(1, -58, 0.5, -12)
	b.ZIndex = 29
	b.Parent = row
	round(b, 6)

	b.MouseButton1Click:Connect(function()
		state = not state
		b.Text = state and "ON" or "OFF"
		b.BackgroundColor3 = state and Colors.Green or Color3.fromRGB(70, 82, 105)
		if cb then cb(state) end
	end)
end

local function newButton(parent, text, cb)
	local b = Instance.new("TextButton")
	b.Text = text
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = Colors.White
	b.BackgroundColor3 = Colors.Card
	b.Size = UDim2.new(1, 0, 0, 34)
	b.ZIndex = 28
	b.Parent = parent
	round(b, 8)
	stroke(b, Colors.Red, 1.1, 0.3)

	b.MouseButton1Click:Connect(function()
		if cb then cb(b) end
	end)
end

local pFutbol = newPage("Fútbol", "Todos los tipos de Touch y activadores")
newToggle(pFutbol, "Auto TouchInterest (75 studs)", function(v) touchConfig.TouchInterest = v end)
newToggle(pFutbol, "Auto Touch Físico / CanTouch", function(v) touchConfig.PhysicalPulse = v end)
newToggle(pFutbol, "Auto ProximityPrompt", function(v) touchConfig.Proximity = v end)
newToggle(pFutbol, "Auto ClickDetector", function(v) touchConfig.Click = v end)
newButton(pFutbol, "⚡ Disparar Todos los Touch Ahora", function(btn)
	runTouchSweep(nil)
	btn.Text = "✅ Touch disparados!"
	task.wait(1)
	btn.Text = "⚡ Disparar Todos los Touch Ahora"
end)

local pJugador = newPage("Jugador", "Ajustes de movimiento")
newToggle(pJugador, "Velocidad Extra (WalkSpeed 30)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v and 30 or 16 end
end)
newToggle(pJugador, "Salto Alto (JumpPower 75)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = v and 75 or 50
	end
end)

local pMundo = newPage("Mundo", "Utilidades rápidas del mapa")
newButton(pMundo, "❄ Pulso Touch Cercano (120 studs)", function(btn)
	runTouchSweep(120)
	btn.Text = "✅ Pulso enviado!"
	task.wait(1)
	btn.Text = "❄ Pulso Touch Cercano (120 studs)"
end)

local sections = {
	{Name = "Inicio", Icon = "🏠", Sub = "Resumen y estado del servidor • Navidad"},
	{Name = "Fútbol", Icon = "⚽", Sub = "Todos los tipos de Touch y activadores"},
	{Name = "Jugador", Icon = "👤", Sub = "Ajustes de movimiento"},
	{Name = "Mundo", Icon = "🌐", Sub = "Utilidades rápidas del mapa"},
}

local secBtns = {}
local function setSection(name)
	for _, s in ipairs(sections) do
		local active = (s.Name == name)
		local btn = secBtns[s.Name]
		if btn then
			btn.BackgroundTransparency = active and 0 or 1
			btn.BackgroundColor3 = Colors.Card
		end
		if active then
			secTitle.Text = s.Name
			secSub.Text = s.Sub
		end
	end
	homeFrame.Visible = (name == "Inicio")
	for pName, pFrame in pairs(tabPages) do
		pFrame.Visible = (pName == name)
	end
end

for _, s in ipairs(sections) do
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, 0, 0, 32)
	btn.BackgroundColor3 = Colors.Card
	btn.BackgroundTransparency = (s.Name == "Inicio") and 0 or 1
	btn.Text = ""
	btn.ZIndex = 28
	btn.Parent = navScroll
	round(btn, 8)

	local ic = Instance.new("TextLabel")
	ic.Text = s.Icon
	ic.TextSize = 13
	ic.BackgroundTransparency = 1
	ic.Size = UDim2.new(0, 22, 1, 0)
	ic.Position = UDim2.new(0, 5, 0, 0)
	ic.ZIndex = 29
	btn.Parent = navScroll
	ic.Parent = btn

	local nm = Instance.new("TextLabel")
	nm.Text = s.Name
	nm.Font = Enum.Font.GothamSemibold
	nm.TextSize = 12
	nm.TextColor3 = Colors.White
	nm.TextXAlignment = Enum.TextXAlignment.Left
	nm.BackgroundTransparency = 1
	nm.Size = UDim2.new(1, -30, 1, 0)
	nm.Position = UDim2.new(0, 28, 0, 0)
	nm.ZIndex = 29
	nm.Parent = btn

	btn.MouseButton1Click:Connect(function()
		setSection(s.Name)
	end)
	secBtns[s.Name] = btn
end

searchInput:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(searchInput.Text)
	for _, s in ipairs(sections) do
		local btn = secBtns[s.Name]
		if btn then
			btn.Visible = (q == "" or string.find(string.lower(s.Name), q, 1, true) ~= nil)
		end
	end
end)

setSection("Inicio")

local function toggleMenu()
	menu.Visible = not menu.Visible
end

enableDrag(floatBtn, floatBtn, toggleMenu)
xBtn.MouseButton1Click:Connect(function()
	menu.Visible = false
end)

local tStart = os.clock()
local fCount = 0
local fTime = 0

RunService.RenderStepped:Connect(function(dt)
	fCount += 1
	fTime += dt
	if fTime >= 0.5 then
		mFps.Text = tostring(math.round(fCount / fTime))
		fCount = 0
		fTime = 0

		pcall(function()
			local ping = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
			if ping then
				mPing.Text = tostring(math.round(ping:GetValue())) .. " ms"
			end
		end)

		mPly.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)

		local sec = math.floor(os.clock() - tStart)
		mSes.Text = string.format("%02d:%02d", math.floor(sec / 60), sec % 60)
	end
end)

-- Llenado progresivo exacto de 5 segundos -> luego aparece el botón flotante
task.spawn(function()
	local duration = 5
	local t0 = os.clock()
	while os.clock() - t0 < duration do
		local alpha = math.clamp((os.clock() - t0) / duration, 0, 1)
		progBar.Size = UDim2.new(alpha, 0, 1, 0)
		RunService.RenderStepped:Wait()
	end
	progBar.Size = UDim2.new(1, 0, 1, 0)
	task.wait(0.15)
	animBox:Destroy()
	floatBtn.Visible = true
end)
