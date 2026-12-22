-- ===== src/04_window.lua =====
-- Clean leftovers from a previous run (re-executing the script in the same session).
do
    local okPg, pg = pcall(function() return plr:WaitForChild("PlayerGui", 5) end)
    if okPg and pg then
        for _, nm in ipairs({ "Zenith_UI", "ZenithLoadingGui" }) do
            local o = pg:FindFirstChild(nm)
            if o then pcall(function() o:Destroy() end) end
        end
    end
end
local gui = Instance.new("ScreenGui")
ZENITH_GUI = gui
gui.Name = "Zenith_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 9999
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.AutoLocalize = false
if syn and syn.protect_gui then pcall(syn.protect_gui, gui) end
gui.Parent = plr:WaitForChild("PlayerGui")

local W, H = 760, 520
local main
do
    local ok, cg = pcall(Instance.new, "CanvasGroup")
    main = mk((ok and cg) and "CanvasGroup" or "Frame", {
        Size = UDim2.fromOffset(W, H),
        Position = UDim2.fromOffset(80, 80),
        BackgroundColor3 = T.bg,
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = true,
        Visible = false,
        ZIndex = 10,
    }, gui)
end
corner(main, 18)
bgTargets[#bgTargets + 1] = { obj = main, key = "bg" }
local mainStroke = stroke(main, WHITE, 1.4, 0.35)
-- Neon window border like the orb and the loading card: rotating pink/purple gradient.
local mainStrokeGrad = Instance.new("UIGradient")
mainStrokeGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 135)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 50, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 135)),
})
mainStrokeGrad.Parent = mainStroke

-- Gradient hairline on the very top of the window.
local topLine = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 3),
    BackgroundColor3 = WHITE,
    BorderSizePixel = 0,
    ZIndex = 40,
}, main)
local topLineGrad = Instance.new("UIGradient")
topLineGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
topLineGrad.Parent = topLine
themeCallbacks[#themeCallbacks + 1] = function()
    topLineGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
end

local mainScale = mk("UIScale", { Scale = 1 }, main)
local isCanvasGroup = main:IsA("CanvasGroup")
local menuToken = 0

-- Fit the window to the screen (desktop and mobile) and keep it inside the viewport.
local fitScale = 1
local function applyFit()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
    fitScale = math.clamp(math.min((vp.X - 16) / W, (vp.Y - 16) / H), 0.3, 1)
    local s = (UI.scale / 100) * fitScale
    mainScale.Scale = s
    local maxX = math.max(4, vp.X - W * s - 4)
    local maxY = math.max(4, vp.Y - H * s - 4)
    local cx = math.floor(math.clamp(main.Position.X.Offset, 4, maxX))
    local cy = math.floor(math.clamp(main.Position.Y.Offset, 4, maxY))
    main.Position = UDim2.fromOffset(cx, cy)
end
task.defer(function()
    applyFit()
    local cam = workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            if main then applyFit() end
        end)
    end
end)

