-- Zenith Menu (auto-generated build)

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

-- ===== src/03_lang.lua =====
-- ===== src/02b_lang.lua =====
-- Language: English / Russian
local TR = {
    -- tabs
    ["OVERVIEW"] = "ОБЗОР", ["FARM"] = "ФАРМ", ["COMBAT"] = "БОЙ", ["TELEPORT"] = "ТЕЛЕПОРТ",
    ["FUN"] = "ФАН", ["MISC"] = "РАЗНОЕ", ["SETTINGS"] = "НАСТРОЙКИ",
    -- header / picker
    ["MM2 MENU"] = "МЕНЮ MM2", ["Main game"] = "Основная игра", ["Expiry unavailable"] = "Срок недоступен",
    ["Ready"] = "Готово", ["Accent Color"] = "Цвет акцента", ["Accent Presets"] = "Готовые цвета",
    ["Custom Accent"] = "Свой цвет", ["Window Theme"] = "Тема окна", ["Menu Toggle Bind"] = "Клавиша меню",
    ["Language"] = "Язык",
    ["Dark"] = "Тёмная", ["Midnight"] = "Полночь", ["Ocean"] = "Океан", ["Crimson"] = "Багровая", ["Carbon"] = "Карбон",
    -- overview
    ["Overview"] = "Обзор", ["Zenith build - quick summary"] = "Сборка Zenith — краткая сводка",
    ["Clean UI shell for Murder Mystery 2. Only Overview and Settings are enabled. Customize theme, opacity, scale, bind and configs in Settings."] = "Чистая оболочка UI для Murder Mystery 2. Тема, прозрачность, масштаб, клавиши и конфиги меняются в Настройках.",
    ["Press the toggle key or mouse button to hide/show this menu. Rebind it in Settings."] = "Нажми клавишу или кнопку мыши, чтобы скрыть или открыть меню. Сменить клавишу можно в Настройках.",
    -- farm
    ["Farm"] = "Фарм",
    ["Hidden coin collector: flies just below the coins and collects them"] = "Скрытый сбор монет: летает чуть ниже монет и собирает их",
    ["Auto Farm"] = "Автофарм",
    ["Fly just under the coins, hidden, and collect Coin_Server coins."] = "Летать под монетами, невидимо, и собирать Coin_Server.",
    ["Collect Speed"] = "Скорость сбора", ["Collection Range"] = "Радиус сбора",
    ["Noclip"] = "Ноклип", ["Walk through walls while farming."] = "Проходить сквозь стены во время фарма.",
    ["Auto Suicide"] = "Авто-суицид", ["Respawn when every coin bag is full."] = "Возрождаться, когда все мешки с монетами полны.",
    ["Death At 50 Coins"] = "Смерть на 50 монетах", ["Die automatically after collecting 50 coins."] = "Умирать автоматически после сбора 50 монет.",
    -- esp
    ["ESP"] = "ESP",
    ["Chams and names: Innocent green, Murderer red, Sheriff blue"] = "Подсветка и ники: невиновный — зелёный, убийца — красный, шериф — синий",
    ["Show roles of other players through walls."] = "Показывать роли других игроков сквозь стены.",
    ["Chams"] = "Подсветка", ["Colored highlight on each player body."] = "Цветная подсветка тела каждого игрока.",
    ["Chams Transparency (%)"] = "Прозрачность подсветки (%)",
    ["Names"] = "Ники", ["Small colored name above each player."] = "Маленький цветной ник над каждым игроком.",
    ["Name Size"] = "Размер ника",
    ["Role Label"] = "Название роли", ["Show the role word under the name."] = "Показывать роль под ником.",
    ["Only Alive"] = "Только живые", ["Hide dead players from ESP."] = "Скрывать мёртвых игроков в ESP.",
    ["Gun ESP"] = "ESP оружия", ["Mark the dropped gun with a purple label."] = "Отмечать выпавшее оружие фиолетовой меткой.",
    -- settings
    ["Settings"] = "Настройки",
    ["Menu look, theme, configs and server tools"] = "Вид меню, тема, конфиги и серверные функции",
    ["UI Scale (%)"] = "Масштаб UI (%)", ["Corner Radius"] = "Скругление углов",
    ["Background Opacity (%)"] = "Прозрачность фона (%)", ["Card Opacity (%)"] = "Прозрачность карточек (%)",
    ["Animations"] = "Анимации", ["Enable smooth UI tweens and hover effects."] = "Включить плавные анимации и эффекты наведения.",
    ["Smooth Drag"] = "Плавное перетаскивание", ["Use inertia when moving the window."] = "Инерция при перемещении окна.",
    ["Glow Effects"] = "Свечение", ["Header gradient, card hover glow and border shimmer."] = "Градиент шапки, свечение карточек и рамки.",
    ["Space Background"] = "Космический фон", ["Quiet starfield and faint nebula behind the menu."] = "Звёздное поле и туманность за меню.",
    ["Animated Accent"] = "Перелив цвета", ["Slowly cycles the accent color through all hues."] = "Медленно меняет цвет акцента по кругу.",
    ["Accent Speed"] = "Скорость перелива",
    ["Status Bar"] = "Строка состояния", ["Show the bottom status bar."] = "Показывать нижнюю строку состояния.",
    ["Save"] = "Сохранить", ["Load"] = "Загрузить", ["Delete"] = "Удалить", ["Refresh"] = "Обновить",
    ["Config name..."] = "Имя конфига...",
    ["No configs yet"] = "Конфигов пока нет", ["writefile unavailable"] = "writefile недоступен",
    -- server tools
    ["Server tools ready."] = "Серверные функции готовы.",
    ["Server Hop"] = "Сменить сервер", ["Move to another server of the same game."] = "Перейти на другой сервер этой игры.",
    ["Rejoin"] = "Перезайти", ["Join this same server again."] = "Вернуться в этот же сервер.",
    ["Copy Job ID"] = "Копировать Job ID", ["Copy this server ID so friends can join you."] = "Скопировать ID сервера, чтобы друзья могли зайти.",
    ["Panic: Everything Off"] = "Паника: всё выключить",
    ["Turn off farm, ESP, fly, aimbot, kill aura and other toggles."] = "Выключить фарм, ESP, флай, аимбот, килл-ауру и другие функции.",
    ["Unload Script"] = "Выгрузить скрипт",
    ["Turn everything off and fully remove Zenith from this session."] = "Всё выключить и полностью убрать Zenith из этой сессии.",
    ["Panic Key"] = "Клавиша паники",
    ["Teleport started. The game will reconnect."] = "Телепорт начат. Игра переподключится.",
    ["Teleport failed: %s"] = "Телепорт не удался: %s",
    ["Looking for another server..."] = "Ищу другой сервер...",
    ["Joining another server..."] = "Захожу на другой сервер...",
    ["No other server found. Rejoining this server..."] = "Других серверов нет. Перезахожу на этот...",
    -- join player
    ["Player nickname..."] = "Ник игрока...", ["Join"] = "Войти", ["Fav+"] = "Избр+",
    ["Type a nickname and press Join. Works when the player is in a joinable MM2 server."] = "Введи ник и нажми Войти. Работает, если игрок в открытом сервере MM2.",
    ["No favorites yet. Type a nickname and press Fav+."] = "Избранных пока нет. Введи ник и нажми Избр+.",
    ["Configs and favorites are saved in Downloads/workspace/Zenith_Configs."] = "Конфиги и избранное сохраняются в Downloads/workspace/Zenith_Configs.",
    ["Enter a player nickname first."] = "Сначала введи ник игрока.",
    ["Looking up %s..."] = "Ищу %s...",
    ["Player '%s' not found."] = "Игрок '%s' не найден.",
    ["This is your own nickname."] = "Это твой собственный ник.",
    ["Player is in another game, not in MM2."] = "Игрок в другой игре, не в MM2.",
    ["%s is in this server already."] = "%s уже в этом сервере.",
    ["Joining %s's server..."] = "Захожу на сервер игрока %s...",
    ["Teleport started: %s"] = "Телепорт начат: %s",
    ["Server not found. The player is offline, hidden, or not in MM2."] = "Сервер не найден. Игрок офлайн, скрыт или не в MM2.",
    ["Added to favorites: %s"] = "Добавлено в избранное: %s",
    ["%s is already in favorites."] = "%s уже в избранном.",
    ["Removed from favorites: %s"] = "Удалено из избранного: %s",
    -- misc
    ["Misc"] = "Разное",
    ["Movement and utility: fly, speed, jump, anti-fling, anti-AFK, fullbright, gun grab"] = "Движение и утилиты: флай, скорость, прыжок, анти-флинг, анти-AFK, фулбрайт, сбор оружия",
    ["Fly"] = "Флай", ["Hold W A S D to move, Space up, LeftShift or LeftCtrl down."] = "W A S D — движение, Пробел — вверх, LeftShift или LeftCtrl — вниз.",
    ["Fly Speed"] = "Скорость полёта", ["Walk Speed"] = "Скорость ходьбы", ["Jump Power"] = "Сила прыжка",
    ["Anti-Fling"] = "Анти-флинг", ["Blocks fling that throws your character."] = "Блокирует флинг, который швыряет персонажа.",
    ["Anti-AFK"] = "Анти-AFK", ["Prevents the game from kicking you for idling."] = "Не даёт игре кикнуть за бездействие.",
    ["Fullbright"] = "Фулбрайт", ["Bright map with no fog or shadows."] = "Яркая карта без тумана и теней.",
    ["Auto Grab Gun"] = "Авто-подбор оружия", ["As Innocent, teleport to the dropped gun and back."] = "Будучи невиновным, телепорт к оружию и обратно.",
    ["Infinite Jump"] = "Бесконечный прыжок", ["Jump again in mid-air as often as you want."] = "Прыгай в воздухе сколько угодно раз.",
    ["Camera FOV"] = "Угол обзора (FOV)",
    ["Round Alerts"] = "Уведомления раунда", ["Notify when your role changes and when the gun drops."] = "Сообщать о смене роли и выпадении оружия.",
    ["Fly Up"] = "Вверх", ["Move up 15 studs. Use on mobile together with Fly."] = "Подняться на 15 стадов. Для телефона вместе с Флай.",
    ["Fly Down"] = "Вниз", ["Move down 15 studs. Use on mobile together with Fly."] = "Опуститься на 15 стадов. Для телефона вместе с Флай.",
    ["Up"] = "Вверх", ["Down"] = "Вниз",
    ["GUN DROP"] = "ОРУЖИЕ",
    ["The sheriff's gun is on the ground!"] = "Оружие шерифа на земле!",
    ["Zenith - Gun dropped"] = "Zenith — оружие выпало", ["Zenith - Your role"] = "Zenith — твоя роль",
    -- combat
    ["Combat"] = "Бой", ["Auto equip, aimbot, auto shoot and kill aura"] = "Авто-экип, аимбот, авто-выстрел и килл-аура",
    ["Auto Equip Weapon"] = "Авто-экип оружия", ["Equip your knife as Murderer or your gun as Sheriff."] = "Брать нож за убийцу и пистолет за шерифа.",
    ["Aimbot"] = "Аимбот", ["Lock the camera on the enemy: Sheriff for Murderer, Murderer for others."] = "Наводить камеру на врага: на шерифа за убийцу, на убийцу за остальных.",
    ["Aim Smoothness (%)"] = "Плавность прицела (%)",
    ["Auto Shoot (Sheriff)"] = "Авто-выстрел (шериф)", ["Fire the gun while the enemy is in front of you."] = "Стрелять, когда враг перед тобой.",
    ["Kill Aura (Murderer)"] = "Килл-аура (убийца)", ["Stab enemies who come close. Use with care."] = "Бить врагов рядом. Используй осторожно.",
    ["Aura Range"] = "Радиус ауры",
    -- teleport
    ["Teleport"] = "Телепорт", ["Jump to roles, the gun, the lobby, players or any clicked spot"] = "Прыжок к ролям, оружию, лобби, игрокам или в точку клика",
    ["Teleport to Murderer"] = "К убийце", ["Move to the murderer's position."] = "Переместиться к убийце.",
    ["Teleport to Sheriff"] = "К шерифу", ["Move to the sheriff's position."] = "Переместиться к шерифу.",
    ["Teleport to Gun Drop"] = "К оружию", ["Move to the dropped gun when it exists."] = "Переместиться к выпавшему оружию.",
    ["Teleport to Lobby"] = "В лобби", ["Move to the lobby spawn area."] = "Переместиться к спавну лобби.",
    ["Teleport to Random Player"] = "К случайному игроку", ["Move to a random alive player."] = "Переместиться к случайному живому игроку.",
    ["Click TP"] = "Телепорт по клику", ["Teleport to the place you click with the left mouse button."] = "Телепорт в место клика левой кнопкой мыши.",
    ["TP"] = "ТП",
    ["Hop"] = "Хоп", ["Copy"] = "Копировать", ["Panic"] = "Паника", ["Unload"] = "Выгрузить",
    -- fun
    ["Fun"] = "Фан", ["Pick a player on the server and troll them: follow, orbit, ride on back, hump, fling, spin yourself"] = "Выбери игрока и тролль его: следуй, кружись, катайся на спине, хамп, флинг, крутилка себя",
    ["Target: nearest player"] = "Цель: ближайший игрок", ["  Nearest player"] = "  Ближайший игрок",
    ["Target: %s"] = "Цель: %s",
    ["Follow Player"] = "Следовать за игроком", ["Fly behind the chosen player at the set distance."] = "Лететь за выбранным игроком на заданной дистанции.",
    ["Follow Distance"] = "Дистанция следования",
    ["Ride On Back"] = "На спине", ["Stick to the back of the chosen player."] = "Держаться за спиной выбранного игрока.",
    ["Hump Behind"] = "Хамп сзади", ["Stay behind the player and move back and forth."] = "Стоять за игроком и двигаться туда-сюда.",
    ["Hump Speed"] = "Скорость хампа",
    ["Orbit Player"] = "Орбита вокруг игрока", ["Circle around the chosen player."] = "Летать по кругу вокруг выбранного игрока.",
    ["Orbit Radius"] = "Радиус орбиты", ["Orbit Speed"] = "Скорость орбиты",
    ["Fling Player"] = "Флинг игрока", ["Push the chosen player away hard (best effort)."] = "Сильно оттолкнуть выбранного игрока.",
    ["Fling"] = "Флинг",
    ["Spin Player"] = "Раскрутить игрока", ["Make the chosen player spin fast (best effort)."] = "Быстро раскрутить выбранного игрока.",
    ["Spin"] = "Крутить",
    ["Rage Spin"] = "Крутилка себя", ["Spin your own character fast in place (like rage)."] = "Быстро крутить своего персонажа на месте (как в rage).",
    -- Rob Rush additions
    ["AIMBOT"] = "АИМБОТ", ["WORLD"] = "МИР", ["ROBRUSH MENU"] = "МЕНЮ ROBRUSH",
    ["PLAYERS"] = "ИГРОКИ", ["RADAR"] = "РАДАР", ["TAGS"] = "ТЕГИ",
    ["Zenith for Rob Rush - quick summary"] = "Zenith для Rob Rush — краткая сводка",
    ["Menu for Rob Rush: ESP, aimbot, blacklist, radar, tags, loot on hover and world tools. Tune everything in Settings."] = "Меню для Rob Rush: ESP, аимбот, чёрный список, радар, теги, инвентарь по наведению и мир. Всё настраивается в Настройках.",
    -- radar
    ["Radar"] = "Радар",
    ["City map, players, death bags, POIs and 3D POI ESP"] = "Карта города, игроки, сумки смерти, точки интереса и 3D ESP точек",
    ["Show Radar on Screen"] = "Показывать радар на экране",
    ["Floating map HUD with players, bags and POIs."] = "Плавающая карта с игроками, сумками и точками.",
    ["Follow Player (Zoom)"] = "Следовать за игроком (зум)",
    ["Center the map on you and zoom by the view radius."] = "Центрировать карту на тебе и приближать по радиусу обзора.",
    ["View Radius (m)"] = "Радиус обзора (м)",
    ["Radar Scale (%)"] = "Масштаб радара (%)",
    ["Show players on the radar map."] = "Показывать игроков на карте радара.",
    ["Death Bags"] = "Сумки смерти",
    ["Show death bags on the radar map."] = "Показывать сумки смерти на карте радара.",
    ["POI on Map"] = "Точки на карте",
    ["Show points of interest on the radar map."] = "Показывать точки интереса на карте радара.",
    ["POI Filter"] = "Фильтр точек",
    ["Cycle the POI group shown on the map and in 3D ESP."] = "Переключать группу точек на карте и в 3D ESP.",
    ["3D POI ESP (in World)"] = "3D ESP точек (в мире)",
    ["Draw POI names and lines in the 3D world."] = "Рисовать названия точек и линии в 3D мире.",
    ["3D POI Distance (m)"] = "Дистанция 3D точек (м)",
    ["Radar dots use the role color."] = "Точки на радаре берут цвет роли.",
    ["Criminals on the radar (red)."] = "Преступники на радаре (красный).",
    ["Police on the radar (blue)."] = "Полиция на радаре (синий).",
    ["Civilians on the radar (green)."] = "Гражданские на радаре (зелёный).",
    ["All POI"] = "Все точки",
    ["Weapons / Gear"] = "Оружие / Снаряжение",
    ["Valuables"] = "Ценности",
    ["Police"] = "Полиция",
    ["Service / Exchange"] = "Сервис / Обмен",
    ["Landmarks"] = "Достопримечательности",
    -- tags / loot
    ["Tags & Loot"] = "Теги и инвентарь",
    ["Weapon and inventory tags above players, loot on hover"] = "Теги оружия и инвентаря над игроками, инвентарь по наведению",
    ["Enable Tags"] = "Включить теги",
    ["Show weapon and inventory value above each player."] = "Показывать стоимость оружия и инвентаря над каждым игроком.",
    ["Weapon Icons"] = "Иконки оружия",
    ["Use weapon pictures; off shows text names."] = "Показывать картинки оружия; выкл — текстом.",
    ["Weapon Value"] = "Стоимость оружия",
    ["Show the total value of equipped weapons."] = "Показывать сумму стоимости экипированного оружия.",
    ["Inventory Value"] = "Стоимость инвентаря",
    ["Show the total value of pockets and backpack."] = "Показывать сумму стоимости карманов и рюкзака.",
    ["Always on Top"] = "Поверх всего",
    ["Tags are visible through walls."] = "Теги видны сквозь стены.",
    ["Tag Distance (m)"] = "Дистанция тегов (м)",
    ["Weapon Value Color"] = "Цвет стоимости оружия",
    ["Color for the weapon value label."] = "Цвет подписи стоимости оружия.",
    ["Inventory Value Color"] = "Цвет стоимости инвентаря",
    ["Color for the inventory value label."] = "Цвет подписи стоимости инвентаря.",
    ["Loot on Hover"] = "Инвентарь по наведению",
    ["Cursor over player shows their inventory."] = "Наведение на игрока открывает его инвентарь.",
    ["Mini Mode"] = "Мини-режим",
    ["Compact panel with equipped items only at the bottom."] = "Компактная панель только с экипировкой внизу.",
    ["Highlight Selected Player"] = "Подсветка выбранного игрока",
    ["Outline the player whose loot is open."] = "Обводить игрока, чей инвентарь открыт.",
    ["Show Cash"] = "Показывать наличные",
    ["Show dirty cash stored in the inventory."] = "Показывать грязные деньги в инвентаре.",
    -- shop
    ["Black Market"] = "Чёрный рынок",
    ["Open the Black Market from any point on the map"] = "Открывать чёрный рынок из любой точки карты",
    ["Open Black Market"] = "Открыть чёрный рынок",
    ["Open the Black Market shop window right now."] = "Открыть окно чёрного рынка прямо сейчас.",
    ["Open"] = "Открыть",
    ["Shop Hotkey"] = "Клавиша магазина",
    ["Black Market: closed"] = "Чёрный рынок: закрыт",
    ["Black Market: open"] = "Чёрный рынок: открыт",
    ["Diagnostics (console)"] = "Диагностика (консоль)",
    ["Print loot data for the hovered player to the console."] = "Вывести данные инвентаря выбранного игрока в консоль.",
    ["Print"] = "Вывести",
    -- players / blacklist
    ["Players"] = "Игроки",
    ["Blacklist: skip selected players in ESP, aimbot, radar and tags"] = "Чёрный список: не показывать выбранных игроков в ESP, аимботе, радаре и тегах",
    ["Blacklist"] = "Чёрный список",
    ["Skip blacklisted players in ESP, aimbot, radar and tags. Click a name below to add or remove it."] = "Не показывать игроков из списка в ESP, аимботе, радаре и тегах. Нажми на имя ниже, чтобы добавить или убрать.",
    ["Search player..."] = "Поиск игрока...",
    ["No other players found."] = "Другие игроки не найдены.",
    -- world / esp extras
    ["Reset Sky"] = "Сбросить небо",
    ["Restore the original fog and ambient light."] = "Вернуть исходный туман и освещение.",
    ["Reset"] = "Сброс",
    ["Death Bag Color"] = "Цвет сумок смерти",
    ["Color of the bag label and highlight."] = "Цвет подписи и подсветки сумок.",
    ["Name Color"] = "Цвет ника",
    ["Name color when Color by Role is off."] = "Цвет ника, когда «Цвет по роли» выключен.",
    ["Distance Color"] = "Цвет дистанции",
    ["Distance color when Color by Role is off."] = "Цвет дистанции, когда «Цвет по роли» выключен.",
    ["Chams Color"] = "Цвет подсветки",
    ["Chams color when Color by Role is off."] = "Цвет подсветки, когда «Цвет по роли» выключен.",
    ["Snaplines Color"] = "Цвет линий",
    ["Line color when Color by Role is off."] = "Цвет линий, когда «Цвет по роли» выключен.",
    ["Line Thickness"] = "Толщина линий",
    ["Chams, names and roles through walls, snaplines"] = "Подсветка, ники и роли сквозь стены, линии",
    ["Chams Opacity (%)"] = "Яркость подсветки (%)",
    ["Snaplines"] = "Линии", ["Line from the bottom of the screen to each player."] = "Линия от низа экрана к каждому игроку.",
    ["ESP Distance (m)"] = "Дистанция ESP (м)", ["Distance Size"] = "Размер дистанции",
    ["Color by Role"] = "Цвет по роли", ["Name, chams and snaplines take the role color."] = "Ник, подсветка и линии берут цвет роли.",
    ["Show Criminals"] = "Показывать преступников", ["Criminal role in ESP (red)."] = "Роль преступника в ESP (красный).",
    ["Show Police"] = "Показывать полицию", ["Police role in ESP (blue)."] = "Роль полиции в ESP (синий).",
    ["Show Civilians"] = "Показывать гражданских", ["Civilian role in ESP (green)."] = "Роль гражданского в ESP (зелёный).",
    ["Silent aim, FOV aim, trigger bot, visibility check and hitbox selection"] = "Сайлент аим, наведение в FOV, триггербот, проверка видимости и выбор хитбокса",
    ["Lock the camera on the closest target inside the FOV."] = "Наводить камеру на ближайшую цель внутри FOV.",
    ["Trigger Bot"] = "Триггербот", ["Shoot automatically as soon as the crosshair is on a target."] = "Стрелять автоматически, как только прицел на цели.",
    ["Visible Check"] = "Проверка видимости", ["Ignore targets behind walls."] = "Не брать цели за стенами.",
    ["Ignore Downed"] = "Игнорировать лежачих", ["Skip knocked players."] = "Пропускать сбитых игроков.",
    ["No Spread"] = "Без разброса", ["Bullets fly straight where the camera points, also while jumping."] = "Пули летят ровно туда, куда смотрит камера, в том числе в прыжке.",
    ["Draw FOV"] = "Рисовать FOV", ["Show the FOV circle on screen."] = "Показывать круг FOV на экране.",
    ["Smooth (%)"] = "Плавность (%)", ["Aim Distance (m)"] = "Дистанция наведения (м)",
    ["Aim at Head"] = "Целиться в голову", ["Target the head hitbox."] = "Выбирать хитбокс головы.",
    ["Aim at Body"] = "Целиться в тело", ["Target chest and torso hitboxes."] = "Выбирать хитбоксы груди и корпуса.",
    ["Aim at Arms"] = "Целиться в руки", ["Target arm and hand hitboxes."] = "Выбирать хитбоксы рук.",
    ["Aim at Legs"] = "Целиться в ноги", ["Target leg and foot hitboxes."] = "Выбирать хитбоксы ног.",
    ["Camera FOV, sky tint and death bag ESP"] = "FOV камеры, цвет неба и ESP сумок",
    ["Visual FOV"] = "Визуальный FOV", ["Change the camera field of view (zoom)."] = "Менять угол обзора камеры (зум).",
    ["FOV (30-140)"] = "FOV (30-140)",
    ["Sky Color"] = "Цвет неба", ["Tint fog and ambient light."] = "Окрашивать туман и освещение.",
    ["Sky Hue (0-360)"] = "Оттенок неба (0-360)",
    ["Death Bag ESP"] = "ESP сумок смерти", ["Mark RRDeathBags with a label and highlight."] = "Помечать RRDeathBags меткой и подсветкой.",
    ["Show Timer"] = "Показывать таймер", ["Add the bag timer text to the label."] = "Добавлять таймер сумки в метку.",
    ["Render Distance (m)"] = "Дистанция отрисовки (м)",
    ["None"] = "Нет",
    ["ON"] = "ВКЛ", ["OFF"] = "ВЫКЛ", ["Everything Off"] = "Всё выключено",
    -- section titles
    ["Main ESP"] = "Основной ESP",
    ["Filters"] = "Фильтры",
    ["Colors"] = "Цвета",
    ["Hitboxes"] = "Хитбоксы",
    ["Camera FOV"] = "FOV камеры",
    ["Death Bags"] = "Сумки смерти",
    ["Player Tags"] = "Теги игроков",
    ["Loot on Hover"] = "Лут при наведении",
    ["Interface"] = "Интерфейс",
    ["Accent Color"] = "Акцентный цвет",
    ["Window Theme"] = "Тема окна",
    ["Language & Menu Key"] = "Язык и клавиша меню",
    ["Configs"] = "Конфиги",
    ["Server Tools"] = "Серверные функции",
    ["Radar Display"] = "Отображение радара",
    ["Map Markers"] = "Метки на карте",
    ["POI & 3D ESP"] = "POI и 3D ESP",
    ["Roles"] = "Роли",
    ["Status HUD"] = "Статус-панель",
    ["Small draggable panel with FPS, ping and online players."] = "Маленькая перетаскиваемая панель: FPS, пинг и игроки онлайн.",
    ["Health Bar"] = "Полоска здоровья",
    ["Small health bar under the ESP text."] = "Маленькая полоска здоровья под текстом ESP.",
    -- search / skeleton / bones / binds
    ["Search settings..."] = "Поиск настроек...",
    ["No matches"] = "Ничего не найдено",
    ["Skeleton"] = "Скелет",
    ["Draw bone lines on each player."] = "Линии скелета на каждом игроке.",
    ["Aim Bones"] = "Кости для прицела",
    ["Click the Roblox character to toggle head, body, arms and legs."] = "Нажми на части человечка, чтобы включить голову, тело, руки и ноги.",
    ["Choose"] = "Выбрать",
    ["Done"] = "Готово",
    ["Head"] = "Голова",
    ["Body"] = "Тело",
    ["Arms"] = "Руки",
    ["Legs"] = "Ноги",
    ["Active Binds"] = "Активные бинды",
    ["Shop"] = "Магазин",
    -- other tab: travel, item search, base stash
    ["OTHER"] = "ДРУГОЕ",
    ["Other"] = "Другое",
    ["World travel and base stash tools"] = "Перемещение между мирами и инструменты хранилища",
    ["TEST"] = "ТЕСТ",
    ["Test"] = "Тест",
    ["Omni sprint: run in any direction with the chosen speed"] = "Омни-спринт: бег в любую сторону с выбранной скоростью",
    ["Move with W A S D in any direction at Sprint Speed."] = "Движение на W A S D в любом направлении со скоростью из ползунка.",
    ["World Travel"] = "Перемещение между мирами",
    ["Teleport to Looty Bay"] = "Телепорт в Looty Bay",
    ["Travel to the city world (Looty Bay)."] = "Перейти в город (Looty Bay).",
    ["Teleport to Looty Sands"] = "Телепорт в Looty Sands",
    ["Travel to the home base world (Looty Sands)."] = "Перейти на базу (Looty Sands).",
    ["Bay"] = "Бей", ["Sands"] = "Сэндс",
    ["Current world: %s"] = "Текущий мир: %s",
    ["Travel: looking for a way to %s..."] = "Переход: ищу способ попасть в %s...",
    ["Travel: teleport to %s started."] = "Переход: телепорт в %s запущен.",
    ["Travel: %s trigger used."] = "Переход: триггер %s сработал.",
    ["Travel: request to %s sent."] = "Переход: запрос в %s отправлен.",
    ["Travel: no trigger to %s found here."] = "Переход: способ попасть в %s не найден.",
    ["Base Stash"] = "Хранилище (база)",
    ["Prices Under Items"] = "Цены под предметами",
    ["Show the value under every item in the base storage."] = "Показывать ценность под каждым предметом в хранилище.",
    ["Take Valuable Button"] = "Кнопка «Забрать важное»",
    ["Add the TAKE VALUABLE button above the game's TAKE ALL button."] = "Добавить кнопку «ЗАБРАТЬ ВАЖНОЕ» над кнопкой «Взять всё».",
    ["Green Items"] = "Зелёные предметы",
    ["Green items are taken by TAKE VALUABLE."] = "Зелёные предметы забирает «Забрать важное».",
    ["Yellow Items"] = "Жёлтые предметы",
    ["Yellow items are taken by TAKE VALUABLE."] = "Жёлтые предметы забирает «Забрать важное».",
    ["Gold Items"] = "Золотые предметы",
    ["Gold items are taken by TAKE VALUABLE."] = "Золотые предметы забирает «Забрать важное».",
    ["Purple Items"] = "Фиолетовые предметы",
    ["Purple items are taken by TAKE VALUABLE."] = "Фиолетовые предметы забирает «Забрать важное».",
    ["Red Items"] = "Красные предметы",
    ["Red items are taken by TAKE VALUABLE."] = "Красные предметы забирает «Забрать важное».",
    ["Blue Items"] = "Синие предметы",
    ["Blue items are taken by TAKE VALUABLE."] = "Синие предметы забирает «Забрать важное».",
    ["Item Search"] = "Поиск предметов",
    ["Search item..."] = "Поиск предмета...",
    ["Items: %d"] = "Предметов: %d",
    ["Items: %d (top 60 by price)"] = "Предметов: %d (топ 60 по цене)",
    ["Found: %d"] = "Найдено: %d",
    ["Loot module not found"] = "Модуль лута не найден",
    ["items"] = "шт.",
    -- self chams / blood / car / weather
    ["Local Player (RGB)"] = "Свой персонаж (RGB)",
    ["Self Chams"] = "Чамсы на себя",
    ["Highlight your own character (skin)."] = "Подсветка своего персонажа (скин).",
    ["Weapon Glow"] = "Свечение оружия",
    ["Highlight the weapon in your hands."] = "Подсветка оружия в руках.",
    ["Rainbow (RGB)"] = "Радуга (RGB)",
    ["Cycle the self chams and the weapon through all colors."] = "Переливать чамсы и оружие всеми цветами.",
    ["Self Chams Color"] = "Цвет чамсов на себя",
    ["Chams and weapon color when Rainbow is off."] = "Цвет чамсов и оружия, когда радуга выключена.",
    ["Self Opacity (%)"] = "Яркость чамсов на себя (%)",
    ["Blood Amount (%)"] = "Пышность крови (%)",
    ["Visual FX"] = "Визуальные эффекты",
    ["CAR"] = "ТАЧКА",
    ["Car"] = "Машина",
    ["Car noclip, fly car, speed, omni sprint and nitro"] = "Ноклип, флай, скорость, омни-спринт и нитро для машины",
    ["Car Noclip"] = "Ноклип машины",
    ["Drive through walls and objects."] = "Проезжать сквозь стены и объекты.",
    ["Fly Car"] = "Флай машины",
    ["Hold W A S D, Space up, LeftControl down."] = "W A S D — движение, Пробел — вверх, LeftControl — вниз.",
    ["Speed Regulator"] = "Регулятор скорости",
    ["Hold W A S D: the car moves at the Car Speed value."] = "Зажми W A S D — машина едет со скоростью из ползунка.",
    ["Car Speed"] = "Скорость машины",
    ["Omni Sprint"] = "Омни-спринт",
    ["Hold Sprint: the character and the car sprint in any direction."] = "Зажми клавишу спринта: персонаж и машина ускоряются в любом направлении.",
    ["Sprint Speed"] = "Скорость спринта",
    ["Nitro Power"] = "Сила нитро",
    ["Keys"] = "Клавиши",
    ["Sprint Key"] = "Клавиша спринта",
    ["Nitro Key"] = "Клавиша нитро",
    ["Car: found (%s)"] = "Машина: найдена (%s)",
    ["Car: not found. Sit in a car."] = "Машина: не найдена. Сядь в машину.",
    ["Weather & Sky"] = "Погода и небо",
    ["Time of Day (0-24)"] = "Время суток (0-24)",
    ["Atmosphere Density (%)"] = "Плотность атмосферы (%)",
    ["Haze (%)"] = "Дымка (%)",
    ["Glare (%)"] = "Блики (%)",
    ["Rain"] = "Дождь",
    ["Add falling rain."] = "Добавить падающий дождь.",
    ["Snow"] = "Снег",
    ["Add falling snow."] = "Добавить падающий снег.",
    ["Reset Weather"] = "Сбросить погоду",
    ["Back to the default game sky and light."] = "Вернуть стандартное небо и свет игры.",
    ["Default"] = "По умолчанию",
    ["Day"] = "День",
    ["Sunset"] = "Закат",
    ["Dawn"] = "Рассвет",
    ["Night"] = "Ночь",
    ["Fog"] = "Туман",
    ["Storm"] = "Гроза",
    ["Neon"] = "Неон",
    ["Sandstorm"] = "Песчаная буря",
    -- tracers
    ["Tracer FX"] = "Трассеры",
    ["Replace the bullet trail with a bright custom tracer."] = "Заменить след пули на яркий кастомный трассер.",
    ["Tracer Style"] = "Стиль трассера",
    ["Classic"] = "Классика",
    ["Laser"] = "Лазер",
    ["Rainbow"] = "Радуга",
    ["Pink"] = "Розовый",
    ["Tracer Color"] = "Цвет трассера",
    ["Trail color when the Style is not Rainbow."] = "Цвет следа, когда стиль не Радуга.",
    ["Tracer Thickness"] = "Толщина трассера",
    ["Tracer Opacity (%)"] = "Яркость трассера (%)",
    -- ESP layout / tags offsets
    ["ESP Layout"] = "Раскладка ESP",
    ["Drag name, role, distance, health bar, weapon icons and price on the Roblox character."] = "Перетащи ник, роль, дистанцию, здоровье, иконки оружия и цену на человечке.",
    ["Drag the labels to move them"] = "Перетаскивай подписи, чтобы двигать их",
    ["Tags Offset X"] = "Сдвиг тегов по X",
    ["Tags Offset Y"] = "Сдвиг тегов по Y",
    ["Reset"] = "Сброс",
    -- server id
    ["Join by Server ID"] = "Зайти по ID сервера",
    ["Join"] = "Зайти",
    ["Server ID (Job ID)"] = "ID сервера (Job ID)",
    ["Server ID"] = "ID сервера",
    ["Copied"] = "Скопировано",
    ["empty ID"] = "пустой ID",
    -- car rvanka
    ["Target locked"] = "Цель зафиксирована",
    ["Press again to yank"] = "Нажми ещё раз — рванка",
    ["Target locked: %s. Press Nitro again to yank."] = "Цель: %s. Нажми нитро ещё раз — рванка.",
    ["Nitro"] = "Нитро",
    ["No target in sight"] = "Цель не найдена",
    ["Yank"] = "Рванка",
    ["Car noclip, fly car, speed and rvanka"] = "Ноклип, флай, скорость и рванка для машины",
    ["Hold Sprint in a car: the car drives in any direction. The character is not affected."] = "Зажми спринт в машине: машина едет в любом направлении. На персонажа не влияет.",
    -- binds panel / item sort
    ["Click a row to toggle"] = "Нажми на строку, чтобы включить",
    ["Price: high"] = "Цена: дороже",
    ["Price: low"] = "Цена: дешевле",
    ["Name A-Z"] = "Имя А-Я",
    ["Name Z-A"] = "Имя Я-А",
    -- anti-aim
    ["ANTI"] = "АНТИ",
    ["Anti-Aim"] = "Анти-аим",
    ["Spinbot and head tilt to trick aimbots"] = "Крутилка и поднятая голова против аимботов",
    ["Turn on spin and head tilt."] = "Включить крутилку и поднятую голову.",
    ["Spin for Others"] = "Крутиться для других",
    ["Your character spins for other players."] = "Твой персонаж крутится для других игроков.",
    ["Spin for Me"] = "Крутиться для себя",
    ["You also see your character spinning. Off: your view stays still."] = "Ты тоже видишь, как крутится персонаж. Выкл: твой обзор на месте.",
    ["Head Up"] = "Вверх ногами",
    ["Flip the character upside down so headshots miss."] = "Перевернуть персонажа вверх ногами, чтобы попадания в голову промахивались.",
    ["Spin Speed"] = "Скорость кручения",
    ["Head Tilt Angle"] = "Угол наклона головы",
    -- silent aim
    ["Silent Aim"] = "Сайлент аим",
    ["Bullets hit the closest player's head in FOV; your camera does not move."] = "Пули попадают в голову ближайшего игрока в FOV; камера не двигается.",
    ["Anti-Recoil (Screen Hold)"] = "Анти-отдача (экран на месте)",
    ["Lock the view while firing: recoil can not move the screen, you still aim with the mouse."] = "Держать обзор при стрельбе: отдача не двигает экран, мышью целиться можно.",
    ["Hold Aim (RMB)"] = "Прицел на ПКМ",
    ["Hold right mouse button while shooting to shrink the game spread."] = "Держать правую кнопку мыши при стрельбе, чтобы уменьшить разброс.",
    ["Silent FOV (px)"] = "FOV сайлента (пикс.)",
    ["Silent Distance (m)"] = "Дистанция сайлента (м)",
    ["Bones"] = "Кости",
    ["Hit Chance (%)"] = "Шанс попадания (%)",
    ["Only hit targets you can see (no hits through walls)."] = "Бить только видимых целей (без попаданий через стены).",
    -- fun
    ["FUN"] = "ФАН",
    ["Fun"] = "Фан",
    ["Hit sounds and visual skin changer"] = "Звук попадания и визуальная смена скина",
    ["Hit Sound"] = "Звук попадания",
    ["Play a bell sound when your shot damages a player."] = "Колокольчик, когда твой выстрел попал по игроку.",
    ["Hit Sound Style"] = "Звук попадания",
    ["Bell"] = "Колокол",
    ["Ding"] = "Динь",
    ["Bell 2"] = "Колокол 2",
    ["Hit"] = "Хит",
    ["Hitmark"] = "Хитмаркер",
    ["Osu"] = "Осу",
    ["Random Sound"] = "Случайный звук",
    ["Pick a random sound on every hit."] = "Выбирать случайный звук при каждом попадании.",
    ["Hit Volume (%)"] = "Громкость попадания (%)",
    ["Hit Pitch (%)"] = "Тон попадания (%)",
    ["Test Sound"] = "Проверить звук",
    ["Play the selected hit sound once."] = "Проиграть выбранный звук один раз.",
    ["Test"] = "Тест",
    ["Outfit Sets"] = "Готовые сэты",
    ["Custom Skin ID"] = "Свой ID скина",
    ["Shirt ID"] = "ID рубашки",
    ["Pants ID"] = "ID штанов",
    ["Any catalog ID"] = "Любой ID из каталога",
    ["Shirt"] = "Рубашка",
    ["Pants"] = "Штаны",
    ["Apply"] = "Применить",
    ["Reset Skin"] = "Сбросить скин",
    ["Remove the local skin change."] = "Убрать локальную смену скина.",
    ["Skin Changer"] = "Смена скина",
    ["Visual only: other players do not see the change."] = "Только визуально: другие игроки не видят изменение.",
    ["Shirt applied: %s"] = "Рубашка применена: %s",
    ["Pants applied: %s"] = "Штаны применены: %s",
    ["T-Shirt applied: %s"] = "Футболка применена: %s",
    ["Set applied: %s"] = "Сэт применён: %s",
    ["Skin reset."] = "Скин сброшен.",
    ["Enter a numeric ID."] = "Введи числовой ID.",
    ["Checking asset..."] = "Проверяю предмет...",
    ["Unsupported asset type: %s. Use Shirt or Pants."] = "Неподходящий тип: %s. Нужна рубашка или штаны.",
    ["Could not read asset info. Enter ID in Shirt or Pants field."] = "Не удалось узнать тип. Впиши ID в поле рубашки или штанов.",
    ["Show equipped weapon as an icon instead of a text name."] = "Показывать оружие в руках иконкой вместо текста.",
    ["Shoot in Vehicles"] = "Стрелять по игрокам в машинах",
    ["Aimbot and Silent Aim also target players in cars."] = "Аимбот и Silent Aim берут в цель игроков в машинах.",
    ["Vehicles"] = "Машины",
    ["Bugs & Ideas"] = "Баги и идеи",
    ["Found a bug or have an idea to improve the script? Write to Discord: #bug-report or #suggestions. Scripts will be updated - follow the updates."] = "Нашёл баг или есть идея улучшить скрипт? Напиши в Discord: #bug-report или #suggestions. Скрипты будут обновляться — следи за обновлениями.",
    ["Vertical health bar with HP number next to the player."] = "Вертикальная полоса здоровья с цифрой HP сбоку от игрока.",
    ["Click a row to toggle, click the key to rebind"] = "Клик по строке — вкл/выкл, клик по клавише — переназначить",
    ["Aim"] = "Аим",
    ["Silent aim, camera aimbot, trigger bot, shared FOV and hitboxes"] = "Сайлент аим, аимбот камерой, триггербот, общий FOV и хитбоксы",
    ["FOV (px)"] = "FOV (пикс.)",
    ["Team Check"] = "Проверка команды",
    ["Do not aim at teammates and civilians. Police aims at criminals, criminals at police."] = "Не целиться в своих и гражданских. Полиция бьёт преступников, преступники — полицию.",
    ["Bullets go to the closest enemy in FOV. Your camera stays still."] = "Пули летят в ближайшего врага в FOV. Камера не двигается.",
    ["Move the camera to the closest enemy in FOV."] = "Двигать камеру к ближайшему врагу в FOV.",
    ["Shoot when a target is in FOV."] = "Стрелять, когда цель в FOV.",
    ["Body parts that Aimbot and Silent Aim may target."] = "Части тела, по которым могут стрелять аимбот и сайлент аим.",
    ["Ignore targets behind walls (Aimbot and Silent Aim)."] = "Не брать цели за стенами (аимбот и сайлент аим).",
    ["Skip knocked players (Aimbot and Silent Aim)."] = "Пропускать сбитых игроков (аимбот и сайлент аим).",
    ["Show the shared FOV circle on screen."] = "Показывать общий круг FOV на экране.",
    ["Show the FOV circle on screen for Aimbot and Silent Aim."] = "Показывать круг FOV на экране для Aimbot и Silent Aim.",
    ["Boxes"] = "Боксы",
    ["Draw a box around each player. The box scales with distance by itself."] = "Рисовать бокс вокруг каждого игрока. Бокс сам меняет размер от дистанции.",
    ["Spin the character so aimbots cannot track it. Works together with the aimbot."] = "Крутить персонажа, чтобы аимботы не могли отследить его. Работает вместе с аимботом.",
    -- menu library additions
    ["COMPONENTS"] = "КОМПОНЕНТЫ", ["Components"] = "Компоненты",
    ["Widgets ready to use in your own tabs"] = "Виджеты, готовые для своих вкладок",
    ["Zenith Menu - quick summary"] = "Zenith Menu — краткая сводка",
    ["Stand-alone Roblox UI library: window, tabs, cards, toggles, sliders, buttons, color picker, search and themes. See the Components tab for examples. Tune everything in Settings."] = "Отдельная библиотека интерфейса для Roblox: окно, вкладки, карточки, переключатели, ползунки, кнопки, выбор цвета, поиск и темы. Примеры — во вкладке Компоненты. Всё настраивается в Настройках.",
    ["Menu look, theme, language and menu key"] = "Вид меню, тема, язык и клавиша меню",
    ["Widgets"] = "Виджеты", ["Toggle"] = "Переключатель",
    ["A switch with a state callback and an optional keybind square."] = "Переключатель с обратным вызовом и квадратиком для клавиши.",
    ["Slider"] = "Ползунок", ["Slider value"] = "Значение ползунка",
    ["Button"] = "Кнопка", ["Runs your function on click."] = "Запускает твою функцию по клику.",
    ["Clicked"] = "Нажато", ["Color"] = "Цвет",
    ["Opens the color picker popup."] = "Открывает окно выбора цвета.",
    ["Dependent Slider"] = "Зависимый ползунок",
    ["Show Dependent Row"] = "Показать зависимую строку",
    ["Turn this on to show the slider in the card below."] = "Включи, чтобы показать ползунок в карточке ниже.",
    ["Row Dependencies"] = "Зависимости строк",
    ["Unload Menu"] = "Выгрузить меню",
    ["Close the menu and remove Zenith from this session."] = "Закрыть меню и полностью убрать Zenith из сессии.",
    ["Menu"] = "Меню",
}

