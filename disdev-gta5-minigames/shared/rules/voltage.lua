-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the Cayo Perico voltage hack (no native: tested by tests/run.lua), read from the game's script
-- fm_content_island_heist (docs/minigames/voltage.md). Three numbers on the left (1-9), three multipliers on the right
-- (x1, x2, x10): wire each number to a multiplier so that the sum reaches the target voltage. The last wire can be
-- unplugged. A wrong total draws a new puzzle (the game has no lives; `lives` is an optional extra of this resource).
--   Rules.Voltage.new(opts, rand) -> state         opts: seconds, lives
--   Rules.Voltage.link(state, left, right) -> 'linked' | 'correct' | 'wrong' | 'failed' | nil
--   Rules.Voltage.unlink(state) -> left?           unplugs the last wire
--   Rules.Voltage.total(state, left?, right?) -> number     the sum, with an optional wire being placed
--   Rules.Voltage.step(state, ms) -> 'timeout'?
--   Rules.Voltage.path(fromRow, toRow, wire) -> { {col, row}, ... }   the wire's route on the board grid

MG = MG or {}
MG.Rules = MG.Rules or {}

local Voltage = {}
MG.Rules.Voltage = Voltage

Voltage.MULTIPLIERS = { 1, 2, 10 }
Voltage.GRID_ROWS = { 1, 5, 9 } -- board rows of the three nodes (the board is 13 columns x 11 rows)
Voltage.LAST_COLUMN = 12

local Common = MG.Rules.Common

---@class VoltageState
---@field totalMs integer
---@field lives integer? wrong totals left (nil = unlimited, as in the game)
---@field numbers integer[]
---@field multipliers integer[] multiplier shown on each right node
---@field target integer
---@field links table<integer, integer> links[left] = right
---@field order integer[] lefts in the order they were wired
---@field elapsed integer
---@field puzzles integer puzzles drawn (1 = the first)
---@field rand fun(m: integer, n: integer): integer

---Draws a puzzle as the game does: numbers 1-9 (never twice in a row), the three multipliers in a random order, and
---a target that one wiring reaches.
---@param s VoltageState
function Voltage.draw(s)
    local rand = s.rand
    local n = { rand(1, 9) }
    repeat
        n[2] = rand(1, 9)
    until n[2] ~= n[1]
    repeat
        n[3] = rand(1, 9)
    until n[3] ~= n[2]
    local order = Common.permutation(3, rand)
    local mult = {}
    for i = 1, 3 do
        mult[i] = Voltage.MULTIPLIERS[order[i] + 1]
    end
    local wiring = Common.permutation(3, rand)
    local target = 0
    for i = 1, 3 do
        target = target + n[i] * mult[wiring[i] + 1]
    end
    s.numbers, s.multipliers, s.target = n, mult, target
    s.links, s.order = {}, {}
    s.puzzles = (s.puzzles or 0) + 1
end

---@param opts table
---@param rand? fun(m: integer, n: integer): integer
---@return VoltageState
function Voltage.new(opts, rand)
    local s = {
        totalMs = Common.ms(opts.seconds, 120),
        lives = opts.lives and Common.clamp(opts.lives, 1, 99, 3) or nil,
        elapsed = 0,
        rand = rand or math.random,
    }
    Voltage.draw(s)
    return s
end

---@param s VoltageState
---@param right integer
---@return boolean a wire already ends on this multiplier
function Voltage.used(s, right)
    for _, r in pairs(s.links) do
        if r == right then
            return true
        end
    end
    return false
end

---@param s VoltageState
---@param left? integer a wire being placed (not linked yet)
---@param right? integer
---@return integer
function Voltage.total(s, left, right)
    local sum = 0
    for l, r in pairs(s.links) do
        sum = sum + s.numbers[l] * s.multipliers[r]
    end
    if left and right and not s.links[left] then
        sum = sum + s.numbers[left] * s.multipliers[right]
    end
    return sum
end

---@param s VoltageState
---@param left integer
---@param right integer
---@return 'linked'|'correct'|'wrong'|'failed'|nil
function Voltage.link(s, left, right)
    if s.links[left] or Voltage.used(s, right) or not s.numbers[left] or not s.multipliers[right] then
        return nil
    end
    s.links[left] = right
    s.order[#s.order + 1] = left
    if #s.order < 3 then
        return 'linked'
    end
    if Voltage.total(s) == s.target then
        return 'correct'
    end
    if s.lives then
        s.lives = s.lives - 1
        if s.lives <= 0 then
            return 'failed'
        end
    end
    return 'wrong'
end

---@param s VoltageState
---@return integer? left the left node that was unplugged
function Voltage.unlink(s)
    local left = table.remove(s.order)
    if left then
        s.links[left] = nil
    end
    return left
end

---@param s VoltageState
---@param from integer
---@param dir integer 1 = down, -1 = up
---@param taken fun(i: integer): boolean
---@return integer the next node (1-3) that is not taken, `from` itself when every other one is
function Voltage.next(s, from, dir, taken)
    local i = from
    for _ = 1, 3 do
        i = (i - 1 + dir) % 3 + 1
        if not taken(i) then
            return i
        end
    end
    return from
end

---@param s VoltageState
---@param ms integer
---@return 'timeout'?
function Voltage.step(s, ms)
    s.elapsed = s.elapsed + ms
    if s.elapsed >= s.totalMs then
        return 'timeout'
    end
    return nil
end

---@param s VoltageState
---@return integer
function Voltage.remaining(s)
    return math.max(0, s.totalMs - s.elapsed)
end

---The row where a wire crosses between its two vertical parts, as the game computes it.
---@param from integer board row of the number
---@param to integer board row of the multiplier
---@param share number
---@return integer
local function middleRow(from, to, share)
    local row = math.ceil(math.abs(to - from) * share + 0.9)
    if to == 0 then
        return row - 1
    end
    if from >= 5 and to >= 5 then
        return row + 4
    end
    if from >= 5 and to >= 3 then
        return row + 2
    end
    return row
end

---The route of a wire on the 13 x 11 board grid, as the game draws it: straight when both nodes are on the same row,
---one bend for a short way down, two bends otherwise. Each wire (1-3) uses its own columns so they do not overlap.
---@param from integer board row of the number (1, 5 or 9)
---@param to integer board row of the multiplier
---@param wire integer 1-3
---@return integer[][] points { col, row }
function Voltage.path(from, to, wire)
    local last = Voltage.LAST_COLUMN
    if from == to then
        return { { 0, from }, { last, from } }
    end
    local share = wire == 2 and 0.3 or wire == 3 and 0.7 or 0.5
    if to > from and to - from <= 4 then
        local col = math.floor(last * share + 0.5)
        return { { 0, from }, { col, from }, { col, to }, { last, to } }
    end
    local c1, c2 = 3, 6
    if wire == 2 then
        c1, c2 = 5, 8
    elseif wire == 3 then
        c1, c2 = 7, 10
    end
    local mid = middleRow(from, to, share)
    return { { 0, from }, { c1, from }, { c1, mid }, { c2, mid }, { c2, to }, { last, to } }
end
