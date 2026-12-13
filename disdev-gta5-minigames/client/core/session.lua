-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Runs one minigame at a time. Every game registers itself with MG.register(name, def):
--   def.minBuild  oldest game build where it exists (GetGameBuildNumber)
--   def.play(opts, session) -> result  waits until the game is over; session.cancelled = true asks it to stop
--   def.cleanup()  optional, frees everything (also called when the resource stops)
-- Results: 'success', 'failed', 'timeout', 'cancelled', 'unavailable' (movie or build missing), 'busy', 'error'.

MG = MG or {}
MG.games = {}

local current = nil ---@type { name: string, cancelled: boolean }?

---@param name string
---@param def { minBuild: integer, play: fun(opts: table, session: table): string, cleanup: fun()? }
function MG.register(name, def)
    MG.games[name] = def
end

---The preset of the difficulty, then every value given by the caller on top.
---@param name string
---@param opts table?
---@return table
local function settings(name, opts)
    opts = type(opts) == 'table' and opts or {}
    local presets = MG.Config.presets[name] or {}
    local level = presets[opts.difficulty] and opts.difficulty or MG.Config.defaultDifficulty
    local out = {}
    for k, v in pairs(presets[level] or {}) do
        out[k] = v
    end
    for k, v in pairs(opts) do
        if k ~= 'texts' then
            out[k] = v
        end
    end
    out.difficulty = level
    local texts = {}
    for k, v in pairs(MG.Config.texts) do
        texts[k] = v
    end
    if type(opts.texts) == 'table' then
        for k, v in pairs(opts.texts) do
            texts[k] = tostring(v)
        end
    end
    out.texts = texts
    return out
end

---@return boolean
function MG.busy()
    return current ~= nil
end

---Asks the minigame on screen to stop (result 'cancelled').
function MG.cancel()
    if current then
        current.cancelled = true
    end
end

---Plays a minigame and waits for its end.
---@param name string
---@param opts table?
---@return boolean success
---@return string result
function MG.play(name, opts)
    local def = MG.games[name]
    if not def then
        return false, 'unavailable'
    end
    if current then
        return false, 'busy'
    end
    if def.minBuild and not MG.Util.hasBuild(def.minBuild) then
        return false, 'unavailable'
    end
    local session = { name = name, cancelled = false }
    current = session
    local ok, result = pcall(def.play, settings(name, opts), session)
    if def.cleanup then
        pcall(def.cleanup)
    end
    current = nil
    if not ok then
        print(('^1[disdev-gta5-minigames] %s failed: %s^7'):format(name, tostring(result)))
        return false, 'error'
    end
    if session.cancelled and result ~= 'success' then
        result = 'cancelled'
    end
    return result == 'success', result
end

AddEventHandler('onResourceStop', function(resource)
    if resource ~= GetCurrentResourceName() then
        return
    end
    for _, def in pairs(MG.games) do
        if def.cleanup then
            pcall(def.cleanup)
        end
    end
end)
