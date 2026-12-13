-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- HackConnect (docs/minigames/hack-connect.md): the IP finder of the game's hacking computer. The player opens
-- HackConnect.exe on the desktop, moves the selector over the grid of scrolling numbers and confirms on the IP address
-- before the countdown ends. A wrong pick costs a life.
-- The movie is driven as the game's own scripts drive it (SET_LIVES, SET_SPEED, OPEN_APP(0), SET_INPUT_EVENT 8-11):
-- Options: lives, seconds, speed, texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Pc = MG.Util, MG.HackingPc

-- SET_INPUT_EVENT values of the game: up, down, left, right
local UP, DOWN, LEFT, RIGHT = 8, 9, 10, 11
local KEYS = {
    { UP, { 32, 172 } }, -- W, arrow up
    { DOWN, { 33, 173 } }, -- S, arrow down
    { LEFT, { 34, 174 } }, -- A, arrow left
    { RIGHT, { 35, 175 } }, -- D, arrow right
}
local MOUSE_WINDOW_S = 0.15 -- the game averages the mouse movement over this time before moving the selector
local MOUSE_STRAIGHT = 0.2 -- the other axis must stay below this to count as a straight move

---@param handle integer
---@param event integer
local function move(handle, event)
    Util.sound('HACKING_MOVE_CURSOR')
    Util.invoke(handle, 'SET_INPUT_EVENT', event)
end

---The selector follows the keys and the mouse, as in the game.
---@param handle integer
---@param mouse { t: number, x: number, y: number, n: integer }
local function steer(handle, mouse)
    for _, key in ipairs(KEYS) do
        if Util.anyPressed(key[2]) then
            move(handle, key[1])
            return
        end
    end
    if not IsUsingKeyboard(Util.PLAYER) then
        return
    end
    mouse.t = mouse.t + GetFrameTime()
    mouse.x = mouse.x + GetDisabledControlNormal(Util.PLAYER, 1)
    mouse.y = mouse.y + GetDisabledControlNormal(Util.PLAYER, 2)
    mouse.n = mouse.n + 1
    if mouse.t < MOUSE_WINDOW_S then
        return
    end
    local x, y = mouse.x / mouse.n, mouse.y / mouse.n
    mouse.t, mouse.x, mouse.y, mouse.n = 0.0, 0.0, 0.0, 0
    if math.abs(y) < MOUSE_STRAIGHT and x ~= 0.0 then
        move(handle, x < 0.0 and LEFT or RIGHT)
    elseif math.abs(x) < MOUSE_STRAIGHT and y ~= 0.0 then
        move(handle, y < 0.0 and UP or DOWN)
    end
end

---@param handle integer
---@param opts table
---@param session table
---@return string result
local function connect(handle, opts, session)
    local lives = math.max(1, math.floor(opts.lives))
    Util.invoke(handle, 'SET_LIVES', lives, lives)
    Util.invoke(handle, 'SET_SPEED', (tonumber(opts.speed) or 50) + 0.0)
    Util.invoke(handle, 'OPEN_APP', 0.0)
    session.hintStage = 'grid' -- the key hints add Move
    local endsAt = GetGameTimer() + math.floor(opts.seconds * 1000)
    local clock, pending = { shown = -1 }, nil
    local mouse = { t = 0.0, x = 0.0, y = 0.0, n = 0 }
    local countdown = GetSoundId()
    PlaySoundFrontend(countdown, 'HACKING_COUNTDOWN_IP_FIND', '', true)
    local function finish(won, text, result)
        Util.stopSound(countdown)
        Pc.outcome(handle, session, 'SET_IP_OUTCOME', won, text)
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
        local left = endsAt - GetGameTimer()
        Pc.countdown(handle, clock, left)
        if left <= 0 then
            return finish(false, opts.texts.ipLost, 'timeout')
        end
        local id = Util.answer(pending)
        if id then
            pending = nil
            if id == Pc.ANSWER.IP_FOUND then
                Util.sound('HACKING_CLICK_GOOD')
                return finish(true, opts.texts.ipFound, 'success')
            elseif id == Pc.ANSWER.IP_WRONG then
                lives = lives - 1
                Util.invoke(handle, 'SET_LIVES', lives, math.floor(opts.lives))
                Util.sound('HACKING_CLICK_BAD')
                if lives <= 0 then
                    return finish(false, opts.texts.ipLost, 'failed')
                end
            elseif id == Pc.ANSWER.POWER_OFF then
                Util.stopSound(countdown)
                return 'cancelled'
            end
        elseif not pending and Util.anyPressed(Pc.SELECT) then
            pending = Util.ask(handle, 'SET_INPUT_EVENT_SELECT')
        else
            steer(handle, mouse)
        end
    end
    Util.stopSound(countdown)
    return 'cancelled'
end

MG.register('hackconnect', {
    minBuild = 0,
    cancelHint = Util.ESCAPE,
    hintSlots = Pc.hintSlots, -- quit, select, and move on the grid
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
            return connect(handle, opts, session)
        end)
        Pc.close(handle)
        if not ok then
            error(result, 0)
        end
        return result
    end,
})
