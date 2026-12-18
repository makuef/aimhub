--[[
    AimHub | Complete Custom Edition v9
    Project: AimHub / File: aimhub.lua
    Fix: slider smooth 1:1 drag (Delta-based), mouse unlock during drag
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local Lighting = game:GetService("Lighting")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ========== SETTINGS ==========
_G.Aimbot = true
_G.SilentAim = false
_G.StealthMode = false
_G.ESP = true
_G.FOV = 120
_G.Smoothness = 0.25
_G.AimPart = "Head"
_G.ShowFOV = true
_G.FOVColor = Color3.fromRGB(200, 200, 255)
_G.FOVThickness = 2
_G.FOVOffsetX = 0
_G.FOVOffsetY = 0
_G.FOVDragEnabled = false
_G.ESPBoxThickness = 1
_G.ESPEnemyColor = Color3.new(1, 0, 0)
_G.ESPFriendlyColor = Color3.new(0, 1, 0)
_G.Noclip = false
_G.WalkSpeed = 16
_G.JumpPower = 50
_G.SkeletonTracers = false
_G.SkeletonColor = Color3.fromRGB(80, 220, 120)
_G.BulletTracers = false
_G.BulletTracerColor = Color3.fromRGB(255, 255, 0)
_G.AntiFlash = false
_G.MenuScale = 1.0
_G.MenuTransparency = 0
_G.InfJump = false
_G.Fly = false
_G.Fullbright = false
_G.NoFog = false
_G.CamFOV = 70
_G.FPS = false
_G.Watermark = false

-- ========== LANGUAGE ==========
local LANG = "RU"
local T = {
    RU = {
        ["Combat"]="Бой", ["ESP"]="ESP", ["Stealth"]="Скрытность",
        ["Visuals"]="Визуал", ["Extra"]="Дополнительно", ["Settings"]="Настройки",
        ["Aimbot"]="Аимбот", ["Silent Aim (Remote Hook)"]="Тихий аим (хук ремоута)",
        ["Smoothness"]="Плавность", ["Aim Part"]="Точка прицела",
        ["FOV Circle"]="FOV круг", ["Show FOV Circle"]="Показать FOV круг",
        ["FOV Radius"]="Радиус FOV", ["FOV Color"]="Цвет FOV",
        ["FOV Thickness"]="Толщина FOV",
        ["Enable FOV Drag (unlock mouse)"]="Тянуть FOV (разблок. мышь)",
        ["FOV Offset X"]="Смещение FOV X", ["FOV Offset Y"]="Смещение FOV Y",
        ["Reset FOV Position"]="Сброс FOV в центр",
        ["Player ESP"]="ESP игроков", ["Box Thickness"]="Толщина боксов",
        ["Enemy Color"]="Цвет врагов", ["Friendly Color"]="Цвет союзников",
        ["Anti-Detection"]="Анти-детект", ["Stealth Mode"]="Режим скрытности",
        ["Movement"]="Движение", ["Noclip"]="Noclip",
        ["WalkSpeed"]="Скорость", ["JumpPower"]="Прыжок",
        ["Skeleton Tracers"]="Скелеты", ["Skeleton Color"]="Цвет скелетов",
        ["Bullet Tracers"]="Трейсеры пуль", ["Bullet Color"]="Цвет пуль",
        ["Anti-Flash"]="Анти-флеш", ["Anti-Flash (Blind)"]="Анти-флеш (слепота)",
        ["Language"]="Язык", ["Menu Scale"]="Масштаб меню",
        ["Menu Transparency"]="Прозрачность меню",
        ["FOV Position"]="Позиция FOV", ["Save Config"]="Сохранить конфиг",
        ["Load Config"]="Загрузить конфиг", ["Interface"]="Интерфейс",
        ["Config"]="Конфиг",
        ["Player Movement"]="Передвижение",
        ["Infinite Jump"]="Бесконечный прыжок",
        ["Fly (Space up, L-Ctrl down)"]="Полёт (Space вверх, Л-Ctrl вниз)",
        ["World Visuals"]="Визуал мира",
        ["Fullbright"]="Яркий свет",
        ["No Fog"]="Без тумана",
        ["Camera FOV"]="FOV камеры",
        ["HUD"]="Экранные элементы",
        ["FPS Counter"]="Счётчик FPS",
        ["Watermark"]="Водяной знак",
        ["Server"]="Сервер",
        ["Rejoin Server"]="Перезайти на сервер",
        ["Teleport to Enemy"]="Телепорт к врагу",
    },
    EN = {},
}
local function L(key)
    if LANG == "EN" then return key end
    return (T[LANG] and T[LANG][key]) or key
end

-- ========== THEME ==========
local THEME = {
    bg = Color3.fromRGB(18, 18, 26),
    bg2 = Color3.fromRGB(24, 24, 34),
    header = Color3.fromRGB(30, 30, 44),
    border = Color3.fromRGB(55, 55, 80),
    accent = Color3.fromRGB(124, 58, 237),
    accent2 = Color3.fromRGB(168, 85, 247),
    text = Color3.fromRGB(230, 230, 240),
    subtext = Color3.fromRGB(150, 150, 170),
    item = Color3.fromRGB(35, 35, 50),
    toggleOff = Color3.fromRGB(50, 50, 70),
    toggleOn = Color3.fromRGB(124, 58, 237),
    danger = Color3.fromRGB(200, 60, 60),
}

-- ========== I18N ==========
local i18nFuncs = {}
local function registerI18n(fn) table.insert(i18nFuncs, fn); pcall(fn) end
local function applyLanguageAll() for _, fn in ipairs(i18nFuncs) do pcall(fn) end end

-- ========== UI ==========
local UI = {}
local activeDropdown = nil
local windowScaleHolder = nil
local bgTransparencyStore = {}
local originalMouseBehavior = Enum.MouseBehavior.LockCenter

function UI:createWindow(title)
    local gui = Instance.new("ScreenGui")
    gui.Name = "AimHub_Custom"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if gethui then gui.Parent = gethui() else gui.Parent = CoreGui end
    self.gui = gui

    local main = Instance.new("Frame")
    main.Size = UDim2.fromOffset(560, 440)
    main.Position = UDim2.new(0.5, -280, 0.5, -220)
    main.BackgroundColor3 = THEME.bg
    main.BorderSizePixel = 0
    main.Active = true
    main.Draggable = true
    main.Parent = gui
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 12); corner.Parent = main
    local stroke = Instance.new("UIStroke"); stroke.Color = THEME.border; stroke.Thickness = 1; stroke.Parent = main

    local uiScale = Instance.new("UIScale")
    uiScale.Scale = _G.MenuScale
    uiScale.Parent = main
    windowScaleHolder = uiScale

    local header = Instance.new("Frame")
    header.Size = UDim2.new(1, 0, 0, 40)
    header.BackgroundColor3 = THEME.header
    header.BorderSizePixel = 0
    header.Parent = main
    local hc = Instance.new("UICorner"); hc.CornerRadius = UDim.new(0, 12); hc.Parent = header
    local hfix = Instance.new("Frame"); hfix.Size = UDim2.new(1, 0, 0, 12); hfix.Position = UDim2.new(0, 0, 1, -12); hfix.BackgroundColor3 = THEME.header; hfix.BorderSizePixel = 0; hfix.Parent = header

    local titleLabel = Instance.new("TextLabel")
    titleLabel.Size = UDim2.new(1, -100, 1, 0)
    titleLabel.Position = UDim2.new(0, 14, 0, 0)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Text = title
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 15
    titleLabel.TextColor3 = THEME.text
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.Parent = header

    local minBtn = Instance.new("TextButton")
    minBtn.Size = UDim2.fromOffset(28, 28)
    minBtn.Position = UDim2.new(1, -70, 0, 6)
    minBtn.BackgroundColor3 = THEME.bg2
    minBtn.Text = "–"
    minBtn.Font = Enum.Font.GothamBold
    minBtn.TextSize = 16
    minBtn.TextColor3 = THEME.text
    minBtn.BorderSizePixel = 0
    minBtn.Parent = header
    local mc = Instance.new("UICorner"); mc.CornerRadius = UDim.new(0, 6); mc.Parent = minBtn

    local closeBtn = Instance.new("TextButton")
    closeBtn.Size = UDim2.fromOffset(28, 28)
    closeBtn.Position = UDim2.new(1, -38, 0, 6)
    closeBtn.BackgroundColor3 = THEME.danger
    closeBtn.Text = "×"
    closeBtn.Font = Enum.Font.GothamBold
    closeBtn.TextSize = 16
    closeBtn.TextColor3 = THEME.text
    closeBtn.BorderSizePixel = 0
    closeBtn.Parent = header
    local cc = Instance.new("UICorner"); cc.CornerRadius = UDim.new(0, 6); cc.Parent = closeBtn

    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -40)
    body.Position = UDim2.new(0, 0, 0, 40)
    body.BackgroundTransparency = 1
    body.Parent = main

    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 130, 1, 0)
    sidebar.BackgroundColor3 = THEME.bg2
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 12); sbc.Parent = sidebar
    local sbfix = Instance.new("Frame"); sbfix.Size = UDim2.new(0, 12, 1, 0); sbfix.Position = UDim2.new(1, -12, 0, 0); sbfix.BackgroundColor3 = THEME.bg2; sbfix.BorderSizePixel = 0; sbfix.Parent = sidebar
    local sbfix2 = Instance.new("Frame"); sbfix2.Size = UDim2.new(1, 0, 0, 12); sbfix2.Position = UDim2.new(0, 0, 1, -12); sbfix2.BackgroundColor3 = THEME.bg2; sbfix2.BorderSizePixel = 0; sbfix2.Parent = sidebar

    local tabList = Instance.new("Frame")
    tabList.Size = UDim2.new(1, -10, 1, -16)
    tabList.Position = UDim2.new(0, 5, 0, 8)
    tabList.BackgroundTransparency = 1
    tabList.Parent = sidebar
    local tabLayout = Instance.new("UIListLayout"); tabLayout.Padding = UDim.new(0, 4); tabLayout.SortOrder = Enum.SortOrder.LayoutOrder; tabLayout.Parent = tabList

    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -130, 1, 0)
    content.Position = UDim2.new(0, 130, 0, 0)
    content.BackgroundTransparency = 1
    content.Parent = body

    local resizeHandle = Instance.new("TextButton")
    resizeHandle.Size = UDim2.fromOffset(20, 20)
    resizeHandle.Position = UDim2.new(1, -22, 1, -22)
    resizeHandle.BackgroundColor3 = THEME.accent
    resizeHandle.Text = ""
    resizeHandle.BorderSizePixel = 0
    resizeHandle.AutoButtonColor = false
    resizeHandle.Parent = main
    local rhc = Instance.new("UICorner"); rhc.CornerRadius = UDim.new(0, 5); rhc.Parent = resizeHandle

    local reopenBar = Instance.new("TextButton")
    reopenBar.Size = UDim2.fromOffset(140, 32)
    reopenBar.Position = UDim2.new(0.5, -70, 0, 6)
    reopenBar.BackgroundColor3 = THEME.accent
    reopenBar.Text = "AimHub"
    reopenBar.Font = Enum.Font.GothamBold
    reopenBar.TextSize = 15
    reopenBar.TextColor3 = THEME.text
    reopenBar.BorderSizePixel = 0
    reopenBar.Visible = false
    reopenBar.Parent = gui
    local rbc = Instance.new("UICorner"); rbc.CornerRadius = UDim.new(0, 8); rbc.Parent = reopenBar
    local rbs = Instance.new("UIStroke"); rbs.Color = THEME.accent2; rbs.Thickness = 1; rbs.Parent = reopenBar

    local window = {gui=gui, main=main, body=body, header=header, sidebar=sidebar, tabs={}, tabButtons={}, currentTab=nil, uiScale=uiScale, resizeHandle=resizeHandle, reopenBar=reopenBar}

    local minimized = false
    local savedHeight = 440
    minBtn.MouseButton1Click:Connect(function()
        minimized = not minimized
        body.Visible = not minimized
        if minimized then
            savedHeight = main.Size.Y.Offset
            main.Size = UDim2.fromOffset(main.Size.X.Offset, 40)
            resizeHandle.Visible = false
        else
            main.Size = UDim2.fromOffset(main.Size.X.Offset, savedHeight)
            resizeHandle.Visible = true
        end
        minBtn.Text = minimized and "+" or "–"
    end)

    closeBtn.MouseButton1Click:Connect(function()
        main.Visible = false
        reopenBar.Visible = true
    end)

    reopenBar.MouseButton1Click:Connect(function()
        main.Visible = true
        reopenBar.Visible = false
    end)

    local resizing = false
    local MIN_W, MIN_H = 400, 320
    resizeHandle.MouseButton1Down:Connect(function() resizing = true end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then resizing = false end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if resizing and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Delta
            local s = uiScale.Scale
            local newW = math.max(MIN_W, main.Size.X.Offset + delta.X / s)
            local newH = math.max(MIN_H, main.Size.Y.Offset + delta.Y / s)
            main.Size = UDim2.fromOffset(newW, newH)
            if not minimized then savedHeight = newH end
        end
    end)

    function window:createTab(name)
        local page = Instance.new("ScrollingFrame")
        page.Size = UDim2.new(1, -20, 1, -20)
        page.Position = UDim2.new(0, 10, 0, 10)
        page.BackgroundTransparency = 1
        page.BorderSizePixel = 0
        page.ScrollBarThickness = 4
        page.ScrollBarImageColor3 = THEME.accent
        page.CanvasSize = UDim2.new(0, 0, 0, 0)
        page.AutomaticCanvasSize = Enum.AutomaticSize.Y
        page.Visible = false
        page.Parent = content
        local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 6); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = page

        local btn = Instance.new("TextButton")
        btn.Size = UDim2.new(1, 0, 0, 30)
        btn.BackgroundColor3 = THEME.item
        btn.Text = L(name)
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 12
        btn.TextColor3 = THEME.text
        btn.BorderSizePixel = 0
        btn.Parent = tabList
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = btn

        self.tabs[name] = page
        self.tabButtons[name] = btn
        registerI18n(function() btn.Text = L(name) end)

        btn.MouseButton1Click:Connect(function()
            for n, p in pairs(self.tabs) do p.Visible = (n == name) end
            for n, b in pairs(self.tabButtons) do
                b.BackgroundColor3 = (n == name) and THEME.accent or THEME.item
            end
        end)

        if not self.currentTab then
            self.currentTab = name
            page.Visible = true
            btn.BackgroundColor3 = THEME.accent
        end
        return page
    end

    return window
