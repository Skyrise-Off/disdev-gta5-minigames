-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Keypad (docs/minigames/keypad.md): the door keypad hack of The Diamond Casino Heist (« order unlock » in the game's
-- files), drawn with the game's textures, sounds and movies on its hacking device. The pattern flashes on a 6 x 5 grid
-- of dots; enter it column by column. Each pattern found lights one digit of the door code. Rules:
-- shared/rules/keypad.lua.
-- Options: stages (1-4), lives, seconds, scramble, resetChance, movies (default true), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Screen, Device, Pc = MG.Util, MG.Screen, MG.HackingDevice, MG.HackingPc
local Rules = MG.Rules.Keypad

local UP, DOWN = { 188, 172, 32 }, { 187, 173, 33 }
local SOUNDS = 'DLC_H3_Cas_Door_Minigame_Sounds'
local BANK = 'DLC_HEIST3/Door_Hacking'
local SCENE = 'DLC_H3_Door_Hack_Scene'
local MOVIE_MS = 4000
local TEXTURES = { 'MPOrderUnlock', 'MPOrderUnlock_Decor', 'MPOrderUnlock_Decor1' }
local MAX_LIVES_SHOWN = 6

---@type { hum: integer?, bank: boolean?, scene: boolean?, textures: string[]? }
local live = {}

local function release()
    Util.stopSound(live.hum)
    if live.scene then
        Screen.stopScene(SCENE)
    end
    if live.bank then
        ReleaseNamedScriptAudioBank(BANK)
    end
    if live.textures then
        Screen.releaseTextures(live.textures)
    end
    live = {}
end

---@param name string
local function sound(name)
    PlaySoundFrontend(-1, name, SOUNDS, true)
end

---@param col integer 1-6
---@param row integer 1-5
---@return number x
---@return number y
local function dot(col, row)
    return 0.073 + 0.1 * (col - 1), 0.317 + 0.1 * (row - 1)
end

---Where a digit sits on the keypad picture (phone layout: 1 2 3 / 4 5 6 / 7 8 9 / 0).
---@param d integer
---@return number x
---@return number y
local function key(d)
    local x = 0.878
    if d == 1 or d == 4 or d == 7 then
        x = 0.878 - 0.0944
    elseif d == 3 or d == 6 or d == 9 then
        x = 0.878 + 0.0944
    end
    local y = 0.433
    if d == 0 then
        y = 0.433 + 0.0944 * 2
    elseif d <= 3 then
        y = 0.433 - 0.0944
    elseif d >= 7 then
        y = 0.433 + 0.0944
    end
    return x, y
end

---@class KeypadView
---@field clock MGClock
---@field blink integer 0/1, the game's 365 ms blink
---@field fast integer 0/1, the game's 311 ms blink
---@field random integer[] rows lit while the pattern scrambles
---@field chosenAt table<string, integer> game time when each dot was entered (it blinks for 825 ms)
---@field maxLives integer

---@param s KeypadState
---@param v KeypadView
---@param now integer
local function drawGrid(s, v, now)
    local marks, pattern = s.marks[s.stage], s.pattern[s.stage]
    for c = 1, Rules.COLUMNS do
        for r = 1, Rules.ROWS do
            local x, y = dot(c, r)
            local entered = marks[c][r]
            local right = pattern[c] == r
            if s.phase == 'scramble' then
                if v.blink == 0 then
                    if c < s.column then
                        if entered and right then
                            Screen.sprite('mporderunlock', 'correct_circles', x, y, 100, 100, 255, 255, 255, 250)
                        end
                    elseif r == v.random[c] then
                        Screen.sprite('mporderunlock', 'correct_circles', x, y, 100, 100, 255, 255, 255, 250)
                    end
                end
            elseif s.phase == 'show' then
                if v.blink == 0 and right then
                    Screen.sprite('mporderunlock', 'correct_circles', x, y, 100, 100, 255, 255, 255, 250)
                end
            else
                if entered then
                    local at = v.chosenAt[c .. ':' .. r]
                    local fresh = at and now - at < Rules.FLASH_MS
                    if not fresh or v.fast == 0 then
                        if right then
                            Screen.sprite('mporderunlock', 'correct_circles', x, y, 100, 100, 255, 255, 255, 250)
                        else
                            Screen.sprite('mporderunlock', 'incorrect_circles', x, y, 32, 32, 255, 255, 255, 250)
                        end
                    end
                end
                if c <= s.column and (c ~= s.column or s.phase ~= 'line' or v.fast == 0) then
                    Screen.sprite('mporderunlock', 'Inner_Circles', x, y, 128, 128, 255, 255, 255, 250)
                end
                if c == s.column and r == s.cursor and Rules.active(s) then
                    Screen.sprite('mporderunlock', 'selector', x, y, 128, 128, 255, 255, 255, 250)
                end
            end
        end
    end
