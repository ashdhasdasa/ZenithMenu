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
