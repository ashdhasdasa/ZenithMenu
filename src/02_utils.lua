-- ===== src/02_utils.lua =====
local cornerRegistry = {}
local cardTargets    = {}
local toggleTargets  = {}
local sliderTargets  = {}
local themeCallbacks = {}
local tabButtons     = {}
local uiSliderRegistry = {}
local uiToggleRegistry = {}
local bgTargets       = {}
local spRoot, spStars, spShoot
local onMenuClose     = nil

local function hex(c)
    return string.format("#%02X%02X%02X",
        math.floor(c.R * 255 + 0.5),
        math.floor(c.G * 255 + 0.5),
        math.floor(c.B * 255 + 0.5))
end

local function bindDisplay(b)
    if not b or not b.value then return "None" end
    local v = b.value
    if b.kind == "key" then return v.Name end
    if v == Enum.UserInputType.MouseButton1 then return "LMB" end
    if v == Enum.UserInputType.MouseButton2 then return "RMB" end
    if v == Enum.UserInputType.MouseButton3 then return "MMB" end
    return "Mouse"
end

local function tw(o, t, p, st)
    if not o then return end
    if not UI.animations then
        for k, v in pairs(p) do o[k] = v end
        return nil
    end
    local ti = TweenInfo.new(t or 0.18, st or Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local x = Tween:Create(o, ti, p)
    x:Play()
    return x
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    if type(r) == "number" then
        c.CornerRadius = UDim.new(0, r)
        cornerRegistry[#cornerRegistry + 1] = { corner = c, base = r }
    else
        c.CornerRadius = r
    end
    c.Parent = p
    return c
end

local function stroke(p, c, th, tr)
    local s = Instance.new("UIStroke")
    s.Color = c or T.line
    s.Thickness = th or 1
    s.Transparency = tr or 0
    s.Parent = p
    return s
end

-- AutoLocalize = false prevents Roblox from translating English into Russian.
-- Do NOT force ClipsDescendants on all GuiObjects: it clips slider/toggle knobs.
local function mk(class, props, parent)
    local o = Instance.new(class)
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        o.AutoLocalize = false
        o.RichText = false
    end
    if o:IsA("TextLabel") then
        o.ClipsDescendants = true
    end
    for k, v in pairs(props or {}) do
        pcall(function() o[k] = v end)
    end
    if parent then o.Parent = parent end
    return o
end
