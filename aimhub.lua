-- AimHub Stealth Edition for Counter Blox / CS-like games
-- UI: Rayfield
-- Features: Aimbot, Silent Aim (remote hook), ESP, FOV, Tracers, Stealth Mode, Anti-Detection

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ========== НАСТРОЙКИ ==========
_G.Aimbot = true
_G.SilentAim = false
_G.StealthMode = false
_G.ESP = true
_G.FOV = 90
_G.Smoothness = 0.2
_G.AimPart = "Head"
_G.ShowFOV = false
_G.Tracers = false
_G.ESPBox = true
_G.ESPName = false
_G.ESPDistance = true
_G.ESPHealth = true
_G.ESPBoxThickness = 1
_G.ESPEnemyColor = Color3.new(1, 0, 0)
_G.ESPFriendlyColor = Color3.new(0, 1, 0)
_G.SkinChanger = false
_G.SkinID = 0
_G.Noclip = false
_G.WalkSpeed = 16
_G.JumpPower = 50

-- ========== ЗАЩИТА ОКРУЖЕНИЯ (ANTI-DETECTION) ==========
-- Блокируем попытки античита сканировать наши объекты через __namecall
local OldNamecall
OldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    local args = {...}
    -- Если античит пытается найти наши GUI-объекты — возвращаем nil
    if not checkcaller() then
        if method == "FindFirstChild" or method == "FindFirstChildWhichIsA" then
            if args[1] == "AimHub_UI" or args[1] == "Rayfield" then
                return nil
            end
        end
    end
    return OldNamecall(self, ...)
end)

-- Защищаем сам ScreenGui от обнаружения
local function protectGUI(gui)
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
    elseif gethui then
        gui.Parent = gethui()
    else
        gui.Parent = game:GetService("CoreGui")
    end
end

-- ========== СОЗДАНИЕ ОКНА ==========
local Window = Rayfield:CreateWindow({
    Name = "AimHub | Stealth Edition",
    LoadingTitle = "Loading AimHub...",
    LoadingSubtitle = "by KeyHub",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "AimHub",
        FileName = "AimHub_Config"
    },
    Discord = {
        Enabled = false,
        Invite = "noinvitelink",
        RememberJoins = true
    },
    KeySystem = false
})

-- Защищаем GUI Rayfield (если возможно)
local success, gui = pcall(function()
    return game:GetService("CoreGui"):FindFirstChild("Rayfield")
end)
if success and gui then
    protectGUI(gui)
end

-- ========== ВКЛАДКА COMBAT ==========
local CombatTab = Window:CreateTab("Combat", 4483362458)

CombatTab:CreateToggle({
    Name = "Aimbot (Camera)",
    CurrentValue = true,
    Flag = "AimbotToggle",
    Callback = function(v) _G.Aimbot = v end
})

CombatTab:CreateToggle({
    Name = "Silent Aim (Remote Hook)",
    CurrentValue = false,
    Flag = "SilentAimToggle",
    Callback = function(v) _G.SilentAim = v end
})

CombatTab:CreateSlider({
    Name = "FOV",
    Range = {10, 500},
    Increment = 10,
    CurrentValue = 90,
    Suffix = "px",
    Flag = "FOVSlider",
    Callback = function(v) _G.FOV = v end
})

CombatTab:CreateSlider({
    Name = "Smoothness",
    Range = {0.05, 0.5},
    Increment = 0.05,
    CurrentValue = 0.2,
    Flag = "SmoothSlider",
    Callback = function(v) _G.Smoothness = v end
})

CombatTab:CreateDropdown({
    Name = "Aim Part",
    Options = {"Head", "HumanoidRootPart", "Torso"},
    CurrentOption = "Head",
    Flag = "AimPartDropdown",
    Callback = function(v) _G.AimPart = v end
})

CombatTab:CreateToggle({
    Name = "Show FOV Circle",
    CurrentValue = false,
    Flag = "ShowFOVToggle",
    Callback = function(v) _G.ShowFOV = v end
})

CombatTab:CreateToggle({
    Name = "Tracers",
    CurrentValue = false,
    Flag = "TracersToggle",
    Callback = function(v) _G.Tracers = v end
})

-- ========== ВКЛАДКА ESP ==========
local ESPTab = Window:CreateTab("ESP Settings", 4483362458)

ESPTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = true,
    Flag = "ESPToggle",
    Callback = function(v) _G.ESP = v end
})

ESPTab:CreateToggle({
    Name = "Show Box",
    CurrentValue = true,
    Flag = "ESPBoxToggle",
    Callback = function(v) _G.ESPBox = v end
})

