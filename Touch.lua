-- Helexia Hub V 0.0.2 | Hecho por Polot
-- Navidad Edition - Delta Touch

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Stats = game:GetService("Stats")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()

local function getContainer()
	local ok1, hui = pcall(function() return gethui and gethui() end)
	if ok1 and hui then return hui end
	local ok2, cg = pcall(function() return CoreGui end)
	if ok2 and cg then return cg end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local container = getContainer()

pcall(function()
	local old = container:FindFirstChild("HelexiaHub_V002_Polot")
	if old then old:Destroy() end
end)

local Pal = {
	Bg = Color3.fromRGB(16, 22, 34),
	Side = Color3.fromRGB(12, 17, 27),
	Card = Color3.fromRGB(22, 31, 48),
	Line = Color3.fromRGB(82, 126, 182),
	Red = Color3.fromRGB(220, 42, 52),
	Green = Color3.fromRGB(36, 170, 92),
	Gold = Color3.fromRGB(255, 206, 76),
	White = Color3.fromRGB(246, 250, 255),
	Gray = Color3.fromRGB(162, 180, 208),
}

local function corner(obj, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = obj
end

local function border(obj, col, th)
	local s = Instance.new("UIStroke")
	s.Color = col or Pal.Line
	s.Thickness = th or 1.2
	s.Transparency = 0.25
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = obj
end

local function makeMoveable(dragArea, moveTarget, onTap)
	local down = false
	local dragged = false
	local startPos
	local startFramePos

	dragArea.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			down = true
			dragged = false
			startPos = inp.Position
			startFramePos = moveTarget.Position
		end
	end)

	dragArea.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseButton1 then
			if down then
				down = false
				if not dragged and onTap then
					onTap()
				end
			end
		end
	end)

	UserInputService.InputChanged:Connect(function(inp)
		if down and (inp.UserInputType == Enum.UserInputType.Touch or inp.UserInputType == Enum.UserInputType.MouseMovement) then
			local d = inp.Position - startPos
			if d.Magnitude > 6 then
				dragged = true
			end
			moveTarget.Position = UDim2.new(
				startFramePos.X.Scale,
				startFramePos.X.Offset + d.X,
				startFramePos.Y.Scale,
				startFramePos.Y.Offset + d.Y
			)
		end
	end)
end

local sg = Instance.new("ScreenGui")
sg.Name = "HelexiaHub_V002_Polot"
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
sg.Parent = container

-- ==========================================
-- 1. ANIMACIÓN NAVIDEÑA DE 5 SEGUNDOS (NO TAPA TODA LA PANTALLA)
-- ==========================================
local anim = Instance.new("Frame")
anim.Size = UDim2.new(0, 310, 0, 154)
anim.Position = UDim2.new(0.5, -155, 0.24, -77)
anim.BackgroundColor3 = Pal.Bg
anim.BackgroundTransparency = 0.05
anim.ZIndex = 10
anim.Parent = sg
corner(anim, 16)
border(anim, Pal.Red, 2)

local garland = Instance.new("Frame")
garland.Size = UDim2.new(1, 0, 0, 14)
garland.BackgroundColor3 = Pal.Green
garland.BorderSizePixel = 0
garland.ZIndex = 11
garland.Parent = anim

for i = 1, 10 do
	local light = Instance.new("Frame")
	light.Size = UDim2.new(0, 8, 0, 8)
	light.Position = UDim2.new(i / 11, -4, 0.5, -4)
	light.BackgroundColor3 = (i % 2 == 0) and Pal.Red or Pal.Gold
	light.ZIndex = 12
	light.Parent = garland
	corner(light, 99)
end

local l1 = Instance.new("TextLabel")
l1.Text = "🎄 Helexia Hub 🎄"
l1.Font = Enum.Font.GothamBold
l1.TextSize = 20
l1.TextColor3 = Pal.White
l1.BackgroundTransparency = 1
l1.Size = UDim2.new(1, -10, 0, 28)
l1.Position = UDim2.new(0, 5, 0, 20)
l1.ZIndex = 12
l1.Parent = anim

local l2 = Instance.new("TextLabel")
l2.Text = "V 0.0.2"
l2.Font = Enum.Font.GothamBold
l2.TextSize = 15
l2.TextColor3 = Pal.Gold
l2.BackgroundTransparency = 1
l2.Size = UDim2.new(1, -10, 0, 20)
l2.Position = UDim2.new(0, 5, 0, 48)
l2.ZIndex = 12
l2.Parent = anim