end

function UI.section(parent, label)
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 22); frame.BackgroundTransparency = 1; frame.Parent = parent
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.Position = UDim2.new(0, 4, 0, 0); lbl.BackgroundTransparency = 1
    lbl.Text = L(label):upper(); lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.TextColor3 = THEME.accent2; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = frame
    registerI18n(function() lbl.Text = L(label):upper() end)
    return frame
end

function UI.toggle(parent, label, initial, callback)
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 30); frame.BackgroundColor3 = THEME.item; frame.BorderSizePixel = 0; frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -70, 1, 0); lbl.Position = UDim2.new(0, 12, 0, 0); lbl.BackgroundTransparency = 1
    lbl.Text = L(label); lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = frame
    registerI18n(function() lbl.Text = L(label) end)
    local sw = Instance.new("Frame"); sw.Size = UDim2.fromOffset(40, 20); sw.Position = UDim2.new(1, -52, 0.5, -10); sw.BackgroundColor3 = initial and THEME.toggleOn or THEME.toggleOff; sw.BorderSizePixel = 0; sw.Parent = frame
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(1, 0); swc.Parent = sw
    local knob = Instance.new("Frame"); knob.Size = UDim2.fromOffset(16, 16); knob.Position = UDim2.new(0, initial and 22 or 2, 0.5, -8); knob.BackgroundColor3 = Color3.new(1, 1, 1); knob.BorderSizePixel = 0; knob.Parent = sw
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob
    local state = initial
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = frame
    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and THEME.toggleOn or THEME.toggleOff
        knob.Position = UDim2.new(0, state and 22 or 2, 0.5, -8)
        callback(state)
    end)
    return frame
