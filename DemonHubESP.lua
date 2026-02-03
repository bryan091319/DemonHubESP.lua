-- Demon Hub ESP + Aimbot + FOV
-- Para testes autorizados

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Config
local AimbotEnabled = false
local AimPart = "Head" -- Head / UpperTorso
local TeamCheck = true
local FOVRadius = 100

-- GUI
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
ScreenGui.Name = "DemonHub"

local Frame = Instance.new("Frame", ScreenGui)
Frame.Position = UDim2.new(0.65, 0, 0.3, 0)
Frame.Size = UDim2.new(0, 230, 0, 200)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel", Frame)
Title.Text = "🔥 Demon Hub | ESP & Aimbot"
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 14

local AimbotBtn = Instance.new("TextButton", Frame)
AimbotBtn.Text = "Aimbot: OFF (E)"
AimbotBtn.Position = UDim2.new(0, 10, 0, 40)
AimbotBtn.Size = UDim2.new(1, -20, 0, 30)
AimbotBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
AimbotBtn.TextColor3 = Color3.new(1,1,1)
AimbotBtn.Font = Enum.Font.Gotham
AimbotBtn.TextSize = 13

AimbotBtn.MouseButton1Click:Connect(function()
	AimbotEnabled = not AimbotEnabled
	AimbotBtn.Text = AimbotEnabled and "Aimbot: ON (E)" or "Aimbot: OFF (E)"
end)

local AimPartBtn = Instance.new("TextButton", Frame)
AimPartBtn.Text = "Mira: Cabeça"
AimPartBtn.Position = UDim2.new(0, 10, 0, 80)
AimPartBtn.Size = UDim2.new(1, -20, 0, 30)
AimPartBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
AimPartBtn.TextColor3 = Color3.new(1,1,1)
AimPartBtn.Font = Enum.Font.Gotham
AimPartBtn.TextSize = 13

AimPartBtn.MouseButton1Click:Connect(function()
	AimPart = (AimPart == "Head") and "UpperTorso" or "Head"
	AimPartBtn.Text = "Mira: "..(AimPart == "Head" and "Cabeça" or "Peito")
end)

-- FOV Circle
local FOV = Drawing.new("Circle")
FOV.Radius = FOVRadius
FOV.Thickness = 1
FOV.Filled = false
FOV.Color = Color3.fromRGB(255,255,255)
FOV.Transparency = 1

RunService.RenderStepped:Connect(function()
	FOV.Position = UserInputService:GetMouseLocation()
end)

-- ESP
local function CreateESP(player)
	if not player.Character or not player.Character:FindFirstChild("Head") then return end
	if player.Character:FindFirstChild("ESP") then return end

	local Billboard = Instance.new("BillboardGui")
	Billboard.Name = "ESP"
	Billboard.Adornee = player.Character.Head
	Billboard.Size = UDim2.new(0,100,0,20)
	Billboard.StudsOffset = Vector3.new(0,2.5,0)
	Billboard.AlwaysOnTop = true

	local Text = Instance.new("TextLabel", Billboard)
	Text.Size = UDim2.new(1,0,1,0)
	Text.BackgroundTransparency = 1
	Text.Text = player.Name
	Text.TextColor3 = Color3.new(1,1,1)
	Text.Font = Enum.Font.Gotham
	Text.TextSize = 13

	Billboard.Parent = player.Character
end

for _,plr in pairs(Players:GetPlayers()) do
	if plr ~= LocalPlayer then
		plr.CharacterAdded:Connect(function()
			task.wait(1)
			CreateESP(plr)
		end)
		CreateESP(plr)
	end
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function()
		task.wait(1)
		CreateESP(plr)
	end)
end)

-- Aimbot
local function GetClosest()
	local closest, shortest = nil, math.huge
	local mousePos = UserInputService:GetMouseLocation()

	for _,plr in pairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer and plr.Character and plr.Character:FindFirstChild(AimPart) then
			if TeamCheck and plr.Team == LocalPlayer.Team then continue end

			local part = plr.Character[AimPart]
			local pos, visible = Camera:WorldToViewportPoint(part.Position)
			local dist = (Vector2.new(pos.X,pos.Y) - mousePos).Magnitude

			if visible and dist < FOVRadius and dist < shortest then
				shortest = dist
				closest = part
			end
		end
	end
	return closest
end

RunService.RenderStepped:Connect(function()
	if AimbotEnabled then
		local target = GetClosest()
		if target then
			Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
		end
	end
end)

UserInputService.InputBegan:Connect(function(input,gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.E then
		AimbotEnabled = not AimbotEnabled
		AimbotBtn.Text = AimbotEnabled and "Aimbot: ON (E)" or "Aimbot: OFF (E)"
	end
end)