local l3 = Instance.new("TextLabel")
l3.Text = "Hecho por Polot  ❄"
l3.Font = Enum.Font.GothamSemibold
l3.TextSize = 13
l3.TextColor3 = Color3.fromRGB(165, 248, 198)
l3.BackgroundTransparency = 1
l3.Size = UDim2.new(1, -10, 0, 20)
l3.Position = UDim2.new(0, 5, 0, 70)
l3.ZIndex = 12
l3.Parent = anim

local barFrame = Instance.new("Frame")
barFrame.Size = UDim2.new(0.88, 0, 0, 24)
barFrame.Position = UDim2.new(0.06, 0, 1, -34)
barFrame.BackgroundColor3 = Color3.fromRGB(30, 40, 58)
barFrame.BorderSizePixel = 0
barFrame.ZIndex = 12
barFrame.Parent = anim
corner(barFrame, 6)
border(barFrame, Pal.Gold, 1)

local barFill = Instance.new("Frame")
barFill.Size = UDim2.new(0.05, 0, 1, 0)
barFill.Position = UDim2.new(0, 0, 0, 0)
barFill.BackgroundColor3 = Pal.Red
barFill.BorderSizePixel = 0
barFill.ZIndex = 13
barFill.Parent = barFrame
corner(barFill, 6)

local barTxt = Instance.new("TextLabel")
barTxt.Text = "Cargando... 0%"
barTxt.Font = Enum.Font.GothamBold
barTxt.TextSize = 12
barTxt.TextColor3 = Pal.White
barTxt.BackgroundTransparency = 1
barTxt.Size = UDim2.new(1, 0, 1, 0)
barTxt.ZIndex = 14
barTxt.Parent = barFrame

-- ==========================================
-- 2. BOTÓN FLOTANTE QUE SE MUEVE ("HH" / "Helexia")
-- ==========================================
local floatBtn = Instance.new("TextButton")
floatBtn.Text = ""
floatBtn.AutoButtonColor = false
floatBtn.Size = UDim2.new(0, 76, 0, 76)
floatBtn.Position = UDim2.new(0, 18, 0.5, -38)
floatBtn.BackgroundColor3 = Pal.Bg
floatBtn.Visible = false
floatBtn.ZIndex = 20
floatBtn.Parent = sg
corner(floatBtn, 18)
border(floatBtn, Pal.Gold, 2)

local hhLbl = Instance.new("TextLabel")
hhLbl.Text = "HH"
hhLbl.Font = Enum.Font.GothamBlack
hhLbl.TextSize = 23
hhLbl.TextColor3 = Pal.White
hhLbl.BackgroundTransparency = 1
hhLbl.Size = UDim2.new(1, 0, 0, 32)
hhLbl.Position = UDim2.new(0, 0, 0, 12)
hhLbl.ZIndex = 21
hhLbl.Parent = floatBtn

local hexLbl = Instance.new("TextLabel")
hexLbl.Text = "Helexia"
hexLbl.Font = Enum.Font.GothamBold
hexLbl.TextSize = 12
hexLbl.TextColor3 = Pal.Gold
hexLbl.BackgroundTransparency = 1
hexLbl.Size = UDim2.new(1, 0, 0, 18)
hexLbl.Position = UDim2.new(0, 0, 0, 44)
hexLbl.ZIndex = 21
hexLbl.Parent = floatBtn

local santaBadge = Instance.new("TextLabel")
santaBadge.Text = "🎅"
santaBadge.TextSize = 18
santaBadge.BackgroundTransparency = 1
santaBadge.Size = UDim2.new(0, 24, 0, 24)
santaBadge.Position = UDim2.new(1, -15, 0, -8)
santaBadge.ZIndex = 22
santaBadge.Parent = floatBtn

-- ==========================================
-- 3. MENÚ PRINCIPAL (ESTILO IMAGEN DE REFERENCIA)
-- ==========================================
local cam = workspace.CurrentCamera
local vp = cam and cam.ViewportSize or Vector2.new(854, 480)
local mw = math.min(560, math.max(350, vp.X - 40))
local mh = math.min(340, math.max(240, vp.Y - 40))