end

-- ===== НОВЫЙ ПЛАВНЫЙ СЛАЙДЕР (v9) =====
function UI.slider(parent, label, min, max, initial, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 50)
    frame.BackgroundColor3 = THEME.item
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame

    local state = {
        value = initial,
        ratio = (initial - min) / (max - min),
        dragging = false,
    }

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = L(label) .. " : " .. tostring(initial)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 12
    lbl.TextColor3 = THEME.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    registerI18n(function() lbl.Text = L(label) .. " : " .. tostring(state.value) end)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 32)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 58)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new(state.ratio, 0, 1, 0)
    fill.BackgroundColor3 = THEME.accent
    fill.BorderSizePixel = 0
    fill.ZIndex = 1
    fill.Parent = bar
    local flc = Instance.new("UICorner"); flc.CornerRadius = UDim.new(1, 0); flc.Parent = fill

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(14, 14)
    knob.Position = UDim2.new(state.ratio, -7, 0.5, -7)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.ZIndex = 2
    knob.Parent = bar
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Active = true
    btn.ZIndex = 3
    btn.Parent = frame

    local function applyRatio(ratio)
        ratio = math.clamp(ratio, 0, 1)
        state.ratio = ratio
        local raw = min + (max - min) * ratio
        local value
        if (max - min) <= 10 then
            value = math.floor(raw * 100 + 0.5) / 100
        else
            value = math.floor(raw + 0.5)
        end
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        knob.Position = UDim2.new(ratio, -7, 0.5, -7)
        if value ~= state.value then
            state.value = value
            lbl.Text = L(label) .. " : " .. tostring(value)
            callback(value)
        end
    end

    btn.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            state.dragging = true
            -- Разблокировка мыши на время драга, чтобы Delta.X шёл без пропусков
            pcall(function()
                originalMouseBehavior = UserInputService.MouseBehavior
                UserInputService.MouseBehavior = Enum.MouseBehavior.Default
                UserInputService.MouseIconEnabled = true
            end)
            local w = bar.AbsoluteSize.X
            if w > 0 then
                local r = (input.Position.X - bar.AbsolutePosition.X) / w
                applyRatio(r)
            end
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not state.dragging then return end
        local w = bar.AbsoluteSize.X
        if w <= 0 then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement then
            local dx = input.Delta.X
            if dx ~= 0 then
                applyRatio(state.ratio + dx / w)
            end
        elseif input.UserInputType == Enum.UserInputType.Touch then
            local r = (input.Position.X - bar.AbsolutePosition.X) / w
            applyRatio(r)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            if state.dragging then
                state.dragging = false
                pcall(function()
                    if not _G.FOVDragEnabled then
                        UserInputService.MouseBehavior = originalMouseBehavior
                    end
                end)
            end
        end
    end)

    return frame