end

---@param s KeypadState
---@param v KeypadView
local function drawKeypad(s, v)
    local done = s.phase == 'stagedone' or s.phase == 'over'
    for i = 1, Rules.MAX_STAGES do
        local fx = 0.777 + 0.067 * (i - 1)
        local digit = s.code[i]
        if i > s.stages then
            Screen.sprite('mporderunlock', 'Disabled_Digit', fx, 0.773, 64, 64, 255, 255, 255, 250)
        elseif i < s.stage or (i == s.stage and done and v.blink == 0) then
            local kx, ky = key(digit)
            Screen.sprite('mporderunlock', 'Keypad_' .. digit, kx, ky, 100, 100, 255, 255, 255, 250)
            Screen.sprite('mporderunlock', 'Keypad_Feedback_' .. digit, fx, 0.773, 64, 64, 255, 255, 255, 250)
        end
        if i == s.stage then
            Screen.sprite('mporderunlock', 'Keypad_Feedback_Box', fx, 0.773, 80, 80, 255, 255, 255, 250)
        end
    end
end

---@param s KeypadState
---@param v KeypadView
---@param now integer
local function draw(s, v, now)
    Device.background(v.clock)
    Screen.sprite('MPOrderUnlock', 'background_layout', 0.5, 0.5, 1264, 940, 255, 255, 255, 250)
    Device.scrambler(Rules.scrambler(s), 0.313, 0.846)
    Device.countdown(Rules.remaining(s), 0.122, 0.144)
    if v.maxLives < MAX_LIVES_SHOWN then
        for i = 1, MAX_LIVES_SHOWN do
            local x = 0.535 + 0.055 * i
            if i > v.maxLives then
                Screen.sprite('mporderunlock', 'disabled_digit', x, 0.145, 64, 64, 255, 255, 255, 250)
            elseif i <= s.lives then
                Screen.sprite('mphackinggame', 'life', x, 0.145, 64, 64, 255, 255, 255, 125)
            end
        end
    else
        Device.lives(s.lives, 0.535, 0.145, false)
    end
    Device.decor(v.clock, 'MPOrderUnlock_Decor')
    drawGrid(s, v, now)
    drawKeypad(s, v)
    if s.phase == 'stagedone' then
        Device.banner(v.clock, true)
    end
    Device.overlay()
end

