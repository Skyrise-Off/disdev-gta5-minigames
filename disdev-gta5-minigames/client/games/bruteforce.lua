-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- BruteForce (docs/minigames/bruteforce.md): the password cracker of the game's hacking computer. The player opens
-- BruteForce.exe on the desktop; one letter of the password scrolls in each of the 8 columns and he clicks it while it
-- is in the window. A wrong letter costs a life.
-- Options: lives, seconds, speed (0-255, every column) or speeds (8 values), word (8 letters), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Pc = MG.Util, MG.HackingPc

---@param word any
---@return string 8 letters, upper case
local function password(word)
    if type(word) == 'string' then
        word = word:upper():gsub('[^A-Z]', '')
        if #word == 8 then
            return word
        end
    end
    local words = MG.Config.words
    return words[math.random(1, #words)]
end

---@param opts table
---@return integer[] 8 speeds, 0-255
local function speeds(opts)
    local out = {}
    for i = 1, 8 do
        local v = type(opts.speeds) == 'table' and opts.speeds[i] or opts.speed
        out[i] = math.max(0, math.min(255, math.floor(tonumber(v) or 50)))
    end
    return out
end

---@param handle integer
---@param opts table
---@param word string
local function openCracker(handle, opts, word)
    Util.invoke(handle, 'SET_LIVES', opts.lives, opts.lives)
    for column, speed in ipairs(speeds(opts)) do
        Util.invoke(handle, 'SET_COLUMN_SPEED', column - 1, speed)
    end
    Util.invoke(handle, 'RUN_PROGRAM', 83.0)
    Util.invoke(handle, 'SET_ROULETTE_WORD', word)
end

---@param handle integer
---@param opts table
---@param session table
---@return string result
local function crack(handle, opts, session)
    local word = password(opts.word)
    local lives = math.max(1, math.floor(opts.lives))
    opts.lives = lives
    openCracker(handle, opts, word)
    local endsAt = GetGameTimer() + math.floor(opts.seconds * 1000)
    local cursor, clock, pending = { x = -1.0, y = -1.0 }, { shown = -1 }, nil
    local countdown = GetSoundId()
    PlaySoundFrontend(countdown, 'HACKING_COUNTDOWN_CRACK_PASS', '', true)
    local function finish(won, text, result)
        Util.stopSound(countdown)
        Pc.outcome(handle, session, 'SET_ROULETTE_OUTCOME', won, text)
        return result
    end
    while not session.cancelled do
        Util.frame()
        Pc.draw(handle)
        Util.drawHints(session)
        if Util.quit(session, Pc.QUIT) then
            Util.stopSound(countdown)
            return 'cancelled'
        end
        Pc.cursor(handle, cursor)
        local left = endsAt - GetGameTimer()
        Pc.countdown(handle, clock, left)
        if left <= 0 then
            return finish(false, opts.texts.denied, 'timeout')
        end
        local id = Util.answer(pending)
        if id then
            pending = nil
            if id == Pc.ANSWER.POWER_OFF then
                Util.stopSound(countdown)
                return 'cancelled'
            elseif id == Pc.ANSWER.LETTER_GOOD then
                Util.sound('HACKING_CLICK_GOOD')
            elseif id == Pc.ANSWER.LETTER_WRONG then
                lives = lives - 1
                Util.invoke(handle, 'SET_ROULETTE_WORD', word) -- the columns start again from the word
                Util.invoke(handle, 'SET_LIVES', lives, opts.lives)
                Util.sound('HACKING_CLICK_BAD')
                if lives <= 0 then
                    return finish(false, opts.texts.denied, 'failed')
                end
            elseif id == Pc.ANSWER.WORD_FOUND then
                return finish(true, opts.texts.granted, 'success')
            end
        elseif not pending and Util.anyPressed(Pc.SELECT) then
            pending = Util.ask(handle, 'SET_INPUT_EVENT_SELECT')
            Util.sound('HACKING_CLICK')
        end
    end
    Util.stopSound(countdown)
    return 'cancelled'
end

MG.register('bruteforce', {
    minBuild = 0,
    cancelHint = Util.ESCAPE,
    hintSlots = Pc.hintSlots, -- quit and select
    play = function(opts, session)
        local handle = Pc.open()
        if not handle then
            return 'unavailable'
        end
        local ok, result = pcall(function()
            Pc.desktop(handle, opts.texts)
            if not Pc.waitProgram(handle, session) then
                return 'cancelled'
            end
            return crack(handle, opts, session)
        end)
        Pc.close(handle)
        if not ok then
            error(result, 0)
        end
        return result
    end,
})
