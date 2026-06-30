

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

local AimlockEnabled = false
local AimPart = "Head"  -- Head / HumanoidRootPart
local FOV = 150
local Smoothness = 0.15
local TeamCheck = true
local WallCheck = false

-- === Маленькая менюшка ===
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DeltaAimlockMenu"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 180)
MainFrame.Position = UDim2.new(0.5, -110, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "Delta Aimlock"
Title.TextColor3 = Color3.fromRGB(0, 170, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- FOV Circle (Drawing)
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.NumSides = 64
FOVCircle.Radius = FOV
FOVCircle.Color = Color3.fromRGB(0, 170, 255)
FOVCircle.Transparency = 0.7
FOVCircle.Filled = false
FOVCircle.Visible = true

-- Функции
local function isVisible(target)
    if not WallCheck then return true end
    local origin = Camera.CFrame.Position
    local direction = (target.Position - origin).Unit * (target.Position - origin).Magnitude
    local ray = Ray.new(origin, direction)
    local hit = workspace:FindPartOnRayWithIgnoreList(ray, {LocalPlayer.Character})
    return hit == nil or hit:IsDescendantOf(target.Parent)
end

local function getClosestPlayer()
    local closest = nil
    local shortestDistance = FOV

    for _, player in ipairs(Players:GetPlayers()) do
        if player \~= LocalPlayer and player.Character and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            if TeamCheck and player.Team == LocalPlayer.Team then continue end

            local root = player.Character:FindFirstChild(AimPart)
            if root then
                local screenPos, onScreen = Camera:WorldToViewportPoint(root.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Mouse.X, Mouse.Y)).Magnitude
                    if distance < shortestDistance and isVisible(root) then
                        shortestDistance = distance
                        closest = root
                    end
                end
            end
        end
    end
    return closest
end

-- Основной цикл aimlock
RunService.RenderStepped:Connect(function()
    FOVCircle.Position = Vector2.new(Mouse.X, Mouse.Y)
    FOVCircle.Radius = FOV
    FOVCircle.Visible = true

    if not AimlockEnabled then return end

    local target = getClosestPlayer()
    if target then
        local targetPos = target.Position
        local currentCFrame = Camera.CFrame
        local targetCFrame = CFrame.lookAt(currentCFrame.Position, targetPos)

        Camera.CFrame = currentCFrame:Lerp(targetCFrame, Smoothness)
    end
end)

-- === Кнопки меню ===
local function createToggle(text, yOffset, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 28)
    btn.Position = UDim2.new(0.05, 0, 0, yOffset)
    btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.Gotham
    btn.TextScaled = true
    btn.Parent = MainFrame

    local corner = Instance.new("UICorner", btn)
    corner.CornerRadius = UDim.new(0, 6)

    btn.MouseButton1Click:Connect(function()
        callback()
    end)
    return btn
end

createToggle("Aimlock: OFF", 40, function()
    AimlockEnabled = not AimlockEnabled
    MainFrame:FindFirstChildWhichIsA("TextButton", true).Text = "Aimlock: " .. (AimlockEnabled and "ON" or "OFF")
end)

createToggle("Team Check: ON", 75, function(btn)
    TeamCheck = not TeamCheck
    btn.Text = "Team Check: " .. (TeamCheck and "ON" or "OFF")
end)

createToggle("Wall Check: OFF", 110, function(btn)
    WallCheck = not WallCheck
    btn.Text = "Wall Check: " .. (WallCheck and "ON" or "OFF")
end)

-- Слайдер FOV (простой)
local fovLabel = Instance.new("TextLabel")
fovLabel.Size = UDim2.new(0.9, 0, 0, 25)
fovLabel.Position = UDim2.new(0.05, 0, 0, 145)
fovLabel.BackgroundTransparency = 1
fovLabel.Text = "FOV: 150"
fovLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
fovLabel.TextScaled = true
fovLabel.Parent = MainFrame

local fovSlider = Instance.new("TextButton")
fovSlider.Size = UDim2.new(0.9, 0, 0, 20)
fovSlider.Position = UDim2.new(0.05, 0, 0, 170)
fovSlider.BackgroundColor3 = Color3.fromRGB(0, 120, 255)
fovSlider.Text = ""
fovSlider.Parent = MainFrame

fovSlider.MouseButton1Down:Connect(function()
    local conn
    conn = UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local mousePos = UserInputService:GetMouseLocation()
            local relX = math.clamp((mousePos.X - fovSlider.AbsolutePosition.X) / fovSlider.AbsoluteSize.X, 0, 1)
            FOV = math.floor(50 + relX * 300)
            fovLabel.Text = "FOV: " .. FOV
        end
    end)
    local releaseConn
    releaseConn = UserInputService.InputEnded:Connect(function()
        conn:Disconnect()
        releaseConn:Disconnect()
    end)
end)

print("Delta Aimlock загружен! Меню draggable.")
