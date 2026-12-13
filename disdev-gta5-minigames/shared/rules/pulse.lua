-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the data crack (no native: tested by tests/run.lua), with the values of the game's story mission « The Bureau
-- Raid » (docs/minigames/data-crack.md): 8 blocks go up and down, each faster than the one before; the player locks
-- the current block while it crosses the window. A miss unlocks the block before it. All 8 locked = cracked.
-- The game has no time limit and no miss limit: `seconds` and `misses` are optional extras of this resource.
--   Rules.Pulse.new({ speed }) -> state
--   Rules.Pulse.step(state, dt)                 moves the blocks
--   Rules.Pulse.press(state) -> 'good' | 'bad' | 'done' | 'early' (within 300 ms of a miss: ignored, the wait restarts)

MG = MG or {}
MG.Rules = MG.Rules or {}

local Pulse = {}
MG.Rules.Pulse = Pulse

Pulse.COUNT = 8
Pulse.X = { 0.35, 0.39, 0.43, 0.47, 0.51, 0.55, 0.59, 0.63 } -- screen x of each block
Pulse.TOP, Pulse.BOTTOM = 0.4, 0.744 -- screen y between which a block travels
Pulse.WINDOW_MIN, Pulse.WINDOW_MAX = 0.53, 0.6 -- a block inside this y range can be locked
Pulse.LOCKED_Y = 0.572 -- y of a locked block
Pulse.BASE = { 0.02, 0.025, 0.03, 0.035, 0.04, 0.045, 0.048, 0.05 } -- relative speed of each block
Pulse.TIME_SCALE = 25.0 -- the game multiplies every speed by 25 and the frame time
Pulse.COOLDOWN_MS = 300 -- after a miss, a press within this time is ignored and restarts the wait (as in the game)

---@class PulseBlock
---@field locked boolean
---@field speed number phase per second
---@field phase number 0 (bottom) to 1 (top)
---@field up boolean
---@field y number

---@class PulseState
---@field blocks PulseBlock[]
---@field current integer index of the block to lock (1-8)
---@field clock integer ms since the start (for the cooldown)
---@field lastMiss integer

---@param from number
---@param to number
---@param t number 0 to 1
---@return number eased between from and to (cosine ease, as in the game)
local function ease(from, to, t)
    local k = (1.0 - math.cos(t * math.pi)) * 0.5
    return from * (1.0 - k) + to * k
end

---@param opts { speed: number } speed 0.55 = the game's own value
---@return PulseState
function Pulse.new(opts)
    local blocks = {}
    for i = 1, Pulse.COUNT do
        -- the game starts the first four at the top, the last four at the bottom
        local top = i <= 4
        blocks[i] = {
            locked = false,
            speed = Pulse.BASE[i] * opts.speed * Pulse.TIME_SCALE,
            phase = top and 1.0 or 0.0,
            up = not top,
            y = top and Pulse.TOP or Pulse.BOTTOM,
        }
    end
    return { blocks = blocks, current = 1, clock = 0, lastMiss = -Pulse.COOLDOWN_MS }
end

---@param s PulseState
---@param dt number seconds
function Pulse.step(s, dt)
    s.clock = s.clock + math.floor(dt * 1000 + 0.5)
    for _, b in ipairs(s.blocks) do
        if b.up then
            b.phase = b.phase + b.speed * dt
            if b.phase >= 1.0 then
                b.phase, b.up = 1.0, false
            end
        else
            b.phase = b.phase - b.speed * dt
            if b.phase <= 0.0 then
                b.phase, b.up = 0.0, true
            end
        end
        if not b.locked then
            b.y = ease(Pulse.BOTTOM, Pulse.TOP, b.phase)
        end
    end
end

---@param s PulseState
---@return boolean the current block is inside the window
function Pulse.inWindow(s)
    local y = s.blocks[s.current].y
    return y >= Pulse.WINDOW_MIN and y <= Pulse.WINDOW_MAX
end

---@param s PulseState
---@return 'good'|'bad'|'done'|'early'
function Pulse.press(s)
    if s.clock - s.lastMiss < Pulse.COOLDOWN_MS then
        s.lastMiss = s.clock
        return 'early'
    end
    if Pulse.inWindow(s) then
        local b = s.blocks[s.current]
        b.locked, b.y = true, Pulse.LOCKED_Y
        if s.current == Pulse.COUNT then
            return 'done'
        end
        s.current = s.current + 1
        return 'good'
    end
    s.lastMiss = s.clock
    if s.current > 1 then
        s.current = s.current - 1
        s.blocks[s.current].locked = false
    end
    return 'bad'
end
