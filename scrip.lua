local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local player = Players.LocalPlayer
repeat task.wait() until player and player:FindFirstChild("PlayerGui")
local playerGui = player:WaitForChild("PlayerGui")
local camera = workspace.CurrentCamera

-- ==========================================
-- VARIABLES DE ESTADO Y CONFIGURACIÓN
-- ==========================================
local infiniteJumpEnabled = false
local noclipEnabled = false
local invisibilityEnabled = false
local speedEnabled = false

local aimbotEnabled = false
local tracersEnabled = false
local drawFovEnabled = false

-- ESP Variables
local masterEspEnabled = false
local playerEspEnabled = false
local enemyEspEnabled = false
local teamEspEnabled = false
local npcEspEnabled = false

-- Hitbox Variables
local hitboxEnabled = false
local hitboxSize = 4
local maxHitboxSize = 50
local hitboxTransparency = 0.5

local defaultSpeed = 16
local maxSliderSpeed = 500
local maxAbsoluteSpeed = 30000
local currentSpeed = defaultSpeed

local aimbotFOV = 50
local maxFovRadius = 500
local aimbotSmoothness = 0.25

-- ==========================================
-- INTERFAZ GRÁFICA PRINCIPAL
-- ==========================================
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "ChupapiHubGui"
screenGui.ResetOnSpawn = false

if gethui then
	screenGui.Parent = gethui()
elseif cloneref and game:GetService("CoreGui") then
	screenGui.Parent = game:GetService("CoreGui")
else
	screenGui.Parent = playerGui
end

-- Círculo FOV GUI
local guiFovFrame = Instance.new("Frame")
guiFovFrame.Name = "FOVCircleGUI"
guiFovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
guiFovFrame.BackgroundTransparency = 1
guiFovFrame.Size = UDim2.new(0, aimbotFOV * 2, 0, aimbotFOV * 2)
guiFovFrame.Position = UDim2.new(0.5, 0, 0.4, 0)
guiFovFrame.Visible = false
guiFovFrame.Parent = screenGui

local guiFovStroke = Instance.new("UIStroke")
guiFovStroke.Color = Color3.fromRGB(0, 170, 255)
guiFovStroke.Thickness = 1.5
guiFovStroke.Parent = guiFovFrame

local guiFovCorner = Instance.new("UICorner")
guiFovCorner.CornerRadius = UDim.new(1, 0)
guiFovCorner.Parent = guiFovFrame

-- Drawing Objects
local fovCircle = nil
local tracersList = {}

if Drawing then
	pcall(function()
		fovCircle = Drawing.new("Circle")
		fovCircle.Color = Color3.fromRGB(0, 170, 255)
		fovCircle.Thickness = 1.5
		fovCircle.NumSides = 60
		fovCircle.Filled = false
		fovCircle.Transparency = 1
		fovCircle.Visible = false
	end)
end

local function clearTracers()
	for _, tracer in pairs(tracersList) do
		if tracer then
			tracer.Visible = false
			tracer:Remove()
		end
	end
	tracersList = {}
end

-- ==========================================
-- MARCO PRINCIPAL (VENTANA ÚNICA)
-- ==========================================
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 360, 0, 270)
mainFrame.Position = UDim2.new(0.5, -180, 0.3, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Parent = screenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 8)
mainCorner.Parent = mainFrame

-- Barra de Título
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "Title"
titleLabel.Size = UDim2.new(1, -60, 0, 30)
titleLabel.Position = UDim2.new(0, 10, 0, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Chupapi Hub"
titleLabel.TextColor3 = Color3.fromRGB(0, 170, 255)
titleLabel.TextSize = 14
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = mainFrame

-- Botones Minimizar y Cerrar
local minimizeBtn = Instance.new("TextButton")
minimizeBtn.Size = UDim2.new(0, 22, 0, 22)
minimizeBtn.Position = UDim2.new(1, -50, 0, 4)
minimizeBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
minimizeBtn.Text = "-"
minimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
minimizeBtn.Font = Enum.Font.SourceSansBold
minimizeBtn.Parent = mainFrame

local minCorner = Instance.new("UICorner")
minCorner.CornerRadius = UDim.new(0, 4)
minCorner.Parent = minimizeBtn

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 22, 0, 22)
closeBtn.Position = UDim2.new(1, -25, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(180, 45, 45)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.SourceSansBold
closeBtn.Parent = mainFrame

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 4)
closeCorner.Parent = closeBtn

-- Arrastre de Ventana
local dragging, dragInput, dragStart, startPos
mainFrame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = mainFrame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

mainFrame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end
end)