end

function UI.button(parent, label, callback)
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 0, 30); btn.BackgroundColor3 = THEME.accent
    btn.Text = L(label); btn.Font = Enum.Font.GothamMedium; btn.TextSize = 12; btn.TextColor3 = THEME.text; btn.BorderSizePixel = 0; btn.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = btn
    registerI18n(function() btn.Text = L(label) end)
    btn.MouseButton1Click:Connect(callback)
    return btn
end

function UI.dropdown(parent, label, options, initial, callback)
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 30); frame.BackgroundColor3 = THEME.item; frame.BorderSizePixel = 0; frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -100, 1, 0); lbl.Position = UDim2.new(0, 12, 0, 0); lbl.BackgroundTransparency = 1
    lbl.Text = L(label); lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = frame
    registerI18n(function() lbl.Text = L(label) end)
    local valLbl = Instance.new("TextLabel"); valLbl.Size = UDim2.new(0, 80, 1, 0); valLbl.Position = UDim2.new(1, -90, 0, 0); valLbl.BackgroundTransparency = 1
    valLbl.Text = initial .. " ▾"; valLbl.Font = Enum.Font.GothamMedium; valLbl.TextSize = 12; valLbl.TextColor3 = THEME.accent2; valLbl.TextXAlignment = Enum.TextXAlignment.Right; valLbl.Parent = frame
    local btn = Instance.new("TextButton"); btn.Size = UDim2.new(1, 0, 1, 0); btn.BackgroundTransparency = 1; btn.Text = ""; btn.Parent = frame
    btn.MouseButton1Click:Connect(function()
        if activeDropdown then pcall(function() activeDropdown.gui:Destroy() end); activeDropdown = nil; return end
        local listGui = Instance.new("ScreenGui"); listGui.DisplayOrder = 999
        if gethui then listGui.Parent = gethui() else listGui.Parent = CoreGui end
        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.fromOffset(frame.AbsoluteSize.X, #options * 26 + 8)
        listFrame.Position = UDim2.fromOffset(frame.AbsolutePosition.X, frame.AbsolutePosition.Y + frame.AbsoluteSize.Y + 2)
        listFrame.BackgroundColor3 = THEME.bg2; listFrame.BorderSizePixel = 0; listFrame.Parent = listGui
        local lfc = Instance.new("UICorner"); lfc.CornerRadius = UDim.new(0, 6); lfc.Parent = listFrame
        local lstroke = Instance.new("UIStroke"); lstroke.Color = THEME.border; lstroke.Parent = listFrame
        local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 2); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = listFrame
        for _, opt in ipairs(options) do
            local ob = Instance.new("TextButton"); ob.Size = UDim2.new(1, -8, 0, 24); ob.BackgroundColor3 = THEME.item
            ob.Text = opt; ob.Font = Enum.Font.Gotham; ob.TextSize = 12; ob.TextColor3 = THEME.text; ob.BorderSizePixel = 0; ob.Parent = listFrame
            local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 4); obc.Parent = ob
            ob.MouseButton1Click:Connect(function()
                valLbl.Text = opt .. " ▾"; callback(opt); listGui:Destroy(); activeDropdown = nil
            end)
        end
        activeDropdown = {gui = listGui}
    end)
    return frame
end

function UI.colorpicker(parent, label, initial, callback)
    local frame = Instance.new("Frame"); frame.Size = UDim2.new(1, 0, 0, 58); frame.BackgroundColor3 = THEME.item; frame.BorderSizePixel = 0; frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame
    local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, -60, 0, 20); lbl.Position = UDim2.new(0, 12, 0, 4); lbl.BackgroundTransparency = 1
    lbl.Text = L(label); lbl.Font = Enum.Font.Gotham; lbl.TextSize = 12; lbl.TextColor3 = THEME.text; lbl.TextXAlignment = Enum.TextXAlignment.Left; lbl.Parent = frame
    registerI18n(function() lbl.Text = L(label) end)
    local preview = Instance.new("Frame"); preview.Size = UDim2.fromOffset(44, 20); preview.Position = UDim2.new(1, -56, 0, 4); preview.BackgroundColor3 = initial; preview.BorderSizePixel = 0; preview.Parent = frame
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 4); pc.Parent = preview
    local presets = {Color3.fromRGB(255,0,0), Color3.fromRGB(0,255,0), Color3.fromRGB(0,128,255), Color3.fromRGB(255,255,0), Color3.fromRGB(255,0,255), Color3.fromRGB(255,255,255), Color3.fromRGB(200,200,255), Color3.fromRGB(80,220,120)}
    for i, c in ipairs(presets) do
        local p = Instance.new("TextButton"); p.Size = UDim2.fromOffset(20, 20); p.Position = UDim2.new(0, 12 + (i - 1) * 24, 0, 30); p.BackgroundColor3 = c; p.Text = ""; p.BorderSizePixel = 0; p.Parent = frame
        local ppc = Instance.new("UICorner"); ppc.CornerRadius = UDim.new(0, 4); ppc.Parent = p
        p.MouseButton1Click:Connect(function() preview.BackgroundColor3 = c; callback(c) end)
    end
    return frame