function tr(s, ...)
    if type(s) ~= "string" then return s end
    if LANG == "ru" and TR[s] then s = TR[s] end
    if select("#", ...) > 0 then
        local ok, r = pcall(string.format, s, ...)
        if ok then return r end
    end
    return s
end

function localizeGui()
    local root = ZENITH_GUI
    if not root then return end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextBox") then
            local ph = d:GetAttribute("EnPh")
            if ph == nil then
                ph = d.PlaceholderText or ""
                d:SetAttribute("EnPh", ph)
            end
            d.PlaceholderText = (LANG == "ru" and TR[ph]) or ph
        elseif d:IsA("TextLabel") or d:IsA("TextButton") then
            local key = d:GetAttribute("EnText")
            if key == nil then
                key = d.Text or ""
                d:SetAttribute("EnText", key)
            end
            local cur = d.Text or ""
            if cur == key or cur == TR[key] then
                d.Text = (LANG == "ru" and TR[key]) or key
            end
        end
    end
end

function setLanguage(lang)
    LANG = (lang == "ru") and "ru" or "en"
    UI.lang = LANG
    localizeGui()
end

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

-- ===== src/05_boot.lua =====
-- Remove leftovers from a previous run, then show the menu.
do
    local old = plr:WaitForChild("PlayerGui"):FindFirstChild("ZenithLoadingGui")
    if old then old:Destroy() end

    local function boot()
        if UNLOADED then return end
        setOrbVisible(true)
        openMenu()
    end
    task.spawn(boot)