-- ==========================================
-- BARRA DE PESTAÑAS (4 TABS)
-- ==========================================
local tabBar = Instance.new("Frame")
tabBar.Name = "TabBar"
tabBar.Size = UDim2.new(1, -20, 0, 26)
tabBar.Position = UDim2.new(0, 10, 0, 32)
tabBar.BackgroundTransparency = 1
tabBar.Parent = mainFrame

local tabUniversalBtn = Instance.new("TextButton")
tabUniversalBtn.Size = UDim2.new(0.23, 0, 1, 0)
tabUniversalBtn.Position = UDim2.new(0, 0, 0, 0)
tabUniversalBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
tabUniversalBtn.Text = "Universal"
tabUniversalBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
tabUniversalBtn.Font = Enum.Font.SourceSansBold
tabUniversalBtn.TextSize = 11
tabUniversalBtn.Parent = tabBar

local tabUCorner = Instance.new("UICorner")
tabUCorner.CornerRadius = UDim.new(0, 4)
tabUCorner.Parent = tabUniversalBtn

local tabAimbotBtn = Instance.new("TextButton")
tabAimbotBtn.Size = UDim2.new(0.23, 0, 1, 0)
tabAimbotBtn.Position = UDim2.new(0.255, 0, 0, 0)
tabAimbotBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
tabAimbotBtn.Text = "Aimbot"
tabAimbotBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
tabAimbotBtn.Font = Enum.Font.SourceSansBold
tabAimbotBtn.TextSize = 11
tabAimbotBtn.Parent = tabBar

local tabACorner = Instance.new("UICorner")
tabACorner.CornerRadius = UDim.new(0, 4)
tabACorner.Parent = tabAimbotBtn

local tabEspBtn = Instance.new("TextButton")
tabEspBtn.Size = UDim2.new(0.23, 0, 1, 0)
tabEspBtn.Position = UDim2.new(0.51, 0, 0, 0)
tabEspBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
tabEspBtn.Text = "ESP"
tabEspBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
tabEspBtn.Font = Enum.Font.SourceSansBold
tabEspBtn.TextSize = 11
tabEspBtn.Parent = tabBar

local tabECorner = Instance.new("UICorner")
tabECorner.CornerRadius = UDim.new(0, 4)
tabECorner.Parent = tabEspBtn

local tabHitboxBtn = Instance.new("TextButton")
tabHitboxBtn.Size = UDim2.new(0.23, 0, 1, 0)
tabHitboxBtn.Position = UDim2.new(0.765, 0, 0, 0)
tabHitboxBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
tabHitboxBtn.Text = "Hitbox"
tabHitboxBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
tabHitboxBtn.Font = Enum.Font.SourceSansBold
tabHitboxBtn.TextSize = 11
tabHitboxBtn.Parent = tabBar

local tabHCorner = Instance.new("UICorner")
tabHCorner.CornerRadius = UDim.new(0, 4)
tabHCorner.Parent = tabHitboxBtn

-- Contenedor de Páginas
local pagesFolder = Instance.new("Frame")
pagesFolder.Name = "PagesFolder"
pagesFolder.Size = UDim2.new(1, -20, 1, -70)
pagesFolder.Position = UDim2.new(0, 10, 0, 62)
pagesFolder.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
pagesFolder.BorderSizePixel = 0
pagesFolder.Parent = mainFrame

local pagesCorner = Instance.new("UICorner")
pagesCorner.CornerRadius = UDim.new(0, 6)
pagesCorner.Parent = pagesFolder

-- PÁGINAS
local pageUniversal = Instance.new("Frame")
pageUniversal.Size = UDim2.new(1, 0, 1, 0)
pageUniversal.BackgroundTransparency = 1
pageUniversal.Visible = true
pageUniversal.Parent = pagesFolder

local pageAimbot = Instance.new("Frame")
pageAimbot.Size = UDim2.new(1, 0, 1, 0)
pageAimbot.BackgroundTransparency = 1
pageAimbot.Visible = false
pageAimbot.Parent = pagesFolder

local pageEsp = Instance.new("Frame")
pageEsp.Size = UDim2.new(1, 0, 1, 0)
pageEsp.BackgroundTransparency = 1
pageEsp.Visible = false
pageEsp.Parent = pagesFolder

local pageHitbox = Instance.new("Frame")
pageHitbox.Size = UDim2.new(1, 0, 1, 0)
pageHitbox.BackgroundTransparency = 1
pageHitbox.Visible = false
pageHitbox.Parent = pagesFolder

-- Lógica de cambio de Pestañas
local function resetTabs()
	tabUniversalBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	tabUniversalBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
	tabAimbotBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	tabAimbotBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
	tabEspBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	tabEspBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
	tabHitboxBtn.BackgroundColor3 = Color3.fromRGB(28, 28, 35)
	tabHitboxBtn.TextColor3 = Color3.fromRGB(150, 150, 150)

	pageUniversal.Visible = false
	pageAimbot.Visible = false
	pageEsp.Visible = false
	pageHitbox.Visible = false