-- Animated aurora blobs behind the content.
local blobs = {}
do
    local specs = {
        { size = 320, x = -70, y = -60, speed = 0.35, phase = 0 },
        { size = 280, x = W - 210, y = H - 210, speed = 0.27, phase = 2.1 },
    }
    for i, sp in ipairs(specs) do
        local b = mk("Frame", {
            Size = UDim2.fromOffset(sp.size, sp.size),
            Position = UDim2.fromOffset(sp.x, sp.y),
            BackgroundColor3 = (i == 1) and UI.accent or ACCENT2,
            BackgroundTransparency = 0.88,
            BorderSizePixel = 0,
            ZIndex = 1,
        }, main)
        corner(b, UDim.new(1, 0))
        blobs[#blobs + 1] = { obj = b, x = sp.x, y = sp.y, speed = sp.speed, phase = sp.phase, id = i }
    end
end

local blobT = 0
RunSrv.RenderStepped:Connect(function(dt)
    blobT += dt
    for _, b in ipairs(blobs) do
        if b.obj and b.obj.Parent then
            local dx = math.sin(blobT * b.speed + b.phase) * 58
            local dy = math.cos(blobT * b.speed * 0.8 + b.phase) * 38
            b.obj.Position = UDim2.fromOffset(b.x + dx, b.y + dy)
        end
    end
end)

local function setMenuFade(v)
    if isCanvasGroup then main.GroupTransparency = v end
end

local function menuOpenTween(dur)
    local base = (UI.scale / 100) * fitScale
    Tween:Create(mainScale, TweenInfo.new(dur, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = base }):Play()
    if isCanvasGroup then
        Tween:Create(main, TweenInfo.new(dur * 0.85, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
    end
end

-- The menu starts hidden. The loading intro (03a_loading.lua) turns into the orb
-- and opens the menu with openMenu() when it finishes.

-- Some games lock the mouse to the screen center (FPS style). Free it while the
-- menu is open so the buttons can be clicked, then restore it when the menu closes.
local savedMouse = nil
local function freeMouse()
    if savedMouse then return end
    savedMouse = { behavior = UIS.MouseBehavior, icon = UIS.MouseIconEnabled }
    pcall(function()
        UIS.MouseBehavior = Enum.MouseBehavior.Default
        UIS.MouseIconEnabled = true
    end)
end
local function restoreMouse()
    if not savedMouse then return end
    local s = savedMouse
    savedMouse = nil
    pcall(function()
        UIS.MouseIconEnabled = s.icon
        UIS.MouseBehavior = s.behavior
    end)
end
-- The game locks the mouse every frame (FPS controls). Hold it free while the
-- menu is open, after the game's own camera step.
RunSrv:BindToRenderStep("ZenithFreeMouse", 2001, function()
    if savedMouse then
        if UIS.MouseBehavior ~= Enum.MouseBehavior.Default then UIS.MouseBehavior = Enum.MouseBehavior.Default end
        if not UIS.MouseIconEnabled then UIS.MouseIconEnabled = true end
    end
end)
-- The floating logo button (orb) is owned by the block below.
local setOrbVisible = function() end

local function openMenu()
    if main.Visible and mainScale.Scale >= (UI.scale / 100) * fitScale * 0.999 then return end
    menuToken += 1
    main.Visible = true
    setOrbVisible(false)
    freeMouse()
    if UI.animations then
        mainScale.Scale = (UI.scale / 100) * fitScale * 0.92
        setMenuFade(1)
        menuOpenTween(0.42)
    else
        mainScale.Scale = (UI.scale / 100) * fitScale
        setMenuFade(0)
    end
end

local function closeMenu()
    if not main.Visible then return end
    menuToken += 1
    restoreMouse()
    local token = menuToken
    -- Closing only hides the menu. Features keep running; the orb or the toggle key opens it again.
    if UI.animations then
        Tween:Create(mainScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = (UI.scale / 100) * fitScale * 0.88 }):Play()
        if isCanvasGroup then
            Tween:Create(main, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
        end
        task.delay(0.22, function()
            if token ~= menuToken then return end
            main.Visible = false
            mainScale.Scale = (UI.scale / 100) * fitScale
            setMenuFade(0)
            setOrbVisible(true)
        end)
    else
        main.Visible = false
        mainScale.Scale = (UI.scale / 100) * fitScale
        setMenuFade(0)
        setOrbVisible(true)
    end
end

-- Full unload: used by the X button, the "Unload Script" button and the close key.
-- Stops every feature and removes every object the script created.
function unloadScript()
    if UNLOADED then return end
    UNLOADED = true
    pcall(function() restoreMouse() end)
    pcall(function() RunSrv:UnbindFromRenderStep("ZenithFreeMouse") end)
    if onMenuClose then pcall(onMenuClose) end
    for _, fn in ipairs(ZENITH_ON_UNLOAD or {}) do
        if type(fn) == "function" then pcall(fn) end
    end
    if main then pcall(function() main.Visible = false end) end
    pcall(function() if setOrbVisible then setOrbVisible(false) end end)
    if gui then pcall(function() gui:Destroy() end) end
    ZENITH_GUI = nil
    ZENITH_FEATURES_STARTED = nil
end

-- Floating logo button (orb): visible only while the menu is hidden, draggable, click to open.
do
    local orbSize = IS_MOBILE and 58 or 48
    local orbPos = Vector2.new(16, IS_MOBILE and 68 or 60)
    -- Same look as the loading card: dark rounded square, pink/purple gradient
    -- border and a white-to-pink Bodoni Z.
    local orb = mk("TextButton", {
        Name = "ZenithOrb",
        Size = UDim2.fromOffset(orbSize, orbSize),
        Position = UDim2.fromOffset(orbPos.X, orbPos.Y),
        BackgroundColor3 = Color3.fromRGB(16, 10, 24),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        Active = true,
        Visible = false,
        ZIndex = 45,
    }, gui)
    corner(orb, math.floor(orbSize * 0.32))
    local orbGrad = Instance.new("UIGradient")
    orbGrad.Rotation = 35
    orbGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 12, 42)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 10, 24)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 8, 16)),
    })
    orbGrad.Parent = orb
    local orbStroke = stroke(orb, WHITE, 2.0, 0.0)
    local orbStrokeGrad = Instance.new("UIGradient")
    orbStrokeGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 135)),
        ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 50, 255)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 135)),
    })
    orbStrokeGrad.Parent = orbStroke
    local orbGlow = mk("Frame", {
        Size = UDim2.new(1, -8, 1, -8),
        Position = UDim2.fromOffset(4, 4),
        BackgroundColor3 = Color3.fromRGB(235, 35, 115),
        BackgroundTransparency = 0.78,
        BorderSizePixel = 0,
        ZIndex = 46,
    }, orb)
    corner(orbGlow, UDim.new(1, 0))
    local orbZGlitchB = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.fromOffset(2, 2),
        BackgroundTransparency = 1,
        Text = "Z",
        Font = Enum.Font.Bodoni,
        TextSize = IS_MOBILE and 36 or 30,
        TextColor3 = Color3.fromRGB(220, 30, 110),
        TextTransparency = 0.35,
        ZIndex = 47,
    }, orb)
    local orbZ = mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Z",
        Font = Enum.Font.Bodoni,
        TextColor3 = WHITE,
        TextSize = IS_MOBILE and 36 or 30,
        ZIndex = 48,
    }, orb)
    local orbZGrad = Instance.new("UIGradient")
    orbZGrad.Rotation = 65
    orbZGrad.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
        ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 190, 225)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 150)),
    })
    orbZGrad.Parent = orbZ
    local orbScale = mk("UIScale", { Scale = 1 }, orb)
    local orbHovered = false

    local function clampOrbPos(x, y)
        local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
        local sz = orb.AbsoluteSize
        return math.clamp(x, 4, math.max(4, vp.X - sz.X - 4)), math.clamp(y, 4, math.max(4, vp.Y - sz.Y - 4))
    end

    setOrbVisible = function(v)
        -- The menu open button now lives in the top bar; the floating orb stays hidden.
        if orb.Visible then orb.Visible = false end
    end

    local orbDrag = nil
    local orbMoved = false

    orb.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            orbDrag = { sx = i.Position.X, sy = i.Position.Y, ox = orbPos.X, oy = orbPos.Y }
            orbMoved = false
        end
    end)
    UIS.InputChanged:Connect(function(i)
        if not orbDrag then return end
        if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local dx, dy = i.Position.X - orbDrag.sx, i.Position.Y - orbDrag.sy
        if not orbMoved and (math.abs(dx) + math.abs(dy)) < 6 then return end
        orbMoved = true
        local nx, ny = clampOrbPos(orbDrag.ox + dx, orbDrag.oy + dy)
        orbPos = Vector2.new(nx, ny)
        orb.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
    end)
    UIS.InputEnded:Connect(function(i)
        if not orbDrag then return end
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local wasMoved = orbMoved
        orbDrag = nil
        orbMoved = false
        if wasMoved or not orb.Visible then return end
        tw(orbScale, 0.08, { Scale = 0.9 })
        task.delay(0.08, function() tw(orbScale, 0.3, { Scale = orbHovered and 1.08 or 1 }, Enum.EasingStyle.Back) end)
        if main.Visible then closeMenu(false) else openMenu() end
    end)

    orb.MouseEnter:Connect(function()
        orbHovered = true
        tw(orbScale, 0.2, { Scale = 1.1 }, Enum.EasingStyle.Back)
        tw(orbStroke, 0.18, { Transparency = 0.0, Thickness = 2.5 })
        tw(orbGlow, 0.2, { BackgroundTransparency = 0.64 })
    end)
    orb.MouseLeave:Connect(function()
        orbHovered = false
        tw(orbScale, 0.2, { Scale = 1 })
        tw(orbStroke, 0.18, { Transparency = 0.0, Thickness = 2.0 })
        tw(orbGlow, 0.2, { BackgroundTransparency = 0.78 })
    end)

    local orbT = 0
    RunSrv.RenderStepped:Connect(function(dt)
        if UNLOADED then return end
        orbT += dt
        if UI.animations and UI.effects then
            orbStrokeGrad.Rotation = (orbT * 65) % 360
            if not orbHovered then
                orbStroke.Transparency = 0.04 + (0.5 + 0.5 * math.sin(orbT * 2.2)) * 0.10
            end
        end
    end)