end

-- ========== WINDOW ==========
local window = UI:createWindow("AimHub")

-- ========== COMBAT ==========
local combatTab = window:createTab("Combat")
UI.section(combatTab, "Aimbot")
UI.toggle(combatTab, "Aimbot", true, function(v) _G.Aimbot = v end)
UI.toggle(combatTab, "Silent Aim (Remote Hook)", false, function(v) _G.SilentAim = v end)
UI.slider(combatTab, "Smoothness", 0.05, 0.5, 0.25, function(v) _G.Smoothness = v end)
UI.dropdown(combatTab, "Aim Part", {"Head", "HumanoidRootPart", "Torso"}, "Head", function(v) _G.AimPart = v end)
UI.section(combatTab, "FOV Circle")
UI.toggle(combatTab, "Show FOV Circle", true, function(v) _G.ShowFOV = v end)
UI.slider(combatTab, "FOV Radius", 30, 600, 120, function(v) _G.FOV = v end)
UI.colorpicker(combatTab, "FOV Color", Color3.fromRGB(200, 200, 255), function(c) _G.FOVColor = c end)
UI.slider(combatTab, "FOV Thickness", 1, 6, 2, function(v) _G.FOVThickness = v end)
UI.toggle(combatTab, "Enable FOV Drag (unlock mouse)", false, function(v)
    _G.FOVDragEnabled = v
    if v then
        pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.Default; UserInputService.MouseIconEnabled = true end)
    else
        pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)
    end
end)

-- ========== ESP ==========
local espTab = window:createTab("ESP")
UI.section(espTab, "Player ESP")
UI.toggle(espTab, "Player ESP", true, function(v) _G.ESP = v end)
UI.slider(espTab, "Box Thickness", 1, 5, 1, function(v) _G.ESPBoxThickness = v end)
UI.colorpicker(espTab, "Enemy Color", Color3.fromRGB(255, 0, 0), function(c) _G.ESPEnemyColor = c end)
UI.colorpicker(espTab, "Friendly Color", Color3.fromRGB(0, 255, 0), function(c) _G.ESPFriendlyColor = c end)

-- ========== STEALTH ==========
local stealthTab = window:createTab("Stealth")
UI.section(stealthTab, "Anti-Detection")
UI.toggle(stealthTab, "Stealth Mode", false, function(v) _G.StealthMode = v end)
UI.section(stealthTab, "Movement")
UI.toggle(stealthTab, "Noclip", false, function(v) _G.Noclip = v end)
UI.slider(stealthTab, "WalkSpeed", 16, 500, 16, function(v) _G.WalkSpeed = v end)
UI.slider(stealthTab, "JumpPower", 50, 500, 50, function(v) _G.JumpPower = v end)

-- ========== VISUALS ==========
local visTab = window:createTab("Visuals")
UI.section(visTab, "Skeleton Tracers")
UI.toggle(visTab, "Skeleton Tracers", false, function(v) _G.SkeletonTracers = v end)
UI.colorpicker(visTab, "Skeleton Color", Color3.fromRGB(80, 220, 120), function(c) _G.SkeletonColor = c end)
UI.section(visTab, "Bullet Tracers")
UI.toggle(visTab, "Bullet Tracers", false, function(v) _G.BulletTracers = v end)
UI.colorpicker(visTab, "Bullet Color", Color3.fromRGB(255, 255, 0), function(c) _G.BulletTracerColor = c end)
UI.section(visTab, "Anti-Flash")
UI.toggle(visTab, "Anti-Flash (Blind)", false, function(v) _G.AntiFlash = v end)

-- ========== EXTRA ==========
local extraTab = window:createTab("Extra")
UI.section(extraTab, "Player Movement")
UI.toggle(extraTab, "Infinite Jump", false, function(v) _G.InfJump = v end)
UI.toggle(extraTab, "Fly (Space up, L-Ctrl down)", false, function(v) _G.Fly = v; ToggleFly(v) end)
UI.section(extraTab, "World Visuals")
UI.toggle(extraTab, "Fullbright", false, function(v) _G.Fullbright = v; ToggleFullbright(v) end)
UI.toggle(extraTab, "No Fog", false, function(v) _G.NoFog = v; ToggleNoFog(v) end)
UI.slider(extraTab, "Camera FOV", 60, 120, 70, function(v) _G.CamFOV = v end)
UI.section(extraTab, "HUD")
UI.toggle(extraTab, "FPS Counter", false, function(v) _G.FPS = v; if _G.FPSGui then _G.FPSGui.Enabled = v end end)
UI.toggle(extraTab, "Watermark", false, function(v) _G.Watermark = v; if _G.WatermarkGui then _G.WatermarkGui.Enabled = v end end)
UI.section(extraTab, "Server")
UI.button(extraTab, "Rejoin Server", function()
    pcall(function() TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer) end)
end)
UI.button(extraTab, "Teleport to Enemy", function()
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local hrp = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            local thp = p.Character:FindFirstChild("HumanoidRootPart")
            if hrp and thp then hrp.CFrame = thp.CFrame + Vector3.new(0, 3, 0); break end
        end
    end
end)