local win = Instance.new("Frame")
win.Size = UDim2.new(0, mw, 0, mh)
win.Position = UDim2.new(0.5, -mw / 2, 0.5, -mh / 2)
win.BackgroundColor3 = Pal.Bg
win.Visible = false
win.ClipsDescendants = true
win.ZIndex = 25
win.Parent = sg
corner(win, 14)
border(win, Pal.Line, 1.5)

local topBar = Instance.new("Frame")
topBar.Size = UDim2.new(1, 0, 0, 38)
topBar.BackgroundColor3 = Pal.Side
topBar.BorderSizePixel = 0
topBar.ZIndex = 26
topBar.Parent = win

local dot = Instance.new("Frame")
dot.Size = UDim2.new(0, 8, 0, 8)
dot.Position = UDim2.new(0, 14, 0.5, -4)
dot.BackgroundColor3 = Pal.Green
dot.ZIndex = 27
dot.Parent = topBar
corner(dot, 99)

local titleBar = Instance.new("TextLabel")
titleBar.Text = "🎄 HELEXIA HUB  V 0.0.2"
titleBar.Font = Enum.Font.GothamBold
titleBar.TextSize = 13
titleBar.TextColor3 = Pal.White
titleBar.TextXAlignment = Enum.TextXAlignment.Left
titleBar.BackgroundTransparency = 1
titleBar.Size = UDim2.new(0, 260, 1, 0)
titleBar.Position = UDim2.new(0, 30, 0, 0)
titleBar.ZIndex = 27
titleBar.Parent = topBar

local closeWin = Instance.new("TextButton")
closeWin.Text = "✕"
closeWin.Font = Enum.Font.GothamBold
closeWin.TextSize = 14
closeWin.TextColor3 = Pal.Gray
closeWin.BackgroundColor3 = Pal.Card
closeWin.Size = UDim2.new(0, 26, 0, 26)
closeWin.Position = UDim2.new(1, -34, 0.5, -13)
closeWin.ZIndex = 27
closeWin.Parent = topBar
corner(closeWin, 6)

makeMoveable(topBar, win, nil)

local sideW = math.clamp(math.floor(mw * 0.27), 120, 160)
local side = Instance.new("Frame")
side.Size = UDim2.new(0, sideW, 1, -38)
side.Position = UDim2.new(0, 0, 0, 38)
side.BackgroundColor3 = Pal.Side
side.BorderSizePixel = 0
side.ZIndex = 26
side.Parent = win

local search = Instance.new("TextBox")
search.PlaceholderText = "Buscar opciones..."
search.PlaceholderColor3 = Pal.Gray
search.Text = ""
search.Font = Enum.Font.Gotham
search.TextSize = 12
search.TextColor3 = Pal.White
search.BackgroundColor3 = Pal.Card
search.Size = UDim2.new(1, -16, 0, 28)
search.Position = UDim2.new(0, 8, 0, 8)
search.ClearTextOnFocus = false
search.ZIndex = 27
search.Parent = side
corner(search, 7)
border(search, Pal.Line, 1)

local nav = Instance.new("ScrollingFrame")
nav.Size = UDim2.new(1, -10, 1, -68)
nav.Position = UDim2.new(0, 5, 0, 42)
nav.BackgroundTransparency = 1
nav.ScrollBarThickness = 2
nav.ZIndex = 27
nav.Parent = side

local navList = Instance.new("UIListLayout")
navList.Padding = UDim.new(0, 4)
navList.Parent = nav

local foot = Instance.new("TextLabel")
foot.Text = "V 0.0.2 • Polot ❄️"
foot.Font = Enum.Font.Gotham
foot.TextSize = 11
foot.TextColor3 = Pal.Gray
foot.TextXAlignment = Enum.TextXAlignment.Left
foot.BackgroundTransparency = 1
foot.Size = UDim2.new(1, -14, 0, 20)
foot.Position = UDim2.new(0, 8, 1, -24)
foot.ZIndex = 27
foot.Parent = side

local mainPanel = Instance.new("Frame")
mainPanel.Size = UDim2.new(1, -sideW, 1, -38)
mainPanel.Position = UDim2.new(0, sideW, 0, 38)
mainPanel.BackgroundColor3 = Pal.Bg
mainPanel.BorderSizePixel = 0
mainPanel.ZIndex = 26
mainPanel.Parent = win

