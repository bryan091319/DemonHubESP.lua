-- SERVIÇOS
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- CONFIG
local AimbotEnabled = true
local TeamCheck = true
local AimPart = "Head" -- "Head" ou "HumanoidRootPart"
local FOV = 150
local Smoothness = 0.15

-- FUNÇÃO PRA PEGAR PLAYER MAIS PRÓXIMO
local function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = FOV

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild(AimPart) and player.Character:FindFirstChild("Humanoid") then
            if TeamCheck and player.Team == LocalPlayer.Team then
                continue
            end

            local pos, onScreen = Camera:WorldToViewportPoint(player.Character[AimPart].Position)
            if onScreen then
                local distance = (Vector2.new(pos.X, pos.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestPlayer = player
                end
            end
        end
    end

    return closestPlayer
end

-- LOOP DO AIMBOT (ESSENCIAL)
RunService.RenderStepped:Connect(function()
    if not AimbotEnabled then return end

    local target = GetClosestPlayer()
    if target and target.Character and target.Character:FindFirstChild(AimPart) then
        local targetPos = target.Character[AimPart].Position
        local newCFrame = CFrame.new(Camera.CFrame.Position, targetPos)
        Camera.CFrame = Camera.CFrame:Lerp(newCFrame, Smoothness)
    end
end)