-- ========== SETTINGS ==========
local settingsTab = window:createTab("Settings")
UI.section(settingsTab, "Language")
UI.dropdown(settingsTab, "Language", {"RU", "EN"}, "RU", function(v) LANG = v; applyLanguageAll() end)
UI.section(settingsTab, "Interface")
UI.slider(settingsTab, "Menu Scale", 0.6, 1.4, 1.0, function(v)
    _G.MenuScale = v
    if windowScaleHolder then windowScaleHolder.Scale = v end
end)
UI.slider(settingsTab, "Menu Transparency", 0, 0.9, 0, function(v)
    _G.MenuTransparency = v
    if not next(bgTransparencyStore) then
        for _, obj in ipairs(window.gui:GetDescendants()) do
            if obj:IsA("Frame") or obj:IsA("TextButton") or obj:IsA("ScrollingFrame") then
                bgTransparencyStore[obj] = obj.BackgroundTransparency
            end
        end
    end
    for obj, initial in pairs(bgTransparencyStore) do
        if obj and obj.Parent then
            if initial < 1 then
                obj.BackgroundTransparency = math.max(initial, v)
            end
        end
    end
end)
UI.section(settingsTab, "FOV Position")
UI.slider(settingsTab, "FOV Offset X", -500, 500, 0, function(v) _G.FOVOffsetX = v end)
UI.slider(settingsTab, "FOV Offset Y", -500, 500, 0, function(v) _G.FOVOffsetY = v end)
UI.button(settingsTab, "Reset FOV Position", function() _G.FOVOffsetX = 0; _G.FOVOffsetY = 0 end)
UI.section(settingsTab, "Config")
UI.button(settingsTab, "Save Config", function()
    if writefile then
        local cfg = {
            LANG = LANG, FOV = _G.FOV,
            FOVColor = {_G.FOVColor.R, _G.FOVColor.G, _G.FOVColor.B},
            FOVOffsetX = _G.FOVOffsetX, FOVOffsetY = _G.FOVOffsetY,
            Smoothness = _G.Smoothness, MenuScale = _G.MenuScale,
            MenuTransparency = _G.MenuTransparency,
            WalkSpeed = _G.WalkSpeed, JumpPower = _G.JumpPower,
            CamFOV = _G.CamFOV,
        }
        pcall(function() writefile("aimhub_settings.json", HttpService:JSONEncode(cfg)) end)
    end
end)
UI.button(settingsTab, "Load Config", function()
    if readfile and isfile and isfile("aimhub_settings.json") then
        pcall(function()
            local cfg = HttpService:JSONDecode(readfile("aimhub_settings.json"))
            if cfg then
                if cfg.LANG then LANG = cfg.LANG; applyLanguageAll() end
                if cfg.FOV then _G.FOV = cfg.FOV end
                if cfg.FOVColor then _G.FOVColor = Color3.new(cfg.FOVColor[1], cfg.FOVColor[2], cfg.FOVColor[3]) end
                if cfg.FOVOffsetX then _G.FOVOffsetX = cfg.FOVOffsetX end
                if cfg.FOVOffsetY then _G.FOVOffsetY = cfg.FOVOffsetY end
                if cfg.Smoothness then _G.Smoothness = cfg.Smoothness end
                if cfg.MenuScale then _G.MenuScale = cfg.MenuScale; if windowScaleHolder then windowScaleHolder.Scale = cfg.MenuScale end end
                if cfg.WalkSpeed then _G.WalkSpeed = cfg.WalkSpeed end
                if cfg.JumpPower then _G.JumpPower = cfg.JumpPower end
                if cfg.CamFOV then _G.CamFOV = cfg.CamFOV end
            end
        end)
    end
end)

-- ========== FOV CIRCLE ==========
local function GetScreenCenter()
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end
local function GetFOVCenter()
    return GetScreenCenter() + Vector2.new(_G.FOVOffsetX, _G.FOVOffsetY)
end

pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)

local fovCircle = nil
if Drawing and Drawing.new then
    local ok, circle = pcall(function() return Drawing.new("Circle") end)
    if ok and circle then
        fovCircle = circle
        fovCircle.Visible = true
        fovCircle.Thickness = _G.FOVThickness
        fovCircle.Radius = _G.FOV
        fovCircle.Transparency = 1
        fovCircle.Color = _G.FOVColor
        fovCircle.Filled = false
        fovCircle.NumSides = 64
    end
end

RunService.RenderStepped:Connect(function()
    if fovCircle then
        fovCircle.Visible = _G.ShowFOV
        fovCircle.Radius = _G.FOV
        fovCircle.Color = _G.FOVColor
        fovCircle.Thickness = _G.FOVThickness
        fovCircle.Position = GetFOVCenter()
    end
end)

local isDraggingFOV = false
UserInputService.InputBegan:Connect(function(input)
    if not _G.FOVDragEnabled then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        local mouse = UserInputService:GetMouseLocation()
        if (mouse - GetFOVCenter()).Magnitude <= _G.FOV + 20 then isDraggingFOV = true end
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if not _G.FOVDragEnabled then return end
    if isDraggingFOV and input.UserInputType == Enum.UserInputType.MouseMovement then
        local mouse = UserInputService:GetMouseLocation()
        local c = GetScreenCenter()
        _G.FOVOffsetX = mouse.X - c.X
        _G.FOVOffsetY = mouse.Y - c.Y
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then isDraggingFOV = false end
end)

-- ========== TARGET SEARCH ==========
local cachedTarget, lastTargetSearch = nil, 0
local function GetClosestPlayer()
    local now = tick()
    if now - lastTargetSearch < 0.05 then return cachedTarget end
    lastTargetSearch = now
    local closestPlayer, shortestDistance = nil, math.huge
    local center = GetFOVCenter()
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
    if _G.FOVDragEnabled then return end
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

-- ========== NOCLIP / SPEED / JUMP ==========
RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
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
            if hum.JumpPower ~= _G.JumpPower then hum.UseJumpPower = true; hum.JumpPower = _G.JumpPower end
        end
    end
end)