end

tabUniversalBtn.Activated:Connect(function()
	resetTabs()
	pageUniversal.Visible = true
	tabUniversalBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	tabUniversalBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

tabAimbotBtn.Activated:Connect(function()
	resetTabs()
	pageAimbot.Visible = true
	tabAimbotBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	tabAimbotBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

tabEspBtn.Activated:Connect(function()
	resetTabs()
	pageEsp.Visible = true
	tabEspBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	tabEspBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

tabHitboxBtn.Activated:Connect(function()
	resetTabs()
	pageHitbox.Visible = true
	tabHitboxBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
	tabHitboxBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
end)

-- Helper Toggle
local function createToggle(parentFrame, name, yPos)
	local btn = Instance.new("TextButton")
	btn.Name = name .. "Checkbox"
	btn.Size = UDim2.new(0, 18, 0, 18)
	btn.Position = UDim2.new(0, 12, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
	btn.Text = ""
	btn.Parent = parentFrame

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 3)
	corner.Parent = btn

	local mark = Instance.new("TextLabel")
	mark.Size = UDim2.new(1, 0, 1, 0)
	mark.BackgroundTransparency = 1
	mark.Text = "✓"
	mark.TextColor3 = Color3.fromRGB(0, 255, 127)
	mark.TextSize = 13
	mark.Font = Enum.Font.SourceSansBold
	mark.Visible = false
	mark.Parent = btn

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(0, 200, 0, 18)
	label.Position = UDim2.new(0, 38, 0, yPos)
	label.BackgroundTransparency = 1
	label.Text = name
	label.TextColor3 = Color3.fromRGB(220, 220, 220)
	label.TextSize = 13
	label.Font = Enum.Font.SourceSans
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = parentFrame

	return btn, mark
end

-- ==========================================
-- ELEMENTOS DE PESTAÑA 1 (UNIVERSAL)
-- ==========================================
local jumpCheckbox, jumpCheckMark = createToggle(pageUniversal, "Infinite Jump", 10)
local noclipCheckbox, noclipCheckMark = createToggle(pageUniversal, "Noclip", 34)
local invisCheckbox, invisCheckMark = createToggle(pageUniversal, "Invisibilidad (Local)", 58)
local speedCheckbox, speedCheckMark = createToggle(pageUniversal, "Enable Speed", 82)

local speedTitleLabel = Instance.new("TextLabel")
speedTitleLabel.Size = UDim2.new(0, 70, 0, 18)
speedTitleLabel.Position = UDim2.new(0, 12, 0, 110)
speedTitleLabel.BackgroundTransparency = 1
speedTitleLabel.Text = "Velocidad:"
speedTitleLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
speedTitleLabel.TextSize = 12
speedTitleLabel.Font = Enum.Font.SourceSans
speedTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
speedTitleLabel.Parent = pageUniversal

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0, 55, 0, 18)
speedBox.Position = UDim2.new(0, 80, 0, 110)
speedBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
speedBox.Text = tostring(defaultSpeed)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.TextSize = 12
speedBox.Font = Enum.Font.SourceSansBold
speedBox.Parent = pageUniversal

local speedBoxCorner = Instance.new("UICorner")
speedBoxCorner.CornerRadius = UDim.new(0, 3)
speedBoxCorner.Parent = speedBox

local sliderBackground = Instance.new("TextButton")
sliderBackground.Size = UDim2.new(1, -24, 0, 8)
sliderBackground.Position = UDim2.new(0, 12, 0, 136)
sliderBackground.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
sliderBackground.Text = ""
sliderBackground.AutoButtonColor = false
sliderBackground.Parent = pageUniversal

local sliderCorner = Instance.new("UICorner")
sliderCorner.CornerRadius = UDim.new(0, 4)
sliderCorner.Parent = sliderBackground

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderBackground

local fillCorner = Instance.new("UICorner")
fillCorner.CornerRadius = UDim.new(0, 4)
fillCorner.Parent = sliderFill

-- ==========================================
-- ELEMENTOS DE PESTAÑA 2 (AIMBOT)
-- ==========================================
local aimbotCheckbox, aimbotCheckMark = createToggle(pageAimbot, "Aimbot Enable", 10)
local tracersCheckbox, tracersCheckMark = createToggle(pageAimbot, "Enable Tracers", 34)
local fovCheckbox, fovCheckMark = createToggle(pageAimbot, "Enable FOV", 58)

local fovTitleLabel = Instance.new("TextLabel")
fovTitleLabel.Size = UDim2.new(0, 80, 0, 18)
fovTitleLabel.Position = UDim2.new(0, 12, 0, 86)
fovTitleLabel.BackgroundTransparency = 1
fovTitleLabel.Text = "FOV Radius"
fovTitleLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
fovTitleLabel.TextSize = 12
fovTitleLabel.Font = Enum.Font.SourceSans
fovTitleLabel.TextXAlignment = Enum.TextXAlignment.Left
fovTitleLabel.Parent = pageAimbot

local fovBox = Instance.new("TextBox")
fovBox.Size = UDim2.new(0, 70, 0, 18)
fovBox.Position = UDim2.new(0, 95, 0, 86)
fovBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
fovBox.Text = tostring(aimbotFOV) .. "/" .. tostring(maxFovRadius)
fovBox.TextColor3 = Color3.fromRGB(255, 255, 255)
fovBox.TextSize = 11
fovBox.Font = Enum.Font.SourceSansBold
fovBox.Parent = pageAimbot

local fovBoxCorner = Instance.new("UICorner")
fovBoxCorner.CornerRadius = UDim.new(0, 3)
fovBoxCorner.Parent = fovBox

local fovSliderBackground = Instance.new("TextButton")
fovSliderBackground.Size = UDim2.new(1, -24, 0, 8)
fovSliderBackground.Position = UDim2.new(0, 12, 0, 112)
fovSliderBackground.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
fovSliderBackground.Text = ""
fovSliderBackground.AutoButtonColor = false
fovSliderBackground.Parent = pageAimbot

local fovSliderCorner = Instance.new("UICorner")
fovSliderCorner.CornerRadius = UDim.new(0, 4)
fovSliderCorner.Parent = fovSliderBackground

local fovSliderFill = Instance.new("Frame")
fovSliderFill.Size = UDim2.new(aimbotFOV / maxFovRadius, 0, 1, 0)
fovSliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
fovSliderFill.BorderSizePixel = 0
fovSliderFill.Parent = fovSliderBackground

local fovFillCorner = Instance.new("UICorner")
fovFillCorner.CornerRadius = UDim.new(0, 4)
fovFillCorner.Parent = fovSliderFill

-- ==========================================
-- ELEMENTOS DE PESTAÑA 3 (ESP)
-- ==========================================
local masterEspBtn, masterEspCheck = createToggle(pageEsp, "Master ESP", 10)
local playerEspBtn, playerEspCheck = createToggle(pageEsp, "Player ESP", 34)
local enemyEspBtn, enemyEspCheck = createToggle(pageEsp, "Enemy ESP", 58)
local teamEspBtn, teamEspCheck = createToggle(pageEsp, "Team ESP", 82)
local npcEspBtn, npcEspCheck = createToggle(pageEsp, "NPC ESP", 106)

-- ==========================================
-- ELEMENTOS DE PESTAÑA 4 (HITBOX)
-- ==========================================
local hitboxToggleBtn, hitboxToggleCheck = createToggle(pageHitbox, "Enable Hitbox Expander", 10)

-- Hitbox Size Slider
local hbSizeLabel = Instance.new("TextLabel")
hbSizeLabel.Size = UDim2.new(0, 80, 0, 18)
hbSizeLabel.Position = UDim2.new(0, 12, 0, 38)
hbSizeLabel.BackgroundTransparency = 1
hbSizeLabel.Text = "Hitbox Size"
hbSizeLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
hbSizeLabel.TextSize = 12
hbSizeLabel.Font = Enum.Font.SourceSans
hbSizeLabel.TextXAlignment = Enum.TextXAlignment.Left
hbSizeLabel.Parent = pageHitbox

local hbSizeBox = Instance.new("TextBox")
hbSizeBox.Size = UDim2.new(0, 45, 0, 18)
hbSizeBox.Position = UDim2.new(0, 95, 0, 38)
hbSizeBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
hbSizeBox.Text = tostring(hitboxSize)
hbSizeBox.TextColor3 = Color3.fromRGB(255, 255, 255)
hbSizeBox.TextSize = 11
hbSizeBox.Font = Enum.Font.SourceSansBold
hbSizeBox.Parent = pageHitbox

local hbSizeBoxCorner = Instance.new("UICorner")
hbSizeBoxCorner.CornerRadius = UDim.new(0, 3)
hbSizeBoxCorner.Parent = hbSizeBox

local hbSizeSliderBg = Instance.new("TextButton")
hbSizeSliderBg.Size = UDim2.new(1, -24, 0, 8)
hbSizeSliderBg.Position = UDim2.new(0, 12, 0, 62)
hbSizeSliderBg.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
hbSizeSliderBg.Text = ""
hbSizeSliderBg.AutoButtonColor = false
hbSizeSliderBg.Parent = pageHitbox

local hbSizeSliderCorner = Instance.new("UICorner")
hbSizeSliderCorner.CornerRadius = UDim.new(0, 4)
hbSizeSliderCorner.Parent = hbSizeSliderBg

local hbSizeSliderFill = Instance.new("Frame")
hbSizeSliderFill.Size = UDim2.new(hitboxSize / maxHitboxSize, 0, 1, 0)
hbSizeSliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
hbSizeSliderFill.BorderSizePixel = 0
hbSizeSliderFill.Parent = hbSizeSliderBg

local hbSizeFillCorner = Instance.new("UICorner")
hbSizeFillCorner.CornerRadius = UDim.new(0, 4)
hbSizeFillCorner.Parent = hbSizeSliderFill

-- Transparency Slider
local hbTransLabel = Instance.new("TextLabel")
hbTransLabel.Size = UDim2.new(0, 80, 0, 18)
hbTransLabel.Position = UDim2.new(0, 12, 0, 80)
hbTransLabel.BackgroundTransparency = 1
hbTransLabel.Text = "Transparency"
hbTransLabel.TextColor3 = Color3.fromRGB(160, 160, 160)
hbTransLabel.TextSize = 12
hbTransLabel.Font = Enum.Font.SourceSans
hbTransLabel.TextXAlignment = Enum.TextXAlignment.Left
hbTransLabel.Parent = pageHitbox

local hbTransBox = Instance.new("TextBox")
hbTransBox.Size = UDim2.new(0, 45, 0, 18)
hbTransBox.Position = UDim2.new(0, 95, 0, 80)
hbTransBox.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
hbTransBox.Text = math.floor(hitboxTransparency * 100) .. "%"
hbTransBox.TextColor3 = Color3.fromRGB(255, 255, 255)
hbTransBox.TextSize = 11
hbTransBox.Font = Enum.Font.SourceSansBold
hbTransBox.Parent = pageHitbox

local hbTransBoxCorner = Instance.new("UICorner")
hbTransBoxCorner.CornerRadius = UDim.new(0, 3)
hbTransBoxCorner.Parent = hbTransBox

local hbTransSliderBg = Instance.new("TextButton")
hbTransSliderBg.Size = UDim2.new(1, -24, 0, 8)
hbTransSliderBg.Position = UDim2.new(0, 12, 0, 104)
hbTransSliderBg.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
hbTransSliderBg.Text = ""
hbTransSliderBg.AutoButtonColor = false
hbTransSliderBg.Parent = pageHitbox

local hbTransSliderCorner = Instance.new("UICorner")
hbTransSliderCorner.CornerRadius = UDim.new(0, 4)
hbTransSliderCorner.Parent = hbTransSliderBg

local hbTransSliderFill = Instance.new("Frame")
hbTransSliderFill.Size = UDim2.new(hitboxTransparency, 0, 1, 0)
hbTransSliderFill.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
hbTransSliderFill.BorderSizePixel = 0
hbTransSliderFill.Parent = hbTransSliderBg

local hbTransFillCorner = Instance.new("UICorner")
hbTransFillCorner.CornerRadius = UDim.new(0, 4)
hbTransFillCorner.Parent = hbTransSliderFill

-- ==========================================
-- LÓGICA DE ESP Y HITBOX EXPANDER UNIVERSAL
-- ==========================================
local originalHitboxes = {}

local function applyEspToCharacter(char, targetPlayer)
	if not char then return end

	local isEnemy = true
	if targetPlayer and player.Team and targetPlayer.Team and player.Team == targetPlayer.Team then
		isEnemy = false
	end

	local shouldShow = masterEspEnabled and (
		(targetPlayer and playerEspEnabled) or
			(targetPlayer and isEnemy and enemyEspEnabled) or
			(targetPlayer and not isEnemy and teamEspEnabled) or
			(not targetPlayer and npcEspEnabled)
	)

	local existingHighlight = char:FindFirstChild("ChupapiEspHighlight")
	if shouldShow then
		if not existingHighlight then
			local hl = Instance.new("Highlight")
			hl.Name = "ChupapiEspHighlight"
			hl.FillColor = isEnemy and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
			hl.OutlineColor = Color3.fromRGB(255, 255, 255)
			hl.FillTransparency = 0.5
			hl.OutlineTransparency = 0
			hl.Parent = char
		end
	else
		if existingHighlight then
			existingHighlight:Destroy()
		end
	end
end

local function applyHitboxExpander(char, targetPlayer)
	if not char then return end

	-- No expandir nuestro propio personaje
	if targetPlayer == player then return end

	local hrp = char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head") or char:FindFirstChild("Torso")
	if hrp then
		if hitboxEnabled then
			if not originalHitboxes[hrp] then
				originalHitboxes[hrp] = {
					Size = hrp.Size,
					Transparency = hrp.Transparency,
					CanCollide = hrp.CanCollide
				}
			end
			hrp.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize)
			hrp.Transparency = hitboxTransparency
			hrp.CanCollide = false
		else
			if originalHitboxes[hrp] then
				hrp.Size = originalHitboxes[hrp].Size
				hrp.Transparency = originalHitboxes[hrp].Transparency
				hrp.CanCollide = originalHitboxes[hrp].CanCollide
				originalHitboxes[hrp] = nil
			end
		end
	end
end

RunService.RenderStepped:Connect(function()
	-- Jugadores
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character then
			applyEspToCharacter(p.Character, p)
			applyHitboxExpander(p.Character, p)
		end
	end

	-- NPCs
	if masterEspEnabled or hitboxEnabled then
		for _, model in ipairs(workspace:GetChildren()) do
			if model:IsA("Model") and model:FindFirstChildOfClass("Humanoid") and not Players:GetPlayerFromCharacter(model) then
				if npcEspEnabled then
					applyEspToCharacter(model, nil)
				end
				if hitboxEnabled then
					applyHitboxExpander(model, nil)
				end
			end
		end
	end
end)

-- ==========================================
-- LÓGICA DE FUNCIONALIDADES GENERALES
-- ==========================================

-- Loop Velocidad
RunService.RenderStepped:Connect(function()
	if speedEnabled then
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.WalkSpeed ~= currentSpeed then
				humanoid.WalkSpeed = currentSpeed
			end
		end
	end
end)

-- Loop Noclip
RunService.Stepped:Connect(function()
	if noclipEnabled then
		local character = player.Character
		if character then
			for _, part in ipairs(character:GetDescendants()) do
				if part:IsA("BasePart") and part.CanCollide then
					part.CanCollide = false
				end
			end
		end
	end
end)

-- Búsqueda de Target para Aimbot
local function getClosestPlayerToCenter()
	local closestTarget = nil
	local shortestDistance = aimbotFOV
	local viewportCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

	for _, target in ipairs(Players:GetPlayers()) do
		if target ~= player and target.Character then
			local humanoid = target.Character:FindFirstChildOfClass("Humanoid")
			if not humanoid or humanoid.Health > 0 then
				local head = target.Character:FindFirstChild("Head") 
					or target.Character:FindFirstChild("HumanoidRootPart")
					or target.Character:FindFirstChild("UpperTorso")

				if head then
					local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
					if onScreen then
						local distanceToCenter = (Vector2.new(screenPos.X, screenPos.Y) - viewportCenter).Magnitude
						if distanceToCenter < shortestDistance then
							shortestDistance = distanceToCenter
							closestTarget = {Part = head, ScreenPos = Vector2.new(screenPos.X, screenPos.Y)}
						end
					end
				end
			end
		end
	end

	return closestTarget
end

-- Loop Principal (Aimbot & Tracers)
RunService.RenderStepped:Connect(function()
	local viewportCenter = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2)

	guiFovFrame.Visible = drawFovEnabled
	guiFovFrame.Size = UDim2.new(0, aimbotFOV * 2, 0, aimbotFOV * 2)

	if fovCircle then
		fovCircle.Visible = drawFovEnabled
		fovCircle.Radius = aimbotFOV
		fovCircle.Position = viewportCenter
	end

	if aimbotEnabled then
		local targetData = getClosestPlayerToCenter()
		if targetData then
			if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter or UserInputService.MouseBehavior == Enum.MouseBehavior.LockCurrentPosition then
				local targetCFrame = CFrame.new(camera.CFrame.Position, targetData.Part.Position)
				camera.CFrame = camera.CFrame:Lerp(targetCFrame, aimbotSmoothness)
			else
				if mousemoverel then
					local mousePos = UserInputService:GetMouseLocation()
					local deltaX = (targetData.ScreenPos.X - mousePos.X) * aimbotSmoothness
					local deltaY = (targetData.ScreenPos.Y - mousePos.Y) * aimbotSmoothness
					mousemoverel(deltaX, deltaY)
				else
					local targetCFrame = CFrame.new(camera.CFrame.Position, targetData.Part.Position)
					camera.CFrame = camera.CFrame:Lerp(targetCFrame, aimbotSmoothness)
				end
			end
		end
	end

	if tracersEnabled and Drawing then
		clearTracers()
		local screenBottom = Vector2.new(camera.ViewportSize.X / 2, camera.ViewportSize.Y)

		for _, target in ipairs(Players:GetPlayers()) do
			if target ~= player and target.Character then
				local head = target.Character:FindFirstChild("Head") or target.Character:FindFirstChild("HumanoidRootPart")
				if head then
					local screenPos, onScreen = camera:WorldToViewportPoint(head.Position)
					if onScreen then
						local tracer = Drawing.new("Line")
						tracer.From = screenBottom
						tracer.To = Vector2.new(screenPos.X, screenPos.Y)
						tracer.Color = Color3.fromRGB(0, 255, 127)
						tracer.Thickness = 1
						tracer.Transparency = 1
						tracer.Visible = true
						table.insert(tracersList, tracer)
					end
				end
			end
		end
	else
		clearTracers()
	end
end)

