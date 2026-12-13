-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- The options every minigame shares (docs/api.md « Common options »), read without any native so tests/run.lua can
-- check them:
--   hints      true (default) = the minigame's own key hints, 'cancel' = only the cancel key, false = no key hint
--   cancelKey  a control index (or a list of them) that also cancels; the minigame's own quit keys keep working
--   onStart    function called once, on the player's first input that plays
--   hideHud    true = hide the HUD, the radar and esx_hud while the minigame is on screen, false = keep them;
--              nil (default) = the minigame's default (hidden on screen minigames, kept on the drill, played in the world)
--   lockInventory  true (default) = ox_inventory can't be opened and its hotbar (Tab) and hotkeys are off meanwhile

MG = MG or {}
local Options = {}
MG.Options = Options

Options.MAX_CONTROL = 360 -- highest control index of the game

---@param value any
---@return boolean|'cancel'
function Options.hints(value)
    if value == false or value == 'cancel' then
        return value
    end
    return true
end

---@param value any a control index or a list of control indexes
---@return integer[] valid control indexes, empty when none
function Options.cancelKeys(value)
    local list = type(value) == 'table' and value or { value }
    local out = {}
    for i = 1, #list do
        local n = tonumber(list[i])
        n = n and math.tointeger(n)
        if n and n >= 0 and n <= Options.MAX_CONTROL then
            out[#out + 1] = n
        end
    end
    return out
end

---A function, or a function reference sent by another resource (a table that can be called).
---@param value any
---@return function|table|nil
function Options.callback(value)
    if type(value) == 'function' then
        return value
    end
    if type(value) == 'table' then
        local meta = getmetatable(value)
        if type(meta) == 'table' and meta.__call then
            return value
        end
    end
    return nil
end

---A yes / no option: true or false as given, anything else = nil (the default decides).
---@param value any
---@return boolean?
function Options.flag(value)
    if value == true or value == false then
        return value
    end
    return nil
end

---Reads the shared options of a call.
---@param opts table?
---@return { hints: boolean|'cancel', cancelKeys: integer[], onStart: function|table|nil, hideHud: boolean?, lockInventory: boolean }
function Options.read(opts)
    opts = type(opts) == 'table' and opts or {}
    return {
        hints = Options.hints(opts.hints),
        cancelKeys = Options.cancelKeys(opts.cancelKey),
        onStart = Options.callback(opts.onStart),
        hideHud = Options.flag(opts.hideHud),
        lockInventory = Options.flag(opts.lockInventory) ~= false,
    }
end

---Whether the HUD is hidden: the caller's choice, else the minigame's default, else the resource's.
---@param asked boolean? hideHud of the call
---@param keepsHud boolean? the minigame keeps the HUD by default (played in the world: the drill)
---@param default boolean? MG.Config.hideHud
---@return boolean
function Options.hidesHud(asked, keepsHud, default)
    if asked ~= nil then
        return asked
    end
    if keepsHud then
        return false
    end
    return default == true
end
