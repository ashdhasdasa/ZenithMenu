# ZenithMenu

Stand-alone Roblox UI library extracted from Zenith. It is the menu shell only:
window, tabs, cards, toggles, sliders, buttons, color rows, color picker, search,
themes, language switch (English / Russian), keybind picking and keybinding squares.

## Structure

- `src/` — source parts. They are joined in sorted order into one script.
- `builder.py` — checks every part and builds one script.
- `build/zenith.lua` — result of the build (not tracked).
- `.github/workflows/build.yml` — runs the builder on every push and uploads the artifact.

## Build

```bash
py -3 builder.py
```

## Executor

You need a Roblox script executor (injector) to run the script.
Free Windows option: **Solara** — official site: <https://getsolara.dev/>.
Download only from the official site. Using an executor breaks the Roblox rules
and can get your account banned.

## Use

Run `build/zenith.lua` with your executor. The menu opens on start. Press
`RightShift` (rebindable in Settings) or the button in the top bar to show/hide it.
The top bar also has FPS, ping and the server ID copy button.

## Add your own tab

Create `src/11_mytab.lua`:

```lua
do
    local sf = makeScrollTab("mytab")          -- id must be added to the tabs list in src/06_elements.lua
    makeHeader(sf, "My Tab", "Short description")

    local enabled = false
    makeListCard(sf, 2, {
        makeToggleRow("My Toggle", "What it does.", false, function(v)
            enabled = v
        end, "my_toggle", "myKey"),
        makeSliderRow("My Slider", 0, 100, 50, function(v)
            -- callback on every change
        end, "my_slider"),
        makeButtonRow("My Button", "Runs on click.", "Click", function()
            -- your code
        end),
        makeColorRow("My Color", "Opens the color picker.", function() return Color3.new(1, 1, 1) end, function(c)
            -- new color
        end, "my_color"),
    }, "My Card")
end
```

Tab rows live in `tabs` at the top of `src/06_elements.lua`. Available icons:
`grid`, `eye`, `combat`, `box`, `car`, `dots`, `radar`, `world`, `sliders`.

## Widget API

- `makeScrollTab(id)` — creates the scroll frame for a tab and returns it.
- `makeHeader(sf, title, subtitle)` — big title block on top of a tab.
- `makeCard(parent, title, text, watermark)` — simple text card.
- `makeListCard(sf, order, rows, title)` — card that holds rows; click the title to collapse it.
- `makeToggleRow(title, desc, default, onChange, regKey, bindKey)` — switch. `bindKey` adds a keybind square.
- `makeSliderRow(title, min, max, value, onChange, regKey)` — slider.
- `makeButtonRow(title, desc, buttonText, onClick)` — button row.
- `makeColorRow(title, desc, getColor, setColor, regKey)` — color preview row with picker.
- `ZenRowDep(row, fn)` — show the row only while `fn()` is not `false`.
- `tr(text)` — returns the current-language text.
- `showBindToast(title, state, key)` — top toast notification.
- `openColorPicker(title, initialColor, onChange)` — color picker popup.
- `unloadScript()` — close the menu and destroy its GUI. `ZenOnUnload(fn)` adds a cleanup callback.
- `setContent(id)` — open a tab by id. `UI` holds the current look settings (see `src/01_core.lua`).

## Notes

- The library does not include any game features. It only builds the interface.
- Configs, server tools and blacklist from the original script are not included.
- `src/03_lang.lua` keeps the full translation table of the original script; the extra
  keys do no harm.