-- Invisibilidad Local
local savedTransparencies = {}
local function setInvisibility(state)
	local character = player.Character
	if not character then return end

	if state then
		savedTransparencies = {}
		for _, desc in ipairs(character:GetDescendants()) do
			if (desc:IsA("BasePart") or desc:IsA("Decal")) and desc.Name ~= "HumanoidRootPart" then
				savedTransparencies[desc] = desc.Transparency
				desc.Transparency = 1
			end
		end
	else
		for desc, trans in pairs(savedTransparencies) do
			if desc and desc.Parent then
				desc.Transparency = trans
			end
		end
		savedTransparencies = {}
	end
end

-- Conexiones Toggles Universal
jumpCheckbox.Activated:Connect(function()
	infiniteJumpEnabled = not infiniteJumpEnabled
	jumpCheckMark.Visible = infiniteJumpEnabled
end)

noclipCheckbox.Activated:Connect(function()
	noclipEnabled = not noclipEnabled
	noclipCheckMark.Visible = noclipEnabled
end)

invisCheckbox.Activated:Connect(function()
	invisibilityEnabled = not invisibilityEnabled
	invisCheckMark.Visible = invisibilityEnabled
	setInvisibility(invisibilityEnabled)
end)

speedCheckbox.Activated:Connect(function()
	speedEnabled = not speedEnabled
	speedCheckMark.Visible = speedEnabled
	if not speedEnabled then
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then humanoid.WalkSpeed = defaultSpeed end
		end
	end
end)

