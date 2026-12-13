-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the casino keypad hack, « order unlock » in the game's files (no native: tested by tests/run.lua), read
-- from the game's mission controller (docs/minigames/keypad.md). A grid of 6 columns x 5 rows: one dot per column is
-- right. The pattern flashes, then the player enters it column by column. Each completed pattern reveals one digit of
-- the door code. A wrong dot costs a life; a scrambler draws a new pattern for the columns not entered yet.
--   Rules.Keypad.new(opts, rand) -> state      opts: stages, lives, seconds, scramble, resetChance
--   Rules.Keypad.move(state, dir) -> boolean    dir 'up' | 'down'
--   Rules.Keypad.choose(state) -> 'good' | 'bad' | 'failed' | nil
--   Rules.Keypad.step(state, ms) -> event?      'show', 'play', 'scramble', 'stagedone', 'stage', 'success', 'timeout'

MG = MG or {}
MG.Rules = MG.Rules or {}

local Keypad = {}
MG.Rules.Keypad = Keypad

Keypad.COLUMNS, Keypad.ROWS = 6, 5
Keypad.MAX_STAGES = 4 -- the code has 4 digits
Keypad.SCRAMBLE_MS = 2000 -- random dots before the pattern is shown
Keypad.SHOW_MS = 2000 -- the pattern flashes this long
Keypad.FLASH_MS = 825 -- a dot just entered blinks this long; after a right one the next column then blinks as long
Keypad.STAGE_MS = 2500 -- the « correct » screen after a full pattern

local Common = MG.Rules.Common

---@class KeypadState
---@field stages integer
---@field lives integer
---@field totalMs integer
---@field scrambleMs integer
---@field resetChance integer
---@field code integer[] door code digits (0-8, as in the game)
---@field pattern integer[][] pattern[stage][column] = right row (1-5)
---@field marks table<integer, boolean>[][] marks[stage][column][row] = dot already entered
---@field stage integer
---@field column integer column to enter (1-6, 7 = pattern complete)
---@field cursor integer row (1-5)
---@field phase 'scramble'|'show'|'play'|'flash'|'line'|'stagedone'|'over'
---@field phaseMs integer
---@field started boolean the countdown runs (from the end of the first pattern)
---@field elapsed integer
---@field scrambleElapsed integer
---@field rand fun(m: integer, n: integer): integer

---A first pattern as the game draws it: any row, a column never on the same row as both its neighbours' first draw.
---@param rand fun(m: integer, n: integer): integer
---@return integer[]
local function firstPattern(rand)
    local rows = {}
    for c = 1, Keypad.COLUMNS do
        rows[c] = rand(1, Keypad.ROWS)
    end
    for c = 2, Keypad.COLUMNS - 1 do
        if rows[c] == rows[c - 1] or rows[c] == rows[c + 1] then
            rows[c] = rand(1, Keypad.ROWS)
        end
    end
    return rows
end

---@param opts table
---@param rand? fun(m: integer, n: integer): integer
---@return KeypadState
function Keypad.new(opts, rand)
    rand = rand or math.random
    local s = {
        stages = Common.clamp(opts.stages, 1, Keypad.MAX_STAGES, 3),
        lives = Common.clamp(opts.lives, 1, 10, 6),
        totalMs = Common.ms(opts.seconds, 240),
        scrambleMs = Common.ms(opts.scramble, 110),
        resetChance = Common.clamp(opts.resetChance, 0, 100, 5),
        code = {},
        pattern = {},
        marks = {},
        stage = 1,
        column = 1,
        cursor = 1,
        phase = 'scramble',
        phaseMs = 0,
        started = false,
        elapsed = 0,
        scrambleElapsed = 0,
        rand = rand,
    }
    for i = 1, Keypad.MAX_STAGES do
        s.code[i] = rand(0, 8)
        s.pattern[i] = firstPattern(rand)
        local marks = {}
        for c = 1, Keypad.COLUMNS do
            marks[c] = {}
        end
        s.marks[i] = marks
    end
    return s
end