ESPTab:CreateToggle({
    Name = "Show Name",
    CurrentValue = false,
    Flag = "ESPNameToggle",
    Callback = function(v) _G.ESPName = v end
})

ESPTab:CreateToggle({
    Name = "Show Distance",
    CurrentValue = true,
    Flag = "ESPDistanceToggle",
    Callback = function(v) _G.ESPDistance = v end
})

ESPTab:CreateToggle({
    Name = "Show Health",
    CurrentValue = true,
    Flag = "ESPHealthToggle",
    Callback = function(v) _G.ESPHealth = v end
})

ESPTab:CreateSlider({
    Name = "Box Thickness",
    Range = {1, 5},
    Increment = 1,
    CurrentValue = 1,
    Flag = "ESPThicknessSlider",
    Callback = function(v) _G.ESPBoxThickness = v end
})

ESPTab:CreateColorPicker({
    Name = "Enemy Color",
    Color = Color3.fromRGB(255, 0, 0),
    Flag = "ESPEnemyColor",
    Callback = function(v) _G.ESPEnemyColor = v end
})

ESPTab:CreateColorPicker({
    Name = "Friendly Color",
    Color = Color3.fromRGB(0, 255, 0),
    Flag = "ESPFriendlyColor",
    Callback = function(v) _G.ESPFriendlyColor = v end
})

-- ========== ВКЛАДКА STEALTH / MISC ==========
local StealthTab = Window:CreateTab("Stealth & Misc", 4483362458)

StealthTab:CreateSection("Anti-Detection")

StealthTab:CreateToggle({
    Name = "Stealth Mode (обфускация + задержки)",
    CurrentValue = false,
    Flag = "StealthToggle",
    Callback = function(v) _G.StealthMode = v end
})

StealthTab:CreateSection("Movement")

StealthTab:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "NoclipToggle",
    Callback = function(v) _G.Noclip = v end
})

StealthTab:CreateSlider({
    Name = "WalkSpeed",
    Range = {16, 500},
    Increment = 1,
    CurrentValue = 16,
    Suffix = "Speed",
    Flag = "SpeedSlider",
    Callback = function(v) _G.WalkSpeed = v end
})

StealthTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 500},
    Increment = 1,
    CurrentValue = 50,
    Suffix = "Power",
    Flag = "JumpSlider",
    Callback = function(v) _G.JumpPower = v end
})

-- ========== ЛОГИКА ФУНКЦИЙ ==========

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- FOV Circle
local fovCircle = Drawing.new("Circle")
fovCircle.Visible = false
fovCircle.Thickness = 1.5
fovCircle.Radius = _G.FOV
fovCircle.Transparency = 1
fovCircle.Color = Color3.fromRGB(200, 200, 200)

-- ========== SILENT AIM (ПЕРЕХВАТ РЕМОУТОВ) ==========
-- Вместо изменения Camera.CFrame перехватываем ремоут-вызовы стрельбы
-- и подменяем направление на цель. Это обходит античиты, которые
-- отслеживают резкие движения камеры[reference:5].
local function setupSilentAimHook()
    -- Хук для __namecall (перехват вызовов RemoteEvent:FireServer)
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        local args = {...}
        if not checkcaller() and _G.SilentAim then
            -- Если это вызов FireServer и похоже на стрельбу
            if method == "FireServer" and self:IsA("RemoteEvent") then
                -- Проверяем, что в аргументах есть направление или позиция
                -- (зависит от игры; здесь — эвристика)
                local target = GetClosestPlayer()
                if target and target.Character then
                    local aimPart = target.Character:FindFirstChild(_G.AimPart)
                    if aimPart then
                        -- Подменяем аргументы: если есть Vector3 — заменяем на направление к цели
                        for i, arg in ipairs(args) do
                            if typeof(arg) == "Vector3" then
                                args[i] = (aimPart.Position - Camera.CFrame.Position).Unit * arg.Magnitude
                            end
                        end
                    end
                end
            end
        end
        return oldNamecall(self, ...)
    end)
end

