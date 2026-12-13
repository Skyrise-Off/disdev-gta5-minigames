-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Data crack (docs/minigames/data-crack.md): the « hackingNG » download hack of the story mission The Bureau Raid,
-- drawn over the hacking computer. 8 blocks go up and down; lock each one while it crosses the window. The rules
-- (shared/rules/pulse.lua) use the game's own positions, speeds, window and sounds.
-- Options: speed (0.55 = the game), seconds (optional time limit), misses (optional miss limit), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Pc, Pulse = MG.Util, MG.HackingPc, MG.Rules.Pulse

local DICT = 'hackingNG'
local SOUNDS = 'DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS'
local MAIN_W, MAIN_H = 0.731, 1.306 -- size of the frame sprite in the game
local BLOCK_SIZE = 0.4
local FLASH_MS = 120 -- red flash after a miss (the game draws it for a single frame)

---@type integer?
local moving = nil -- looping sound of the current block

local function stopMoving()
    Util.stopSound(moving)
    moving = nil
end

---@param s PulseState
---@param flash boolean
local function draw(s, flash)
    if IsPauseMenuActive() then
        return
    end
    DrawSprite(DICT, 'DHMain', 0.5, 0.5, MAIN_W, MAIN_H, 0.0, 255, flash and 0 or 255, flash and 0 or 255, 255)
    for i, b in ipairs(s.blocks) do
        DrawSprite(
            DICT,
            i == s.current and 'DHCompHi' or 'DHComp',
            Pulse.X[i],
            b.y,
            BLOCK_SIZE,
            BLOCK_SIZE,
            0.0,
            255,
            255,
            255,
            255
        )
    end
    if flash then
        DrawRect(0.5, 0.5, 4.0, 4.0, 255, 0, 0, 100)
    end
end

---The moving block hums; its pitch follows its height (the game's « PinMovementY »).
---@param s PulseState
local function hum(s)
    if not moving then
        moving = GetSoundId()
        PlaySoundFrontend(moving, 'Pin_Movement', SOUNDS, true)
    end
    local phase = s.blocks[s.current].phase
    SetVariableOnSound(moving, 'PinMovementY', phase >= 0.5 and 2.0 * (1.0 - phase) or 2.0 * phase)
end

---@param handle integer
---@param opts table
---@param session table
---@return string result
local function crack(handle, opts, session)
    Util.invoke(handle, 'SET_CURSOR_VISIBILITY', false)
    local s = Pulse.new({ speed = tonumber(opts.speed) or 0.55 })
    local endsAt = opts.seconds and GetGameTimer() + math.floor(opts.seconds * 1000) or nil
    local misses, flashUntil, wasIn, current = 0, 0, false, 1
    while not session.cancelled do
        Util.frame()
        Pc.draw(handle)
        if Util.quit(session, Pc.QUIT) then
            return 'cancelled'
        end
        if endsAt and GetGameTimer() >= endsAt then
            Util.sound('HACKING_FAILURE')
            return 'timeout'
        end
        Pulse.step(s, GetFrameTime())
        if s.current ~= current then
            current = s.current
            stopMoving()
        end
        hum(s)
        local inside = Pulse.inWindow(s)
        if inside and not wasIn then
            Util.sound('Pin_Centred', SOUNDS)
        end
        wasIn = inside
        if Util.anyPressed(Pc.SELECT) then
            MG.start(session)
            local event = Pulse.press(s)
            if event == 'done' then
                stopMoving()
                draw(s, false)
                Util.sound('Hack_Success', SOUNDS)
                return 'success'
            elseif event == 'good' then
                Util.sound('Pin_Good', SOUNDS)
            else
                flashUntil = GetGameTimer() + FLASH_MS
                SetPadShake(0, 100, 100)
                if event == 'bad' then
                    Util.sound('Pin_Bad', SOUNDS)
                    misses = misses + 1
                    if opts.misses and misses >= opts.misses then
                        stopMoving()
                        Util.sound('HACKING_FAILURE')
                        return 'failed'
                    end
                end
            end
        end
        draw(s, GetGameTimer() < flashUntil)
        Util.drawHints(session)
    end
    return 'cancelled'
end

MG.register('datacrack', {
    minBuild = 0,
    cancelHint = Util.ESCAPE,
    hintSlots = Pc.hintSlots, -- quit and select
    play = function(opts, session)
        local handle = Pc.open()
        if not handle or not Util.loadTextures(DICT) then
            if handle then
                SetScaleformMovieAsNoLongerNeeded(handle)
            end
            return 'unavailable'
        end
        local ok, result = pcall(function()
            Pc.desktop(handle, opts.texts)
            return crack(handle, opts, session)
        end)
        Pc.close(handle)
        if not ok then
            error(result, 0)
        end
        return result
    end,
    cleanup = function()
        stopMoving()
        SetStreamedTextureDictAsNoLongerNeeded(DICT)
    end,
})