local hTitle = Instance.new("TextLabel")
hTitle.Text = "Inicio"
hTitle.Font = Enum.Font.GothamBold
hTitle.TextSize = 19
hTitle.TextColor3 = Pal.White
hTitle.TextXAlignment = Enum.TextXAlignment.Left
hTitle.BackgroundTransparency = 1
hTitle.Size = UDim2.new(1, -24, 0, 26)
hTitle.Position = UDim2.new(0, 14, 0, 8)
hTitle.ZIndex = 27
hTitle.Parent = mainPanel

local hSub = Instance.new("TextLabel")
hSub.Text = "Resumen y estado del servidor"
hSub.Font = Enum.Font.Gotham
hSub.TextSize = 11
hSub.TextColor3 = Pal.Gray
hSub.TextXAlignment = Enum.TextXAlignment.Left
hSub.BackgroundTransparency = 1
hSub.Size = UDim2.new(1, -24, 0, 16)
hSub.Position = UDim2.new(0, 14, 0, 33)
hSub.ZIndex = 27
hSub.Parent = mainPanel

local home = Instance.new("Frame")
home.Size = UDim2.new(1, -28, 1, -58)
home.Position = UDim2.new(0, 14, 0, 52)
home.BackgroundTransparency = 1
home.ZIndex = 27
home.Parent = mainPanel

local pCard = Instance.new("Frame")
pCard.Size = UDim2.new(1, 0, 0, 88)
pCard.BackgroundColor3 = Pal.Card
pCard.ClipsDescendants = true
pCard.ZIndex = 28
pCard.Parent = home
corner(pCard, 10)
border(pCard, Pal.Line, 1)

local av = Instance.new("ImageLabel")
av.Size = UDim2.new(0, 60, 0, 60)
av.Position = UDim2.new(0, 12, 0.5, -30)
av.BackgroundColor3 = Pal.Side
av.ZIndex = 29
av.Parent = pCard
corner(av, 12)

task.spawn(function()
	pcall(function()
		local img = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
		if img then av.Image = img end
	end)
end)

local dn = Instance.new("TextLabel")
dn.Text = LocalPlayer.DisplayName
dn.Font = Enum.Font.GothamBold
dn.TextSize = 15
dn.TextColor3 = Pal.White
dn.TextXAlignment = Enum.TextXAlignment.Left
dn.BackgroundTransparency = 1
dn.Size = UDim2.new(1, -86, 0, 20)
dn.Position = UDim2.new(0, 82, 0, 14)
dn.ZIndex = 29
dn.Parent = pCard

local un = Instance.new("TextLabel")
un.Text = "@" .. LocalPlayer.Name
un.Font = Enum.Font.Gotham
un.TextSize = 12
un.TextColor3 = Pal.Gray
un.TextXAlignment = Enum.TextXAlignment.Left
un.BackgroundTransparency = 1
un.Size = UDim2.new(1, -86, 0, 18)
un.Position = UDim2.new(0, 82, 0, 34)
un.ZIndex = 29
un.Parent = pCard

local st = Instance.new("TextLabel")
st.Text = "🎄 Helexia Hub  •  Supported"
st.Font = Enum.Font.GothamSemibold
st.TextSize = 11
st.TextColor3 = Color3.fromRGB(115, 238, 165)
st.TextXAlignment = Enum.TextXAlignment.Left
st.BackgroundTransparency = 1
st.Size = UDim2.new(1, -86, 0, 18)
st.Position = UDim2.new(0, 82, 0, 54)
st.ZIndex = 29
st.Parent = pCard

local mRow = Instance.new("Frame")
mRow.Size = UDim2.new(1, 0, 0, 60)
mRow.Position = UDim2.new(0, 0, 0, 96)
mRow.BackgroundTransparency = 1
mRow.ZIndex = 28
mRow.Parent = home

local mLayout = Instance.new("UIListLayout")
mLayout.FillDirection = Enum.EnumDirection.Horizontal
mLayout.Padding = UDim.new(0, 7)
mLayout.Parent = mRow

