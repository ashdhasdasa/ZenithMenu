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