---@param s KeypadState
---@param opts table
---@param session MGSession
---@param help integer?
---@return string result
local function play(s, opts, session, help)
    local v = {
        clock = Screen.clock(),
        blink = 0,
        fast = 0,
        random = {},
        chosenAt = {},
        maxLives = s.lives,
    }
    for c = 1, Rules.COLUMNS do
        v.random[c] = math.random(1, Rules.ROWS - 1)
    end
    local hintKey, segments = nil, Device.SCRAMBLER_SEGMENTS
    sound('Play_Start')
    while not session.cancelled do
        Util.frame()
        Screen.update()
        local now = GetGameTimer()
        local ms = math.floor(GetFrameTime() * 1000 + 0.5)
        Screen.tick(v.clock, ms)
        local blink = Screen.frame(v.clock, 'blink', 2, 'slow')
        v.fast = Screen.frame(v.clock, 'fast', 2, 'mid')
        if blink ~= v.blink then
            v.blink = blink
            if blink == 0 then -- the game's tick sounds follow the blink
                if s.phase == 'line' then
                    sound('New_Line_Flash')
                elseif s.phase == 'scramble' then
                    sound('Dot_Sequence_Change')
                elseif s.phase == 'show' then
                    sound('Dot_Sequence_Choose_Flash')
                end
            elseif s.phase == 'scramble' then
                for c = 1, Rules.COLUMNS do
                    v.random[c] = math.random(1, Rules.ROWS - 1)
                end
            end
        end
        if not live.hum then
            live.hum = GetSoundId()
        end
        if HasSoundFinished(live.hum) then
            PlaySoundFrontend(live.hum, 'Background_Hum', SOUNDS, true)
        end
        if Util.quit(session, Pc.QUIT) then
            return 'cancelled'
        end
        if Rules.active(s) then
            local dir = Util.anyPressed(UP) and 'up' or Util.anyPressed(DOWN) and 'down'
            if dir and Rules.move(s, dir) then
                MG.start(session)
                sound('Cursor_Move')
            end
            if Util.anyPressed(Pc.SELECT) then
                MG.start(session)
                local col, row = s.column, s.cursor
                local event = Rules.choose(s)
                if event then
                    v.chosenAt[col .. ':' .. row] = now
                    sound(event == 'good' and 'Cursor_Choose_Good' or 'Cursor_Choose_Bad')
                    if event == 'failed' then
                        return 'failed'
                    end
                end
            end
        end
        local event = Rules.step(s, ms)
        if event == 'stagedone' then
            sound('Section_Success_Window_Appears')
        elseif event == 'stage' then
            sound('Section_Success_Window_Cleared')
            v.chosenAt = {}
        elseif event == 'success' or event == 'timeout' then
            return event
        end
        if not IsPauseMenuActive() then
            draw(s, v, now)
            local full = Rules.scrambler(s)
            local count = math.floor(Device.SCRAMBLER_SEGMENTS * full)
            if count ~= segments and full < 1.0 then
                Device.scramblerSound(SOUNDS, count)
            end
            segments = count
        end
        if help then
            local k = tostring(IsUsingKeyboard(Util.PLAYER))
            if hintKey ~= k then
                hintKey = k
                Util.hints(help, {
                    { session.cancelHint, opts.texts.hintCancel },
                    { 201, opts.texts.hintSelect },
                    { { 187, 188 }, opts.texts.hintMove },
                })
            end
            DrawScaleformMovieFullscreen(help, 255, 255, 255, 255, 0)
        end
        Util.cancelHelp(session)
    end
    return 'cancelled'
end

MG.register('keypad', {
    minBuild = 2060, -- The Diamond Casino Heist
    cancelHint = Util.ESCAPE,
    play = function(opts, session)
        local textures = {}
        for _, dict in ipairs(Device.TEXTURES) do
            textures[#textures + 1] = dict
        end
        for _, dict in ipairs(TEXTURES) do
            textures[#textures + 1] = dict
        end
        live.textures = textures
        if not Screen.loadTextures(textures) then
            return 'unavailable'
        end
        live.bank = Screen.loadBank(BANK)
        live.scene = true
        Screen.startScene(SCENE)
        local s = Rules.new(opts)
        local help = opts.hints == true and Util.loadMovie(Util.HELP) or nil -- 'cancel' and false: see session.lua
        local ok, result = pcall(function()
            if opts.movies ~= false then
                local steps = {}
                local played = Screen.movie('Intro_OU', MOVIE_MS, session, Pc.QUIT, function(t)
                    if t > 0.1 and not steps[1] then
                        steps[1] = true
                        sound('Startup_Sequence')
                    elseif t > 75.0 and not steps[2] then
                        steps[2] = true
                        sound('Draw_Screen')
                    end
                end)
                if not played then
                    return 'cancelled'
                end
            end
            local r = play(s, opts, session, help)
            Util.stopSound(live.hum)
            live.hum = nil
            if r ~= 'cancelled' then
                sound(r == 'success' and 'Hack_Success' or 'Hack_Failed')
                if opts.movies ~= false then
                    Screen.movie(r == 'success' and 'Success_OU' or 'Fail_OU', MOVIE_MS, session, Pc.QUIT)
                end
            end
            return r
        end)
        if help then
            SetScaleformMovieAsNoLongerNeeded(help)
        end
        release()
        if not ok then
            error(result, 0)
        end
        return result
    end,
    cleanup = release,
})
