--[[
    AimHub | Stealth Edition v3 (Aim Center + Universal ESP Fix)
    Project: AimHub / File: aimhub.lua
]]

local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

-- ========== НАСТРОЙКИ ==========
_G.Aimbot = true
_G.SilentAim = false
_G.StealthMode = false
_G.ESP = true
_G.FOV = 120
_G.Smoothness = 0.25
_G.AimPart = "Head"
_G.ShowFOV = true
_G.ESPBoxThickness = 1
_G.ESPEnemyColor = Color3.new(1, 0, 0)
_G.ESPFriendlyColor = Color3.new(0, 1, 0)
_G.Noclip = false
_G.WalkSpeed = 16
_G.JumpPower = 50

-- ========== ЗАЩИТА ==========
local OldNamecall
OldNamecall = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "FindFirstChild" or method == "FindFirstChildWhichIsA" then
        if not checkcaller() then
            local args = {...}
            local name = args[1]
            if name == "AimHub_UI" or name == "Rayfield" then
                return nil
            end
        end
    end
    return OldNamecall(self, ...)
end)

local function protectGUI(gui)
    if syn and syn.protect_gui then
        syn.protect_gui(gui)
    elseif gethui then
        gui.Parent = gethui()
    end
end

-- ========== ОКНО ==========
local Window = Rayfield:CreateWindow({
    Name = "AimHub | Stealth Edition v3",
    LoadingTitle = "Loading AimHub...",
    LoadingSubtitle = "project: AimHub / file: aimhub.lua",
    ConfigurationSaving = { Enabled = true, FolderName = "AimHub", FileName = "aimhub_config" },
    KeySystem = false
})

pcall(function()
    local g = game:GetService("CoreGui"):FindFirstChild("Rayfield")
    if g then protectGUI(g) end
end)

-- ========== ВКЛАДКИ ==========
local CombatTab = Window:CreateTab("Combat", 4483362458)

CombatTab:CreateToggle({
    Name = "Aimbot",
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
    Name = "FOV Radius",
    Range = {30, 600}, Increment = 10, CurrentValue = 120, Suffix = "px",
    Flag = "FOVSlider",
    Callback = function(v) _G.FOV = v end
})

CombatTab:CreateSlider({
    Name = "Smoothness",
    Range = {0.05, 0.5}, Increment = 0.05, CurrentValue = 0.25,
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
    CurrentValue = true,
    Flag = "ShowFOVToggle",
    Callback = function(v) _G.ShowFOV = v end
})

local ESPTab = Window:CreateTab("ESP Settings", 4483362458)

ESPTab:CreateToggle({
    Name = "Player ESP",
    CurrentValue = true,
    Flag = "ESPToggle",
    Callback = function(v) _G.ESP = v end
})

