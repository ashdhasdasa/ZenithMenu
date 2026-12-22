-- ===== src/10_search.lua =====
-- MENU SEARCH: type in the header box to find any setting. Click a result to
-- open its tab, expand its section and scroll to the row.
do
    local index = ZENITH_SEARCH or {}
    if not header then return end

    local searchBox = mk("TextBox", {
        Name = "ZenithSearchBox",
        Size = UDim2.fromOffset(200, 26),
        Position = UDim2.new(1, -300, 0, 14),
        BackgroundColor3 = T.card2,
        BackgroundTransparency = 0.25,
        BorderSizePixel = 0,
        PlaceholderText = "Search settings...",
        PlaceholderColor3 = T.sub,
        Text = "",
        TextColor3 = T.text,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        ClearTextOnFocus = false,
        ZIndex = 16,
    }, header)
    corner(searchBox, 8)
    local searchStroke = stroke(searchBox, T.line, 1, 0.3)
    mk("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 8) }, searchBox)
    themeCallbacks[#themeCallbacks + 1] = function()
        searchBox.BackgroundColor3 = T.card2
        searchStroke.Color = T.line
    end

    local DROP_W, RES_H = 440, 34
    local drop = mk("Frame", {
        Name = "ZenithSearchResults",
        Size = UDim2.fromOffset(DROP_W, 0),
        Position = UDim2.fromOffset((CONTENT_X or 0) + 16, (CONTENT_Y or 104) + 4),
        BackgroundColor3 = T.card,
        BackgroundTransparency = 0.03,
        BorderSizePixel = 0,
        Visible = false,
        ClipsDescendants = true,
        ZIndex = 98,
    }, main)
    corner(drop, 12)
    local dropStroke = stroke(drop, T.line, 1, 0.2)
    mk("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, drop)

    local function tabLabel(id)
        for _, t in ipairs(tabs) do
            if t.id == id then return tr(t.label) end
        end
        return id
    end

    local function clearDrop()
        for _, ch in ipairs(drop:GetChildren()) do
            if ch:IsA("TextButton") or ch:IsA("TextLabel") then ch:Destroy() end
        end
    end

    local function goTo(item)
        if item.expand then pcall(item.expand) end
        if currentTab ~= item.tab then setContent(item.tab) end
        searchBox.Text = ""
        drop.Visible = false
        task.defer(function()
            task.wait(0.06)
            local sf = tabContent[item.tab]
            local row = item.row
            if sf and row and row.Parent then
                local top = row.AbsolutePosition.Y - sf.AbsolutePosition.Y + sf.CanvasPosition.Y
                sf.CanvasPosition = Vector2.new(0, math.max(0, top - 70))
            end
        end)
    end

    local function runSearch()
        clearDrop()
        local q = string.lower(searchBox.Text or "")
        q = q:gsub("^%s+", ""):gsub("%s+$", "")
        if q == "" then
            drop.Visible = false
            return
        end
        local shown, total = 0, 0
        for _, item in ipairs(index) do
            local title = tostring(item.title or "")
            local ru = tr(title)
            if string.find(string.lower(title), q, 1, true) or string.find(string.lower(ru), q, 1, true) then
                total = total + 1
                if shown < 8 then
                    shown += 1
                    local b = mk("TextButton", {
                        Size = UDim2.new(1, 0, 0, RES_H),
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        Text = "",
                        AutoButtonColor = false,
                        LayoutOrder = shown,
                        ZIndex = 99,
                    }, drop)
                    local titleL = mk("TextLabel", {
                        Size = UDim2.new(1, -128, 1, 0),
                        Position = UDim2.fromOffset(14, 0),
                        BackgroundTransparency = 1,
                        Text = ru,
                        TextColor3 = T.text,
                        Font = Enum.Font.GothamBold,
                        TextSize = 12,
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 100,
                    }, b)
                    local tabL = mk("TextLabel", {
                        Size = UDim2.fromOffset(110, RES_H),
                        Position = UDim2.new(1, -122, 0, 0),
                        BackgroundTransparency = 1,
                        Text = tabLabel(item.tab),
                        TextColor3 = UI.accent,
                        Font = Enum.Font.GothamBold,
                        TextSize = 9,
                        TextXAlignment = Enum.TextXAlignment.Right,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        ZIndex = 100,
                    }, b)
                    b.MouseEnter:Connect(function()
                        b.BackgroundTransparency = 0.92
                        b.BackgroundColor3 = UI.accent
                        titleL.TextColor3 = UI.accent
                    end)
                    b.MouseLeave:Connect(function()
                        b.BackgroundTransparency = 1
                        titleL.TextColor3 = T.text
                    end)
                    b.MouseButton1Click:Connect(function()
                        goTo(item)
                    end)
                end
            end
        end
        if shown == 0 then
            mk("TextLabel", {
                Size = UDim2.new(1, 0, 0, RES_H),
                BackgroundTransparency = 1,
                Text = "No matches",
                TextColor3 = T.sub,
                Font = Enum.Font.Gotham,
                TextSize = 11,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 100,
            }, drop)
            mk("UIPadding", { PaddingLeft = UDim.new(0, 14) }, drop:FindFirstChildOfClass("TextLabel"))
            drop.Size = UDim2.fromOffset(DROP_W, RES_H + 8)
        else
            drop.Size = UDim2.fromOffset(DROP_W, shown * RES_H + 8)
        end
        dropStroke.Color = T.line
        drop.Visible = true
    end

    searchBox:GetPropertyChangedSignal("Text"):Connect(runSearch)
    searchBox.Focused:Connect(function()
        searchStroke.Color = UI.accent
        runSearch()
    end)
    searchBox.FocusLost:Connect(function()
        searchStroke.Color = T.line
    end)
end
