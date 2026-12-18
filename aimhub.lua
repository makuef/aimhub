--[[
    AimHub | Custom UI Edition v6
    Project: AimHub / File: aimhub.lua
    NO Rayfield — полностью собственный интерфейс
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer

-- ========== НАСТРОЙКИ ==========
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

-- ========== ТЕМА ==========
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

-- ========== UI ==========
local UI = {}
local activeDropdown = nil

function UI:createWindow(title)
    local gui = Instance.new("ScreenGui")
    gui.Name = "AimHub_Custom"
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    if gethui then gui.Parent = gethui() else gui.Parent = CoreGui end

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

    -- Header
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

    -- Body
    local body = Instance.new("Frame")
    body.Size = UDim2.new(1, 0, 1, -40)
    body.Position = UDim2.new(0, 0, 0, 40)
    body.BackgroundTransparency = 1
    body.Parent = main

    -- Sidebar
    local sidebar = Instance.new("Frame")
    sidebar.Size = UDim2.new(0, 130, 1, 0)
    sidebar.BackgroundColor3 = THEME.bg2
    sidebar.BorderSizePixel = 0
    sidebar.Parent = body
    local sb = Instance.new("Frame"); sb.Size = UDim2.new(1, 0, 0, 12); sb.Position = UDim2.new(0, 0, 1, -12); sb.BackgroundColor3 = THEME.bg2; sb.BorderSizePixel = 0; sb.Parent = sidebar
    local sbc = Instance.new("UICorner"); sbc.CornerRadius = UDim.new(0, 12); sbc.Parent = sidebar
    local sbfix = Instance.new("Frame"); sbfix.Size = UDim2.new(0, 12, 1, 0); sbfix.Position = UDim2.new(1, -12, 0, 0); sbfix.BackgroundColor3 = THEME.bg2; sbfix.BorderSizePixel = 0; sbfix.Parent = sidebar

    local tabList = Instance.new("Frame")
    tabList.Size = UDim2.new(1, -10, 1, -16)
    tabList.Position = UDim2.new(0, 5, 0, 8)
    tabList.BackgroundTransparency = 1
    tabList.Parent = sidebar
    local tabLayout = Instance.new("UIListLayout"); tabLayout.Padding = UDim.new(0, 4); tabLayout.SortOrder = Enum.SortOrder.LayoutOrder; tabLayout.Parent = tabList

    -- Content
    local content = Instance.new("Frame")
    content.Size = UDim2.new(1, -130, 1, 0)
    content.Position = UDim2.new(0, 130, 0, 0)
    content.BackgroundTransparency = 1
    content.Parent = body

    local window = {gui=gui, main=main, body=body, header=header, sidebar=sidebar, tabList=tabList, tabLayout=tabLayout, content=content, tabs={}, tabButtons={}, currentTab=nil}

    minBtn.MouseButton1Click:Connect(function()
        body.Visible = not body.Visible
        main.Size = body.Visible and UDim2.fromOffset(560, 440) or UDim2.fromOffset(560, 40)
        minBtn.Text = body.Visible and "–" or "+"
    end)

    closeBtn.MouseButton1Click:Connect(function()
        gui.Enabled = false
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
        btn.Size = UDim2.new(1, 0, 0, 32)
        btn.BackgroundColor3 = THEME.item
        btn.Text = name
        btn.Font = Enum.Font.GothamMedium
        btn.TextSize = 13
        btn.TextColor3 = THEME.text
        btn.BorderSizePixel = 0
        btn.Parent = tabList
        local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = btn

        self.tabs[name] = page
        self.tabButtons[name] = btn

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
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 24)
    frame.BackgroundTransparency = 1
    frame.Parent = parent
    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.Position = UDim2.new(0, 4, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label:upper()
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 11
    lbl.TextColor3 = THEME.accent2
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame
    return frame
end

function UI.toggle(parent, label, initial, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 32)
    frame.BackgroundColor3 = THEME.item
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -70, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = THEME.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local sw = Instance.new("Frame")
    sw.Size = UDim2.fromOffset(42, 22)
    sw.Position = UDim2.new(1, -54, 0.5, -11)
    sw.BackgroundColor3 = initial and THEME.toggleOn or THEME.toggleOff
    sw.BorderSizePixel = 0
    sw.Parent = frame
    local swc = Instance.new("UICorner"); swc.CornerRadius = UDim.new(1, 0); swc.Parent = sw

    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.Position = UDim2.new(0, initial and 22 or 2, 0.5, -9)
    knob.BackgroundColor3 = Color3.new(1, 1, 1)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    local kc = Instance.new("UICorner"); kc.CornerRadius = UDim.new(1, 0); kc.Parent = knob

    local state = initial
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = frame

    btn.MouseButton1Click:Connect(function()
        state = not state
        sw.BackgroundColor3 = state and THEME.toggleOn or THEME.toggleOff
        knob.Position = UDim2.new(0, state and 22 or 2, 0.5, -9)
        callback(state)
    end)
    return frame
end

function UI.slider(parent, label, min, max, initial, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 48)
    frame.BackgroundColor3 = THEME.item
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -12, 0, 18)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label .. " : " .. tostring(initial)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = THEME.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(1, -24, 0, 6)
    bar.Position = UDim2.new(0, 12, 0, 30)
    bar.BackgroundColor3 = Color3.fromRGB(40, 40, 58)
    bar.BorderSizePixel = 0
    bar.Parent = frame
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(1, 0); bc.Parent = bar

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((initial - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = THEME.accent
    fill.BorderSizePixel = 0
    fill.Parent = bar
    local flc = Instance.new("UICorner"); flc.CornerRadius = UDim.new(1, 0); flc.Parent = fill

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = bar

    local dragging = false
    local function applyRatio(ratio)
        ratio = math.clamp(ratio, 0, 1)
        local value = math.floor(min + (max - min) * ratio + 0.5)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        lbl.Text = label .. " : " .. tostring(value)
        callback(value)
    end

    btn.MouseButton1Down:Connect(function()
        dragging = true
        local mouse = UserInputService:GetMouseLocation()
        applyRatio((mouse.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X)
    end)
    btn.MouseButton1Up:Connect(function() dragging = false end)
    btn.MouseLeave:Connect(function() dragging = false end)

    UserInputService.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local mouse = UserInputService:GetMouseLocation()
            applyRatio((mouse.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X)
        end
    end)
    return frame
end

function UI.button(parent, label, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.BackgroundColor3 = THEME.accent
    btn.Text = label
    btn.Font = Enum.Font.GothamMedium
    btn.TextSize = 13
    btn.TextColor3 = THEME.text
    btn.BorderSizePixel = 0
    btn.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = btn
    btn.MouseButton1Click:Connect(callback)
    return btn
end

function UI.dropdown(parent, label, options, initial, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 32)
    frame.BackgroundColor3 = THEME.item
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -100, 1, 0)
    lbl.Position = UDim2.new(0, 12, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = THEME.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local valLbl = Instance.new("TextLabel")
    valLbl.Size = UDim2.new(0, 80, 1, 0)
    valLbl.Position = UDim2.new(1, -90, 0, 0)
    valLbl.BackgroundTransparency = 1
    valLbl.Text = initial .. " ▾"
    valLbl.Font = Enum.Font.GothamMedium
    valLbl.TextSize = 13
    valLbl.TextColor3 = THEME.accent2
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = frame

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = frame

    btn.MouseButton1Click:Connect(function()
        if activeDropdown then
            pcall(function() activeDropdown.gui:Destroy() end)
            activeDropdown = nil
            return
        end

        local listGui = Instance.new("ScreenGui")
        listGui.DisplayOrder = 999
        if gethui then listGui.Parent = gethui() else listGui.Parent = CoreGui end

        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.fromOffset(frame.AbsoluteSize.X, #options * 26 + 8)
        listFrame.Position = UDim2.fromOffset(frame.AbsolutePosition.X, frame.AbsolutePosition.Y + 34)
        listFrame.BackgroundColor3 = THEME.bg2
        listFrame.BorderSizePixel = 0
        listFrame.Parent = listGui
        local lfc = Instance.new("UICorner"); lfc.CornerRadius = UDim.new(0, 6); lfc.Parent = listFrame
        local lstroke = Instance.new("UIStroke"); lstroke.Color = THEME.border; lstroke.Parent = listFrame

        local layout = Instance.new("UIListLayout")
        layout.Padding = UDim.new(0, 2)
        layout.SortOrder = Enum.SortOrder.LayoutOrder
        layout.Parent = listFrame

        for _, opt in ipairs(options) do
            local ob = Instance.new("TextButton")
            ob.Size = UDim2.new(1, -8, 0, 24)
            ob.BackgroundColor3 = THEME.item
            ob.Text = opt
            ob.Font = Enum.Font.Gotham
            ob.TextSize = 12
            ob.TextColor3 = THEME.text
            ob.BorderSizePixel = 0
            ob.Parent = listFrame
            local obc = Instance.new("UICorner"); obc.CornerRadius = UDim.new(0, 4); obc.Parent = ob
            ob.MouseButton1Click:Connect(function()
                valLbl.Text = opt .. " ▾"
                callback(opt)
                listGui:Destroy()
                activeDropdown = nil
            end)
        end

        activeDropdown = {gui = listGui}
    end)
    return frame
end

function UI.colorpicker(parent, label, initial, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, 60)
    frame.BackgroundColor3 = THEME.item
    frame.BorderSizePixel = 0
    frame.Parent = parent
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(0, 6); fc.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -60, 0, 20)
    lbl.Position = UDim2.new(0, 12, 0, 4)
    lbl.BackgroundTransparency = 1
    lbl.Text = label
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextColor3 = THEME.text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = frame

    local preview = Instance.new("Frame")
    preview.Size = UDim2.fromOffset(44, 20)
    preview.Position = UDim2.new(1, -56, 0, 4)
    preview.BackgroundColor3 = initial
    preview.BorderSizePixel = 0
    preview.Parent = frame
    local pc = Instance.new("UICorner"); pc.CornerRadius = UDim.new(0, 4); pc.Parent = preview

    local presets = {
        Color3.fromRGB(255, 0, 0), Color3.fromRGB(0, 255, 0),
        Color3.fromRGB(0, 128, 255), Color3.fromRGB(255, 255, 0),
        Color3.fromRGB(255, 0, 255), Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(200, 200, 255), Color3.fromRGB(80, 220, 120),
    }
    for i, c in ipairs(presets) do
        local p = Instance.new("TextButton")
        p.Size = UDim2.fromOffset(20, 20)
        p.Position = UDim2.new(0, 12 + (i - 1) * 24, 0, 30)
        p.BackgroundColor3 = c
        p.Text = ""
        p.BorderSizePixel = 0
        p.Parent = frame
        local ppc = Instance.new("UICorner"); ppc.CornerRadius = UDim.new(0, 4); ppc.Parent = p
        p.MouseButton1Click:Connect(function()
            preview.BackgroundColor3 = c
            callback(c)
        end)
    end
    return frame
end

-- ========== ОКНО ==========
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
UI.slider(combatTab, "FOV Offset X", -500, 500, 0, function(v) _G.FOVOffsetX = v end)
UI.slider(combatTab, "FOV Offset Y", -500, 500, 0, function(v) _G.FOVOffsetY = v end)
UI.button(combatTab, "Reset FOV Position", function() _G.FOVOffsetX = 0; _G.FOVOffsetY = 0 end)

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
UI.toggle(visTab, "Anti-Flash (Blind)", false, function(v)
    _G.AntiFlash = v
    if v then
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
    end
end)

-- ========== FACE ==========
local faceTab = window:createTab("Face")
UI.section(faceTab, "Avatar Widget")
UI.toggle(faceTab, "Show Face Widget", true, function(v)
    if _G.FaceWidgetGui then _G.FaceWidgetGui.Enabled = v end
end)
UI.button(faceTab, "Test Kill Reaction", function()
    if _G.TriggerFaceHappy then _G.TriggerFaceHappy() end
end)

-- ========== FACE WIDGET ==========
local function CreateFaceWidget()
    local gui = Instance.new("ScreenGui")
    gui.Name = "AimHubFaceWidget"
    gui.ResetOnSpawn = false
    if gethui then gui.Parent = gethui() else gui.Parent = CoreGui end
    _G.FaceWidgetGui = gui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(90, 90)
    frame.Position = UDim2.new(0.85, 0, 0.15, 0)
    frame.BackgroundColor3 = THEME.bg
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    local fc = Instance.new("UICorner"); fc.CornerRadius = UDim.new(1, 0); fc.Parent = frame
    local fstroke = Instance.new("UIStroke"); fstroke.Color = THEME.accent; fstroke.Thickness = 2; fstroke.Parent = frame

    local image = Instance.new("ImageLabel")
    image.Size = UDim2.fromScale(1, 1)
    image.BackgroundTransparency = 1
    image.Image = ""
    image.ScaleType = Enum.ScaleType.Fit
    image.Parent = frame
    local ic = Instance.new("UICorner"); ic.CornerRadius = UDim.new(1, 0); ic.Parent = image

    task.spawn(function()
        local ok, url = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size150x150)
        end)
        if ok and url then image.Image = url end
    end)

    local function HappyFace()
        local orig = fstroke.Color
        fstroke.Color = Color3.fromRGB(0, 255, 100)
        fstroke.Thickness = 4
        task.wait(0.6)
        fstroke.Color = orig
        fstroke.Thickness = 2
    end
    _G.TriggerFaceHappy = HappyFace
    return {gui = gui, frame = frame, image = image}
end
CreateFaceWidget()

-- ========== ЛОГИКА ==========
local function GetScreenCenter()
    return Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
end
local function GetFOVCenter()
    return GetScreenCenter() + Vector2.new(_G.FOVOffsetX, _G.FOVOffsetY)
end

pcall(function() UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter end)

-- FOV Circle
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

-- FOV Drag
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

-- Target search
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

-- Aimbot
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

-- Silent Aim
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

-- Noclip
RunService.Stepped:Connect(function()
    if _G.Noclip and LocalPlayer.Character then
        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
            if part:IsA("BasePart") and part.CanCollide then part.CanCollide = false end
        end
    end
end)

-- Speed/Jump (10 Hz)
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

-- ESP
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

-- Skeleton tracers
local skeletonLines = {}
local SKELETON_CONNECTIONS = {
    {"Head", "UpperTorso"}, {"Head", "Torso"}, {"UpperTorso", "LowerTorso"}, {"Torso", "HumanoidRootPart"},
    {"LowerTorso", "RightUpperLeg"}, {"LowerTorso", "LeftUpperLeg"},
    {"RightUpperLeg", "RightLowerLeg"}, {"LeftUpperLeg", "LeftLowerLeg"},
    {"RightLowerLeg", "RightFoot"}, {"LeftLowerLeg", "LeftFoot"},
    {"UpperTorso", "RightUpperArm"}, {"UpperTorso", "LeftUpperArm"},
    {"RightUpperArm", "RightLowerArm"}, {"LeftUpperArm", "LeftLowerArm"},
    {"RightLowerArm", "RightHand"}, {"LeftLowerArm", "LeftHand"},
    {"Torso", "Right Arm"}, {"Torso", "Left Arm"}, {"Torso", "Right Leg"}, {"Torso", "Left Leg"},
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

-- Bullet tracers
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

-- Toggle window with K
UserInputService.InputBegan:Connect(function(input, processed)
    if processed then return end
    if input.KeyCode == Enum.KeyCode.K then
        window.gui.Enabled = not window.gui.Enabled
    end
end)

print("AimHub custom UI loaded. Press K to toggle.")
