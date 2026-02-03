-- Demon Hub ESP + Aimbot + FOV
-- Para testes autorizados

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Config
local AimbotEnabled = false
local AimPart = "Head" -- Head / UpperTorso
local TeamCheck = true
local FOVRadius = 120

-- FOV Circle
local FOV = Drawing.new("Circle")
FOV.Color = Color3.fromRGB(255,255,255)
FOV.Thickness = 2
FOV.NumSides = 100
FOV.Radius = FOVRadius
FOV.Filled = false
FOV.Visible = true

RunService.RenderStepped:Connect(function()
	FOV.Position = UIS:GetMouseLocation()
	FOV.Radius = FOVRadius
end)

-- Get closest player
local function GetClosestPlayer()
	local closest, dist = nil, math.huge
	for _, player in pairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(AimPart) then
			if TeamCheck and player.Team == LocalPlayer.Team then
				continue
			end

			local pos, onscreen = Camera:WorldToViewportPoint(player.Character[AimPart].Position)
			if onscreen then
				local mousePos = UIS:GetMouseLocation()
				local magnitude = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
				if magnitude < dist and magnitude <= FOVRadius then
					dist = magnitude
					closest = player
				end
			end
		end
	end
	return closest
end

-- Aimbot
RunService.RenderStepped:Connect(function()
	if AimbotEnabled then
		local target = GetClosestPlayer()
		if target and target.Character and target.Character:FindFirstChild(AimPart) then
			Camera.CFrame = CFrame.new(
				Camera.CFrame.Position,
				target.Character[AimPart].Position
			)
		end
	end
end)

-- GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "DemonHub"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Size = UDim2.new(0, 230, 0, 180)
Frame.Position = UDim2.new(0.05, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(25,25,25)
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1,0,0,30)
Title.Text = "😈 Demon Hub ESP"
Title.TextColor3 = Color3.new(1,1,1)
Title.BackgroundColor3 = Color3.fromRGB(45,45,45)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14

local function Button(text, posY)
	local b = Instance.new("TextButton", Frame)
	b.Size = UDim2.new(1,-20,0,30)
	b.Position = UDim2.new(0,10,0,posY)
	b.BackgroundColor3 = Color3.fromRGB(60,60,60)
	b.TextColor3 = Color3.new(1,1,1)
	b.Font = Enum.Font.Gotham
	b.TextSize = 13
	b.Text = text
	return b
end

local AimbotBtn = Button("Aimbot: OFF", 40)
local AimPartBtn = Button("Mira: Cabeça", 80)
local FOVBtn = Button("FOV +", 120)

AimbotBtn.MouseButton1Click:Connect(function()
	AimbotEnabled = not AimbotEnabled
	AimbotBtn.Text = AimbotEnabled and "Aimbot: ON" or "Aimbot: OFF"
end)

AimPartBtn.MouseButton1Click:Connect(function()
	if AimPart == "Head" then
		AimPart = "UpperTorso"
		AimPartBtn.Text = "Mira: Peito"
	else
		AimPart = "Head"
		AimPartBtn.Text = "Mira: Cabeça"
	end
end)

FOVBtn.MouseButton1Click:Connect(function()
	FOVRadius = FOVRadius + 20
	if FOVRadius > 300 then
		FOVRadius = 60
	end
end)