-- ========== ESP ==========
local espBoxes = {}
local function GetESPPart(character)
    for _, name in ipairs({"HumanoidRootPart", "LowerTorso", "UpperTorso", "Torso", "Head"}) do
        local p = character:FindFirstChild(name)
        if p and p:IsA("BasePart") then return p end
    end
    return nil
end
local function RemoveESP(player)
    if espBoxes[player] then
        if espBoxes[player].Parent then espBoxes[player]:Destroy() end
        espBoxes[player] = nil
    end
end
local function CreateESPBox(player, character)
    RemoveESP(player)
    if not _G.ESP then return end
    local part = GetESPPart(character)
    if not part then return end
    local box = Instance.new("BoxHandleAdornment")
    box.Size = Vector3.new(4, 6, 4)
    box.Adornee = part
    box.AlwaysOnTop = true
    box.ZIndex = 5
    box.Transparency = 0.5
    box.Color3 = (player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team) and _G.ESPFriendlyColor or _G.ESPEnemyColor
    box.Thickness = _G.ESPBoxThickness
    box.Parent = part
    espBoxes[player] = box
end
local function SetupPlayerESP(player)
    if player == LocalPlayer then return end
    player.CharacterAdded:Connect(function(char) task.wait(0.2); CreateESPBox(player, char) end)
    if player.Character then CreateESPBox(player, player.Character) end
end
for _, p in pairs(Players:GetPlayers()) do SetupPlayerESP(p) end
Players.PlayerAdded:Connect(SetupPlayerESP)
Players.PlayerRemoving:Connect(RemoveESP)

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
            box.Color3 = (player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team) and _G.ESPFriendlyColor or _G.ESPEnemyColor
        end
    end
end)

-- ========== SKELETON TRACERS ==========
local skeletonLines = {}
local SKELETON_CONNECTIONS = {
    {"Head","UpperTorso"},{"Head","Torso"},{"UpperTorso","LowerTorso"},{"Torso","HumanoidRootPart"},
    {"LowerTorso","RightUpperLeg"},{"LowerTorso","LeftUpperLeg"},
    {"RightUpperLeg","RightLowerLeg"},{"LeftUpperLeg","LeftLowerLeg"},
    {"RightLowerLeg","RightFoot"},{"LeftLowerLeg","LeftFoot"},
    {"UpperTorso","RightUpperArm"},{"UpperTorso","LeftUpperArm"},
    {"RightUpperArm","RightLowerArm"},{"LeftUpperArm","LeftLowerArm"},
    {"RightLowerArm","RightHand"},{"LeftLowerArm","LeftHand"},
    {"Torso","Right Arm"},{"Torso","Left Arm"},{"Torso","Right Leg"},{"Torso","Left Leg"},
}
local function CreateSkeleton(player)
    if skeletonLines[player] or not (Drawing and Drawing.new) then return end
    skeletonLines[player] = {}
    for i = 1, #SKELETON_CONNECTIONS do
        local ok, line = pcall(function() return Drawing.new("Line") end)
        if ok and line then
            line.Visible = false; line.Color = _G.SkeletonColor; line.Thickness = 1; line.Transparency = 0.8
            skeletonLines[player][i] = line
        end
    end
end
local function UpdateSkeleton(player)
    local char = player.Character; if not char then return end
    local lines = skeletonLines[player]; if not lines then return end
    for i, pair in ipairs(SKELETON_CONNECTIONS) do
        local a, b = char:FindFirstChild(pair[1]), char:FindFirstChild(pair[2])
        local line = lines[i]
        if line then
            if a and b and a:IsA("BasePart") and b:IsA("BasePart") then
                local sa, onA = Camera:WorldToViewportPoint(a.Position)
                local sb, onB = Camera:WorldToViewportPoint(b.Position)
                if onA and onB and sa.Z > 0 and sb.Z > 0 then
                    line.From = Vector2.new(sa.X, sa.Y); line.To = Vector2.new(sb.X, sb.Y)
                    line.Color = _G.SkeletonColor; line.Visible = _G.SkeletonTracers
                else line.Visible = false end
            else line.Visible = false end
        end
    end
end
local function RemoveSkeleton(player)
    if skeletonLines[player] then
        for _, line in ipairs(skeletonLines[player]) do pcall(function() line:Remove() end) end
        skeletonLines[player] = nil
    end
end
RunService.RenderStepped:Connect(function()
    if not _G.SkeletonTracers then
        for _, lines in pairs(skeletonLines) do
            for _, line in ipairs(lines) do if line then line.Visible = false end end
        end
        return
    end
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if not skeletonLines[player] then CreateSkeleton(player) end
            UpdateSkeleton(player)
        end
    end
end)
Players.PlayerRemoving:Connect(RemoveSkeleton)

-- ========== BULLET TRACERS ==========
local bulletLines = {}
local oldNCBullet
oldNCBullet = hookmetamethod(game, "__namecall", function(self, ...)
    local method = getnamecallmethod()
    if method == "FireServer" and _G.BulletTracers and not checkcaller() then
        if self:IsA("RemoteEvent") then
            local args = {...}
            local targetPos = nil
            for _, arg in ipairs(args) do
                if typeof(arg) == "Vector3" then targetPos = arg; break end
            end
            if targetPos and Drawing and Drawing.new then
                local sp1, on1 = Camera:WorldToViewportPoint(Camera.CFrame.Position)
                local sp2, on2 = Camera:WorldToViewportPoint(targetPos)
                if on1 and on2 then
                    local ok, line = pcall(function() return Drawing.new("Line") end)
                    if ok and line then
                        line.Color = _G.BulletTracerColor; line.Thickness = 1.5; line.Transparency = 0.9
                        line.From = Vector2.new(sp1.X, sp1.Y); line.To = Vector2.new(sp2.X, sp2.Y); line.Visible = true
                        table.insert(bulletLines, {line = line, t0 = tick(), duration = 0.3})
                    end
                end
            end
        end
    end
    return oldNCBullet(self, ...)
end)
RunService.RenderStepped:Connect(function()
    local now = tick()
    for i = #bulletLines, 1, -1 do
        local b = bulletLines[i]
        if now - b.t0 > b.duration then
            pcall(function() b.line:Remove() end)
            table.remove(bulletLines, i)
        end
    end
end)