end

local HEADER_H = 54
local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, HEADER_H),
    BackgroundColor3 = T.panel,
    BackgroundTransparency = PANEL_TRANSPARENCY,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 12,
}, main)

bgTargets[#bgTargets + 1] = { obj = header, key = "panel" }

mk("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.line,
    BorderSizePixel = 0,
    ZIndex = 13,
}, header)

local headerGlow = mk("Frame", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundColor3 = UI.accent,
    BackgroundTransparency = 0.92,
    BorderSizePixel = 0,
    ZIndex = 12,
}, header)
local headerGrad = Instance.new("UIGradient")
headerGrad.Rotation = 18
headerGrad.Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0),
    NumberSequenceKeypoint.new(0.5, 1),
    NumberSequenceKeypoint.new(1, 1),
})
headerGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
headerGrad.Parent = headerGlow

-- Menu logo: same style as the loading card (dark card, rotating pink/purple
-- border, white-to-pink Bodoni Z).
local logoColors = {
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 135)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 50, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 135)),
}
local logoGlow = mk("Frame", {
    Size = UDim2.fromOffset(44, 44),
    Position = UDim2.fromOffset(12, 5),
    BackgroundColor3 = Color3.fromRGB(235, 35, 115),
    BackgroundTransparency = 0.82,
    BorderSizePixel = 0,
    ZIndex = 13,
}, header)
corner(logoGlow, UDim.new(1, 0))

