-- ===== src/08_settings.lua =====
local refreshBindButtons

-- Small keybind row placed inside each script tab.
local function makeBindRow(title, key)
    local row = mk("Frame", { Size = UDim2.new(1, 0, 0, 34), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, -110, 1, 0),
        BackgroundTransparency = 1,
        Text = title,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)
    local btn = mk("TextButton", {
        Size = UDim2.fromOffset(92, 26),
        Position = UDim2.new(1, -96, 0, 4),
        BackgroundColor3 = Color3.fromRGB(24, 32, 54),
        BorderSizePixel = 0,
        Text = BINDS[key] and BINDS[key].Name or "None",
        TextColor3 = UI.accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 24,
    }, row)
    corner(btn, 8)
    stroke(btn, T.line, 1, 0.3)
    btn.MouseButton1Click:Connect(function()
        capturingBindKey = key
        btn.Text = "..."
    end)
    bindButtons[key] = { btn = btn }
    return row
end

refreshBindButtons = function()
    for key, item in pairs(bindButtons) do
        if BINDS[key] then
            if item.desc then
                item.desc.Text = tr(item.base)
                if item.btn then item.btn.Text = bindSquareText(BINDS[key].Name) end
            elseif item.btn then
                item.btn.Text = BINDS[key].Name
            end
        end
    end
end

-- Overview
do
    local sf = makeScrollTab("overview")
    makeHeader(sf, "Overview", "Zenith Menu - quick summary")
    local c1 = makeCard(sf, "Zenith Menu", "Stand-alone Roblox UI library: window, tabs, cards, toggles, sliders, buttons, color picker, search and themes. See the Components tab for examples. Tune everything in Settings.", true)
    c1.LayoutOrder = 2
    local c2 = makeCard(sf, "Ready", "Press the toggle key or mouse button to hide/show this menu. Rebind it in Settings.", false)
    c2.LayoutOrder = 3