-- ========== AIMBOT (КАМЕРА) ==========
-- Если Silent Aim выключен, используем камеру, но с плавным Lerp
-- и (в Stealth Mode) с рандомной задержкой, чтобы избежать детекта
-- по резким движениям.
local lastAimTime = 0
RunService.RenderStepped:Connect(function()
    if _G.ShowFOV then
        fovCircle.Visible = true
        fovCircle.Radius = _G.FOV
        fovCircle.Position = UserInputService:GetMouseLocation()
    else
        fovCircle.Visible = false
    end

    if not (_G.Aimbot or _G.SilentAim) then return end

    -- В Stealth Mode добавляем случайную задержку между обновлениями
    if _G.StealthMode then
        local now = tick()
        if now - lastAimTime < 0.03 + math.random() * 0.05 then
            return
        end
        lastAimTime = now
    end

    local target = GetClosestPlayer()
    if not target or not target.Character then return end

    local aimPart = target.Character:FindFirstChild(_G.AimPart)
    if not aimPart then return end

    if _G.SilentAim then
        -- Silent Aim обрабатывается хуком выше; камеру не трогаем
        return
    end

    if _G.Aimbot then
        local targetPos = aimPart.Position
        local currentCFrame = Camera.CFrame
        local newCFrame = CFrame.new(currentCFrame.Position, targetPos)
        -- В Stealth Mode — более плавный Lerp, чтобы движения выглядели естественно
        local smooth = _G.StealthMode and math.clamp(_G.Smoothness * 1.5, 0.05, 0.5) or _G.Smoothness
        Camera.CFrame = currentCFrame:Lerp(newCFrame, 1 - smooth)
    end
end)

-- ========== ФУНКЦИЯ ПОИСКА ЦЕЛИ ==========
-- Вынесена вперёд для использования в хуке Silent Aim
function GetClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local mousePos = UserInputService:GetMouseLocation()

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local part = player.Character:FindFirstChild(_G.AimPart)
            if part then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local distance = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                    if distance < shortestDistance and distance <= _G.FOV then
                        -- Проверка на видимость (опционально, для Stealth Mode)
                        if _G.StealthMode then
                            -- Простая проверка: если часть за стеной, пропускаем
                            local ray = Ray.new(Camera.CFrame.Position, part.Position - Camera.CFrame.Position)
                            local hit = workspace:FindPartOnRay(ray, LocalPlayer.Character)
                            if hit and hit:IsDescendantOf(player.Character) then
                                closestPlayer = player
                                shortestDistance = distance
                            end
                        else
                            closestPlayer = player
                            shortestDistance = distance
                        end
                    end
                end
            end
        end
    end
    return closestPlayer
end

-- ========== NOCLIP ==========
RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end)

-- ========== SPEED / JUMP ==========
RunService.Heartbeat:Connect(function()
    if LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = _G.WalkSpeed
            humanoid.UseJumpPower = true
            humanoid.JumpPower = _G.JumpPower
        end
    end
end)

-- ========== ESP (УЛУЧШЕННЫЙ) ==========
-- Используем BoxHandleAdornment с проверкой на существование,
-- чтобы избежать ошибок при респавне.
local espObjects = {}

local function RemoveESP(player)
    if espObjects[player] then
        for _, obj in pairs(espObjects[player]) do
            if obj and obj.Parent then
                obj:Destroy()
            end
        end
        espObjects[player] = nil
    end
end

local function CreateESP(player)
    RemoveESP(player)
    if not _G.ESP then return end
    local character = player.Character
    if not character then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(4, 6, 4)
    box.Adornee = root
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Transparency = 0.5
    box.Color3 = (player.Team == LocalPlayer.Team) and _G.ESPFriendlyColor or _G.ESPEnemyColor
    box.Thickness = _G.ESPBoxThickness
    box.Parent = root

    espObjects[player] = {box}
end

RunService.Heartbeat:Connect(function()
    if not _G.ESP then
        for player, _ in pairs(espObjects) do
            RemoveESP(player)
        end
        return
    end
    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            CreateESP(player)
        else
            RemoveESP(player)
        end
    end
end)

-- ========== STEALTH MODE: ДОПОЛНИТЕЛЬНЫЕ МЕРЫ ==========
-- При включении Stealth Mode отключаем ESP-обновление на кадрах,
-- где античит может сканировать (эмуляция "тишины").
local stealthCounter = 0
RunService.Heartbeat:Connect(function()
    if _G.StealthMode then
        stealthCounter = stealthCounter + 1
        -- Каждые 60 кадров делаем паузу в обновлении ESP на 0.5 сек
        if stealthCounter % 60 == 0 then
            task.wait(0.5)
        end
    end
end)

-- ========== ИНИЦИАЛИЗАЦИЯ ==========
setupSilentAimHook()

Rayfield:Notify({
    Title = "AimHub Stealth загружен",
    Content = "Используйте Silent Aim для обхода перехвата камеры. Stealth Mode — для дополнительной скрытности.",
    Duration = 5
})

print("AimHub Stealth Edition loaded.")
