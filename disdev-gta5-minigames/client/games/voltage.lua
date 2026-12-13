-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Voltage (docs/minigames/voltage.md): the voltage hack of The Cayo Perico Heist, drawn with the game's textures,
-- sounds and movies. Wire each number on the left to a multiplier on the right so that the sum reaches the target.
-- Rules: shared/rules/voltage.lua.
-- Options: seconds (120 = the game), lives (optional: wrong totals allowed), movies (default true), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Screen, Pc = MG.Util, MG.Screen, MG.HackingPc
local Rules = MG.Rules.Voltage

local UP, DOWN = { 188, 172, 32 }, { 187, 173, 33 }
local UNPLUG = { 25, 203 } -- right click, Space / pad X (the game uses Escape / B, which quit here like every minigame)
local SOUNDS = 'DLC_H4_Voltage_Minigame_Sounds'
local BANK = 'DLC_HEI4/DLC_HEI4_V_MG'
local SCENE = 'DLC_H4_Voltage_Hack_Scene'
local DICT, DICT_BG = 'MPIsland_Voltage', 'MPIsland_Voltage_BG'
local MOVIE_MS = 4000
local FLASH_MS, RESULT_MS = 1250, 2500 -- a new wire blinks, then the result of a full wiring stays
local NODE_Y = { 307, 543, 777 } -- pixel y of the three numbers and multipliers
local WIRE_COLOR = { 1, 0, 2 } -- colour of the wire of each number (orange, red, blue)
local COLORS = { [0] = { 255, 10, 10 }, [1] = { 255, 171, 0 }, [2] = { 50, 30, 255 } }
local TEXT_COLORS = { [0] = { 160, 160, 160 }, [1] = { 231, 99, 99 }, [2] = { 93, 234, 154 } }
local MULT_ICON = { [1] = 'Icons__x1', [2] = 'Icons__x2', [10] = 'Icons__x10' }

---@type { loop: integer?, bank: boolean?, scene: boolean?, textures: boolean? }
local live = {}

local function release()
    Util.stopSound(live.loop)
    if live.scene then
        Screen.stopScene(SCENE)
    end
    if live.bank then
        ReleaseNamedScriptAudioBank(BANK)
    end
    if live.textures then
        Screen.releaseTextures({ DICT, DICT_BG })
    end
    live = {}
end

---@param name string
local function sound(name)
    PlaySoundFrontend(-1, name, SOUNDS, true)
end

---@param px number
---@param py number
---@param w number
---@param h number
---@param r integer
---@param g integer
---@param b integer
---@param a integer
local function rect(px, py, w, h, r, g, b, a)
    local x, y = Screen.px(px, py)
    Screen.rect(x, y, w, h, r, g, b, a)
end

---@param dict string
---@param name string
---@param px number
---@param py number
---@param w number
---@param h number
---@param color integer[]
---@param a integer
local function sprite(dict, name, px, py, w, h, color, a)
    local x, y = Screen.px(px, py)
    Screen.sprite(dict, name, x, y, w, h, color[1], color[2], color[3], a)
end

---Pixel position of a point of the 13 x 11 board grid.
---@param col integer
---@param row integer
---@return number px
---@return number py
local function grid(col, row)
    return 585 + (59 + 1 / 3) * col, 248 + (58 + 1 / 3) * row
end

---@param index integer colour 0-2, or 4-6 for the same colour dimmed
---@return integer[]
local function color(index)
    local c = COLORS[index % 4] or COLORS[0]
    if index > 3 then
        return { math.floor(c[1] / 2 + 0.5), math.floor(c[2] / 2 + 0.5), math.floor(c[3] / 2 + 0.5) }
    end
    return c
end