local function makeMetric(cap, val)
	local box = Instance.new("Frame")
	box.Size = UDim2.new(0.25, -5.5, 1, 0)
	box.BackgroundColor3 = Pal.Card
	box.ZIndex = 29
	box.Parent = mRow
	corner(box, 8)
	border(box, Pal.Line, 1)

	local vLbl = Instance.new("TextLabel")
	vLbl.Text = val
	vLbl.Font = Enum.Font.GothamBold
	vLbl.TextSize = 13
	vLbl.TextColor3 = Pal.White
	vLbl.BackgroundTransparency = 1
	vLbl.Size = UDim2.new(1, -4, 0, 24)
	vLbl.Position = UDim2.new(0, 2, 0, 7)
	vLbl.ZIndex = 30
	vLbl.Parent = box

	local cLbl = Instance.new("TextLabel")
	cLbl.Text = cap
	cLbl.Font = Enum.Font.GothamMedium
	cLbl.TextSize = 10
	cLbl.TextColor3 = Pal.Gray
	cLbl.BackgroundTransparency = 1
	cLbl.Size = UDim2.new(1, -4, 0, 16)
	cLbl.Position = UDim2.new(0, 2, 0, 32)
	cLbl.ZIndex = 30
	cLbl.Parent = box
	return vLbl
end

local vFps = makeMetric("FPS", "60")
local vPing = makeMetric("PING", "0 ms")
local vPly = makeMetric("JUGADORES", "1/1")
local vSes = makeMetric("SESIÓN", "00:00")

local disc = Instance.new("TextButton")
disc.Text = "🎁 Copiar enlace del Discord"
disc.Font = Enum.Font.GothamBold
disc.TextSize = 12
disc.TextColor3 = Pal.White
disc.BackgroundColor3 = Pal.Card
disc.Size = UDim2.new(1, 0, 0, 32)
disc.Position = UDim2.new(0, 0, 1, -32)
disc.ZIndex = 29
disc.Parent = home
corner(disc, 8)
border(disc, Pal.Red, 1.2)

disc.MouseButton1Click:Connect(function()
	local ok = false
	pcall(function()
		if setclipboard then
			setclipboard("https://discord.gg/helexia")
			ok = true
		elseif toclipboard then
			toclipboard("https://discord.gg/helexia")
			ok = true
		end
	end)
	disc.Text = ok and "✅ ¡Enlace copiado!" or "⚠️ No disponible"
	task.wait(1.2)
	disc.Text = "🎁 Copiar enlace del Discord"
end)

-- ==========================================
-- TODOS LOS TIPOS DE TOUCH
-- ==========================================
local touchOpts = {
	TouchInterest = false,
	PhysicalTouch = false,
	Proximity = false,
	Click = false,
}

local function getRoot()
	local ch = LocalPlayer.Character
	if not ch then return nil end
	return ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("Torso") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChildWhichIsA("BasePart")
end

local function firePartTouch(root, part)
	if not root or not part or not part:IsA("BasePart") then return end
	pcall(function()
		if firetouchinterest then
			firetouchinterest(root, part, 0)
			firetouchinterest(root, part, 1)
		end
	end)
end

local function runTouchAll(maxDist)
	local root = getRoot()
	if not root then return end

	for _, d in ipairs(workspace:GetDescendants()) do
		if d:IsA("BasePart") and d.CanTouch then
			local inRange = (not maxDist) or ((d.Position - root.Position).Magnitude <= maxDist)
			if inRange then
				if touchOpts.TouchInterest or d:FindFirstChildOfClass("TouchTransmitter") then
					firePartTouch(root, d)
				end
				if touchOpts.PhysicalTouch then
					pcall(function()
						for _, tp in ipairs(d:GetTouchingParts()) do
							if LocalPlayer.Character and tp:IsDescendantOf(LocalPlayer.Character) then
								firePartTouch(root, d)
							end
						end
					end)
				end
			end
		elseif touchOpts.Proximity and d:IsA("ProximityPrompt") then
			local p = d.Parent:IsA("BasePart") and d.Parent or (d.Parent and d.Parent:FindFirstChildWhichIsA("BasePart"))
			if p and ((not maxDist) or ((p.Position - root.Position).Magnitude <= maxDist)) then
				pcall(function()
					if fireproximityprompt then fireproximityprompt(d) end
				end)
			end
		elseif touchOpts.Click and d:IsA("ClickDetector") and d.Parent and d.Parent:IsA("BasePart") then
			if (not maxDist) or ((d.Parent.Position - root.Position).Magnitude <= maxDist) then
				pcall(function()
					if fireclickdetector then fireclickdetector(d) end
				end)
			end
		end
	end
