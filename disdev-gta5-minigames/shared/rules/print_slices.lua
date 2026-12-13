-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the Cayo Perico fingerprint scanner (no native: tested by tests/run.lua), read from the game's mission
-- controller (docs/minigames/fingerprint.md, style 'island'). The print is cut into 8 rows; each row shows one of the
-- 8 slices. Pick a row (up / down) and change its slice (left / right) until every row is right: the print matches by
-- itself. A scrambler mixes the rows again at regular intervals. No lives: only the countdown can end it.
--   Rules.PrintSlices.new(opts, rand) -> state      opts: prints, seconds, scramble
--   Rules.PrintSlices.move(state, dir) -> boolean   dir 'up' | 'down'
--   Rules.PrintSlices.turn(state, dir) -> boolean   dir -1 | 1 (true = the print is complete)
--   Rules.PrintSlices.step(state, ms) -> event?     'shuffle', 'resume', 'match', 'next', 'success', 'timeout'

MG = MG or {}
MG.Rules = MG.Rules or {}

local PrintSlices = {}
MG.Rules.PrintSlices = PrintSlices

PrintSlices.ROWS = 8
PrintSlices.PRINTS = 8 -- island prints in the game (MPFClone_Retro_PrintFull1 to 8)
PrintSlices.MAX_PRINTS = 4 -- the game plays 1 to 4 in a row
PrintSlices.PROCESS_MS = 2000
PrintSlices.RESULT_MS = 4000
PrintSlices.SHUFFLE_MS = 4000
-- the first prints start with their last rows already right, as in the game (first: rows 5-8, second: 6-8, third: 7-8)
PrintSlices.SOLVED_FROM = { 4, 5, 6 }

---@class PrintSlicesState
---@field prints integer
---@field totalMs integer
---@field scrambleMs integer
---@field order integer[] print ids (0-7) in the order they are played
---@field rows integer[][] rows[print][row + 1] = slice shown (0-7); right when it equals the row
---@field current integer
---@field cursor integer row 0-7
---@field phase 'play'|'shuffle'|'process'|'over'
---@field phaseMs integer
---@field elapsed integer
---@field scrambleElapsed integer
---@field rand fun(m: integer, n: integer): integer

local permutation, clamp, ms = MG.Rules.Common.permutation, MG.Rules.Common.clamp, MG.Rules.Common.ms

---@param rows integer[]
---@return boolean every row shows its own slice
local function solved(rows)
    for i = 1, PrintSlices.ROWS do
        if rows[i] ~= i - 1 then
            return false
        end
    end
    return true
end
PrintSlices.solved = solved

---@param s PrintSlicesState
---@param p integer
local function scramble(s, p)
    local rows = permutation(PrintSlices.ROWS, s.rand)
    if solved(rows) then
        rows[1] = (rows[1] + 1) % PrintSlices.ROWS -- never start on a complete print
    end
    s.rows[p] = rows
end

---@param opts table
---@param rand? fun(m: integer, n: integer): integer
---@return PrintSlicesState
function PrintSlices.new(opts, rand)
    rand = rand or math.random
    local s = {
        prints = clamp(opts.prints, 1, PrintSlices.MAX_PRINTS, 3),
        totalMs = ms(opts.seconds, 300),
        scrambleMs = ms(opts.scramble, 90),
        order = {},
        rows = {},
        current = 1,
        cursor = 0,
        phase = 'play',
        phaseMs = 0,
        elapsed = 0,
        scrambleElapsed = 0,
        rand = rand,
    }
    local ids = permutation(PrintSlices.PRINTS, rand)
    for p = 1, s.prints do
        s.order[p] = ids[p]
        scramble(s, p)
        local from = PrintSlices.SOLVED_FROM[p]
        if from then
            for row = from, PrintSlices.ROWS - 1 do
                s.rows[p][row + 1] = row
            end
        end
        if solved(s.rows[p]) then
            s.rows[p][1] = (s.rows[p][1] + 1) % PrintSlices.ROWS
        end
    end
    return s
end

---@param s PrintSlicesState
---@return boolean
function PrintSlices.active(s)
    return s.phase == 'play'
end

---@param s PrintSlicesState
---@param dir 'up'|'down'
---@return boolean moved
function PrintSlices.move(s, dir)
    if not PrintSlices.active(s) then
        return false
    end
    if dir == 'up' then
        s.cursor = s.cursor > 0 and s.cursor - 1 or PrintSlices.ROWS - 1
    elseif dir == 'down' then
        s.cursor = s.cursor < PrintSlices.ROWS - 1 and s.cursor + 1 or 0
    else
        return false
    end
    return true
end

---Changes the slice of the selected row.
---@param s PrintSlicesState
---@param dir integer -1 or 1
---@return boolean complete the print is right: the check starts
function PrintSlices.turn(s, dir)
    if not PrintSlices.active(s) then
        return false
    end
    local rows = s.rows[s.current]
    local row = s.cursor + 1
    rows[row] = (rows[row] + (dir < 0 and -1 or 1)) % PrintSlices.ROWS
    if solved(rows) then
        s.phase, s.phaseMs = 'process', 0
        return true
    end
    return false
end

---@param s PrintSlicesState
---@return integer
function PrintSlices.remaining(s)
    return math.max(0, s.totalMs - s.elapsed)
end

---@param s PrintSlicesState
---@return number
function PrintSlices.scrambler(s)
    if s.phase ~= 'play' then
        return 1.0
    end
    return math.max(0.0, 1.0 - s.scrambleElapsed / s.scrambleMs)
end

---@param s PrintSlicesState
---@param ms integer
---@return string? event
function PrintSlices.step(s, ms)
    if s.phase == 'over' then
        return nil
    end
    if s.phase ~= 'process' then -- the game stops the countdown during a check
        s.elapsed = s.elapsed + ms
        if s.elapsed >= s.totalMs then
            s.phase = 'over'
            return 'timeout'
        end
    end
    if s.phase == 'play' then
        s.scrambleElapsed = s.scrambleElapsed + ms
        if s.scrambleElapsed >= s.scrambleMs then
            s.phase, s.phaseMs = 'shuffle', 0
            scramble(s, s.current)
            return 'shuffle'
        end
        return nil
    end
    local before = s.phaseMs
    s.phaseMs = s.phaseMs + ms
    if s.phase == 'shuffle' then
        if s.phaseMs >= PrintSlices.SHUFFLE_MS then
            s.phase, s.phaseMs, s.scrambleElapsed = 'play', 0, 0
            return 'resume'
        end
    elseif s.phase == 'process' then
        if s.phaseMs >= PrintSlices.RESULT_MS then
            s.phase, s.phaseMs, s.scrambleElapsed, s.cursor = 'play', 0, 0, 0
            if s.current >= s.prints then
                s.phase = 'over'
                return 'success'
            end
            s.current = s.current + 1
            return 'next'
        end
        if before < PrintSlices.PROCESS_MS and s.phaseMs >= PrintSlices.PROCESS_MS then
            return 'match'
        end
    end
    return nil
end