---A wire from a number to a multiplier, with its nodes when `nodes` is set.
---@param left integer
---@param right integer
---@param dim boolean
---@param nodes boolean
---@param a integer
local function wire(left, right, dim, nodes, a)
    local c = color(WIRE_COLOR[left] + (dim and 4 or 0))
    local points = Rules.path(Rules.GRID_ROWS[left], Rules.GRID_ROWS[right], left)
    local x0, y0 = grid(points[1][1], points[1][2])
    rect(x0, y0, 20, 20, c[1], c[2], c[3], a)
    for i = 2, #points do
        local x1, y1 = grid(points[i - 1][1], points[i - 1][2])
        local x2, y2 = grid(points[i][1], points[i][2])
        local w, h = math.abs(x2 - x1), math.abs(y2 - y1)
        rect((x1 + x2) / 2, (y1 + y2) / 2, x1 == x2 and 4 or w, y1 == y2 and 4 or h, c[1], c[2], c[3], a)
        rect(x2, y2, 20, 20, c[1], c[2], c[3], a)
    end
    if nodes then
        sprite(DICT, 'NUMBER_NODE', x0 - 54, y0, 128, 120, c, a)
        local xe, ye = grid(Rules.LAST_COLUMN, Rules.GRID_ROWS[right])
        sprite(DICT, 'CIRCLE_NODE', xe + 68, ye, 164, 152, c, a)
    end
end