end
-- Settings
do
    local sf = makeScrollTab("settings")
    makeHeader(sf, "Settings", "Menu look, theme, language and menu key")

    makeListCard(sf, 2, {
        makeSliderRow("UI Scale (%)", 70, 130, UI.scale, function(v)
            UI.scale = v; applyScale()
        end, "UI_scale"),
        makeSliderRow("Corner Radius", 0, 24, UI.corner, function(v)
            UI.corner = v; applyCorner()
        end, "UI_corner"),
        makeSliderRow("Background Opacity (%)", 0, 100, UI.bgOpacity, function(v)
            UI.bgOpacity = v; applyTransparency()
        end, "UI_bg"),
        makeSliderRow("Card Opacity (%)", 0, 100, UI.cardOpacity, function(v)
            UI.cardOpacity = v; applyTransparency()
        end, "UI_card"),
        makeToggleRow("Animations", "Enable smooth UI tweens and hover effects.", UI.animations, function(v)
            UI.animations = v; applyAllUI()
        end, "UI_anim"),
        makeToggleRow("Smooth Drag", "Use inertia when moving the window.", UI.smoothDrag, function(v)
            UI.smoothDrag = v
        end, "UI_smooth"),
        makeToggleRow("Glow Effects", "Header gradient, card hover glow and border shimmer.", UI.effects, function(v)
            UI.effects = v
        end, "UI_effects"),
        makeToggleRow("Space Background", "Quiet starfield and faint nebula behind the menu.", UI.space, function(v)
            UI.space = v
            if spRoot then spRoot.Visible = v end
        end, "UI_space"),
        makeToggleRow("Animated Accent", "Slowly cycles the accent color through all hues.", UI.accentAnim, function(v)
            UI.accentAnim = v
        end, "UI_rainbow"),
        makeSliderRow("Accent Speed", 1, 100, UI.accentSpeed, function(v)
            UI.accentSpeed = v
        end, "UI_rainbowspeed"),
    }, "Interface")

    -- Status HUD toggle lives in the Interface card above; this row is added there.
    local presetsRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 74), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, -260, 0, 18),
        BackgroundTransparency = 1,
        Text = "Accent Presets",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, presetsRow)
    local swatchCont = mk("Frame", {
        Size = UDim2.fromOffset(240, 62),
        Position = UDim2.new(1, -240, 0, 18),
        BackgroundTransparency = 1,
        ZIndex = 23,
    }, presetsRow)
    local swatches = {
        Color3.fromRGB(24, 118, 219),
        Color3.fromRGB(0, 150, 255),
        Color3.fromRGB(72, 214, 255),
        Color3.fromRGB(168, 92, 255),
        Color3.fromRGB(255, 105, 180),
        Color3.fromRGB(102, 126, 255),
        Color3.fromRGB(255, 170, 70),
        Color3.fromRGB(240, 242, 248),
        Color3.fromRGB(46, 204, 113),
        Color3.fromRGB(235, 64, 82),
        Color3.fromRGB(245, 197, 66),
        Color3.fromRGB(138, 92, 255),
        Color3.fromRGB(20, 190, 170),
        Color3.fromRGB(255, 120, 90),
        Color3.fromRGB(150, 220, 80),
        Color3.fromRGB(120, 130, 150),
    }
    for i, col in ipairs(swatches) do
        local colIdx = (i - 1) % 8
        local rowIdx = math.floor((i - 1) / 8)
        local sb = mk("TextButton", {
            Size = UDim2.fromOffset(24, 24),
            Position = UDim2.fromOffset(colIdx * 30, rowIdx * 32),
            BackgroundColor3 = col,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 24,
        }, swatchCont)
        corner(sb, 7)
        stroke(sb, T.line, 1, 0.3)
        local sc = mk("UIScale", { Scale = 1 }, sb)
        sb.MouseEnter:Connect(function() tw(sc, 0.14, { Scale = 1.18 }, Enum.EasingStyle.Back) end)
        sb.MouseLeave:Connect(function() tw(sc, 0.14, { Scale = 1 }) end)
        sb.MouseButton1Click:Connect(function()
            UI.accent = col
            T.lime = col
            tw(sc, 0.2, { Scale = 1.28 }, Enum.EasingStyle.Back)
            task.delay(0.2, function() tw(sc, 0.16, { Scale = 1 }) end)
            applyAllUI()
        end)
    end

    local customRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, -150, 1, 0),
        BackgroundTransparency = 1,
        Text = "Custom Accent",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, customRow)

    accentHex = mk("TextLabel", {
        Size = UDim2.fromOffset(60, 20),
        Position = UDim2.new(1, -112, 0, 10),
        BackgroundTransparency = 1,
        Text = hex(UI.accent),
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        ZIndex = 23,
    }, customRow)

    accentPreviewBtn = mk("TextButton", {
        Size = UDim2.fromOffset(44, 24),
        Position = UDim2.new(1, -48, 0, 8),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 24,
    }, customRow)
    corner(accentPreviewBtn, 6)
    stroke(accentPreviewBtn, T.line, 1.3, 0)
    accentPreviewBtn.MouseButton1Click:Connect(openAccentPicker)

    makeListCard(sf, 4, { presetsRow, customRow }, "Accent Color")

    -- Window themes
    local themeOrder = { "Neon", "Dark", "Midnight", "Ocean", "Crimson", "Carbon" }
    local themeButtons = {}
    local themeRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 62), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 18),
        BackgroundTransparency = 1,
        Text = "Window Theme",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, themeRow)
    local function refreshThemeButtons()
        for _, item in ipairs(themeButtons) do
            local active = (UI.theme == item.name)
            item.btn.BackgroundColor3 = active and UI.accent:Lerp(T.bg, 0.78) or T.card2
            item.btn.TextColor3 = active and UI.accent or T.text
            item.stroke.Color = active and UI.accent or T.line
            item.stroke.Transparency = active and 0.15 or 0.35
        end
    end
    for i, name in ipairs(themeOrder) do
        local b = mk("TextButton", {
            Size = UDim2.new(1 / #themeOrder, -4, 0, 28),
            Position = UDim2.new((i - 1) / #themeOrder, 0, 0, 28),
            BackgroundColor3 = T.card2,
            BorderSizePixel = 0,
            Text = name,
            TextColor3 = T.text,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            AutoButtonColor = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 24,
        }, themeRow)
        corner(b, 8)
        local bSt = stroke(b, T.line, 1, 0.35)
        local bScale = mk("UIScale", { Scale = 1 }, b)
        themeButtons[#themeButtons + 1] = { name = name, btn = b, stroke = bSt }
        b.MouseEnter:Connect(function()
            tw(bScale, 0.14, { Scale = 1.04 }, Enum.EasingStyle.Back)
            if UI.theme ~= name then tw(bSt, 0.12, { Color = UI.accent, Transparency = 0.2 }) end
        end)
        b.MouseLeave:Connect(function()
            tw(bScale, 0.14, { Scale = 1 })
            if UI.theme ~= name then tw(bSt, 0.12, { Color = T.line, Transparency = 0.35 }) end
        end)
        b.MouseButton1Click:Connect(function()
            applyThemePreset(name)
            refreshThemeButtons()
        end)
    end
    themeCallbacks[#themeCallbacks + 1] = refreshThemeButtons
    refreshThemeButtons()
    makeListCard(sf, 3, { themeRow }, "Window Theme")

    local keyRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 40), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, -120, 1, 0),
        BackgroundTransparency = 1,
        Text = "Menu Toggle Bind",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, keyRow)

    menuKeyBtn = mk("TextButton", {
        Size = UDim2.fromOffset(100, 26),
        Position = UDim2.new(1, -104, 0, 7),
        BackgroundColor3 = Color3.fromRGB(24, 32, 54),
        BorderSizePixel = 0,
        Text = bindDisplay(UI.toggleBind),
        TextColor3 = UI.accent,
        Font = Enum.Font.GothamBold,
        TextSize = 10,
        AutoButtonColor = false,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 24,
    }, keyRow)
    corner(menuKeyBtn, 7)
    stroke(menuKeyBtn, T.line, 1, 0.3)
    menuKeyBtn.MouseButton1Click:Connect(function()
        capturingMenuKey = true
        menuKeyBtn.Text = "..."
    end)

    local langRow = mk("Frame", { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1, ZIndex = 22 })
    mk("TextLabel", {
        Size = UDim2.new(1, -190, 1, 0),
        BackgroundTransparency = 1,
        Text = "Language",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, langRow)
    local langBtns = {}
    local function refreshLangButtons()
        for _, it in ipairs(langBtns) do
            local active = (UI.lang == it.code)
            it.btn.BackgroundColor3 = active and UI.accent:Lerp(T.bg, 0.78) or T.card2
            it.btn.TextColor3 = active and UI.accent or T.text
            it.stroke.Color = active and UI.accent or T.line
            it.stroke.Transparency = active and 0.15 or 0.35
        end
    end
    for i, item in ipairs({ { code = "en", label = "English" }, { code = "ru", label = "Русский" } }) do
        local b = mk("TextButton", {
            Size = UDim2.fromOffset(86, 28),
            Position = UDim2.new(1, -178 + (i - 1) * 90, 0, 4),
            BackgroundColor3 = T.card2,
            BorderSizePixel = 0,
            Text = item.label,
            TextColor3 = T.text,
            Font = Enum.Font.GothamBold,
            TextSize = 10,
            AutoButtonColor = false,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 24,
        }, langRow)
        corner(b, 8)
        local bSt = stroke(b, T.line, 1, 0.35)
        langBtns[#langBtns + 1] = { code = item.code, btn = b, stroke = bSt }
        b.MouseButton1Click:Connect(function()
            setLanguage(item.code)
            refreshLangButtons()
            if refreshBindButtons then refreshBindButtons() end
            if menuKeyBtn then menuKeyBtn.Text = bindDisplay(UI.toggleBind) end
        end)
    end
    refreshLangButtons()

    makeListCard(sf, 5, { langRow, keyRow }, "Language & Menu Key")

    makeListCard(sf, 6, {
        makeButtonRow("Unload Menu", "Close the menu and remove Zenith from this session.", "Unload", function()
            unloadScript()
        end),
    }, "Menu")
end


-- Sidebar buttons (all tabs share the bar width)
local TAB_GAP = 4
local TAB_W = math.floor((W - 16 - (#tabs - 1) * TAB_GAP) / #tabs)
for i, t in ipairs(tabs) do
    local cont = mk("Frame", {
        Size = UDim2.fromOffset(TAB_W, 36),
        Position = UDim2.fromOffset(8 + (i - 1) * (TAB_W + TAB_GAP), 7),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
        ZIndex = 14,
    }, sidebar)

    local bar = mk("Frame", {
        Size = UDim2.new(0, 0, 0, 3),
        Position = UDim2.new(0.5, 0, 1, -3),
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        ZIndex = 16,
    }, cont)
    corner(bar, UDim.new(1, 0))

    local btn = mk("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        Position = UDim2.fromOffset(0, 0),
        BackgroundColor3 = T.panel,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = true,
        ZIndex = 15,
    }, cont)
    corner(btn, 12)

    local iconWrap = mk("Frame", {
        Size = UDim2.fromOffset(20, 20),
        Position = UDim2.fromOffset(7, 8),
        BackgroundTransparency = 1,
        ZIndex = 17,
    }, btn)

    local iconRoot, iconParts = makeIcon(t.icon, iconWrap)
    local iconScale = mk("UIScale", { Scale = 1 }, iconWrap)

    local label = mk("TextLabel", {
        Size = UDim2.new(1, -30, 1, 0),
        Position = UDim2.fromOffset(28, 0),
        BackgroundTransparency = 1,
        Text = t.label,
        TextColor3 = T.sub,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextScaled = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 17,
    }, btn)
    mk("UITextSizeConstraint", {
        MaxTextSize = 12,
        MinTextSize = 8,
    }, label)

    tabButtons[t.id] = {
        cont = cont, bg = btn, bgStroke = stroke(btn, UI.accent, 1, 1), bar = bar,
        label = label, iconParts = iconParts, iconScale = iconScale,
    }

    btn.MouseEnter:Connect(function()
        if currentTab ~= t.id then
            tw(btn, 0.12, { BackgroundTransparency = 0.55, BackgroundColor3 = T.card2 })
            tw(label, 0.12, { TextColor3 = T.text })
            tw(iconScale, 0.2, { Scale = 1.08 }, Enum.EasingStyle.Back)
        end
    end)
    btn.MouseLeave:Connect(function()
        if currentTab ~= t.id then
            tw(btn, 0.12, { BackgroundTransparency = 1 })
            tw(label, 0.12, { TextColor3 = T.sub })
            tw(iconScale, 0.2, { Scale = 1 })
        end
    end)
    btn.MouseButton1Click:Connect(function()
        setContent(t.id)
    end)
end

-- Drag
local dragging = false
local dragScale = 1
local dragStartMouse = Vector2.zero
local dragStartPos = Vector2.zero
local targetPos = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
local smoothPos = targetPos

local function currentScale()
    local s = mainScale and mainScale.Scale or 1
    if s <= 0 then s = 1 end
    return s
end

local function clampPos(x, y)
    local vp = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local s = main.AbsoluteSize
    return math.clamp(x, -s.X + 100, vp.X - 100), math.clamp(y, 0, vp.Y - 40)
end

header.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragScale = currentScale()
        dragStartMouse = Vector2.new(i.Position.X, i.Position.Y)
        dragStartPos = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
        targetPos = dragStartPos
        smoothPos = dragStartPos
    end
end)
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)
UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local nx, ny = clampPos(
            dragStartPos.X + (i.Position.X - dragStartMouse.X) / dragScale,
            dragStartPos.Y + (i.Position.Y - dragStartMouse.Y) / dragScale
        )
        targetPos = Vector2.new(nx, ny)
    end
end)

RunSrv.RenderStepped:Connect(function(dt)
    if not main.Visible then return end
    if not dragging then
        -- Keep in sync if the window position was changed from outside (mobile fit).
        local cur = Vector2.new(main.Position.X.Offset, main.Position.Y.Offset)
        if math.abs(cur.X - math.floor(smoothPos.X)) > 1 or math.abs(cur.Y - math.floor(smoothPos.Y)) > 1 then
            targetPos = cur
            smoothPos = cur
        end
        if smoothPos == targetPos then return end
    end
    if not UI.smoothDrag or dragging then
        -- Direct follow while dragging: the header stays under the finger or cursor.
        smoothPos = targetPos
        main.Position = UDim2.fromOffset(math.floor(smoothPos.X), math.floor(smoothPos.Y))
        return
    end
    local dx, dy = targetPos.X - smoothPos.X, targetPos.Y - smoothPos.Y
    if math.abs(dx) < 0.1 and math.abs(dy) < 0.1 then
        smoothPos = targetPos
        main.Position = UDim2.fromOffset(math.floor(smoothPos.X), math.floor(smoothPos.Y))
        return
    end
    local a = 1 - math.exp(-dt * 24)
    smoothPos = smoothPos:Lerp(targetPos, a)
    main.Position = UDim2.fromOffset(smoothPos.X, smoothPos.Y)
end)

-- ===== Space background (cosmic minimalism) =====
do
    spRoot = mk("Frame", {
        Name = "SpaceBackground",
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Visible = UI.space,
        ZIndex = 2,
    }, main)

    local nebulas = {}
    local function nebula(w, h, x, y, rot, c1, c2, stops, z)
        local f = mk("Frame", {
            Size = UDim2.fromOffset(w, h),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(x, 0, y, 0),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            Rotation = rot,
            ZIndex = z,
        }, spRoot)
        local g = Instance.new("UIGradient")
        g.Rotation = 0
        g.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, T.bg),
            ColorSequenceKeypoint.new(0.35, c1),
            ColorSequenceKeypoint.new(0.65, c2),
            ColorSequenceKeypoint.new(1, T.bg),
        })
        local pts = {}
        for _, st in ipairs(stops) do
            pts[#pts + 1] = NumberSequenceKeypoint.new(st[1], st[2])
        end
        g.Transparency = NumberSequence.new(pts)
        g.Parent = f
        nebulas[#nebulas + 1] = { frame = f, c1 = c1, c2 = c2, stops = stops }
        return f
    end

    -- Faint galaxy band
    nebula(980, 250, 0.36, 0.36, 18, Color3.fromRGB(40, 58, 132), Color3.fromRGB(96, 58, 156), {
        { 0, 1 }, { 0.2, 0.86 }, { 0.42, 0.66 }, { 0.62, 0.80 }, { 0.82, 0.93 }, { 1, 1 },
    }, 2)
    -- Soft deep-space haze in the corner
    nebula(560, 420, 0.88, 0.90, -34, Color3.fromRGB(24, 74, 104), Color3.fromRGB(58, 46, 132), {
        { 0, 1 }, { 0.35, 0.93 }, { 0.55, 0.86 }, { 0.8, 0.95 }, { 1, 1 },
    }, 2)

    -- Stars
    spStars = {}
    local rng = Random.new(20261)
    local tints = {
        Color3.fromRGB(255, 255, 255),
        Color3.fromRGB(206, 222, 255),
        Color3.fromRGB(255, 236, 214),
    }
    for i = 1, 120 do
        local big = rng:NextNumber() < 0.10
        local size = big and rng:NextNumber(2.2, 3.0) or rng:NextNumber(1.0, 1.8)
        local sx, sy
        if i <= 48 then
            sx = rng:NextNumber(0, W)
            local lineY = 82 + sx * 0.325
            sy = math.clamp(lineY + (rng:NextNumber() + rng:NextNumber() + rng:NextNumber() - 1.5) * 26, 3, H - 3)
        else
            sx = rng:NextNumber(3, W - 3)
            sy = rng:NextNumber(3, H - 3)
        end
        local star = mk("Frame", {
            Size = UDim2.fromOffset(size, size),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(sx, sy),
            BackgroundColor3 = tints[rng:NextInteger(1, #tints)],
            BorderSizePixel = 0,
            ZIndex = 3,
        }, spRoot)
        corner(star, UDim.new(1, 0))
        local baseTr = big and rng:NextNumber(0.05, 0.25) or rng:NextNumber(0.25, 0.72)
        star.BackgroundTransparency = baseTr
        spStars[#spStars + 1] = {
            obj = star,
            base = baseTr,
            amp = big and rng:NextNumber(0.10, 0.2) or rng:NextNumber(0.18, 0.38),
            phase = rng:NextNumber(0, math.pi * 2),
            speed = rng:NextNumber(0.4, 1.6),
        }
    end

    -- Rare shooting star
    spShoot = mk("Frame", {
        Size = UDim2.fromOffset(46, 2),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromOffset(-60, 40),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        Rotation = 25,
        ZIndex = 4,
        Visible = false,
    }, spRoot)
    corner(spShoot, UDim.new(1, 0))
    local sg = Instance.new("UIGradient")
    sg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.35, 0.2),
        NumberSequenceKeypoint.new(1, 1),
    })
    sg.Parent = spShoot

    themeCallbacks[#themeCallbacks + 1] = function()
        for _, n in ipairs(nebulas) do
            local g = n.frame:FindFirstChildOfClass("UIGradient")
            if g then
                g.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, T.bg),
                    ColorSequenceKeypoint.new(0.35, n.c1),
                    ColorSequenceKeypoint.new(0.65, n.c2),
                    ColorSequenceKeypoint.new(1, T.bg),
                })
            end
        end
    end