-- ========== ANTI-FLASH ==========
local lastFlashScan = 0
RunService.Heartbeat:Connect(function()
    if not _G.AntiFlash then return end
    local now = tick()
    if now - lastFlashScan < 0.5 then return end
    lastFlashScan = now
    for _, gui in ipairs(CoreGui:GetChildren()) do
        if gui:IsA("ScreenGui") then
            local n = gui.Name:lower()
            if n:find("flash") or n:find("blind") or n:find("hurt") then gui.Enabled = false end
        end
    end
    local pg = LocalPlayer:FindFirstChild("PlayerGui")
    if pg then
        for _, obj in ipairs(pg:GetDescendants()) do
            if obj:IsA("ScreenGui") then
                local n = obj.Name:lower()
                if n:find("flash") or n:find("blind") or n:find("hurt") then obj.Enabled = false end
            end
        end
    end
end)

-- ========== EXTRA FUNCTIONS ==========
UserInputService.JumpRequest:Connect(function()
    if _G.InfJump and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

local flyBV, flyBG, flyConn
function ToggleFly(enabled)
    local char = LocalPlayer.Character
    if enabled then
        if char then
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(1e5,1e5,1e5); flyBV.Velocity = Vector3.zero; flyBV.Parent = hrp
                flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(1e5,1e5,1e5); flyBG.P = 1e4; flyBG.Parent = hrp
            end
        end
        if not flyConn then
            flyConn = RunService.RenderStepped:Connect(function()
                if not _G.Fly then return end
                if not LocalPlayer.Character then return end
                local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                if not flyBV then flyBV = Instance.new("BodyVelocity"); flyBV.MaxForce = Vector3.new(1e5,1e5,1e5); flyBV.Parent = hrp end
                if not flyBG then flyBG = Instance.new("BodyGyro"); flyBG.MaxTorque = Vector3.new(1e5,1e5,1e5); flyBG.P = 1e4; flyBG.Parent = hrp end
                local moveDir = Vector3.zero
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then
                    local move = hum.MoveDirection
                    if move.Magnitude > 0 then
                        moveDir = Camera.CFrame.Rotation:VectorToWorldSpace(move) * 60
                    end
                end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then moveDir = moveDir + Vector3.new(0, 60, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then moveDir = moveDir - Vector3.new(0, 60, 0) end
                flyBV.Velocity = moveDir
                flyBG.CFrame = Camera.CFrame
            end)
        end
    else
        if flyBV then flyBV:Destroy(); flyBV = nil end
        if flyBG then flyBG:Destroy(); flyBG = nil end
    end
end

local origLighting = {}
function ToggleFullbright(enabled)
    if enabled then
        origLighting.Ambient = Lighting.Ambient
        origLighting.OutdoorAmbient = Lighting.OutdoorAmbient
        origLighting.Brightness = Lighting.Brightness
        Lighting.Ambient = Color3.fromRGB(255, 255, 255)
        Lighting.OutdoorAmbient = Color3.fromRGB(255, 255, 255)
        Lighting.Brightness = 2
    else
        if origLighting.Ambient then Lighting.Ambient = origLighting.Ambient end
        if origLighting.OutdoorAmbient then Lighting.OutdoorAmbient = origLighting.OutdoorAmbient end
        if origLighting.Brightness then Lighting.Brightness = origLighting.Brightness end
    end
end

function ToggleNoFog(enabled)
    if enabled then
        Lighting.FogEnd = 1e6
        Lighting.FogStart = 1e6
    else
        Lighting.FogEnd = 10000
        Lighting.FogStart = 0
    end
end

RunService.RenderStepped:Connect(function()
    if Camera.FieldOfView ~= _G.CamFOV then
        Camera.FieldOfView = _G.CamFOV
    end
end)

local fpsLabel, frameCount, fpsLastTime = nil, 0, tick()
do
    local sg = Instance.new("ScreenGui"); sg.Name = "AimHubFPS"; sg.ResetOnSpawn = false; sg.Enabled = false
    if gethui then sg.Parent = gethui() else sg.Parent = CoreGui end
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromOffset(110, 24); lbl.Position = UDim2.new(0, 10, 0, 10)
    lbl.BackgroundColor3 = THEME.bg; lbl.BackgroundTransparency = 0.4
    lbl.Text = "FPS: 60"; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 14; lbl.TextColor3 = THEME.text; lbl.BorderSizePixel = 0
    lbl.Parent = sg
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = lbl
    fpsLabel = lbl
    _G.FPSGui = sg
end
RunService.RenderStepped:Connect(function()
    frameCount = frameCount + 1
    local now = tick()
    if now - fpsLastTime >= 1 then
        if fpsLabel then fpsLabel.Text = "FPS: " .. frameCount end
        frameCount = 0
        fpsLastTime = now
    end
end)

do
    local sg = Instance.new("ScreenGui"); sg.Name = "AimHubWatermark"; sg.ResetOnSpawn = false; sg.Enabled = false
    if gethui then sg.Parent = gethui() else sg.Parent = CoreGui end
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.fromOffset(220, 24); lbl.Position = UDim2.new(0.5, -110, 0, 10)
    lbl.BackgroundTransparency = 1; lbl.Text = "AimHub · Custom UI"
    lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 16; lbl.TextColor3 = THEME.accent
    lbl.TextStrokeTransparency = 0.5; lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
    lbl.Parent = sg
    _G.WatermarkGui = sg
end

-- ========== KEY TOGGLE ==========
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.K then
        window.main.Visible = not window.main.Visible
        window.reopenBar.Visible = not window.main.Visible
    end
end)

print("AimHub v9 loaded. Press K to toggle menu.")