local logo = mk("Frame", {
    Size = UDim2.fromOffset(36, 36),
    Position = UDim2.fromOffset(16, 9),
    BackgroundColor3 = Color3.fromRGB(16, 10, 24),
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 14,
}, header)
corner(logo, 12)
local logoGrad = Instance.new("UIGradient")
logoGrad.Rotation = 35
logoGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(32, 12, 42)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(16, 10, 24)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 8, 16)),
})
logoGrad.Parent = logo
local logoStroke = stroke(logo, WHITE, 1.6, 0.05)
local logoStrokeGrad = Instance.new("UIGradient")
logoStrokeGrad.Color = ColorSequence.new(logoColors)
logoStrokeGrad.Parent = logoStroke
local logoShine = mk("Frame", {
    Name = "ShineBar",
    Size = UDim2.new(0, 12, 1.7, 0),
    Position = UDim2.new(-0.3, 0, 0.5, 0),
    AnchorPoint = Vector2.new(0.5, 0.5),
    Rotation = 25,
    BackgroundColor3 = WHITE,
    BackgroundTransparency = 0.88,
    BorderSizePixel = 0,
    ZIndex = 15,
}, logo)
local logoZShadow = mk("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    Position = UDim2.fromOffset(1.5, 1.5),
    BackgroundTransparency = 1,
    Text = "Z",
    TextColor3 = Color3.fromRGB(220, 30, 110),
    TextTransparency = 0.35,
    Font = Enum.Font.Bodoni,
    TextSize = 24,
    ZIndex = 15,
}, logo)
local logoZ = mk("TextLabel", {
    Size = UDim2.new(1, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "Z",
    TextColor3 = WHITE,
    Font = Enum.Font.Bodoni,
    TextSize = 24,
    ZIndex = 16,
}, logo)
local logoZGrad = Instance.new("UIGradient")
logoZGrad.Rotation = 65
logoZGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.6, Color3.fromRGB(255, 190, 225)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 70, 150)),
})
logoZGrad.Parent = logoZ

do
    local shineT = 0
    local logoRot = 0
    RunSrv.RenderStepped:Connect(function(dt)
        if UNLOADED then return end
        if not (UI.animations and UI.effects) then return end
        logoRot = (logoRot + dt * 65) % 360
        logoStrokeGrad.Rotation = logoRot
        -- Shine sweep across the logo every 2.6 seconds.
        shineT = (shineT + dt) % 2.6
        local p = math.clamp(shineT / 1.1, 0, 1)
        logoShine.Position = UDim2.new(-0.3 + p * 1.6, 0, 0.5, 0)
    end)
end

local brand = mk("TextLabel", {
    Size = UDim2.fromOffset(120, 20),
    Position = UDim2.fromOffset(60, 6),
    BackgroundTransparency = 1,
    Text = "Zenith",
    TextColor3 = T.text,
    Font = Enum.Font.GothamBlack,
    TextSize = 18,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14,
}, header)

mk("TextLabel", {
    Size = UDim2.fromOffset(110, 14),
    Position = UDim2.fromOffset(60, 27),
    BackgroundTransparency = 1,
    Text = "UI LIBRARY",
    TextColor3 = UI.accent,
    Font = Enum.Font.GothamBold,
    TextSize = 9,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14,
}, header)

mk("Frame", {
    Size = UDim2.new(0, 1, 0, 30),
    Position = UDim2.fromOffset(176, 14),
    BackgroundColor3 = T.line,
    BorderSizePixel = 0,
    ZIndex = 14,
}, header)

mk("TextLabel", {
    Size = UDim2.fromOffset(190, 18),
    Position = UDim2.fromOffset(190, 10),
    BackgroundTransparency = 1,
    Text = "ROBLOX",
    TextColor3 = T.text,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14,
}, header)

mk("TextLabel", {
    Size = UDim2.fromOffset(140, 14),
    Position = UDim2.fromOffset(190, 28),
    BackgroundTransparency = 1,
    Text = "Main game",
    TextColor3 = T.sub,
    Font = Enum.Font.Gotham,
    TextSize = 10,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
    ZIndex = 14,
}, header)