---A three digit number drawn with the game's digit sprites.
---@param value integer
---@param px number
---@param py number
---@param tone integer 0 grey, 1 red, 2 green
---@param a integer
local function number(value, px, py, tone, a)
    local c = TEXT_COLORS[tone]
    value = math.max(0, math.min(999, math.floor(value + 0.5)))
    sprite(DICT, tostring(value // 100), px - 90, py, 64, 104, c, a)
    sprite(DICT, tostring((value // 10) % 10), px, py, 64, 104, c, a)
    sprite(DICT, tostring(value % 10), px + 90, py, 64, 104, c, a)
end

---The six bars of the countdown (20 s each), green, then yellow, then blinking red.
---@param elapsed integer
---@param a integer
local function timebar(elapsed, a)
    local t, bars, c = elapsed, 0, { 93, 234, 154 }
    if t < 20000 then
        bars = 6
    elseif t < 40000 then
        bars = 5
    elseif t < 60000 then
        bars = 4
    elseif t < 80000 then
        bars, c = 3, { 240, 220, 60 }
    elseif t < 100000 then
        bars, c = (t % 1000 <= 500) and 2 or 0, { 240, 10, 10 }
    else
        bars, c = (t % 500 <= 250) and 1 or 0, { 240, 10, 10 }
    end
    for i = 7 - bars, 6 do
        rect(602 + 22 * (i - 1), 919, 16, 38, c[1], c[2], c[3], a)
    end
end

---@class VoltageView
---@field mode 'pick'|'route'|'flash'|'result'
---@field left integer number selected (1-3)
---@field right integer multiplier aimed at while placing a wire
---@field last integer? the wire placed last (it blinks)
---@field modeAt integer
---@field shown number the sum on screen, moving towards the real one
---@field alpha integer fade in of the interface
---@field outcome string? 'correct' / 'wrong' / 'failed' after a full wiring

---@param s VoltageState
---@param v VoltageView
---@param now integer
local function draw(s, v, now)
    local a = v.alpha
    local white = { 255, 255, 255 }
    local scale = (1920 / 1.778) * Screen.aspect()
    sprite(DICT_BG, 'PHONE_BACKGROUND', 960, 540, 1920, 1080, white, 255)
    sprite(DICT_BG, 'target_text', 956, 88, 76, 16, TEXT_COLORS[1], a)
    sprite(DICT, 'Phone_Icons', 0.99 * scale, 66, 132, 44, white, a)
    sprite(DICT, 'MainInterface_BG', 960, 540, 1064, 880, white, a)
    for i = 1, 3 do
        sprite(DICT, tostring(s.numbers[i]), 512, NODE_Y[i], 64, 104, white, a)
        sprite(DICT, MULT_ICON[s.multipliers[i]], 1383, NODE_Y[i], 108, 96, white, a)
    end
    timebar(s.elapsed, a)
    number(s.target, 956, 158, 1, a)

    local blinkOn = (now - v.modeAt) % 500 <= 250
    if v.mode == 'result' then
        for l, r in pairs(s.links) do
            wire(l, r, not blinkOn, true, a)
        end
    else
        for l, r in pairs(s.links) do
            local flashing = v.mode == 'flash' and l == v.last
            wire(l, r, not (flashing and blinkOn), false, a)
        end
        if v.mode == 'route' then
            wire(v.left, v.right, false, true, a)
        elseif v.mode == 'pick' then
            local c = color(WIRE_COLOR[v.left])
            local x0, y0 = grid(0, Rules.GRID_ROWS[v.left])
            sprite(DICT, 'NUMBER_NODE', x0 - 54, y0, 128, 120, c, a)
            rect(x0, y0, 20, 20, c[1], c[2], c[3], a)
        end
    end
    local total = v.mode == 'route' and Rules.total(s, v.left, v.right) or Rules.total(s)
    local tone = 0
    if v.mode ~= 'pick' then
        tone = total == s.target and 2 or total > s.target and 1 or 0
    end
    number(v.shown, 956, 920, tone, a)
    sprite(DICT_BG, 'result_text', 956, 992, 76, 16, TEXT_COLORS[tone], a)
    sprite(DICT_BG, 'VOLTAGE_PIXEL_GRID', 960, 540, 1920, 1080, white, 190)
end

---@param s VoltageState
---@param v VoltageView
---@param target integer
local function loopSound(s, v, target)
    if not live.loop then
        live.loop = GetSoundId()
    end
    if HasSoundFinished(live.loop) then
        PlaySoundFrontend(live.loop, 'Background_loop', SOUNDS, true)
    end
    local total = Rules.total(s, v.mode == 'route' and v.left or nil, v.right)
    local glitch = total > target or (#s.order >= 3 and total ~= target)
    SetVariableOnSound(live.loop, 'Timebar', (s.totalMs - s.elapsed) / 10000.0)
    SetVariableOnSound(live.loop, 'Voltage_Current', total + 0.0)
    SetVariableOnSound(live.loop, 'Voltage_Target', target + 0.0)
    SetVariableOnSound(live.loop, 'Glitch', glitch and 1.0 or 0.0)
end

---@param s VoltageState
---@param v VoltageView
---@param mode 'pick'|'route'|'flash'|'result'
local function setMode(s, v, mode)
    v.mode, v.modeAt = mode, GetGameTimer()
    if mode == 'pick' then
        v.left = Rules.next(s, v.left - 1 < 1 and 3 or v.left - 1, 1, function(i)
            return s.links[i] ~= nil
        end)
    end
end

---@param s VoltageState
---@param opts table
---@param session MGSession
---@param help integer?
---@return string result
local function play(s, opts, session, help)
    local v = { mode = 'pick', left = 1, right = 1, modeAt = GetGameTimer(), shown = 0.0, alpha = 0 }
    local hintKey
    sound('Main_Screen_Draw')
    while not session.cancelled do
        Util.frame()
        Screen.update()
        local now = GetGameTimer()
        local ms = math.floor(GetFrameTime() * 1000 + 0.5)
        v.alpha = math.min(255, v.alpha + math.floor(ms * 0.2 + 0.5))
        if Util.quit(session, Pc.QUIT) then
            return 'cancelled'
        end
        local ready = v.alpha >= 255
        local up, down = Util.anyPressed(UP), Util.anyPressed(DOWN)
        if ready and v.mode == 'pick' then
            if up or down then
                MG.start(session)
                sound(up and 'Nav_up' or 'Nav_down')
                v.left = Rules.next(s, v.left, up and -1 or 1, function(i)
                    return s.links[i] ~= nil
                end)
            elseif Util.anyPressed(Pc.SELECT) then
                MG.start(session)
                sound('OS_Draw')
                v.right = Rules.used(s, v.left)
                        and Rules.next(s, v.left, 1, function(i)
                            return Rules.used(s, i)
                        end)
                    or v.left
                setMode(s, v, 'route')
            elseif Util.anyPressed(UNPLUG) then
                local left = Rules.unlink(s)
                if left then
                    sound('Disconnect_Wire')
                    v.left = left
                end
            end
        elseif v.mode == 'route' then
            if up or down then
                sound(up and 'Nav_up' or 'Nav_down')
                v.right = Rules.next(s, v.right, up and -1 or 1, function(i)
                    return Rules.used(s, i)
                end)
            elseif Util.anyPressed(Pc.SELECT) then
                local event = Rules.link(s, v.left, v.right)
                if event then
                    sound('Connect_Multiply_' .. s.multipliers[v.right])
                    v.last = v.left
                    if event ~= 'linked' then
                        sound(event == 'correct' and 'All_Connected_Correct' or 'All_Connected_Incorrect')
                    end
                    v.outcome = event ~= 'linked' and event or nil
                    setMode(s, v, 'flash')
                end
            elseif Util.anyPressed(UNPLUG) then
                sound('Disconnect_Wire')
                v.mode = 'pick'
            end
        end
        if v.mode == 'flash' and now - v.modeAt >= FLASH_MS then
            if v.outcome then
                sound(v.outcome == 'correct' and 'Minigame_Success' or 'Minigame_Failure')
                setMode(s, v, 'result')
                v.modeAt = v.modeAt - FLASH_MS -- the result ends 2.5 s after the wire, as in the game
            else
                setMode(s, v, 'pick')
            end
        elseif v.mode == 'result' and now - v.modeAt >= RESULT_MS then
            if v.outcome == 'correct' then
                return 'success'
            elseif v.outcome == 'failed' then
                return 'failed'
            end
            Rules.draw(s)
            v.outcome, v.left = nil, 1
            setMode(s, v, 'pick')
        end
        if ready and v.mode ~= 'flash' and v.mode ~= 'result' and Rules.step(s, ms) == 'timeout' then
            sound('Minigame_Failure')
            return 'timeout'
        end
        local total = v.mode == 'route' and Rules.total(s, v.left, v.right) or Rules.total(s)
        local step = 50.0 * ms / 1000.0
        if v.shown < total then
            v.shown = math.min(total, v.shown + step)
        elseif v.shown > total then
            v.shown = math.max(total, v.shown - step)
        end
        loopSound(s, v, s.target)
        if not IsPauseMenuActive() then
            draw(s, v, now)
        end
        if help then
            local k = tostring(IsUsingKeyboard(Util.PLAYER))
            if hintKey ~= k then
                hintKey = k
                Util.hints(help, {
                    { session.cancelHint, opts.texts.hintCancel },
                    { UNPLUG[2], opts.texts.hintUnplug },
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

MG.register('voltage', {
    minBuild = 2189, -- The Cayo Perico Heist
    cancelHint = Util.ESCAPE,
    play = function(opts, session)
        live.textures = true
        if not Screen.loadTextures({ DICT, DICT_BG }) then
            return 'unavailable'
        end
        live.bank = Screen.loadBank(BANK)
        live.scene = true
        Screen.startScene(SCENE)
        local s = Rules.new(opts)
        local help = opts.hints == true and Util.loadMovie(Util.HELP) or nil -- 'cancel' and false: see session.lua
        local ok, result = pcall(function()
            if opts.movies ~= false then
                sound('Loading_Bink')
                if not Screen.movie('Voltage_Intro', MOVIE_MS, session, Pc.QUIT) then
                    return 'cancelled'
                end
            end
            local r = play(s, opts, session, help)
            Util.stopSound(live.loop)
            live.loop = nil
            if r ~= 'cancelled' then
                sound(r == 'success' and 'Success_Bink' or 'Fail_Bink')
                if opts.movies ~= false then
                    Screen.movie(r == 'success' and 'Voltage_Success' or 'Voltage_Fail', MOVIE_MS, session, Pc.QUIT)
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