-- Conexiones Toggles Aimbot
aimbotCheckbox.Activated:Connect(function()
	aimbotEnabled = not aimbotEnabled
	aimbotCheckMark.Visible = aimbotEnabled
end)

tracersCheckbox.Activated:Connect(function()
	tracersEnabled = not tracersEnabled
	tracersCheckMark.Visible = tracersEnabled
end)

fovCheckbox.Activated:Connect(function()
	drawFovEnabled = not drawFovEnabled
	fovCheckMark.Visible = drawFovEnabled
end)

-- Conexiones Toggles ESP
masterEspBtn.Activated:Connect(function()
	masterEspEnabled = not masterEspEnabled
	masterEspCheck.Visible = masterEspEnabled
end)

playerEspBtn.Activated:Connect(function()
	playerEspEnabled = not playerEspEnabled
	playerEspCheck.Visible = playerEspEnabled
end)

enemyEspBtn.Activated:Connect(function()
	enemyEspEnabled = not enemyEspEnabled
	enemyEspCheck.Visible = enemyEspEnabled
end)

teamEspBtn.Activated:Connect(function()
	teamEspEnabled = not teamEspEnabled
	teamEspCheck.Visible = teamEspEnabled
end)

npcEspBtn.Activated:Connect(function()
	npcEspEnabled = not npcEspEnabled
	npcEspCheck.Visible = npcEspEnabled
end)

