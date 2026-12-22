-- ===== src/06_elements.lua =====
local tabs = {
    { id = "overview", label = "OVERVIEW", icon = "grid" },
    { id = "demo", label = "COMPONENTS", icon = "box" },
    { id = "settings", label = "SETTINGS", icon = "sliders" },
}

local tabContent = {}
ZENITH_SEARCH = {}

-- Rows that are shown only while their feature is enabled.
local rowDeps = setmetatable({}, { __mode = "k" })
local listCardRefreshers = {}
function ZenRowDep(row, fn)
    rowDeps[row] = fn
    return row
end

local function makeScrollTab(id)
    local sf = mk("ScrollingFrame", {
        Name = "Tab_" .. id,
        Size = UDim2.fromOffset(CONTENT_W - 32, CONTENT_H - 24),
        Position = UDim2.fromOffset(CONTENT_X + 16, CONTENT_Y + 16),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        ScrollBarImageColor3 = UI.accent,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        ScrollingDirection = Enum.ScrollingDirection.Y,
        ScrollingEnabled = true,
        Active = true,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 15,
    }, main)

    mk("UIPadding", {
        PaddingTop = UDim.new(0, 2),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 4),
        PaddingRight = UDim.new(0, 8),
    }, sf)

    mk("UIListLayout", {
        Padding = UDim.new(0, 10),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, sf)

    tabContent[id] = sf
    return sf
end

local function makeHeader(sf, titleText, subText)
    local box = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 46),
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        ZIndex = 16,
    }, sf)

    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 26),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 22,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 17,
    }, box)

    mk("TextLabel", {
        Size = UDim2.new(1, 0, 0, 16),
        Position = UDim2.fromOffset(0, 28),
        BackgroundTransparency = 1,
        Text = subText or "",
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 17,
    }, box)

    return box
end