local function winBtn(xOff, icon, onClick)
    local b = mk("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, xOff, 0, 14),
        BackgroundColor3 = T.card2,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 14,
    }, header)
    corner(b, 7)
    local s = stroke(b, T.line, 1, 0.2)
    themeCallbacks[#themeCallbacks + 1] = function()
        b.BackgroundColor3 = T.card2
        s.Color = T.line
    end

    if icon == "min" then
        mk("Frame", {
            Size = UDim2.fromOffset(11, 2),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundColor3 = T.text,
            BorderSizePixel = 0,
            ZIndex = 15,
        }, b)
    else
        for _, rot in ipairs({ 45, -45 }) do
            mk("Frame", {
                Size = UDim2.fromOffset(11, 2),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Rotation = rot,
                BackgroundColor3 = T.text,
                BorderSizePixel = 0,
                ZIndex = 15,
            }, b)
        end
    end

    b.MouseEnter:Connect(function() tw(s, 0.12, { Color = UI.accent, Transparency = 0 }) end)
    b.MouseLeave:Connect(function() tw(s, 0.12, { Color = T.line, Transparency = 0.2 }) end)
    b.MouseButton1Click:Connect(onClick)
    return b
end

local closeBtn = winBtn(-34, "close", function()
    -- X closes the script completely: everything is turned off and removed.
    unloadScript()
end)

local minBtn = winBtn(-64, "min", function()
    closeMenu(false)
end)

local TABBAR_H = 50
local STATUS_H = 0

-- Top navigation bar (replaces the old left sidebar).
local sidebar = mk("Frame", {
    Size = UDim2.new(1, 0, 0, TABBAR_H),
    Position = UDim2.fromOffset(0, HEADER_H),
    BackgroundColor3 = T.panel,
    BackgroundTransparency = PANEL_TRANSPARENCY + 0.2,
    BorderSizePixel = 0,
    ClipsDescendants = true,
    ZIndex = 11,
}, main)
bgTargets[#bgTargets + 1] = { obj = sidebar, key = "panel" }

mk("Frame", {
    Size = UDim2.new(1, 0, 0, 1),
    Position = UDim2.new(0, 0, 1, -1),
    BackgroundColor3 = T.line,
    BorderSizePixel = 0,
    ZIndex = 12,
}, sidebar)

local accentPreviewBtn, accentHex, menuKeyBtn, cfgScroll
local currentTab = nil
local capturingMenuKey = false

local function applyScale()
    if mainScale then mainScale.Scale = (UI.scale / 100) * fitScale end
end

local function applyCorner()
    local factor = UI.corner / 18
    for _, item in ipairs(cornerRegistry) do
        local v = math.clamp(math.floor(item.base * factor + 0.5), 0, 36)
        item.corner.CornerRadius = UDim.new(0, v)
    end
end

local function applyTransparency()
    if main then main.BackgroundTransparency = 1 - (UI.bgOpacity / 100) end
    for _, card in ipairs(cardTargets) do
        if card and card.Parent then
            card.BackgroundTransparency = 1 - (UI.cardOpacity / 100)
        end
    end
end

local function applyTheme()
    if not UI.accent then UI.accent = Color3.fromRGB(24, 118, 219) end
    T.lime = UI.accent

    if mainStroke then
        mainStroke.Color = WHITE
        if UI.theme == "Neon" then
            mainStrokeGrad.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 50, 135)),
                ColorSequenceKeypoint.new(0.5, Color3.fromRGB(130, 50, 255)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 50, 135)),
            })
        else
            mainStrokeGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
        end
    end
    if headerGrad then headerGrad.Color = ColorSequence.new(UI.accent, ACCENT2) end
    for _, b in ipairs(blobs or {}) do
        if b.obj then b.obj.BackgroundColor3 = (b.id == 1) and UI.accent or ACCENT2 end
    end
    if accentPreviewBtn then accentPreviewBtn.BackgroundColor3 = UI.accent end
    if accentHex then accentHex.Text = hex(UI.accent) end

    for _, t in ipairs(toggleTargets) do pcall(t.apply, t.isOn(), true) end
    for _, fn in ipairs(sliderTargets) do pcall(fn) end
    for _, fn in ipairs(themeCallbacks) do pcall(fn) end

    for tid, data in pairs(tabButtons) do
        local active = (currentTab == tid)
        if active then
            data.bg.BackgroundColor3 = UI.accent:Lerp(T.bg, 0.78)
            data.bg.BackgroundTransparency = 0.1
            data.label.TextColor3 = UI.accent
            for _, p in ipairs(data.iconParts) do p.obj[p.prop] = UI.accent end
        else
            data.bg.BackgroundColor3 = T.panel
            data.bg.BackgroundTransparency = 1
            data.label.TextColor3 = T.sub
            for _, p in ipairs(data.iconParts) do p.obj[p.prop] = T.sub end
        end
        data.bar.BackgroundColor3 = UI.accent
    end

    if cfgScroll then cfgScroll.ScrollBarImageColor3 = UI.accent end
