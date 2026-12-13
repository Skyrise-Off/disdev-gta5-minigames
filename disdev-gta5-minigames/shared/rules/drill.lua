-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the drill (no native: tested by tests/run.lua). The bit goes to the bottom of the hole; the hole deepens while
-- the drill turns and is pushed, and the bit heats up. Too hot = the bit jams: it draws back for a moment and the player
-- starts again, `jams` times at most (0 = the first overheat loses). These are DisDev's rules, built around the values the
-- game's DRILLING movie shows (speed, bit position, temperature, hole depth): the game's own tuning is not public.
--   Rules.Drill.new({ seconds, jams, pins }) -> state
--   Rules.Drill.step(state, dt, push, trigger) -> 'pin' | 'jam' | 'won' | 'lost' | nil

MG = MG or {}
MG.Rules = MG.Rules or {}

local Drill = {}
MG.Rules.Drill = Drill

local SPEED_UP_S, SPEED_DOWN_S = 0.5, 0.8 -- time to full speed, then to a stop
local TURNING = 0.3 -- below this speed nothing is drilled
local IN_S, OUT_S = 2.0, 1.2 -- time for the bit to cross the whole hole, in and out
local HEAT_S, COOL_S, COOL_TURNING_S = 6.0, 3.0, 5.0 -- full heat while pushed; cold again, stopped or turning
local JAM_S = 2.0 -- a jammed bit is stuck this long

---@class DrillState
---@field seconds number shortest drilling time, at full speed and full push
---@field jamsLeft integer
---@field pins number[] depths (0-1) where a pin breaks
---@field bit number place of the bit in the hole, 0 to 1
---@field depth number 0 to 1 (through)
---@field speed number 0 to 1
---@field heat number 0 to 1
---@field locked number seconds the bit stays jammed
---@field pin integer pins broken
---@field drilling boolean the hole is being deepened now

---@param v number
---@return number
local function unit(v)
    return math.max(0.0, math.min(1.0, v))
end

---@param rules { seconds: number, jams: integer, pins: integer? }
---@return DrillState
function Drill.new(rules)
    local count = math.max(0, math.floor(rules.pins or 3))
    local pins = {}
    for i = 1, count do
        pins[i] = i / (count + 1) -- evenly spaced along the hole
    end
    return {
        seconds = math.max(1.0, rules.seconds + 0.0),
        jamsLeft = math.max(0, math.floor(rules.jams)),
        pins = pins,
        bit = 0.0,
        depth = 0.0,
        speed = 0.0,
        heat = 0.0,
        locked = 0.0,
        pin = 0,
        drilling = false,
    }
end

---@param s DrillState
---@param dt number
local function jammed(s, dt)
    s.locked = math.max(0.0, s.locked - dt)
    s.speed, s.drilling = 0.0, false
    s.bit = unit(s.bit - dt / OUT_S)
    s.heat = unit(s.heat - dt / COOL_S)
end

---One frame.
---@param s DrillState
---@param dt number seconds since the last frame
---@param push number -1 (draw back) to 1 (push)
---@param trigger boolean the drill turns
---@return 'pin'|'jam'|'won'|'lost'|nil event
function Drill.step(s, dt, push, trigger)
    if s.locked > 0.0 then
        jammed(s, dt)
        return nil
    end
    s.speed = unit(s.speed + (trigger and dt / SPEED_UP_S or -dt / SPEED_DOWN_S))
    push = math.max(-1.0, math.min(1.0, push))
    if push < 0.0 then
        s.bit = unit(s.bit + push * dt / OUT_S)
    else
        s.bit = math.min(s.depth, s.bit + push * dt / IN_S)
    end
    s.drilling = push > 0.0 and s.bit >= s.depth and s.speed >= TURNING
    if not s.drilling then
        s.heat = unit(s.heat - dt / (s.speed > 0.0 and COOL_TURNING_S or COOL_S))
        return nil
    end
    s.heat = unit(s.heat + push * dt / HEAT_S)
    if s.heat >= 1.0 then
        s.jamsLeft = s.jamsLeft - 1
        s.locked, s.drilling = JAM_S, false
        return s.jamsLeft < 0 and 'lost' or 'jam'
    end
    s.depth = unit(s.depth + push * s.speed * dt / s.seconds)
    s.bit = s.depth
    if s.depth >= 1.0 then
        return 'won'
    end
    local nextPin = s.pins[s.pin + 1]
    if nextPin and s.depth >= nextPin then
        s.pin = s.pin + 1
        return 'pin'
    end
    return nil
end
