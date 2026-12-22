-- ===== src/07_picker.lua =====
local activePicker = nil

-- Shared color picker popup: hue ring + saturation/value square + preview.
-- onChange(col) is called live while the user drags.
function openColorPicker(titleText, initial, onChange)
    if activePicker then
        pcall(function() activePicker:Destroy() end)
        activePicker = nil
    end

    local startColor = initial or Color3.new(1, 1, 1)
    local h, s, v = Color3.toHSV(startColor)
    local popup = mk("Frame", {
        Name = "ColorPicker",
        Size = UDim2.fromOffset(268, 340),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        BackgroundColor3 = T.panel,
        BorderSizePixel = 0,
        Active = true,
        ZIndex = 200,
    }, main)
    corner(popup, 14)
    stroke(popup, UI.accent, 1.4, 0.2)
    activePicker = popup

    mk("TextLabel", {
        Size = UDim2.new(1, -50, 0, 30),
        Position = UDim2.fromOffset(16, 4),
        BackgroundTransparency = 1,
        Text = titleText or "Color",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 13,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        ZIndex = 201,
    }, popup)

    local closeB = mk("TextButton", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(1, -32, 0, 6),
        BackgroundColor3 = Color3.fromRGB(32, 40, 62),
        BorderSizePixel = 0,
        Text = "X",
        TextColor3 = T.text,
        Font = Enum.Font.GothamBold,
        TextSize = 11,
        AutoButtonColor = false,
        ZIndex = 202,
    }, popup)
    corner(closeB, 6)

    local wheelSize = 172
    local wheel = mk("Frame", {
        Size = UDim2.fromOffset(wheelSize, wheelSize),
        Position = UDim2.new(0.5, -wheelSize / 2, 0, 38),
        BackgroundTransparency = 1,
        Active = true,
        ZIndex = 201,
    }, popup)

    local center = wheelSize / 2
    local ringRadius = 72
    for i = 0, 47 do
        local segH = i / 48
        local ang = segH * math.pi * 2
        local seg = mk("Frame", {
            Size = UDim2.fromOffset(7, 12),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.new(0, center + math.sin(ang) * ringRadius, 0, center - math.cos(ang) * ringRadius),
            BackgroundColor3 = Color3.fromHSV(segH, 1, 1),
            BorderSizePixel = 0,
            Rotation = math.deg(ang),
            ZIndex = 202,
        }, wheel)
        corner(seg, UDim.new(1, 0))
    end

    local marker = mk("Frame", {
        Size = UDim2.fromOffset(14, 14),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ZIndex = 206,
    }, wheel)
    corner(marker, UDim.new(1, 0))
    stroke(marker, WHITE, 2.2, 0)

    local svSize = 88
    local sv = mk("Frame", {
        Size = UDim2.fromOffset(svSize, svSize),
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0, center, 0, center),
        BackgroundColor3 = Color3.fromHSV(h, 1, 1),
        BorderSizePixel = 0,
        ClipsDescendants = true,
        ZIndex = 203,
    }, wheel)
    corner(sv, 8)

    local sat = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 204,
    }, sv)
    corner(sat, 8)
    local satG = Instance.new("UIGradient")
    satG.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1),
    })
    satG.Parent = sat

    local val = mk("Frame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundColor3 = Color3.new(0, 0, 0),
        BorderSizePixel = 0,
        ZIndex = 204,
    }, sv)
    corner(val, 8)
    local valG = Instance.new("UIGradient")
    valG.Rotation = 90
    valG.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1),
        NumberSequenceKeypoint.new(1, 0),
    })
    valG.Parent = val

    local svCursor = mk("Frame", {
        Size = UDim2.fromOffset(12, 12),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        ZIndex = 207,
    }, sv)
    corner(svCursor, UDim.new(1, 0))
    stroke(svCursor, WHITE, 2, 0)

    local preview = mk("Frame", {
        Size = UDim2.new(1, -30, 0, 32),
        Position = UDim2.fromOffset(15, 222),
        BackgroundColor3 = startColor,
        BorderSizePixel = 0,
        ZIndex = 202,
    }, popup)
    corner(preview, 8)
    stroke(preview, T.line, 1, 0.1)

    local hexLabel = mk("TextLabel", {
        Size = UDim2.new(1, -14, 1, 0),
        Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1,
        Text = hex(startColor),
        TextColor3 = WHITE,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        ZIndex = 203,
    }, preview)

    local function applyColor(nh, ns, nv)
        h, s, v = nh % 1, math.clamp(ns, 0, 1), math.clamp(nv, 0, 1)
        local col = Color3.fromHSV(h, s, v)
        sv.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        marker.Position = UDim2.new(0, center + math.sin(h * math.pi * 2) * ringRadius, 0, center - math.cos(h * math.pi * 2) * ringRadius)
        svCursor.Position = UDim2.new(s, 0, 1 - v, 0)
        preview.BackgroundColor3 = col
        hexLabel.Text = hex(col)
        if onChange then pcall(onChange, col) end
    end

    applyColor(h, s, v)

    local wheelMode = nil
    local connChanged, connEnded

    local function handle(px, py)
        local ax, ay = wheel.AbsolutePosition.X, wheel.AbsolutePosition.Y
        local dx, dy = (px - ax) - center, (py - ay) - center
        if wheelMode == "hue" then
            local angle = math.atan2(dx, -dy)
            applyColor((angle / (math.pi * 2)) % 1, s, v)
        elseif wheelMode == "sv" then
            local sx = math.clamp((px - sv.AbsolutePosition.X) / svSize, 0, 1)
            local sy = math.clamp((py - sv.AbsolutePosition.Y) / svSize, 0, 1)
            applyColor(h, sx, 1 - sy)
        end
    end

    wheel.InputBegan:Connect(function(i)
        if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
        local dx = (i.Position.X - wheel.AbsolutePosition.X) - center
        local dy = (i.Position.Y - wheel.AbsolutePosition.Y) - center
        local half = svSize / 2
        wheelMode = (math.abs(dx) <= half and math.abs(dy) <= half) and "sv" or "hue"
        handle(i.Position.X, i.Position.Y)
    end)

    connChanged = UIS.InputChanged:Connect(function(i)
        if wheelMode and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
            handle(i.Position.X, i.Position.Y)
        end
    end)
    connEnded = UIS.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
            wheelMode = nil
        end
    end)

    closeB.MouseButton1Click:Connect(function()
        if connChanged then connChanged:Disconnect() end
        if connEnded then connEnded:Disconnect() end
        popup:Destroy()
        activePicker = nil
    end)
end

local function openAccentPicker()
    openColorPicker("Accent Color", UI.accent, function(col)
        UI.accent = col
        T.lime = col
        if accentPreviewBtn then accentPreviewBtn.BackgroundColor3 = col end
        if accentHex then accentHex.Text = hex(col) end
        applyTheme()
    end)
end