ESPTab:CreateSlider({
    Name = "Box Thickness",
    Range = {1, 5}, Increment = 1, CurrentValue = 1,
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

local StealthTab = Window:CreateTab("Stealth & Misc", 4483362458)

StealthTab:CreateSection("Anti-Detection")
StealthTab:CreateToggle({
    Name = "Stealth Mode",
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
    Range = {16, 500}, Increment = 1, CurrentValue = 16, Suffix = "Speed",
    Flag = "SpeedSlider",
    Callback = function(v) _G.WalkSpeed = v end
})
StealthTab:CreateSlider({
    Name = "JumpPower",
    Range = {50, 500}, Increment = 1, CurrentValue = 50, Suffix = "Power",
    Flag = "JumpSlider",
    Callback = function(v) _G.JumpPower = v end
})

-- ========== СЕРВИСЫ ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ========== ФУНКЦИЯ ЦЕНТРА ЭКРАНА (ИСПРАВЛЕНИЕ АИМА) ==========
local function GetScreenCenter()
    -- Всегда возвращает точный центр экрана, игнорируя позицию мыши
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end

-- Принудительно блокируем курсор в центре при загрузке (для FPS-игр)
pcall(function()
    UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
end)

-- ========== FOV CIRCLE ==========
local fovCircle = nil
if Drawing and Drawing.new then
    local ok, circle = pcall(function() return Drawing.new("Circle") end)
    if ok and circle then
        fovCircle = circle
        fovCircle.Visible = true
        fovCircle.Thickness = 2
        fovCircle.Radius = _G.FOV
        fovCircle.Transparency = 1
        fovCircle.Color = Color3.fromRGB(200, 200, 255)
        fovCircle.Filled = false
        fovCircle.NumSides = 64
    end
end

local fovGui, fovFrame
if not fovCircle then
    fovGui = Instance.new("ScreenGui")
    fovGui.Name = "AimHubFOV"
    fovGui.ResetOnSpawn = false
    if gethui then fovGui.Parent = gethui() else fovGui.Parent = game:GetService("CoreGui") end

    fovFrame = Instance.new("ImageLabel")
    fovFrame.BackgroundTransparency = 1
    fovFrame.Image = "rbxassetid://3570695787"
    fovFrame.ImageColor3 = Color3.fromRGB(200, 200, 255)
    fovFrame.ImageTransparency = 0
    fovFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    fovFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
    fovFrame.Size = UDim2.new(0, _G.FOV * 2, 0, _G.FOV * 2)
    fovFrame.Parent = fovGui
end

RunService.RenderStepped:Connect(function()
    if fovCircle then
        fovCircle.Visible = _G.ShowFOV
        fovCircle.Radius = _G.FOV
        fovCircle.Position = GetScreenCenter()
    elseif fovFrame then
        fovFrame.Visible = _G.ShowFOV
        fovFrame.Size = UDim2.new(0, _G.FOV * 2, 0, _G.FOV * 2)
    end
end)

-- ========== ПОИСК ЦЕЛИ (ИСПРАВЛЕНО НА ЦЕНТР ЭКРАНА) ==========
local cachedTarget = nil
local lastTargetSearch = 0

local function GetClosestPlayer()
    local now = tick()
    if now - lastTargetSearch < 0.05 then return cachedTarget end
    lastTargetSearch = now

    local closestPlayer, shortestDistance = nil, math.huge
    local center = GetScreenCenter() -- Используем точный центр

    for _, player in pairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local part = player.Character:FindFirstChild(_G.AimPart)
            if part and part:IsA("BasePart") then
                local pos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local distance = (Vector2.new(pos.X, pos.Y) - center).Magnitude
                    if distance < shortestDistance and distance <= _G.FOV then
                        closestPlayer, shortestDistance = player, distance
                    end
                end
            end
        end
    end
    cachedTarget = closestPlayer
    return closestPlayer
end

-- ========== AIMBOT ==========
RunService.RenderStepped:Connect(function()
    if not _G.Aimbot or _G.SilentAim then return end

    local target = GetClosestPlayer()
    if not target or not target.Character then return end
    local aimPart = target.Character:FindFirstChild(_G.AimPart)
    if not aimPart or not aimPart:IsA("BasePart") then return end

    local currentCFrame = Camera.CFrame
    local newCFrame = CFrame.new(currentCFrame.Position, aimPart.Position)
    local smooth = _G.StealthMode and math.clamp(_G.Smoothness * 1.5, 0.05, 0.5) or _G.Smoothness
    Camera.CFrame = currentCFrame:Lerp(newCFrame, 1 - smooth)
end)

-- ========== SILENT AIM ==========
local function setupSilentAimHook()
    local oldNC
    oldNC = hookmetamethod(game, "__namecall", function(self, ...)
        local method = getnamecallmethod()
        if method == "FireServer" and _G.SilentAim and not checkcaller() then
            if self:IsA("RemoteEvent") then
                local args = {...}
                local target = GetClosestPlayer()
                if target and target.Character then
                    local aimPart = target.Character:FindFirstChild(_G.AimPart)
                    if aimPart and aimPart:IsA("BasePart") then
                        for i, arg in ipairs(args) do
                            if typeof(arg) == "Vector3" then
                                args[i] = (aimPart.Position - Camera.CFrame.Position).Unit * arg.Magnitude
                            end
                        end
                        return oldNC(self, unpack(args))
                    end
                end
            end
        end
        return oldNC(self, ...)
    end)
end

-- ========== NOCLIP / SPEED / JUMP ==========
RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then
                part.CanCollide = false
            end
        end
    end
end)

local lastStatUpdate = 0
RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - lastStatUpdate < 0.1 then return end
    lastStatUpdate = now

    if LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            if hum.WalkSpeed ~= _G.WalkSpeed then hum.WalkSpeed = _G.WalkSpeed end
            if hum.JumpPower ~= _G.JumpPower then
                hum.UseJumpPower = true
                hum.JumpPower = _G.JumpPower
            end
        end
    end
end)