end

task.spawn(function()
	while task.wait(0.2) do
		if touchOpts.TouchInterest or touchOpts.PhysicalTouch or touchOpts.Proximity or touchOpts.Click then
			runTouchAll(80)
		end
	end
end)

local pages = {}
local function makePage(name, sub)
	local sf = Instance.new("ScrollingFrame")
	sf.Size = UDim2.new(1, -28, 1, -58)
	sf.Position = UDim2.new(0, 14, 0, 52)
	sf.BackgroundTransparency = 1
	sf.ScrollBarThickness = 3
	sf.Visible = false
	sf.ZIndex = 27
	sf.Parent = mainPanel

	local ll = Instance.new("UIListLayout")
	ll.Padding = UDim.new(0, 7)
	ll.Parent = sf

	local sL = Instance.new("TextLabel")
	sL.Text = sub
	sL.Font = Enum.Font.Gotham
	sL.TextSize = 11
	sL.TextColor3 = Pal.Gray
	sL.TextXAlignment = Enum.TextXAlignment.Left
	sL.BackgroundTransparency = 1
	sL.Size = UDim2.new(1, 0, 0, 18)
	sL.ZIndex = 28
	sL.Parent = sf

	pages[name] = sf
	return sf
end

local function makeToggle(parent, txt, cb)
	local row = Instance.new("Frame")
	row.Size = UDim2.new(1, 0, 0, 36)
	row.BackgroundColor3 = Pal.Card
	row.ZIndex = 28
	row.Parent = parent
	corner(row, 8)
	border(row, Pal.Line, 1)

	local l = Instance.new("TextLabel")
	l.Text = txt
	l.Font = Enum.Font.GothamSemibold
	l.TextSize = 12
	l.TextColor3 = Pal.White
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
	b.TextColor3 = Pal.White
	b.BackgroundColor3 = Color3.fromRGB(70, 82, 105)
	b.Size = UDim2.new(0, 50, 0, 24)
	b.Position = UDim2.new(1, -58, 0.5, -12)
	b.ZIndex = 29
	b.Parent = row
	corner(b, 6)

	b.MouseButton1Click:Connect(function()
		state = not state
		b.Text = state and "ON" or "OFF"
		b.BackgroundColor3 = state and Pal.Green or Color3.fromRGB(70, 82, 105)
		if cb then cb(state) end
	end)
end

local function makeBtn(parent, txt, cb)
	local b = Instance.new("TextButton")
	b.Text = txt
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	b.TextColor3 = Pal.White
	b.BackgroundColor3 = Pal.Card
	b.Size = UDim2.new(1, 0, 0, 34)
	b.ZIndex = 28
	b.Parent = parent
	corner(b, 8)
	border(b, Pal.Red, 1.1)

	b.MouseButton1Click:Connect(function()
		if cb then cb(b) end
	end)
end

local pFut = makePage("Fútbol", "Todos los tipos de Touch")
makeToggle(pFut, "Auto TouchInterest (80 studs)", function(v) touchOpts.TouchInterest = v end)
makeToggle(pFut, "Auto Touch Físico / CanTouch", function(v) touchOpts.PhysicalTouch = v end)
makeToggle(pFut, "Auto ProximityPrompt", function(v) touchOpts.Proximity = v end)
makeToggle(pFut, "Auto ClickDetector", function(v) touchOpts.Click = v end)
makeBtn(pFut, "⚡ Disparar Todos los Touch Ahora", function(btn)
	runTouchAll(nil)
	btn.Text = "✅ Touch disparados!"
	task.wait(1)
	btn.Text = "⚡ Disparar Todos los Touch Ahora"
end)

local pJug = makePage("Jugador", "Ajustes del jugador")
makeToggle(pJug, "Velocidad Extra (WalkSpeed 30)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.WalkSpeed = v and 30 or 16 end
end)
makeToggle(pJug, "Salto Alto (JumpPower 75)", function(v)
	local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = v and 75 or 50
	end
end)

local pMun = makePage("Mundo", "Utilidades del mundo")
makeBtn(pMun, "❄ Pulso Touch Cercano (120 studs)", function(btn)
	runTouchAll(120)
	btn.Text = "✅ Pulso enviado!"
	task.wait(1)
	btn.Text = "❄ Pulso Touch Cercano (120 studs)"
end)

