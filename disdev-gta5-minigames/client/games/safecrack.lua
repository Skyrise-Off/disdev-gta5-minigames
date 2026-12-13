-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Safe cracking (docs/minigames/safe-crack.md): the game's dial (« MPSafeCracking » textures), its tumbler sounds and
-- the player's safe-cracking animations. Turn the dial with A / D (left stick); the dial shakes and the tumbler sound
-- rises as the number gets close; stay on it to drop the pin. After each pin, turn the other way. Rules:
-- shared/rules/safe.lua.
-- Options: locks (1-3), tolerance (degrees), holdMs, seconds (optional time limit), animation (default true), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Rules = MG.Util, MG.Rules.Safe

local DICT_TEX = 'MPSafeCracking'
local DICT_ANIM = 'mini@safe_cracking'
local SOUNDS = 'SAFE_CRACK_SOUNDSET'
local BANK = 'SAFE_CRACK'
local TURN_AXIS = 30 -- move left / right (A / D, left stick)
local QUIT = { 202, 194, 73 } -- Escape, Backspace, X
local CANCEL_HINT = 73 -- X, the key shown by the cancel hint (hints = 'cancel')
local REPEAT_MS = 70 -- a held key turns one number every 70 ms, as in the game
local AXIS_DEAD = 0.2
local BG = { x = 0.5, y = 0.5, w = 0.298, h = 0.495 } -- the game's sizes
local DIAL = { x = 0.499, y = 0.499, w = 0.15, h = 0.25 }
local SHAKE = 0.0007 -- jitter of the dial per band of closeness
local IDLES = { 'idle_base', 'idle_heavy_breathe', 'idle_look_around' }

local state = { animated = false, sound = nil, bank = false } ---@type { animated: boolean, sound: integer?, bank: boolean }

---@param clip string
---@param loop boolean
local function gesture(clip, loop)
    if state.animated then
        TaskPlayAnim(PlayerPedId(), DICT_ANIM, clip, 4.0, -4.0, -1, loop and 1 or 0, 0.0, false, false, false)
    end
end

---@param name string
local function tumbler(name)
    PlaySoundFrontend(-1, name, SOUNDS, true)
end

---The tick of the dial; its « in zone » value follows the closeness, as in the game.
---@param s SafeState
local function tick(s)
    Util.stopSound(state.sound)
    state.sound = GetSoundId()
    PlaySoundFrontend(state.sound, 'TUMBLER_TURN', SOUNDS, true)
    SetVariableOnSound(state.sound, 'TUMBLER_IN_ZONE', Rules.closeness(s) / 5.0)
end

---@param s SafeState
---@param jitter { x: number, y: number, untilAt: integer }
---@param texts table
local function draw(s, jitter, texts)
    local level = Rules.closeness(s)
    local now = GetGameTimer()
    if level > 0 and now >= jitter.untilAt then
        local r = SHAKE * level
        jitter.x, jitter.y = math.random() * 2 * r - r, math.random() * 2 * r - r
        jitter.untilAt = now + 100 - 20 * level
    elseif level == 0 then
        jitter.x, jitter.y = 0.0, 0.0
    end
    DrawSprite(DICT_TEX, 'Dial_BG', BG.x + jitter.x, BG.y + jitter.y, BG.w, BG.h, 0.0, 255, 255, 255, 255)
    DrawSprite(DICT_TEX, 'Dial', DIAL.x + jitter.x, DIAL.y + jitter.y, DIAL.w, DIAL.h, s.angle, 255, 255, 255, 255)
    Util.text(texts.locks:format(s.lock, s.locks), 0.5, 0.78, 0.5)
end

---@param s SafeState
---@param dir integer
---@return boolean reset
local function turn(s, dir)
    if Rules.turn(s, dir) == 'reset' then
        tumbler('TUMBLER_RESET')
        return true
    end
    tick(s)
    gesture(dir > 0 and 'dial_turn_clock_fast' or 'dial_turn_anti_fast', false)
    return false
end

---@param opts table
---@param session table
---@return string result
local function crack(opts, session)
    local s = Rules.new({ locks = opts.locks, tolerance = opts.tolerance, holdMs = opts.holdMs })
    local endsAt = opts.seconds and GetGameTimer() + math.floor(opts.seconds * 1000) or nil
    local jitter = { x = 0.0, y = 0.0, untilAt = 0 }
    local nextTurn, idleAt, last = 0, 0, GetGameTimer()
    gesture('step_into', false)
    while not session.cancelled do
        Util.frame()
        local now = GetGameTimer()
        local dt = now - last
        last = now
        if Util.quit(session, QUIT) then
            return 'cancelled'
        end
        if endsAt and now >= endsAt then
            tumbler('TUMBLER_RESET')
            return 'timeout'
        end
        local axis = GetDisabledControlNormal(Util.PLAYER, TURN_AXIS)
        if math.abs(axis) > AXIS_DEAD then
            if now >= nextTurn then
                nextTurn = now + REPEAT_MS
                MG.start(session)
                turn(s, axis < 0 and 1 or -1)
            end
            idleAt = now + 600
        else
            nextTurn = 0
            if idleAt > 0 and now >= idleAt then
                idleAt = 0
                gesture(IDLES[math.random(1, #IDLES)], true)
            end
            local event = Rules.hold(s, dt)
            if event == 'pin' then
                tumbler('TUMBLER_PIN_FALL')
                SetPadShake(0, 200, 250)
            elseif event == 'open' then
                tumbler('TUMBLER_PIN_FALL_FINAL')
                tumbler('SAFE_DOOR_OPEN')
                draw(s, jitter, opts.texts)
                gesture('door_open_succeed_stand', false)
                return 'success'
            elseif Rules.closeness(s) == 5 then
                SetPadShake(0, 300, 180)
            end
        end
        draw(s, jitter, opts.texts)
        Util.cancelHelp(session)
    end
    return 'cancelled'
end

MG.register('safecrack', {
    minBuild = 0,
    cancelHint = CANCEL_HINT,
    play = function(opts, session)
        if not Util.loadTextures(DICT_TEX) then
            return 'unavailable'
        end
        RequestAmbientAudioBank(BANK, false)
        state.bank = true
        state.animated = opts.animation ~= false and Util.loadAnim(DICT_ANIM)
        local result = crack(opts, session)
        if result ~= 'success' then
            gesture('step_out', false)
        end
        return result
    end,
    cleanup = function()
        Util.stopSound(state.sound)
        state.sound = nil
        SetStreamedTextureDictAsNoLongerNeeded(DICT_TEX)
        if state.animated then
            state.animated = false
            RemoveAnimDict(DICT_ANIM)
        end
        if state.bank then
            state.bank = false
            ReleaseAmbientAudioBank()
        end
    end,
})
