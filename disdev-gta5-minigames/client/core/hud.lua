-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- What is put aside while a minigame is on screen, and given back at its end (options hideHud and lockInventory,
-- shared/options.lua):
--   HUD      the game's HUD and radar (hidden every frame by Util.frame) and esx_hud when it runs (export HudToggle)
--   ox_inventory  can't be opened (state invBusy) and its hotbar (Tab) and hotkeys 1-5 are off (state invHotkeys):
--            its key bindings are key mappings, not controls, so disabling the controls does not stop them
-- Only what was changed here is given back, and only if nobody changed it meanwhile. The states are written locally
-- (not replicated): servers with sv_stateBagStrictMode refuse replicated writes from a client, and ox_inventory reads
-- them through its own change handlers (docs: ox_inventory Client functions, Statebags).

MG = MG or {}
local Hud = {}
MG.Hud = Hud

Hud.hideThisFrame = false -- read by Util.frame: the game's HUD and radar are hidden every frame of the minigame

local changed = nil ---@type { esxHud: boolean, invBusy: boolean, invHotkeys: boolean }?

---@param label string
---@param fn function
local function try(label, fn)
    local ok, err = pcall(fn)
    if not ok then
        print(('^3[disdev-gta5-minigames] %s failed: %s^7'):format(label, tostring(err)))
    end
    return ok
end

---Puts the HUD and the inventory aside for one minigame.
---@param hideHud boolean
---@param lockInventory boolean
function Hud.begin(hideHud, lockInventory)
    Hud.finish() -- never two layers
    local state = { esxHud = false, invBusy = false, invHotkeys = false }
    changed = state
    Hud.hideThisFrame = hideHud
    if hideHud and GetResourceState('esx_hud') == 'started' then
        state.esxHud = try('esx_hud HudToggle', function()
            exports.esx_hud:HudToggle(false)
        end)
    end
    if lockInventory and GetResourceState('ox_inventory') == 'started' then
        local bag = LocalPlayer.state
        if not bag.invBusy then
            bag:set('invBusy', true, false)
            state.invBusy = true
        end
        if bag.invHotkeys ~= false then
            bag:set('invHotkeys', false, false)
            state.invHotkeys = true
        end
    end
end

---Gives back what Hud.begin put aside. Safe to call when nothing is aside (resource stop).
function Hud.finish()
    local state = changed
    Hud.hideThisFrame = false
    if not state then
        return
    end
    changed = nil
    local bag = LocalPlayer.state
    if state.invBusy and bag.invBusy == true then
        bag:set('invBusy', false, false)
    end
    if state.invHotkeys and bag.invHotkeys == false then
        bag:set('invHotkeys', true, false)
    end
    if state.esxHud and GetResourceState('esx_hud') == 'started' then
        try('esx_hud HudToggle', function()
            exports.esx_hud:HudToggle(true)
        end)
    end
end