end

local spTime = 0
local spShotT = 0
RunSrv.RenderStepped:Connect(function(dt)
    if not spRoot or not spRoot.Visible or not main.Visible then return end
    spTime += dt
    local fx = UI.animations and UI.effects
    for _, st in ipairs(spStars) do
        if fx then
            st.obj.BackgroundTransparency = math.clamp(st.base + math.sin(spTime * st.speed + st.phase) * st.amp, 0, 1)
        else
            st.obj.BackgroundTransparency = st.base
        end
    end
    if fx then
        spShotT += dt
        local cycle = 8.5
        local idx = math.floor(spShotT / cycle)
        local pr = (spShotT % cycle) / 1.15
        if pr <= 1 then
            local sx = -40 + ((idx * 173) % 520)
            local sy = 6 + ((idx * 97) % 150)
            local x = sx + 0.9 * 620 * pr
            local y = sy + 0.42 * 620 * pr
            spShoot.Visible = true
            spShoot.Position = UDim2.fromOffset(x, y)
            spShoot.BackgroundTransparency = 1 - math.sin(pr * math.pi) * 0.8
        elseif spShoot.Visible then
            spShoot.Visible = false
        end
    elseif spShoot.Visible then
        spShoot.Visible = false
    end
end)

-- ===== Effects: header shimmer, animated accent =====
-- ===== Effects: glow orbs, pulse, animated accent =====
local fxTime = 0
local fxHueTimer = 0
local fxHue = Color3.toHSV(UI.accent)