end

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

-- ===== src/09_demo.lua =====
-- COMPONENTS: live demo of the widget API. Copy this block to build your own tab.
do
    local sf = makeScrollTab("demo")
    makeHeader(sf, "Components", "Widgets ready to use in your own tabs")

    local demoOn = false
    local demoColor = Color3.fromRGB(255, 46, 147)

    makeListCard(sf, 2, {
        makeToggleRow("Toggle", "A switch with a state callback and an optional keybind square.", false, function(v)
            demoOn = v
        end, "demo_toggle", "demoKey"),
        makeSliderRow("Slider", 0, 100, 50, function(v)
            -- callback runs on every change
        end, "demo_slider"),
        makeButtonRow("Button", "Runs your function on click.", "Click", function()
            if showBindToast then showBindToast(tr("Button"), tr("Clicked"), "") end
        end),
        makeColorRow("Color", "Opens the color picker popup.", function() return demoColor end, function(c)
            demoColor = c
        end, "demo_color"),
    }, "Widgets")

    -- Example of a feature toggle that hides its own settings rows with ZenRowDep.
    local xpRow = makeSliderRow("Dependent Slider", 1, 10, 5, function() end, "demo_dep")
    ZenRowDep(xpRow, function() return demoOn end)
    makeListCard(sf, 3, {
        makeToggleRow("Show Dependent Row", "Turn this on to show the slider in the card below.", demoOn, function(v)
            demoOn = v
        end, "demo_dep_toggle"),
        xpRow,
    }, "Row Dependencies")
end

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