local tabs = {
	{Name = "Inicio", Icon = "🏠", Sub = "Resumen y estado del servidor"},
	{Name = "Fútbol", Icon = "⚽", Sub = "Todos los tipos de Touch"},
	{Name = "Jugador", Icon = "👤", Sub = "Ajustes del jugador"},
	{Name = "Mundo", Icon = "🌐", Sub = "Utilidades del mundo"},
}

local tabButtons = {}
local function showTab(name)
	for _, t in ipairs(tabs) do
		local active = (t.Name == name)
		local b = tabButtons[t.Name]
		if b then
			b.BackgroundTransparency = active and 0 or 1
			b.BackgroundColor3 = Pal.Card
		end
		if active then
			hTitle.Text = t.Name
			hSub.Text = t.Sub
		end
	end
	home.Visible = (name == "Inicio")
	for k, p in pairs(pages) do
		p.Visible = (k == name)
	end
end

for _, t in ipairs(tabs) do
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, 0, 0, 32)
	b.BackgroundColor3 = Pal.Card
	b.BackgroundTransparency = (t.Name == "Inicio") and 0 or 1
	b.Text = ""
	b.ZIndex = 28
	b.Parent = nav
	corner(b, 8)

	local ic = Instance.new("TextLabel")
	ic.Text = t.Icon
	ic.TextSize = 13
	ic.BackgroundTransparency = 1
	ic.Size = UDim2.new(0, 22, 1, 0)
	ic.Position = UDim2.new(0, 5, 0, 0)
	ic.ZIndex = 29
	ic.Parent = b

	local nm = Instance.new("TextLabel")
	nm.Text = t.Name
	nm.Font = Enum.Font.GothamSemibold
	nm.TextSize = 12
	nm.TextColor3 = Pal.White
	nm.TextXAlignment = Enum.TextXAlignment.Left
	nm.BackgroundTransparency = 1
	nm.Size = UDim2.new(1, -30, 1, 0)
	nm.Position = UDim2.new(0, 28, 0, 0)
	nm.ZIndex = 29
	nm.Parent = b

	b.MouseButton1Click:Connect(function()
		showTab(t.Name)
	end)
	tabButtons[t.Name] = b
end

search:GetPropertyChangedSignal("Text"):Connect(function()
	local q = string.lower(search.Text)
	for _, t in ipairs(tabs) do
		local b = tabButtons[t.Name]
		if b then
			b.Visible = (q == "" or string.find(string.lower(t.Name), q, 1, true) ~= nil)
		end
	end
end)

showTab("Inicio")

makeMoveable(floatBtn, floatBtn, function()
	win.Visible = not win.Visible
end)

closeWin.MouseButton1Click:Connect(function()
	win.Visible = false
end)

local elapsedSec = 0
local frames = 0
local dtSum = 0

RunService.RenderStepped:Connect(function(dt)
	frames += 1
	dtSum += dt
	if dtSum >= 0.5 then
		vFps.Text = tostring(math.round(frames / dtSum))
		frames = 0
		dtSum = 0

		pcall(function()
			local pItem = Stats.Network.ServerStatsItem:FindFirstChild("Data Ping")
			if pItem then
				vPing.Text = tostring(math.round(pItem:GetValue())) .. " ms"
			end
		end)

		vPly.Text = tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers)
	end
end)

task.spawn(function()
	while task.wait(1) do
		elapsedSec += 1
		vSes.Text = string.format("%02d:%02d", math.floor(elapsedSec / 60), elapsedSec % 60)
	end
end)

-- Bucle directo de 5 segundos sin depender de task.spawn inicial
local tStart = os.clock()
while (os.clock() - tStart) < 5 do
	local pct = math.clamp((os.clock() - tStart) / 5, 0, 1)
	barFill.Size = UDim2.new(math.max(0.04, pct), 0, 1, 0)
	barTxt.Text = string.format("Cargando... %d%%", math.floor(pct * 100))
	task.wait(0.05)
end

barFill.Size = UDim2.new(1, 0, 1, 0)
barTxt.Text = "Cargando... 100%"
task.wait(0.1)
anim:Destroy()
floatBtn.Visible = true