end

local function applyWindowColors()
    for _, item in ipairs(bgTargets) do
        if item.obj and item.obj.Parent then
            item.obj.BackgroundColor3 = T[item.key]
        end
    end
end

local function applyThemePreset(name)
    local th = THEMES[name]
    if not th then return end
    UI.theme = name
    T.bg = th.bg
    T.panel = th.panel
    T.card = th.card
    T.card2 = th.card2
    T.line = th.line
    applyWindowColors()
    applyTheme()
end

local function applyAllUI()
    applyScale()
    applyCorner()
    applyTransparency()
    applyWindowColors()
    applyTheme()
end

local CONTENT_X = 0
local CONTENT_Y = HEADER_H + TABBAR_H
local CONTENT_W = W
local CONTENT_H = H - HEADER_H - TABBAR_H - STATUS_H

-- ===== Bind notifications: top toast with a progress bar =====
do
    local TOAST_W, TOAST_H, TOAST_TIME = 260, 58, 2.4
    local toastOpen = UDim2.new(0.5, 0, 0, 46)
    local toastClosed = UDim2.new(0.5, 0, 0, -90)
    local toast = mk("Frame", {
        Name = "ZenithToast",
        Size = UDim2.fromOffset(TOAST_W, TOAST_H),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = toastClosed,
        BackgroundColor3 = T.card,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 60,
    }, gui)
    corner(toast, 14)
    local toastStroke = stroke(toast, UI.accent, 1.4, 0.25)

    local glow = mk("Frame", {
        Size = UDim2.fromOffset(4, TOAST_H - 18),
        Position = UDim2.fromOffset(8, 9),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        ZIndex = 62,
    }, toast)
    corner(glow, UDim.new(1, 0))

    local titleL = mk("TextLabel", {
        Size = UDim2.new(1, -92, 0, 18),
        Position = UDim2.fromOffset(22, 8),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 62,
    }, toast)

    local stateL = mk("TextLabel", {
        Size = UDim2.new(1, -92, 0, 14),
        Position = UDim2.fromOffset(22, 26),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = UI.accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 62,
    }, toast)

    local keyBox = mk("Frame", {
        Size = UDim2.fromOffset(34, 34),
        Position = UDim2.new(1, -46, 0, 8),
        BackgroundColor3 = UI.accent,
        BackgroundTransparency = 0.86,
        BorderSizePixel = 0,
        ZIndex = 62,
    }, toast)
    corner(keyBox, 9)
    local keyStroke = stroke(keyBox, UI.accent, 1.2, 0.35)

    local keyL = mk("TextLabel", {
        Size = UDim2.new(1, -4, 1, -4),
        Position = UDim2.fromOffset(2, 2),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = UI.accent,
        Font = Enum.Font.GothamBlack,
        TextSize = 11,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Center,
        TextYAlignment = Enum.TextYAlignment.Center,
        ZIndex = 63,
    }, keyBox)
    mk("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 6 }, keyL)

    local barBg = mk("Frame", {
        Size = UDim2.new(1, -28, 0, 4),
        Position = UDim2.new(0, 14, 1, -10),
        BackgroundColor3 = T.line,
        BackgroundTransparency = 0.35,
        BorderSizePixel = 0,
        ZIndex = 62,
    }, toast)
    corner(barBg, UDim.new(1, 0))

    local barFill = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        ZIndex = 63,
    }, barBg)
    corner(barFill, UDim.new(1, 0))
    local barGrad = Instance.new("UIGradient")
    barGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
    barGrad.Parent = barFill

    themeCallbacks[#themeCallbacks + 1] = function()
        toast.BackgroundColor3 = T.card
        barBg.BackgroundColor3 = T.line
        toastStroke.Color = UI.accent
        glow.BackgroundColor3 = UI.accent
        stateL.TextColor3 = UI.accent
        keyBox.BackgroundColor3 = UI.accent
        keyStroke.Color = UI.accent
        keyL.TextColor3 = UI.accent
        barFill.BackgroundColor3 = UI.accent
        barGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
    end

    local toastToken = 0
    local toastActive = false
    local toastT = 0

    function showBindToast(titleText, stateText, keyText)
        if UNLOADED then return end
        toastToken += 1
        local wasVisible = toastActive and toast.Visible
        toastActive = true
        toastT = 0
        titleL.Text = titleText or ""
        stateL.Text = stateText or ""
        keyL.Text = keyText or ""
        toast.BackgroundColor3 = T.card
        toastStroke.Color = UI.accent
        barBg.BackgroundColor3 = T.line
        glow.BackgroundColor3 = UI.accent
        stateL.TextColor3 = UI.accent
        barFill.BackgroundColor3 = UI.accent
        barGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
        keyBox.BackgroundColor3 = UI.accent
        keyStroke.Color = UI.accent
        keyL.TextColor3 = UI.accent
        barFill.Size = UDim2.new(1, 0, 1, 0)
        toast.Visible = true
        if not wasVisible then toast.Position = toastClosed end
        if UI.animations then
            tw(toast, 0.3, { Position = toastOpen }, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        else
            toast.Position = toastOpen
        end
    end

    RunSrv.RenderStepped:Connect(function(dt)
        if not toastActive or UNLOADED then return end
        toastT += dt
        local p = math.clamp(1 - toastT / TOAST_TIME, 0, 1)
        barFill.Size = UDim2.new(p, 0, 1, 0)
        if toastT >= TOAST_TIME then
            toastActive = false
            local token = toastToken
            if UI.animations then
                tw(toast, 0.22, { Position = toastClosed }, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
                task.delay(0.24, function()
                    if token == toastToken and not toastActive then toast.Visible = false end
                end)
            else
                toast.Position = toastClosed
                toast.Visible = false
            end
        end
    end)
end

-- ===== Top bar: script name, FPS, ping, server ID =====
do
    local BAR_W, BAR_H = 498, 30
    local bar = mk("Frame", {
        Name = "ZenithTopBar",
        Size = UDim2.fromOffset(BAR_W, BAR_H),
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 0, 8),
        BackgroundColor3 = T.card,
        BackgroundTransparency = 0.12,
        BorderSizePixel = 0,
        ZIndex = 70,
    }, gui)
    corner(bar, 15)
    local barGrad = Instance.new("UIGradient")
    barGrad.Rotation = 90
    barGrad.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.84, 0.86, 0.96))
    barGrad.Parent = bar
    local barStroke = stroke(bar, UI.accent, 1.2, 0.45)

    local badge = mk("Frame", {
        Size = UDim2.fromOffset(18, 18),
        Position = UDim2.fromOffset(9, 6),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        ZIndex = 71,
    }, bar)
    corner(badge, 6)
    local badgeGrad = Instance.new("UIGradient")
    badgeGrad.Rotation = 135
    badgeGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
    badgeGrad.Parent = badge
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "Z",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBlack,
        TextSize = 11,
        ZIndex = 72,
    }, badge)

    local nameL = mk("TextLabel", {
        Size = UDim2.fromOffset(58, BAR_H),
        Position = UDim2.fromOffset(33, 0),
        BackgroundTransparency = 1,
        Text = "ZENITH",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 71,
    }, bar)

    local seps = {}
    local function addSep(x)
        local s = mk("Frame", {
            Size = UDim2.fromOffset(1, 16),
            Position = UDim2.fromOffset(x, 7),
            BackgroundColor3 = T.line,
            BorderSizePixel = 0,
            ZIndex = 71,
        }, bar)
        seps[#seps + 1] = s
    end

    local caps, vals = {}, {}
    local function addCap(x, w, text)
        local l = mk("TextLabel", {
            Size = UDim2.fromOffset(w, BAR_H),
            Position = UDim2.fromOffset(x, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = T.sub,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 71,
        }, bar)
        caps[#caps + 1] = l
        return l
    end
    local function addVal(x, w, text)
        local l = mk("TextLabel", {
            Size = UDim2.fromOffset(w, BAR_H),
            Position = UDim2.fromOffset(x, 0),
            BackgroundTransparency = 1,
            Text = text,
            TextColor3 = T.text,
            Font = Enum.Font.GothamBlack,
            TextSize = 11,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 71,
        }, bar)
        vals[#vals + 1] = l
        return l
    end

    addSep(98)
    addCap(108, 26, "FPS")
    local fpsL = addVal(136, 32, "--")
    addSep(174)
    addCap(184, 36, "PING")
    local pingL = addVal(222, 68, "-- ms")
    addSep(298)
    addCap(308, 50, "SERVER ID")
    local sid = tostring(game.JobId or "")
    local idText = (#sid > 0) and sid:sub(1, 8) or "LOCAL"
    local idL = addVal(364, 88, idText)
    -- Click the server ID area to copy the full JobId to the clipboard.
    local copySrvBtn = mk("TextButton", {
        Name = "ZenithCopyServerId",
        Size = UDim2.fromOffset(160, BAR_H - 4),
        Position = UDim2.fromOffset(298, 2),
        BackgroundColor3 = UI.accent,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 73,
    }, bar)
    corner(copySrvBtn, 10)
    copySrvBtn.MouseEnter:Connect(function() copySrvBtn.BackgroundTransparency = 0.86 end)
    copySrvBtn.MouseLeave:Connect(function() copySrvBtn.BackgroundTransparency = 1 end)
    copySrvBtn.MouseButton1Click:Connect(function()
        local okClip = false
        if type(setclipboard) == "function" then
            okClip = pcall(setclipboard, sid)
        end
        if not okClip then
            pcall(function() if toclipboard then toclipboard(sid) end end)
        end
        if showBindToast then
            showBindToast(tr("Server ID"), okClip and tr("Copied") or tostring(game.JobId), idText)
        end
    end)

    -- Menu open button at the right end of the top bar: a square four-corners (⛶) icon.
    local openBtn = mk("TextButton", {
        Name = "ZenithOpenMenuButton",
        Size = UDim2.fromOffset(24, 22),
        Position = UDim2.fromOffset(BAR_W - 30, 4),
        BackgroundColor3 = UI.accent,
        BackgroundTransparency = 0.84,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 74,
    }, bar)
    corner(openBtn, 7)
    local openStroke = stroke(openBtn, UI.accent, 1, 0.35)
    local openParts = {}
    for _, c in ipairs({ { 5, 5, 1, 1 }, { 19, 5, -1, 1 }, { 5, 17, 1, -1 }, { 19, 17, -1, -1 } }) do
        local cx, cy, sx, sy = c[1], c[2], c[3], c[4]
        local h = mk("Frame", {
            Size = UDim2.fromOffset(5, 2),
            Position = UDim2.fromOffset(sx > 0 and cx or cx - 5, sy > 0 and cy or cy - 2),
            BackgroundColor3 = UI.accent,
            BorderSizePixel = 0,
            ZIndex = 75,
        }, openBtn)
        corner(h, 1)
        local v = mk("Frame", {
            Size = UDim2.fromOffset(2, 5),
            Position = UDim2.fromOffset(sx > 0 and cx or cx - 2, sy > 0 and cy or cy - 5),
            BackgroundColor3 = UI.accent,
            BorderSizePixel = 0,
            ZIndex = 75,
        }, openBtn)
        corner(v, 1)
        openParts[#openParts + 1] = h
        openParts[#openParts + 1] = v
    end
    openBtn.MouseEnter:Connect(function() openBtn.BackgroundTransparency = 0.7 end)
    openBtn.MouseLeave:Connect(function() openBtn.BackgroundTransparency = 0.84 end)
    openBtn.MouseButton1Click:Connect(function()
        if main.Visible then closeMenu(false) else openMenu() end
    end)

    themeCallbacks[#themeCallbacks + 1] = function()
        bar.BackgroundColor3 = T.card
        barStroke.Color = UI.accent
        badge.BackgroundColor3 = UI.accent
        badgeGrad.Color = ColorSequence.new(UI.accent, ACCENT2)
        nameL.TextColor3 = T.text
        for _, s in ipairs(seps) do s.BackgroundColor3 = T.line end
        for _, c in ipairs(caps) do c.TextColor3 = T.sub end
        for _, v in ipairs(vals) do v.TextColor3 = T.text end
        copySrvBtn.BackgroundColor3 = UI.accent
        openBtn.BackgroundColor3 = UI.accent
        openStroke.Color = UI.accent
        for _, p in ipairs(openParts) do p.BackgroundColor3 = UI.accent end
    end

    -- Full server ID (the bar shows only the first 8 characters).
    ZenithServerId = sid

    local frames, acc, pingAcc, pingDone = 0, 0, 0, false
    RunSrv.RenderStepped:Connect(function(dt)
        if UNLOADED then return end
        frames += 1
        acc += dt
        pingAcc += dt
        if acc >= 0.5 then
            local fps = math.floor(frames / acc + 0.5)
            fpsL.Text = tostring(fps)
            frames, acc = 0, 0
        end
        if pingAcc >= 0.25 or not pingDone then
            pingAcc = 0
            local ms = nil
            -- Method 1: Roblox Stats ping (works in most executors).
            local okS, stats = pcall(function() return game:GetService("Stats") end)
            if okS and stats then
                local okP, v = pcall(function()
                    local net = stats:FindFirstChild("Network")
                    return net and net.ServerStatsItem["Data Ping"]:GetValue()
                end)
                if okP and type(v) == "number" and v > 0 then ms = v end
            end
            -- Method 2: Players:GetNetworkPing (returns seconds).
            if not ms then
                local ok, p = pcall(function() return Players:GetNetworkPing() end)
                if ok and type(p) == "number" and p > 0 then ms = p * 1000 end
            end
            -- Method 3: local player ping (returns seconds).
            if not ms then
                local ok, p = pcall(function() return plr:GetNetworkPing() end)
                if ok and type(p) == "number" and p > 0 then ms = p * 1000 end
            end
            if ms then
                pingL.Text = tostring(math.floor(ms + 0.5)) .. " ms"
                pingDone = true
            elseif not pingDone then
                pingL.Text = "n/a"
            end
        end
    end)
end