-- ========== ESP (УНИВЕРСАЛЬНАЯ ВЕРСИЯ ДЛЯ R6/R15) ==========
local espBoxes = {}

local function GetESPPart(character)
    -- Возвращает наиболее подходящую часть для привязки ESP
    local hrp = character:FindFirstChild("HumanoidRootPart")
    if hrp and hrp:IsA("BasePart") then return hrp end

    local lowerTorso = character:FindFirstChild("LowerTorso")
    if lowerTorso and lowerTorso:IsA("BasePart") then return lowerTorso end

    local upperTorso = character:FindFirstChild("UpperTorso")
    if upperTorso and upperTorso:IsA("BasePart") then return upperTorso end

    -- Если ничего не найдено, пробуем голову
    local head = character:FindFirstChild("Head")
    if head and head:IsA("BasePart") then return head end

    return nil
end

local function RemoveESP(player)
    if espBoxes[player] then
        if espBoxes[player].Parent then
            espBoxes[player]:Destroy()
        end
        espBoxes[player] = nil
    end
end

local function CreateESPBox(player, character)
    RemoveESP(player)
    if not _G.ESP then return end

    local part = GetESPPart(character)
    if not part then return end -- Не создаём бокс, если нет подходящей части

    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(4, 6, 4) -- Можно адаптировать под размер части
    box.Adornee = part
    box.AlwaysOnTop = true -- Обязательно для видимости сквозь стены
    box.ZIndex = 5 -- Положительное значение, чтобы избежать багов отображения
    box.Transparency = 0.5
    box.Color3 = (player.Team and player.Team == LocalPlayer.Team) and _G.ESPFriendlyColor or _G.ESPEnemyColor
    box.Thickness = _G.ESPBoxThickness
    box.Parent = part
    espBoxes[player] = box
end

local function SetupPlayerESP(player)
    if player == LocalPlayer then return end

    player.CharacterAdded:Connect(function(char)
        task.wait(0.2) -- Небольшая задержка, чтобы персонаж полностью загрузился
        CreateESPBox(player, char)
    end)

    if player.Character then
        CreateESPBox(player, player.Character)
    end
end

for _, player in pairs(Players:GetPlayers()) do
    SetupPlayerESP(player)
end

Players.PlayerAdded:Connect(SetupPlayerESP)
Players.PlayerRemoving:Connect(function(player)
    RemoveESP(player)
end)

-- Обновление настроек ESP (цвет, толщина) без пересоздания
local lastESPUpdate = 0
RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - lastESPUpdate < 0.25 then return end
    lastESPUpdate = now

    if not _G.ESP then
        for _, player in pairs(Players:GetPlayers()) do RemoveESP(player) end
        return
    end
    for player, box in pairs(espBoxes) do
        if box and box.Parent then
            box.Thickness = _G.ESPBoxThickness
            box.Color3 = (player.Team and player.Team == LocalPlayer.Team) and _G.ESPFriendlyColor or _G.ESPEnemyColor
        end
    end
end)

-- ========== СТАРТ ==========
setupSilentAimHook()

Rayfield:Notify({
    Title = "AimHub v3 загружен",
    Content = "Аим выровнен по центру. ESP теперь универсальный (R6/R15).",
    Duration = 5
})

print("AimHub v3 loaded. Aim centered, ESP universal.")
