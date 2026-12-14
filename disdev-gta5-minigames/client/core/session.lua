-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Runs one minigame at a time. Every game registers itself with MG.register(name, def):
--   def.minBuild  oldest game build where it exists (GetGameBuildNumber)
--   def.cancelHint  control shown by the cancel key hint (hints = 'cancel') when the caller gave no cancelKey
--   def.hintSlots(session, keyboard) -> slots  optional: the minigame's key hints (hints = true) drawn by
--                   Util.drawHints; session.hintStage (any value) redraws them when the stage of the game changes
--   def.keepsHud  optional, true = the HUD stays by default (a minigame played in the world: the drill)
--   def.play(opts, session) -> result  waits until the game is over; session.cancelled = true asks it to stop
--   def.cleanup()  optional, frees everything (also called when the resource stops)
-- A game reads its quit keys plus opts.cancelKey with Util.quit(session, keys), calls MG.start(session) on the
-- player's first input that plays, and Util.drawHints(session) after drawing its screen.
-- While a game is on screen the HUD and ox_inventory are put aside (client/core/hud.lua, options hideHud and
-- lockInventory).
-- Results: 'success', 'failed', 'timeout', 'cancelled', 'unavailable' (movie or build missing), 'busy', 'error'.

MG = MG or {}
MG.games = {}

---@class MGSession
---@field name string
---@field cancelled boolean the minigame must stop (result 'cancelled')
---@field started boolean the player made his first input that plays
---@field cancelKeys integer[] controls given by the caller that also cancel
---@field cancelHint integer control shown by the cancel key hint
---@field cancelText string text of the cancel key hint
---@field onStart function|table|nil
---@field help integer? INSTRUCTIONAL_BUTTONS movie drawn by Util.drawHints (hints = 'cancel', or def.hintSlots)
---@field hintSlots (fun(session: MGSession, keyboard: boolean): table)? the minigame's key hints (hints = true)
---@field hintStage any the stage of the game the key hints depend on (def.hintSlots)
---@field hintsDrawn string? input device and stage the key hints were drawn for
---@field texts table texts of the call (key hints in the game language, then MG.Config.texts, then opts.texts)

local current = nil ---@type MGSession?

---@param name string
---@param def { minBuild: integer, cancelHint: integer?, hintSlots: function?, keepsHud: boolean?, play: fun(opts: table, session: table): string, cleanup: fun()? }
function MG.register(name, def)
    MG.games[name] = def
end

---The game's own translation of a text label, nil when the game has none.
---@param label string
---@return string?
local function gameText(label)
    if DoesTextLabelExist(label) then
        return GetLabelText(label)
    end
    return nil
end

---The preset of the difficulty, then every value given by the caller on top. A style with its own presets
---(MG.Config.presets[name .. '_' .. style], e.g. fingerprint_island) uses them instead of the minigame's.
---@param name string
---@param opts table?
---@return table
local function settings(name, opts)
    opts = type(opts) == 'table' and opts or {}
    local presets = opts.style and MG.Config.presets[name .. '_' .. tostring(opts.style)]
        or MG.Config.presets[name]
        or {}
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
    local shared = MG.Options.read(opts)
    out.cancelKey = nil
    out.hints, out.cancelKeys, out.onStart = shared.hints, shared.cancelKeys, shared.onStart
    out.hideHud, out.lockInventory = shared.hideHud, shared.lockInventory
    local texts = MG.HintTexts.resolve(GetCurrentLanguage(), gameText)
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

---The player made his first input that plays. Called by the minigame; runs opts.onStart once, in its own thread so
---a slow or failing callback never stops the minigame.
---@param session MGSession
function MG.start(session)
    if session.started then
        return
    end
    session.started = true
    local cb = session.onStart
    if not cb then
        return
    end
    CreateThread(function()
        local ok, err = pcall(cb --[[@as function]], session.name)
        if not ok then
            print(('^3[disdev-gta5-minigames] onStart of %s failed: %s^7'):format(session.name, tostring(err)))
        end
    end)
end

---Plays a minigame and waits for its end.
---@param name string
---@param opts table?
---@return boolean success
---@return string result
---@return boolean started the player made his first input that plays (false = closed before starting)
function MG.play(name, opts)
    local def = MG.games[name]
    if not def then
        return false, 'unavailable', false
    end
    if current then
        return false, 'busy', false
    end
    if def.minBuild and not MG.Util.hasBuild(def.minBuild) then
        return false, 'unavailable', false
    end
    local set = settings(name, opts)
    ---@type MGSession
    local session = {
        name = name,
        cancelled = false,
        started = false,
        cancelKeys = set.cancelKeys,
        cancelHint = set.cancelKeys[1] or def.cancelHint or MG.Util.ESCAPE,
        onStart = set.onStart,
        cancelText = set.texts.hintCancel,
        hintSlots = set.hints == true and def.hintSlots or nil,
        texts = set.texts,
    }
    current = session
    if set.hints == 'cancel' or session.hintSlots then
        session.help = MG.Util.loadMovie(MG.Util.HELP)
    end
    MG.Hud.begin(MG.Options.hidesHud(set.hideHud, def.keepsHud, MG.Config.hideHud), set.lockInventory)
    local ok, result = pcall(def.play, set, session)
    if def.cleanup then
        pcall(def.cleanup)
    end
    MG.Hud.finish()
    if session.help then
        SetScaleformMovieAsNoLongerNeeded(session.help)
        session.help = nil
    end
    current = nil
    if not ok then
        print(('^1[disdev-gta5-minigames] %s failed: %s^7'):format(name, tostring(result)))
        return false, 'error', session.started
    end
    if session.cancelled and result ~= 'success' then
        result = 'cancelled'
    end
    return result == 'success', result, session.started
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
    MG.Hud.finish()
end)