local function makeCard(parent, titleText, descText, watermark)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 90),
        BackgroundColor3 = T.card,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 20,
    }, parent)
    corner(card, 14)
    local cardStroke = stroke(card, T.line, 1, 0.25)
    cardTargets[#cardTargets + 1] = card
    bgTargets[#bgTargets + 1] = { obj = card, key = "card" }
    card.MouseEnter:Connect(function()
        tw(cardStroke, 0.15, { Color = UI.accent, Transparency = 0.05 })
    end)
    card.MouseLeave:Connect(function()
        tw(cardStroke, 0.15, { Color = T.line, Transparency = 0.25 })
    end)
    themeCallbacks[#themeCallbacks + 1] = function()
        if cardStroke.Transparency < 0.2 then
            cardStroke.Color = UI.accent
        else
            cardStroke.Color = T.line
        end
    end

    mk("TextLabel", {
        Size = UDim2.new(1, -156, 0, 22),
        Position = UDim2.fromOffset(18, 14),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBlack,
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 22,
    }, card)

    local descLbl = mk("TextLabel", {
        Size = UDim2.new(1, -156, 0, 0),
        Position = UDim2.fromOffset(18, 40),
        BackgroundTransparency = 1,
        Text = descText or "",
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        AutomaticSize = Enum.AutomaticSize.Y,
        ZIndex = 22,
    }, card)
    -- Grow the card with the text so long descriptions are not cut off.
    local function fitCard()
        card.Size = UDim2.new(1, 0, 0, math.max(90, 40 + descLbl.AbsoluteSize.Y + 18))
    end
    descLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(fitCard)
    task.defer(fitCard)

    if watermark then
        local wm = mk("TextLabel", {
            Size = UDim2.fromOffset(94, 94),
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -8, 0.5, 0),
            BackgroundTransparency = 1,
            Text = "Z",
            TextColor3 = UI.accent,
            TextTransparency = 0.86,
            Font = Enum.Font.GothamBlack,
            TextSize = 86,
            ZIndex = 21,
        }, card)

        local badge = mk("TextLabel", {
            Size = UDim2.fromOffset(130, 22),
            Position = UDim2.new(1, -144, 0, 20),
            BackgroundColor3 = Color3.fromRGB(14, 24, 46),
            BackgroundTransparency = 0.15,
            BorderSizePixel = 0,
            Text = "ZENITH UI",
            TextColor3 = UI.accent,
            Font = Enum.Font.GothamBold,
            TextSize = 9,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Center,
            ZIndex = 23,
        }, card)
        mk("UITextSizeConstraint", {
            MaxTextSize = 9,
            MinTextSize = 7,
        }, badge)
        corner(badge, 6)
        local badgeStroke = stroke(badge, UI.accent, 1, 0.4)

        themeCallbacks[#themeCallbacks + 1] = function()
            wm.TextColor3 = UI.accent
            badge.TextColor3 = UI.accent
            badgeStroke.Color = UI.accent
        end
    end
    return card
end

-- Remember which sections the user collapsed (kept while the menu is open).
local collapsedSections = {}

local function makeListCard(sf, order, rows, titleText)
    local card = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 12),
        BackgroundColor3 = T.card,
        BackgroundTransparency = 0.06,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        LayoutOrder = order or 2,
        ZIndex = 18,
    }, sf)
    corner(card, 14)
    local cardStroke = stroke(card, T.line, 1, 0.25)
    cardTargets[#cardTargets + 1] = card
    bgTargets[#bgTargets + 1] = { obj = card, key = "card" }
    card.MouseEnter:Connect(function()
        tw(cardStroke, 0.15, { Color = UI.accent, Transparency = 0.05 })
    end)
    card.MouseLeave:Connect(function()
        tw(cardStroke, 0.15, { Color = T.line, Transparency = 0.25 })
    end)
    themeCallbacks[#themeCallbacks + 1] = function()
        if cardStroke.Transparency < 0.2 then
            cardStroke.Color = UI.accent
        else
            cardStroke.Color = T.line
        end
    end

    mk("UIPadding", {
        PaddingTop = UDim.new(0, 8),
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 18),
        PaddingRight = UDim.new(0, 18),
    }, card)

    local list = mk("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, card)

    local hideWhenCollapsed = {}
    local rowList, sepList = {}, {}
    local collapsed = titleText ~= nil and collapsedSections[titleText] == true
    local chevron
    local refreshDeps = function()
        local vis = {}
        for i, row in ipairs(rowList) do
            local dep = rowDeps[row]
            local v = (not collapsed) and (dep == nil or dep() ~= false)
            row.Visible = v
            vis[i] = v
        end
        for i, sep in ipairs(sepList) do
            sep.Visible = (not collapsed) and ((vis[i] or false) or (vis[i + 1] or false))
        end
    end
    local updateSize = function()
        refreshDeps()
        card.Size = UDim2.new(1, 0, 0, list.AbsoluteContentSize.Y + 16)
    end
    local applyCollapsed = function()
        refreshDeps()
        if chevron then chevron.Rotation = collapsed and -90 or 0 end
        updateSize()
    end
    local expandSection = function()
        if collapsed then
            collapsed = false
            collapsedSections[titleText] = nil
            applyCollapsed()
        end
    end

    -- Section header with a chevron: click to collapse or expand the rows.
    if titleText then
        local head = mk("TextButton", {
            Size = UDim2.new(1, 0, 0, 30),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            LayoutOrder = 1,
            ZIndex = 21,
        }, card)
        -- Chevron drawn from two bars (font glyphs like "▾" render as boxes).
        chevron = mk("Frame", {
            Size = UDim2.fromOffset(16, 14),
            Position = UDim2.fromOffset(0, 8),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Rotation = 0,
            ZIndex = 22,
        }, head)
        local function chevronBar(x, rot)
            local bar = mk("Frame", {
                Size = UDim2.fromOffset(2, 8),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(x, 7),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                Rotation = rot,
                ZIndex = 22,
            }, chevron)
            corner(bar, UDim.new(1, 0))
            return bar
        end
        local chevA = chevronBar(4.5, 45)
        local chevB = chevronBar(9.5, -45)
        local titleLbl = mk("TextLabel", {
            Size = UDim2.new(1, -22, 1, 0),
            Position = UDim2.fromOffset(20, 0),
            BackgroundTransparency = 1,
            Text = titleText,
            TextColor3 = T.text,
            Font = Enum.Font.GothamBold,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            ZIndex = 22,
        }, head)
        head.MouseEnter:Connect(function()
            chevA.BackgroundColor3 = UI.accent
            chevB.BackgroundColor3 = UI.accent
            titleLbl.TextColor3 = UI.accent
        end)
        head.MouseLeave:Connect(function()
            chevA.BackgroundColor3 = T.sub
            chevB.BackgroundColor3 = T.sub
            titleLbl.TextColor3 = T.text
        end)
        head.MouseButton1Click:Connect(function()
            collapsed = not collapsed
            collapsedSections[titleText] = collapsed or nil
            applyCollapsed()
        end)
    end

    for i, row in ipairs(rows) do
        row.LayoutOrder = 10 + i * 10
        row.Parent = card
        rowList[#rowList + 1] = row
        local rowTitle = row:GetAttribute("ZenTitle")
        if rowTitle and sf and sf.Name then
            ZENITH_SEARCH[#ZENITH_SEARCH + 1] = {
                title = rowTitle,
                row = row,
                tab = sf.Name:gsub("^Tab_", ""),
                expand = expandSection,
            }
        end
        if i < #rows then
            local sep = mk("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = T.line,
                BackgroundTransparency = 0.55,
                BorderSizePixel = 0,
                LayoutOrder = 10 + i * 10 + 5,
                ZIndex = 19,
            }, card)
            sepList[i] = sep
        end
    end
    listCardRefreshers[#listCardRefreshers + 1] = refreshDeps

    if titleText then applyCollapsed() end
    list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateSize)
    task.defer(updateSize)
    return card
end

local function makeToggleRow(titleText, descText, default, onChange, regKey, bindKey)
    local row = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 22,
    })

    local textW = bindKey and -140 or -64
    row:SetAttribute("ZenTitle", titleText)
    mk("TextLabel", {
        Size = UDim2.new(1, textW, 0, 18),
        Position = UDim2.fromOffset(0, 10),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local descLabel = mk("TextLabel", {
        Size = UDim2.new(1, textW, 0, 28),
        Position = UDim2.fromOffset(0, 29),
        BackgroundTransparency = 1,
        Text = descText or "",
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local track = mk("TextButton", {
        Size = UDim2.fromOffset(40, 22),
        Position = UDim2.new(1, -42, 0, 18),
        BackgroundColor3 = default and UI.accent or Color3.fromRGB(34, 40, 58),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = false,
        ZIndex = 24,
    }, row)
    corner(track, UDim.new(1, 0))
    local trSt = stroke(track, default and UI.accent or T.line, 1, default and 1 or 0.25)

    local knob = mk("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = default and UDim2.new(1, -18, 0, 3) or UDim2.fromOffset(3, 3),
        BackgroundColor3 = default and Color3.fromRGB(8, 18, 38) or WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 25,
    }, track)
    corner(knob, UDim.new(1, 0))

    local on = default
    local function apply(v, instant)
        on = v
        local bg = v and UI.accent or Color3.fromRGB(34, 40, 58)
        local knobPos = v and UDim2.new(1, -18, 0, 3) or UDim2.fromOffset(3, 3)
        local knobCol = v and Color3.fromRGB(8, 18, 38) or WHITE
        local strokeCol = v and UI.accent or T.line
        local strokeTr = v and 1 or 0.25

        -- Apply exact colors immediately so there is no off-color tween flash.
        track.BackgroundColor3 = bg
        knob.BackgroundColor3 = knobCol
        trSt.Color = strokeCol
        trSt.Transparency = strokeTr

        if instant or not UI.animations then
            knob.Position = knobPos
        else
            tw(knob, 0.18, { Position = knobPos }, Enum.EasingStyle.Back)
        end
    end

    track.MouseButton1Click:Connect(function()
        apply(not on)
        if onChange then onChange(on) end
    end)

    if bindKey then
        local bb = mk("TextButton", {
            Size = UDim2.fromOffset(26, 26),
            Position = UDim2.new(1, -74, 0, 16),
            BackgroundColor3 = Color3.fromRGB(24, 32, 54),
            BorderSizePixel = 0,
            Text = (bindKey and BINDS[bindKey]) and bindSquareText(BINDS[bindKey].Name) or "...",
            TextColor3 = UI.accent,
            Font = Enum.Font.GothamBold,
            TextSize = 11,
            TextScaled = true,
            AutoButtonColor = false,
            ZIndex = 24,
        }, row)
        corner(bb, 7)
        mk("UITextSizeConstraint", { MaxTextSize = 11, MinTextSize = 6 }, bb)
        stroke(bb, T.line, 1, 0.3)
        bb.MouseButton1Click:Connect(function()
            capturingBindKey = bindKey
            bb.Text = "..."
        end)
        bindButtons[bindKey] = { btn = bb, desc = descLabel, base = descText or "" }
    end

    toggleTargets[#toggleTargets + 1] = {
        apply = apply,
        isOn = function() return on end,
    }
    if regKey then uiToggleRegistry[regKey] = apply end
    return row
end

local activeSlider = nil
UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        activeSlider = nil
    end
end)
UIS.InputChanged:Connect(function(i)
    if activeSlider and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        activeSlider(i.Position.X)
    end
end)

local function makeSliderRow(titleText, min, max, value, onChange, regKey)
    local row = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 48),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 22,
    })

    row:SetAttribute("ZenTitle", titleText)
    mk("TextLabel", {
        Size = UDim2.new(1, -60, 0, 16),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local valLabel = mk("TextLabel", {
        Size = UDim2.fromOffset(56, 16),
        Position = UDim2.new(1, -56, 0, 0),
        BackgroundTransparency = 1,
        Text = tostring(value),
        TextColor3 = UI.accent,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    -- Track must NOT clip descendants; otherwise the 14px knob is cut to 5px height and clipped at edges.
    local track = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 5),
        Position = UDim2.fromOffset(0, 26),
        BackgroundColor3 = Color3.fromRGB(28, 36, 54),
        BorderSizePixel = 0,
        Active = true,
        ClipsDescendants = false,
        ZIndex = 23,
    }, row)
    corner(track, UDim.new(1, 0))

    local fill = mk("Frame", {
        Size = UDim2.new((value - min) / (max - min), 0, 1, 0),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        ZIndex = 24,
    }, track)
    corner(fill, UDim.new(1, 0))

    local knob = mk("TextButton", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new((value - min) / (max - min), 0, 0.5, 0),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ClipsDescendants = false,
        ZIndex = 25,
    }, track)
    corner(knob, UDim.new(1, 0))
    local kStroke = stroke(knob, UI.accent, 1.8, 0)

    local function setVisual(v)
        local p = math.clamp((v - min) / (max - min), 0, 1)
        fill.Size = UDim2.new(p, 0, 1, 0)
        knob.Position = UDim2.new(p, 0, 0.5, 0)
        valLabel.Text = tostring(math.floor(v))
    end

    local function update(mx)
        local sx = track.AbsolutePosition.X
        local sw = track.AbsoluteSize.X
        if sw <= 0 then return end
        local p = math.clamp((mx - sx) / sw, 0, 1)
        local v = math.floor(min + (max - min) * p)
        setVisual(v)
        if onChange then onChange(v) end
    end

    knob.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            activeSlider = update
        end
    end)
    track.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            activeSlider = update
            update(i.Position.X)
        end
    end)

    local function refreshTheme()
        fill.BackgroundColor3 = UI.accent
        valLabel.TextColor3 = UI.accent
        kStroke.Color = UI.accent
    end
    sliderTargets[#sliderTargets + 1] = refreshTheme

    if regKey then uiSliderRegistry[regKey] = { set = setVisual } end
    return row
end

local function makeButtonRow(titleText, descText, buttonText, onClick)
    local row = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 22,
    })

    row:SetAttribute("ZenTitle", titleText)
    mk("TextLabel", {
        Size = UDim2.new(1, -112, 0, 18),
        Position = UDim2.fromOffset(0, 10),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    mk("TextLabel", {
        Size = UDim2.new(1, -112, 0, 28),
        Position = UDim2.fromOffset(0, 29),
        BackgroundTransparency = 1,
        Text = descText or "",
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local btn = mk("TextButton", {
        Size = UDim2.fromOffset(98, 28),
        Position = UDim2.new(1, -98, 0, 17),
        BackgroundColor3 = UI.accent,
        BorderSizePixel = 0,
        Text = buttonText or "Run",
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 24,
    }, row)
    corner(btn, UDim.new(1, 0))
    local bSt = stroke(btn, UI.accent, 1, 1)

    themeCallbacks[#themeCallbacks + 1] = function()
        btn.BackgroundColor3 = UI.accent
        bSt.Color = UI.accent
    end

    btn.MouseEnter:Connect(function()
        btn.BackgroundColor3 = UI.accent:Lerp(WHITE, 0.18)
    end)
    btn.MouseLeave:Connect(function()
        btn.BackgroundColor3 = UI.accent
    end)
    btn.MouseButton1Click:Connect(function()
        if onClick then task.spawn(onClick) end
    end)
    return row, btn
end

local uiColorRegistry = {}

local function makeColorRow(titleText, descText, getColor, setColor, regKey)
    local row = mk("Frame", {
        Size = UDim2.new(1, 0, 0, 62),
        BackgroundTransparency = 1,
        ClipsDescendants = false,
        ZIndex = 22,
    })

    row:SetAttribute("ZenTitle", titleText)
    mk("TextLabel", {
        Size = UDim2.new(1, -126, 0, 18),
        Position = UDim2.fromOffset(0, 10),
        BackgroundTransparency = 1,
        Text = titleText,
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    mk("TextLabel", {
        Size = UDim2.new(1, -126, 0, 28),
        Position = UDim2.fromOffset(0, 29),
        BackgroundTransparency = 1,
        Text = descText or "",
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextWrapped = true,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local hexLbl = mk("TextLabel", {
        Size = UDim2.fromOffset(62, 24),
        Position = UDim2.new(1, -118, 0, 19),
        BackgroundTransparency = 1,
        Text = hex(getColor()),
        TextColor3 = T.sub,
        Font = Enum.Font.Gotham,
        TextSize = 10,
        TextXAlignment = Enum.TextXAlignment.Right,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 23,
    }, row)

    local btn = mk("TextButton", {
        Size = UDim2.fromOffset(40, 26),
        Position = UDim2.new(1, -48, 0, 18),
        BackgroundColor3 = getColor(),
        BorderSizePixel = 0,
        Text = "",
        AutoButtonColor = false,
        ZIndex = 24,
    }, row)
    corner(btn, 7)
    stroke(btn, T.line, 1, 0.2)

    local function refresh(col)
        btn.BackgroundColor3 = col
        hexLbl.Text = hex(col)
    end
    refresh(getColor())

    btn.MouseButton1Click:Connect(function()
        if openColorPicker then
            openColorPicker(titleText, getColor(), function(col)
                setColor(col)
                refresh(col)
            end)
        end
    end)

    if regKey then uiColorRegistry[regKey] = refresh end
    return row
end

local function makeIcon(kind, parent)
    local root = mk("Frame", {
        Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1,
        ZIndex = 20,
    }, parent)
    local parts = {}
    local function add(obj, prop)
        parts[#parts + 1] = { obj = obj, prop = prop or "BackgroundColor3" }
    end

    if kind == "grid" then
        for _, pos in ipairs({ { 2, 2 }, { 11, 2 }, { 2, 11 }, { 11, 11 } }) do
            local s = mk("Frame", {
                Size = UDim2.fromOffset(7, 7),
                Position = UDim2.fromOffset(pos[1], pos[2]),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            corner(s, 2)
            add(s)
        end
    elseif kind == "sliders" then
        local kxTable = { 6, 12, 8 }
        for i, y in ipairs({ 4, 9, 14 }) do
            local bar = mk("Frame", {
                Size = UDim2.fromOffset(16, 2),
                Position = UDim2.fromOffset(2, y),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            add(bar)
            local kx = kxTable[i] or 8
            local k = mk("Frame", {
                Size = UDim2.fromOffset(5, 5),
                Position = UDim2.fromOffset(kx - 2, y - 1.5),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 22,
            }, root)
            corner(k, UDim.new(1, 0))
            add(k)
        end
    elseif kind == "farm" then
        -- Coin with a sparkle: collect coins.
        local c = mk("Frame", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.fromOffset(2, 5),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local cc = Instance.new("UICorner")
        cc.CornerRadius = UDim.new(1, 0)
        cc.Parent = c
        local cs = Instance.new("UIStroke")
        cs.Color = T.sub
        cs.Thickness = 2
        cs.Parent = c
        add(cs, "Color")
        local inner = mk("Frame", {
            Size = UDim2.fromOffset(4, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, c)
        local dc = Instance.new("UICorner")
        dc.CornerRadius = UDim.new(1, 0)
        dc.Parent = inner
        add(inner)
        -- Sparkle cross at the top-right corner.
        for _, sp in ipairs({
            { Size = UDim2.fromOffset(2, 7), Position = UDim2.fromOffset(15, 1) },
            { Size = UDim2.fromOffset(7, 2), Position = UDim2.fromOffset(12.5, 3.5) },
        }) do
            local bar = mk("Frame", {
                Size = sp.Size,
                Position = sp.Position,
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 22,
            }, root)
            corner(bar, 1)
            add(bar)
        end
    elseif kind == "eye" then
        -- Scan frame with a player silhouette: ESP scan.
        local brackets = {
            { Size = UDim2.fromOffset(6, 2), Position = UDim2.fromOffset(1, 1) },
            { Size = UDim2.fromOffset(2, 6), Position = UDim2.fromOffset(1, 1) },
            { Size = UDim2.fromOffset(6, 2), Position = UDim2.fromOffset(13, 1) },
            { Size = UDim2.fromOffset(2, 6), Position = UDim2.fromOffset(17, 1) },
            { Size = UDim2.fromOffset(6, 2), Position = UDim2.fromOffset(1, 17) },
            { Size = UDim2.fromOffset(2, 6), Position = UDim2.fromOffset(1, 13) },
            { Size = UDim2.fromOffset(6, 2), Position = UDim2.fromOffset(13, 17) },
            { Size = UDim2.fromOffset(2, 6), Position = UDim2.fromOffset(17, 13) },
        }
        for _, bk in ipairs(brackets) do
            local bar = mk("Frame", {
                Size = bk.Size,
                Position = bk.Position,
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            corner(bar, 1)
            add(bar)
        end
        local head = mk("Frame", {
            Size = UDim2.fromOffset(5, 5),
            Position = UDim2.fromOffset(7.5, 4.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(head, UDim.new(1, 0))
        add(head)
        local body = mk("Frame", {
            Size = UDim2.fromOffset(10, 5),
            Position = UDim2.fromOffset(5, 11),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(body, 3)
        add(body)
    elseif kind == "fun" then
        -- Smiley face: ring, two eyes and a mouth.
        local face = mk("Frame", {
            Size = UDim2.fromOffset(15, 15),
            Position = UDim2.fromOffset(2.5, 2.5),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local fc = Instance.new("UICorner")
        fc.CornerRadius = UDim.new(1, 0)
        fc.Parent = face
        local fs = Instance.new("UIStroke")
        fs.Color = T.sub
        fs.Thickness = 1.7
        fs.Parent = face
        add(fs, "Color")
        for _, ex in ipairs({ 4.5, 9.5 }) do
            local eye = mk("Frame", {
                Size = UDim2.fromOffset(2, 2),
                Position = UDim2.fromOffset(ex, 4.5),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 22,
            }, face)
            corner(eye, UDim.new(1, 0))
            add(eye)
        end
        local mouth = mk("Frame", {
            Size = UDim2.fromOffset(6, 2),
            Position = UDim2.fromOffset(4.5, 9.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, face)
        corner(mouth, UDim.new(1, 0))
        add(mouth)
    elseif kind == "combat" then
        local ring = mk("Frame", {
            Size = UDim2.fromOffset(14, 14),
            Position = UDim2.fromOffset(3, 3),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(1, 0)
        rc.Parent = ring
        local rs = Instance.new("UIStroke")
        rs.Color = T.sub
        rs.Thickness = 1.8
        rs.Parent = ring
        add(rs, "Color")
        local dot = mk("Frame", {
            Size = UDim2.fromOffset(4, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, ring)
        corner(dot, UDim.new(1, 0))
        add(dot)
        -- cross ticks: top, bottom, left, right
        local ticks = {
            { Size = UDim2.fromOffset(2, 4), Position = UDim2.fromOffset(9, 0) },
            { Size = UDim2.fromOffset(2, 4), Position = UDim2.fromOffset(9, 16) },
            { Size = UDim2.fromOffset(4, 2), Position = UDim2.fromOffset(0, 9) },
            { Size = UDim2.fromOffset(4, 2), Position = UDim2.fromOffset(16, 9) },
        }
        for _, tk in ipairs(ticks) do
            local bar = mk("Frame", {
                Size = tk.Size,
                Position = tk.Position,
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            add(bar)
        end
    elseif kind == "teleport" then
        -- paper-plane / chevron arrow pointing to the top-right
        local function bar(sx, sy, sz, px, py, rot)
            local b = mk("Frame", {
                Size = UDim2.fromOffset(sx, sz),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(px, py),
                Rotation = rot,
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            corner(b, 1)
            add(b)
        end
        bar(13, 2, 2, 8, 12, -45)
        bar(8, 2, 2, 12, 6, 45)
        bar(8, 2, 2, 14, 8, -45)
        bar(6, 2, 2, 5, 12, 45)
    elseif kind == "pin" then
        -- Map pin: filled teardrop with a dark hole.
        local tail = mk("Frame", {
            Size = UDim2.fromOffset(7, 7),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(10, 13.5),
            Rotation = 45,
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 20,
        }, root)
        corner(tail, 1)
        add(tail)
        local head = mk("Frame", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.fromOffset(4, 2),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, root)
        corner(head, UDim.new(1, 0))
        add(head)
        local hole = mk("Frame", {
            Size = UDim2.fromOffset(4, 4),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(10, 8),
            BackgroundColor3 = T.panel,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(hole, UDim.new(1, 0))
        themeCallbacks[#themeCallbacks + 1] = function()
            hole.BackgroundColor3 = T.panel
        end
    elseif kind == "world" then
        -- Globe: circle with equator and meridian.
        local globe = mk("Frame", {
            Size = UDim2.fromOffset(15, 15),
            Position = UDim2.fromOffset(2.5, 2.5),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local gc = Instance.new("UICorner")
        gc.CornerRadius = UDim.new(1, 0)
        gc.Parent = globe
        local gs = Instance.new("UIStroke")
        gs.Color = T.sub
        gs.Thickness = 1.7
        gs.Parent = globe
        add(gs, "Color")
        local eq = mk("Frame", {
            Size = UDim2.fromOffset(15, 2),
            Position = UDim2.fromOffset(0, 6.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, globe)
        add(eq)
        local mer = mk("Frame", {
            Size = UDim2.fromOffset(7, 15),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(7.5, 7.5),
            BackgroundTransparency = 1,
            ZIndex = 22,
        }, globe)
        local mc = Instance.new("UICorner")
        mc.CornerRadius = UDim.new(1, 0)
        mc.Parent = mer
        local ms = Instance.new("UIStroke")
        ms.Color = T.sub
        ms.Thickness = 1.4
        ms.Parent = mer
        add(ms, "Color")
    elseif kind == "shop" then
        -- Laptop: screen outline with a base bar.
        local screen = mk("Frame", {
            Size = UDim2.fromOffset(14, 10),
            Position = UDim2.fromOffset(3, 3),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local sc = Instance.new("UICorner")
        sc.CornerRadius = UDim.new(0, 2)
        sc.Parent = screen
        local ss = Instance.new("UIStroke")
        ss.Color = T.sub
        ss.Thickness = 1.6
        ss.Parent = screen
        add(ss, "Color")
        local base = mk("Frame", {
            Size = UDim2.fromOffset(18, 3),
            Position = UDim2.fromOffset(1, 15),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, root)
        corner(base, 1)
        add(base)
    elseif kind == "radar" then
        -- Radar sweep: ring, needle and center dot.
        local ring = mk("Frame", {
            Size = UDim2.fromOffset(15, 15),
            Position = UDim2.fromOffset(2.5, 2.5),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(1, 0)
        rc.Parent = ring
        local rs = Instance.new("UIStroke")
        rs.Color = T.sub
        rs.Thickness = 1.7
        rs.Parent = ring
        add(rs, "Color")
        local needle = mk("Frame", {
            Size = UDim2.fromOffset(7, 2),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromOffset(10, 10),
            Rotation = -35,
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(needle, 1)
        add(needle)
        local dot = mk("Frame", {
            Size = UDim2.fromOffset(3, 3),
            Position = UDim2.fromOffset(8.5, 8.5),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 23,
        }, root)
        corner(dot, UDim.new(1, 0))
        add(dot)
    elseif kind == "car" then
        -- Front view of a car: roof, body, wheels and headlights.
        local roof = mk("Frame", {
            Size = UDim2.fromOffset(11, 6),
            Position = UDim2.fromOffset(4.5, 4),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, root)
        corner(roof, 3)
        add(roof)
        local body = mk("Frame", {
            Size = UDim2.fromOffset(18, 7),
            Position = UDim2.fromOffset(1, 9),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(body, 2)
        add(body)
        for _, wx in ipairs({ 2.5, 13.5 }) do
            local wheel = mk("Frame", {
                Size = UDim2.fromOffset(4, 4),
                Position = UDim2.fromOffset(wx, 14.5),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 23,
            }, root)
            corner(wheel, UDim.new(1, 0))
            add(wheel)
        end
        for _, lx in ipairs({ 2.8, 15 }) do
            local lamp = mk("Frame", {
                Size = UDim2.fromOffset(2, 2),
                Position = UDim2.fromOffset(lx, 11),
                BackgroundColor3 = T.panel,
                BorderSizePixel = 0,
                ZIndex = 24,
            }, root)
            corner(lamp, UDim.new(1, 0))
            themeCallbacks[#themeCallbacks + 1] = function() lamp.BackgroundColor3 = T.panel end
        end
    elseif kind == "tag" then
        -- Price tag: rotated square with a hole.
        local tagBody = mk("Frame", {
            Size = UDim2.fromOffset(12, 12),
            Position = UDim2.fromOffset(4, 4),
            Rotation = 45,
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, root)
        corner(tagBody, 2)
        add(tagBody)
        local hole = mk("Frame", {
            Size = UDim2.fromOffset(3, 3),
            Position = UDim2.fromOffset(8.5, 8.5),
            BackgroundColor3 = T.panel,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(hole, UDim.new(1, 0))
        themeCallbacks[#themeCallbacks + 1] = function() hole.BackgroundColor3 = T.panel end
    elseif kind == "box" then
        -- Toolbox: handle, box outline and lid line.
        local handle = mk("Frame", {
            Size = UDim2.fromOffset(9, 6),
            Position = UDim2.fromOffset(5.5, 1.5),
            BackgroundTransparency = 1,
            ZIndex = 21,
        }, root)
        local hc = Instance.new("UICorner")
        hc.CornerRadius = UDim.new(0, 3)
        hc.Parent = handle
        local hs = Instance.new("UIStroke")
        hs.Color = T.sub
        hs.Thickness = 1.6
        hs.Parent = handle
        add(hs, "Color")
        local box = mk("Frame", {
            Size = UDim2.fromOffset(16, 12),
            Position = UDim2.fromOffset(2, 6),
            BackgroundColor3 = T.panel,
            BorderSizePixel = 0,
            ZIndex = 22,
        }, root)
        corner(box, 2)
        local bs = Instance.new("UIStroke")
        bs.Color = T.sub
        bs.Thickness = 1.6
        bs.Parent = box
        add(bs, "Color")
        local lid = mk("Frame", {
            Size = UDim2.fromOffset(16, 2),
            Position = UDim2.fromOffset(2, 10),
            BackgroundColor3 = T.sub,
            BorderSizePixel = 0,
            ZIndex = 23,
        }, root)
        add(lid)
    elseif kind == "dots" then
        for _, y in ipairs({ 2, 9, 16 }) do
            local d = mk("Frame", {
                Size = UDim2.fromOffset(5, 5),
                Position = UDim2.fromOffset(7.5, y),
                BackgroundColor3 = T.sub,
                BorderSizePixel = 0,
                ZIndex = 21,
            }, root)
            corner(d, UDim.new(1, 0))
            add(d)
        end
    end

    return root, parts
end

local function getTabFrame(id) return tabContent[id] end

local function setContent(id)
    if currentTab == id then return end
    for tid, fr in pairs(tabContent) do fr.Visible = (tid == id) end
    currentTab = id

    -- Плавный сдвиг вкладки при переключении.
    local fr = tabContent[id]
    if fr then
        local bx, by = CONTENT_X + 16, CONTENT_Y + 16
        if UI.animations then
            fr.Position = UDim2.fromOffset(bx + 18, by)
            tw(fr, 0.24, { Position = UDim2.fromOffset(bx, by) }, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
        else
            fr.Position = UDim2.fromOffset(bx, by)
        end
    end

    for tid, data in pairs(tabButtons) do
        local active = (tid == id)
        tw(data.bg, 0.16, {
            BackgroundColor3 = active and UI.accent:Lerp(T.bg, 0.78) or T.panel,
            BackgroundTransparency = active and 0.1 or 1,
        })
        tw(data.bar, 0.22, { Size = UDim2.new(0, active and 24 or 0, 0, 3) }, Enum.EasingStyle.Back)
        tw(data.label, 0.16, { TextColor3 = active and UI.accent or T.sub })
        if data.bgStroke then
            tw(data.bgStroke, 0.16, { Transparency = active and 0.12 or 1 })
        end
        for _, p in ipairs(data.iconParts) do
            tw(p.obj, 0.22, { [p.prop] = active and UI.accent or T.sub })
        end
        if data.iconScale then
            tw(data.iconScale, 0.34, { Scale = active and 1.15 or 1 }, Enum.EasingStyle.Back)
        end
    end
end

-- Hide/show dependent rows while their feature toggle changes.
do
    local acc = 0
    RunSrv.RenderStepped:Connect(function(dt)
        if UNLOADED then return end
        acc += dt
        if acc < 0.12 then return end
        acc = 0
        for _, fn in ipairs(listCardRefreshers) do pcall(fn) end
    end)
end
