-- ===== src/01_core.lua =====
--[[
    Zenith Menu - stand-alone Roblox UI library
    Window, tabs, cards, toggles, sliders, buttons, color picker, search, themes.
    Toggle key: RightShift (rebindable in Settings).
]]

local Players     = game:GetService("Players")
local UIS         = game:GetService("UserInputService")
local RunSrv      = game:GetService("RunService")
local Tween       = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local plr         = Players.LocalPlayer

local WHITE = Color3.new(1, 1, 1)
local IS_MOBILE = UIS.TouchEnabled and not UIS.KeyboardEnabled
local ACCENT2 = Color3.fromRGB(160, 80, 255)

-- Everything the settings tab can change lives in this table.
local UI = {
    accent      = Color3.fromRGB(255, 46, 147), -- neon pink
    scale       = 100,
    corner      = 10,
    bgOpacity   = 100,
    cardOpacity = 74,
    animations  = true,
    smoothDrag  = true,
    effects     = true,
    accentAnim  = false,
    accentSpeed = 25,
    theme       = "Neon",
    space       = true,
    lang        = "en",
    toggleBind  = { kind = "key", value = Enum.KeyCode.RightShift },
}

LANG = "en"
UNLOADED = false
-- Reset every run: some executors keep globals between script restarts.
ZENITH_FEATURES_STARTED = nil
capturingBindKey = nil
bindButtons = {}

-- Callbacks that run when the menu unloads (unloadScript). Add your own with ZenOnUnload.
ZENITH_ON_UNLOAD = {}
function ZenOnUnload(fn)
    if type(fn) == "function" then ZENITH_ON_UNLOAD[#ZENITH_ON_UNLOAD + 1] = fn end
end

-- Keybinds used by keybind squares inside tabs. Each value is an Enum.KeyCode.
local BINDS = {
    demoKey = Enum.KeyCode.G,
}

local PANEL_TRANSPARENCY = 0.18

local T = {
    bg      = Color3.fromRGB(8, 5, 16),
    panel   = Color3.fromRGB(16, 9, 30),
    card    = Color3.fromRGB(24, 13, 44),
    card2   = Color3.fromRGB(36, 20, 64),
    line    = Color3.fromRGB(70, 40, 112),
    text    = Color3.fromRGB(248, 242, 255),
    sub     = Color3.fromRGB(170, 150, 210),
    lime    = UI.accent,
    green   = Color3.fromRGB(74, 222, 128),
    red     = Color3.fromRGB(215, 62, 82),
}

local THEMES = {
    Neon     = { bg = Color3.fromRGB(8, 5, 16),   panel = Color3.fromRGB(16, 9, 30),  card = Color3.fromRGB(24, 13, 44), card2 = Color3.fromRGB(36, 20, 64), line = Color3.fromRGB(70, 40, 112) },
    Dark     = { bg = Color3.fromRGB(9, 11, 26),  panel = Color3.fromRGB(14, 17, 38), card = Color3.fromRGB(20, 25, 52), card2 = Color3.fromRGB(27, 34, 68), line = Color3.fromRGB(43, 51, 94) },
    Midnight = { bg = Color3.fromRGB(8, 10, 22),  panel = Color3.fromRGB(13, 17, 34), card = Color3.fromRGB(18, 23, 44), card2 = Color3.fromRGB(23, 29, 54), line = Color3.fromRGB(42, 50, 86) },
    Ocean    = { bg = Color3.fromRGB(7, 16, 26),  panel = Color3.fromRGB(10, 24, 38), card = Color3.fromRGB(14, 32, 50), card2 = Color3.fromRGB(19, 42, 64), line = Color3.fromRGB(34, 64, 92) },
    Crimson  = { bg = Color3.fromRGB(22, 10, 14), panel = Color3.fromRGB(32, 14, 20), card = Color3.fromRGB(42, 19, 27), card2 = Color3.fromRGB(54, 24, 35), line = Color3.fromRGB(82, 40, 52) },
    Carbon   = { bg = Color3.fromRGB(14, 14, 16), panel = Color3.fromRGB(20, 20, 23), card = Color3.fromRGB(27, 27, 31), card2 = Color3.fromRGB(34, 34, 39), line = Color3.fromRGB(52, 52, 60) },
}

-- Short key name for the 26x26 bind square.
function bindSquareText(name)
    if type(name) ~= "string" or name == "" then return "..." end
    local short = {
        LeftShift = "LShft", RightShift = "RShft",
        LeftControl = "LCtrl", RightControl = "RCtrl",
        LeftAlt = "LAlt", RightAlt = "RAlt",
        MouseButton1 = "LMB", MouseButton2 = "RMB", MouseButton3 = "MMB",
        Backspace = "Bksp", CapsLock = "Caps", Return = "Entr",
        KeypadEnter = "Entr", Space = "Spc",
        Insert = "Ins", Delete = "Del",
        PageUp = "PgUp", PageDown = "PgDn",
    }
    if short[name] then return short[name] end
    if #name > 5 then return name:sub(1, 5) end
    return name
end
