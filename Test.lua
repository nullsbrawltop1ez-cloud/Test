-- ESP (BillboardGui) + Aimbot + GUI (работает везде)
print("Загрузка...")

local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local espEnabled = true
local aimbotEnabled = false
local FOV = 150

-- ===== ESP через BillboardGui (имя + здоровье + дистанция) =====
local espLabels = {}

local function createESP(player)
    if espLabels[player] then return end
    local char = player.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    local head = char:FindFirstChild("Head") or hrp
    if not head then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Billboard"
    billboard.Adornee = head
    billboard.Size = UDim2.new(0, 200, 0, 80)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head

    -- Имя
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = player.Name
    nameLabel.TextColor3 = player.TeamColor and player.TeamColor.Color or Color3.new(1, 0, 0)
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.Parent = billboard

    -- Здоровье (полоска)
    local healthBar = Instance.new("Frame")
    healthBar.Size = UDim2.new(0, 80, 0, 6)
    healthBar.Position = UDim2.new(0.5, -40, 0.6, 0)
    healthBar.BackgroundColor3 = Color3.new(0, 1, 0)
    healthBar.BackgroundTransparency = 0.3
    healthBar.Parent = billboard

    -- Дистанция (под полоской)
    local distLabel = Instance.new("TextLabel")
    distLabel.Size = UDim2.new(1, 0, 0.3, 0)
    distLabel.Position = UDim2.new(0, 0, 0.7, 0)
    distLabel.BackgroundTransparency = 1
    distLabel.Text = ""
    distLabel.TextColor3 = Color3.new(1, 1, 0)
    distLabel.TextScaled = true
    distLabel.Font = Enum.Font.Gotham
    distLabel.Parent = billboard

    espLabels[player] = {
        billboard = billboard,
        name = nameLabel,
        health = healthBar,
        dist = distLabel
    }
end

local function removeESP(player)
    if espLabels[player] then
        espLabels[player].billboard:Destroy()
        espLabels[player] = nil
    end
end

local function updateESP()
    if not espEnabled then
        for p, _ in pairs(espLabels) do removeESP(p) end
        return
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char then
            if espLabels[player] then removeESP(player) end
            continue
        end
        local hum = char:FindFirstChild("Humanoid")
        if not hum or hum.Health <= 0 then
            if espLabels[player] then removeESP(player) end
            continue
        end

        if not espLabels[player] then
            createESP(player)
        end

        if espLabels[player] then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                espLabels[player].dist.Text = string.format("%.0fm", dist)
            end

            -- Обновляем цвет имени (команда)
            local color = player.TeamColor and player.TeamColor.Color or Color3.new(1, 0, 0)
            espLabels[player].name.TextColor3 = color

            -- Обновляем здоровье
            local healthPercent = hum.Health / hum.MaxHealth
            local healthBar = espLabels[player].health
            healthBar.Size = UDim2.new(healthPercent, 0, 0, 6)
            if healthPercent > 0.5 then
                healthBar.BackgroundColor3 = Color3.new(0, 1, 0)
            elseif healthPercent > 0.25 then
                healthBar.BackgroundColor3 = Color3.new(1, 1, 0)
            else
                healthBar.BackgroundColor3 = Color3.new(1, 0, 0)
            end
        end
    end

    -- Чистка удалённых игроков
    for p, _ in pairs(espLabels) do
        if not p.Parent then removeESP(p) end
    end
end

-- Обработка появления новых игроков
Players.PlayerAdded:Connect(function(player)
    player.CharacterAdded:Connect(function()
        task.wait(0.3)
        if espEnabled then createESP(player) end
    end)
end)

-- ===== АИМБОТ (CFrame) =====
local function getClosestTarget()
    local closest, minDist = nil, FOV
    local center = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        local char = player.Character
        if not char then continue end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChild("Humanoid")
        if not hrp or not hum or hum.Health <= 0 then continue end

        local pos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
        if not onScreen then continue end
        local dist = (Vector2.new(pos.X, pos.Y) - center).Magnitude
        if dist < minDist then
            minDist = dist
            closest = hrp
        end
    end
    return closest
end

RunService.RenderStepped:Connect(function()
    updateESP() -- обновляем ESP каждый кадр

    if aimbotEnabled then
        local target = getClosestTarget()
        if target then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Position)
        end
    end
end)

-- ===== GUI (кнопки) =====
local gui = Instance.new("ScreenGui")
gui.Name = "MyGUI"
gui.Parent = CoreGui

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0, 150, 0, 40)
espBtn.Position = UDim2.new(1, -170, 0, 20)
espBtn.Text = "ESP: ON"
espBtn.TextColor3 = Color3.new(1,1,1)
espBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
espBtn.Parent = gui
espBtn.MouseButton1Click:Connect(function()
    espEnabled = not espEnabled
    espBtn.Text = espEnabled and "ESP: ON" or "ESP: OFF"
    espBtn.BackgroundColor3 = espEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
    if not espEnabled then
        for p, _ in pairs(espLabels) do removeESP(p) end
    else
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character then createESP(p) end
        end
    end
end)

local aimBtn = Instance.new("TextButton")
aimBtn.Size = UDim2.new(0, 150, 0, 40)
aimBtn.Position = UDim2.new(1, -170, 0, 70)
aimBtn.Text = "Aimbot: OFF"
aimBtn.TextColor3 = Color3.new(1,1,1)
aimBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
aimBtn.Parent = gui
aimBtn.MouseButton1Click:Connect(function()
    aimbotEnabled = not aimbotEnabled
    aimBtn.Text = aimbotEnabled and "Aimbot: ON" or "Aimbot: OFF"
    aimBtn.BackgroundColor3 = aimbotEnabled and Color3.fromRGB(0, 200, 0) or Color3.fromRGB(200, 0, 0)
end)

local fovMinus = Instance.new("TextButton")
fovMinus.Size = UDim2.new(0, 50, 0, 40)
fovMinus.Position = UDim2.new(1, -170, 0, 120)
fovMinus.Text = "-"
fovMinus.TextColor3 = Color3.new(1,1,1)
fovMinus.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
fovMinus.Parent = gui
fovMinus.MouseButton1Click:Connect(function()
    FOV = math.max(20, FOV - 10)
    fovText.Text = "FOV: " .. FOV
end)

local fovPlus = Instance.new("TextButton")
fovPlus.Size = UDim2.new(0, 50, 0, 40)
fovPlus.Position = UDim2.new(1, -110, 0, 120)
fovPlus.Text = "+"
fovPlus.TextColor3 = Color3.new(1,1,1)
fovPlus.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
fovPlus.Parent = gui
fovPlus.MouseButton1Click:Connect(function()
    FOV = math.min(300, FOV + 10)
    fovText.Text = "FOV: " .. FOV
end)

local fovText = Instance.new("TextLabel")
fovText.Size = UDim2.new(0, 80, 0, 30)
fovText.Position = UDim2.new(1, -170, 0, 170)
fovText.BackgroundTransparency = 1
fovText.Text = "FOV: " .. FOV
fovText.TextColor3 = Color3.new(1,1,1)
fovText.TextSize = 14
fovText.Parent = gui

print("✅ ESP (BillboardGui) + Aimbot загружены!")
