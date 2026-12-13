-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the dial safe (no native: tested by tests/run.lua), as GTA Online's safe cracking works (docs/minigames/
-- safe-crack.md): a dial of 100 numbers (3.6 degrees each) and 3 numbers to find. The first number is anywhere on the
-- dial, the two others 45 to 155 degrees away, one on each side. After the first number the player must turn the other
-- way, then the other way again: turning the wrong way sends him back to the first number. The closer the dial is to
-- the number, the stronger the feedback (5 bands of 3.6 degrees); inside the tolerance, holding still for `holdMs` drops
-- the pin.
--   Rules.Safe.new({ tolerance, holdMs, locks? }, random?) -> state
--   Rules.Safe.turn(state, dir) -> 'turn' | 'reset'        dir = 1 (left key) or -1 (right key)
--   Rules.Safe.hold(state, ms) -> 'pin' | 'open' | nil      every frame, ms since the last frame
--   Rules.Safe.closeness(state) -> 0 (far) .. 5 (on the number)

MG = MG or {}
MG.Rules = MG.Rules or {}

local Safe = {}
MG.Rules.Safe = Safe

Safe.STEP = 3.6 -- one number of the dial, in degrees

---@class SafeState
---@field numbers integer[] angles to find (degrees, 0-359)
---@field angle number angle of the dial
---@field lock integer locks already open (0 = looking for the first number)
---@field locks integer
---@field tolerance number degrees around the number that count as « on it »
---@field holdMs integer
---@field held integer ms spent on the number without moving
---@field forbidden integer? direction that resets the dial at this lock (nil = any direction is fine)
---@field lastDir integer direction of the last turn

---@param a number
---@param b number
---@return number difference in degrees, -180 to 180
local function delta(a, b)
    local d = ((b - a) + 180.0) % 360.0
    if d < 0 then
        d = d + 360.0
    end
    return d - 180.0
end

---@param angle number
---@return integer
local function wrap(angle)
    return math.floor(angle) % 360
end

---@param rules { tolerance: number, holdMs: integer, locks: integer? }
---@param random? fun(m: integer, n: integer): integer defaults to math.random
---@return SafeState
function Safe.new(rules, random)
    random = random or math.random
    local locks = math.max(1, math.min(3, math.floor(rules.locks or 3)))
    local first = random(60, 300)
    local near = random(first + 45, first + 155)
    local far = random(first - 155, first - 45)
    local numbers = { first }
    if random(0, 1) == 1 then
        numbers[2], numbers[3] = wrap(near), wrap(far)
    else
        numbers[2], numbers[3] = wrap(far), wrap(near)
    end
    for i = #numbers, locks + 1, -1 do
        numbers[i] = nil
    end
    return {
        numbers = numbers,
        angle = 0.0,
        lock = 0,
        locks = locks,
        tolerance = math.max(0.1, rules.tolerance + 0.0),
        holdMs = math.max(0, math.floor(rules.holdMs)),
        held = 0,
        forbidden = nil,
        lastDir = 1,
    }
end

---Distance between the dial and the number of the current lock, in degrees.
---@param s SafeState
---@return number
function Safe.distance(s)
    return math.abs(delta(s.angle, s.numbers[s.lock + 1]))
end

---@param s SafeState
---@return integer 5 = on the number, 4..1 = one to four numbers away (bands), 0 = far
function Safe.closeness(s)
    if s.lock >= s.locks then
        return 0
    end
    local d = Safe.distance(s)
    if d < s.tolerance then
        return 5
    end
    for band = 1, 4 do
        if d < s.tolerance + Safe.STEP * band then
            return 5 - band
        end
    end
    return 0
end

---The player turns the dial one number.
---@param s SafeState
---@param dir integer 1 = left key, -1 = right key
---@return 'turn'|'reset'
function Safe.turn(s, dir)
    s.held = 0
    if s.forbidden and dir == s.forbidden then
        s.lock, s.forbidden = 0, nil
        return 'reset'
    end
    s.lastDir = dir
    s.angle = (s.angle + Safe.STEP * dir) % 360.0
    return 'turn'
end

---The dial stays where it is for `ms`.
---@param s SafeState
---@param ms integer
---@return 'pin'|'open'|nil
function Safe.hold(s, ms)
    if s.lock >= s.locks or Safe.closeness(s) < 5 then
        s.held = 0
        return nil
    end
    s.held = s.held + ms
    if s.held < s.holdMs then
        return nil
    end
    s.held = 0
    s.lock = s.lock + 1
    -- the next number is found turning the other way: the direction just used now resets the dial
    s.forbidden = s.lastDir
    return s.lock >= s.locks and 'open' or 'pin'
end

---The number shown under the marker (0-99).
---@param s SafeState
---@return integer
function Safe.number(s)
    return math.floor(s.angle / Safe.STEP + 0.5) % 100
end