-- Conexión Toggle Hitbox
hitboxToggleBtn.Activated:Connect(function()
	hitboxEnabled = not hitboxEnabled
	hitboxToggleCheck.Visible = hitboxEnabled
end)

-- Lógica Sliders
local sliderDragging = false
local function setSpeedVal(val)
	val = math.clamp(val, 0, maxAbsoluteSpeed)
	currentSpeed = val
	speedBox.Text = tostring(val)
	local pct = math.clamp((val - 16) / (maxSliderSpeed - 16), 0, 1)
	sliderFill.Size = UDim2.new(pct, 0, 1, 0)
end

local function updateSpeedSlider(input)
	local sliderPos = sliderBackground.AbsolutePosition.X
	local sliderSize = sliderBackground.AbsoluteSize.X
	local touchX = input.Position.X
	local pct = math.clamp((touchX - sliderPos) / sliderSize, 0, 1)
	local newSpeed = math.floor(16 + (pct * (maxSliderSpeed - 16)))
	setSpeedVal(newSpeed)
end

sliderBackground.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sliderDragging = true
		updateSpeedSlider(input)
	end
end)

local fovSliderDragging = false
local function setFovVal(val)
	val = math.clamp(val, 0, maxFovRadius)
	aimbotFOV = val
	fovBox.Text = tostring(val) .. "/" .. tostring(maxFovRadius)
	fovSliderFill.Size = UDim2.new(val / maxFovRadius, 0, 1, 0)
