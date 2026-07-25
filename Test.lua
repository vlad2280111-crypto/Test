-- [[ ТРЕБУЕТСЯ СОВРЕМЕННЫЙ ЭКЗЕКЬЮТОР ]] --
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

-- Настройки функций
local Settings = {
    ESP = true,
    Fly = false,
    FlySpeed = 50,
    Wallhop = true,
    FlickKey = Enum.KeyCode.F -- Клавиша для резкого разворота (Flick)
}

-- [[ 1. ФУНКЦИЯ ESP (Подсветка игроков) ]] --
local function createESP(player)
    if player == LocalPlayer then return end
    
    local function applyESP(character)
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESP_Highlight"
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
        highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
        highlight.FillTransparency = 0.5
        highlight.OutlineTransparency = 0
        highlight.Adornee = character
        highlight.Parent = character
        
        -- Кастомные цвета для MM2/MMV (если роли известны локально)
        if character:FromName("Knife") or character:FindFirstChild("Knife") then
            highlight.FillColor = Color3.fromRGB(255, 0, 0) -- Убийца
        elseif character:FromName("Gun") or character:FindFirstChild("Gun") then
            highlight.FillColor = Color3.fromRGB(0, 0, 255) -- Шериф
        end
    end

    if player.Character then applyESP(player.Character) end
    player.CharacterAdded:Connect(applyESP)
end

for _, p in pairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)

-- [[ 2. ФУНКЦИЯ ПОЛЕТА (Fly) ]] --
local camera = workspace.CurrentCamera
local moveKeys = {W = false, S = false, A = false, D = false, Space = false, LeftShift = false}

UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.E then -- Кнопка E для вкл/выкл полета
        Settings.Fly = not Settings.Fly
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.Velocity = Vector3.new(0,0,0)
        end
    end
    if input.KeyCode == Enum.KeyCode.W then moveKeys.W = true end
    if input.KeyCode == Enum.KeyCode.S then moveKeys.S = true end
    if input.KeyCode == Enum.KeyCode.A then moveKeys.A = true end
    if input.KeyCode == Enum.KeyCode.D then moveKeys.D = true end
    if input.KeyCode == Enum.KeyCode.Space then moveKeys.Space = true end
    if input.KeyCode == Enum.KeyCode.LeftShift then moveKeys.LeftShift = true end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.KeyCode == Enum.KeyCode.W then moveKeys.W = false end
    if input.KeyCode == Enum.KeyCode.S then moveKeys.S = false end
    if input.KeyCode == Enum.KeyCode.A then moveKeys.A = false end
    if input.KeyCode == Enum.KeyCode.D then moveKeys.D = false end
    if input.KeyCode == Enum.KeyCode.Space then moveKeys.Space = false end
    if input.KeyCode == Enum.KeyCode.LeftShift then moveKeys.LeftShift = false end
end)

RunService.RenderStepped:Connect(function()
    if not Settings.Fly then return end
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local moveDir = Vector3.new(0,0,0)
    if moveKeys.W then moveDir = moveDir + camera.CFrame.LookVector end
    if moveKeys.S then moveDir = moveDir - camera.CFrame.LookVector end
    if moveKeys.A then moveDir = moveDir - camera.CFrame.RightVector end
    if moveKeys.D then moveDir = moveDir + camera.CFrame.RightVector end
    if moveKeys.Space then moveDir = moveDir + Vector3.new(0,1,0) end
    if moveKeys.LeftShift then moveDir = moveDir - Vector3.new(0,1,0) end

    if moveDir.Magnitude > 0 then
        hrp.Velocity = moveDir.Unit * Settings.FlySpeed
    else
        hrp.Velocity = Vector3.new(0,0,0)
    end
end)

-- [[ 3. WALLHOP (Прыжки по стенам) ]] --
UserInputService.JumpRequest:Connect(function()
    if not Settings.Wallhop then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

-- [[ 4. МГНОВЕННЫЙ ФЛИК (Flick 180°) ]] --
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Settings.FlickKey then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(180), 0)
        end
    end
end)

print("Скрипт успешно запущен! Нажмите 'E' для Полета, 'F' для Флика.")