RunSrv.RenderStepped:Connect(function(dt)
    if not main.Visible then return end
    fxTime += dt
    local animate = UI.animations

    if animate and UI.effects then
        if headerGrad then
            headerGrad.Offset = Vector2.new(math.sin(fxTime * 0.6) * 0.18, 0)
        end
        if mainStroke then mainStroke.Transparency = 0.30 + math.sin(fxTime * 1.6) * 0.14 end
        if mainStrokeGrad then mainStrokeGrad.Rotation = (fxTime * 55) % 360 end
    else
        if mainStroke then mainStroke.Transparency = 0.45 end
    end

    if animate and UI.accentAnim then
        fxHueTimer += dt
        fxHue = (fxHue + dt * (UI.accentSpeed / 100) * 0.35) % 1
        if fxHueTimer >= 0.05 then
            fxHueTimer = 0
            UI.accent = Color3.fromHSV(fxHue, 0.70, 0.95)
            T.lime = UI.accent
            applyTheme()
        end
    end
end)

-- Hotkeys
UIS.InputBegan:Connect(function(input, gp)
    if UNLOADED then return end
    if capturingBindKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                capturingBindKey = nil
            else
                BINDS[capturingBindKey] = input.KeyCode
                capturingBindKey = nil
            end
            if refreshBindButtons then refreshBindButtons() end
            if menuKeyBtn then menuKeyBtn.Text = bindDisplay(UI.toggleBind) end
        end
        return
    end
    if capturingMenuKey then
        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Escape then
                capturingMenuKey = false
                if menuKeyBtn then menuKeyBtn.Text = bindDisplay(UI.toggleBind) end
                return
            end
            UI.toggleBind = { kind = "key", value = input.KeyCode }
            capturingMenuKey = false
            if menuKeyBtn then menuKeyBtn.Text = bindDisplay(UI.toggleBind) end
            return
        elseif input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3 then
            UI.toggleBind = { kind = "mouse", value = input.UserInputType }
            capturingMenuKey = false
            if menuKeyBtn then menuKeyBtn.Text = bindDisplay(UI.toggleBind) end
            return
        end
        return
    end

    if gp then return end
    if not main then return end

    local triggered = false
    if UI.toggleBind.kind == "key"
       and input.UserInputType == Enum.UserInputType.Keyboard
       and input.KeyCode == UI.toggleBind.value then
        triggered = true
    elseif UI.toggleBind.kind == "mouse"
       and input.UserInputType == UI.toggleBind.value then
        triggered = true
    end

    if triggered then
        if main.Visible then closeMenu(false) else openMenu() end
    end
end)


-- Apply the saved language after the whole UI is built.
if UI.lang then setLanguage(UI.lang) end

-- Open the Overview tab right on start.
task.defer(function()
    if setContent and not UNLOADED then setContent("overview") end
end)