end

local function updateFovSlider(input)
	local sliderPos = fovSliderBackground.AbsolutePosition.X
	local sliderSize = fovSliderBackground.AbsoluteSize.X
	local touchX = input.Position.X
	local pct = math.clamp((touchX - sliderPos) / sliderSize, 0, 1)
	local newFov = math.floor(pct * maxFovRadius)
	setFovVal(newFov)
end

fovSliderBackground.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		fovSliderDragging = true
		updateFovSlider(input)
	end
end)

-- Hitbox Sliders Logic
local hbSizeDragging = false
local function setHitboxSizeVal(val)
	val = math.clamp(val, 1, maxHitboxSize)
	hitboxSize = val
	hbSizeBox.Text = tostring(val)
	hbSizeSliderFill.Size = UDim2.new(val / maxHitboxSize, 0, 1, 0)
end

local function updateHbSizeSlider(input)
	local sliderPos = hbSizeSliderBg.AbsolutePosition.X
	local sliderSize = hbSizeSliderBg.AbsoluteSize.X
	local touchX = input.Position.X
	local pct = math.clamp((touchX - sliderPos) / sliderSize, 0, 1)
	local newSize = math.floor(1 + (pct * (maxHitboxSize - 1)))
	setHitboxSizeVal(newSize)
end

hbSizeSliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		hbSizeDragging = true
		updateHbSizeSlider(input)
	end
end)

local hbTransDragging = false
local function setHitboxTransVal(val)
	val = math.clamp(val, 0, 1)
	hitboxTransparency = val
	hbTransBox.Text = math.floor(val * 100) .. "%"
	hbTransSliderFill.Size = UDim2.new(val, 0, 1, 0)
end

local function updateHbTransSlider(input)
	local sliderPos = hbTransSliderBg.AbsolutePosition.X
	local sliderSize = hbTransSliderBg.AbsoluteSize.X
	local touchX = input.Position.X
	local pct = math.clamp((touchX - sliderPos) / sliderSize, 0, 1)
	setHitboxTransVal(pct)
end

hbTransSliderBg.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		hbTransDragging = true
		updateHbTransSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		if sliderDragging then
			updateSpeedSlider(input)
		elseif fovSliderDragging then
			updateFovSlider(input)
		elseif hbSizeDragging then
			updateHbSizeSlider(input)
		elseif hbTransDragging then
			updateHbTransSlider(input)
		end
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		sliderDragging = false
		fovSliderDragging = false
		hbSizeDragging = false
		hbTransDragging = false
	end
end)

speedBox.FocusLost:Connect(function()
	local num = tonumber(speedBox.Text)
	if num then setSpeedVal(num) else speedBox.Text = tostring(currentSpeed) end
end)

fovBox.FocusLost:Connect(function()
	local num = tonumber(fovBox.Text:match("%d+"))
	if num then setFovVal(num) else fovBox.Text = tostring(aimbotFOV) .. "/" .. tostring(maxFovRadius) end
end)

hbSizeBox.FocusLost:Connect(function()
	local num = tonumber(hbSizeBox.Text:match("%d+"))
	if num then setHitboxSizeVal(num) else hbSizeBox.Text = tostring(hitboxSize) end
end)

hbTransBox.FocusLost:Connect(function()
	local num = tonumber(hbTransBox.Text:match("%d+"))
	if num then setHitboxTransVal(num / 100) else hbTransBox.Text = math.floor(hitboxTransparency * 100) .. "%" end
end)

-- Minimizar / Cerrar
local isMinimized = false
minimizeBtn.Activated:Connect(function()
	isMinimized = not isMinimized
	tabBar.Visible = not isMinimized
	pagesFolder.Visible = not isMinimized
	mainFrame.Size = isMinimized and UDim2.new(0, 360, 0, 30) or UDim2.new(0, 360, 0, 270)
	minimizeBtn.Text = isMinimized and "+" or "-"
end)

closeBtn.Activated:Connect(function()
	clearTracers()
	if fovCircle then fovCircle:Remove() end
	screenGui:Destroy()
end)

-- Infinite Jump Request
UserInputService.JumpRequest:Connect(function()
	if infiniteJumpEnabled then
		local character = player.Character
		if character then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid then humanoid:ChangeState(Enum.HumanoidStateType.Jumping) end
		end
	end
end)