---@param s KeypadState
---@return boolean the player can move and choose
function Keypad.active(s)
    return s.phase == 'play'
end

---@param s KeypadState
---@param dir 'up'|'down'
---@return boolean
function Keypad.move(s, dir)
    if not Keypad.active(s) then
        return false
    end
    if dir == 'up' then
        s.cursor = s.cursor > 1 and s.cursor - 1 or Keypad.ROWS
    elseif dir == 'down' then
        s.cursor = s.cursor < Keypad.ROWS and s.cursor + 1 or 1
    else
        return false
    end
    return true
end

---@param s KeypadState
---@return 'good'|'bad'|'failed'|nil nil = this dot was already entered, or the player cannot play now
function Keypad.choose(s)
    if not Keypad.active(s) then
        return nil
    end
    local marks = s.marks[s.stage][s.column]
    if marks[s.cursor] then
        return nil
    end
    marks[s.cursor] = true
    if s.pattern[s.stage][s.column] == s.cursor then
        s.column = s.column + 1
        s.phase, s.phaseMs = 'flash', 0
        return 'good'
    end
    s.lives = s.lives - 1
    if s.lives <= 0 then
        s.phase = 'over'
        return 'failed'
    end
    return 'bad'
end

---The scrambler: a new pattern for the columns not entered yet (the game never puts it on the bottom row), and
---sometimes (resetChance %) for the whole grid.
---@param s KeypadState
function Keypad.scramble(s)
    if s.rand(0, 99) < s.resetChance then
        s.column = 1
    end
    for c = s.column, Keypad.COLUMNS do
        s.marks[s.stage][c] = {}
        s.pattern[s.stage][c] = s.rand(1, Keypad.ROWS - 1)
    end
    s.phase, s.phaseMs = 'scramble', 0
end

---@param s KeypadState
---@return integer
function Keypad.remaining(s)
    return math.max(0, s.totalMs - s.elapsed)
end

---@param s KeypadState
---@return number
function Keypad.scrambler(s)
    if s.phase ~= 'play' and s.phase ~= 'flash' and s.phase ~= 'line' then
        return 1.0
    end
    return math.max(0.0, 1.0 - s.scrambleElapsed / s.scrambleMs)
end

---@param s KeypadState
---@param ms integer
---@return string? event
function Keypad.step(s, ms)
    if s.phase == 'over' then
        return nil
    end
    if s.started then
        s.elapsed = s.elapsed + ms
        if s.elapsed >= s.totalMs then
            s.phase = 'over'
            return 'timeout'
        end
    end
    s.phaseMs = s.phaseMs + ms
    local phase = s.phase
    if phase == 'scramble' and s.phaseMs >= Keypad.SCRAMBLE_MS then
        s.phase, s.phaseMs = 'show', 0
        return 'show'
    elseif phase == 'show' and s.phaseMs >= Keypad.SHOW_MS then
        s.phase, s.phaseMs, s.scrambleElapsed, s.started = 'play', 0, 0, true
        return 'play'
    elseif phase == 'play' or phase == 'flash' or phase == 'line' then
        s.scrambleElapsed = s.scrambleElapsed + ms
        if phase == 'flash' and s.phaseMs >= Keypad.FLASH_MS then
            if s.column > Keypad.COLUMNS then
                s.phase, s.phaseMs = 'stagedone', 0
                return 'stagedone'
            end
            s.phase, s.phaseMs = 'line', 0
        elseif phase == 'line' and s.phaseMs >= Keypad.FLASH_MS then
            s.phase, s.phaseMs = 'play', 0
        end
        if s.phase == 'play' and s.scrambleElapsed >= s.scrambleMs then
            Keypad.scramble(s)
            return 'scramble'
        end
    elseif phase == 'stagedone' and s.phaseMs >= Keypad.STAGE_MS then
        if s.stage >= s.stages then
            s.phase = 'over'
            return 'success'
        end
        s.stage, s.column = s.stage + 1, 1
        s.phase, s.phaseMs = 'scramble', 0
        return 'stage'
    end
    return nil
end
