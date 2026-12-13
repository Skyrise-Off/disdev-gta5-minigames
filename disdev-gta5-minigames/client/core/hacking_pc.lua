-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- The game's hacking computer, the HACKING_PC scaleform movie (docs/minigames/bruteforce.md): its desktop, its cursor,
-- its countdown and its last screen. Used by the BruteForce, the HackConnect and the data crack.

MG = MG or {}
local Util = MG.Util
local Pc = {}
MG.HackingPc = Pc

Pc.MOVIE = 'HACKING_PC'
Pc.SELECT = { 201, 24, 237 } -- Enter, left click, cursor click
Pc.QUIT = { 202, 194 } -- Escape, Backspace
Pc.WARMUP_FRAMES = 3 -- the movie is drawn a few frames before its programs are opened, else it may stay closed

-- what the movie answers to a click (read in the game's scripts, docs/minigames/bruteforce.md)
Pc.ANSWER = {
    POWER_OFF = 6,
    CONNECT_ICON = 82, -- HackConnect.exe opened from the desktop
    CRACK_ICON = 83, -- BruteForce.exe opened from the desktop
    IP_FOUND = 84,
    IP_WRONG = 85,
    WORD_FOUND = 86,
    LETTER_WRONG = 87,
    LETTER_GOOD = 92,
}

-- key hints (hints = true): the game explains these keys in its help text while the computer is on screen
-- (fm_content_island_heist, H_USE_PC6-9: select with Enter / the mouse button, quit with Escape)
local SELECT_KEYBOARD, SELECT_PAD = 237, 201 -- left mouse button, A
local MOVE_KEYBOARD = { 32, 33, 34, 35 } -- W, S, A, D (the arrows work too)
local MOVE_PAD = { 172, 173, 174, 175 } -- d-pad

---The key hints of the hacking computer: quit, select, and move on the HackConnect grid (session.hintStage = 'grid').
---@param session MGSession
---@param keyboard boolean
---@return table slots
function Pc.hintSlots(session, keyboard)
    local texts = session.texts
    local slots = {
        { session.cancelHint, #session.cancelKeys > 0 and texts.hintCancel or texts.hintExit },
        { keyboard and SELECT_KEYBOARD or SELECT_PAD, texts.hintSelect },
    }
    if session.hintStage == 'grid' then
        slots[#slots + 1] = { keyboard and MOVE_KEYBOARD or MOVE_PAD, texts.hintMove }
    end
    return slots
end

---Loads the movie. nil = not available.
---@return integer?
function Pc.open()
    return Util.loadMovie(Pc.MOVIE, true)
end

---@param handle integer
function Pc.close(handle)
    Util.invoke(handle, 'CLOSE_APP')
    SetScaleformMovieAsNoLongerNeeded(handle)
end

---@param handle integer
function Pc.draw(handle)
    DrawScaleformMovieFullscreen(handle, 255, 255, 255, 255, 0)
end

---The desktop with our texts.
---@param handle integer
---@param texts table
function Pc.desktop(handle, texts)
    for _ = 1, Pc.WARMUP_FRAMES do
        Util.frame()
        Pc.draw(handle)
    end
    Util.invoke(
        handle,
        'SET_LABELS',
        texts.labelDisk,
        texts.labelNetwork,
        texts.labelDevice,
        texts.labelConnect,
        texts.labelCrack
    )
    Util.invoke(handle, 'SET_BACKGROUND', 1)
    Util.invoke(handle, 'ADD_PROGRAM', 1.0, 4.0, texts.programComputer)
    Util.invoke(handle, 'ADD_PROGRAM', 6.0, 6.0, texts.programPowerOff)
end

---Follows the mouse: the movie's cursor moves only when the mouse moved.
---@param handle integer
---@param cursor { x: number, y: number }
function Pc.cursor(handle, cursor)
    local x = GetDisabledControlNormal(Util.PLAYER, 239)
    local y = GetDisabledControlNormal(Util.PLAYER, 240)
    if x ~= cursor.x or y ~= cursor.y then
        cursor.x, cursor.y = x, y
        Util.invoke(handle, 'SET_CURSOR', x, y)
    end
end

---Shows the countdown, once per second.
---@param handle integer
---@param clock { shown: integer }
---@param msLeft integer
function Pc.countdown(handle, clock, msLeft)
    local s = math.max(0, msLeft) // 1000
    if s ~= clock.shown then
        clock.shown = s
        Util.invoke(handle, 'SET_COUNTDOWN', s // 60, s % 60, 0)
    end
end

---Waits until the player double-clicks one of the two programs of the desktop (or powers off / quits).
---Opening a program counts as the start of the game (MG.start).
---@param handle integer
---@param session MGSession
---@return integer? answer CONNECT_ICON or CRACK_ICON, nil = the player left
function Pc.waitProgram(handle, session)
    local cursor, pending = { x = -1.0, y = -1.0 }, nil
    while not session.cancelled do
        Util.frame()
        Pc.draw(handle)
        Util.drawHints(session)
        if Util.quit(session, Pc.QUIT) then
            return nil
        end
        Pc.cursor(handle, cursor)
        local id = Util.answer(pending)
        if id then
            pending = nil
            if id == Pc.ANSWER.POWER_OFF then
                return nil
            elseif id == Pc.ANSWER.CONNECT_ICON or id == Pc.ANSWER.CRACK_ICON then
                MG.start(session) -- opening the program starts the game
                return id
            end
        elseif not pending and Util.anyPressed(Pc.SELECT) then
            pending = Util.ask(handle, 'SET_INPUT_EVENT_SELECT')
            Util.sound('HACKING_CLICK')
        end
    end
    return nil
end

---The last screen of a game, then the end.
---@param handle integer
---@param session { cancelled: boolean }
---@param method string 'SET_ROULETTE_OUTCOME' (BruteForce) or 'SET_IP_OUTCOME' (HackConnect)
---@param won boolean
---@param text string
function Pc.outcome(handle, session, method, won, text)
    Util.invoke(handle, method, won, text)
    Util.sound(won and 'HACKING_SUCCESS' or 'HACKING_FAILURE')
    local untilAt = GetGameTimer() + MG.Config.outcomeMs
    while GetGameTimer() < untilAt and not session.cancelled do
        Util.frame()
        Pc.draw(handle)
    end
end
