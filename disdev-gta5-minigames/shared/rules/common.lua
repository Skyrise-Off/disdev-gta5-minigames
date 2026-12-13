-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Small helpers shared by the game rules (no native: tested by tests/run.lua). Loaded before the other rules.

MG = MG or {}
MG.Rules = MG.Rules or {}

local Common = {}
MG.Rules.Common = Common

---@param n integer
---@param rand fun(m: integer, n: integer): integer
---@return integer[] 0 .. n-1 in a random order
function Common.permutation(n, rand)
    local out = {}
    for i = 1, n do
        out[i] = i - 1
    end
    for i = n, 2, -1 do
        local j = rand(1, i)
        out[i], out[j] = out[j], out[i]
    end
    return out
end

---A whole number between low and high, or the default when the value is not a number.
---@param value any
---@param low integer
---@param high integer
---@param default integer
---@return integer
function Common.clamp(value, low, high, default)
    local n = tonumber(value)
    if not n or n ~= n then
        return default
    end
    n = math.floor(n + 0.5)
    return math.max(low, math.min(high, n))
end

---Milliseconds from a number of seconds given by the caller.
---@param seconds any
---@param default number seconds
---@return integer
function Common.ms(seconds, default)
    return Common.clamp((tonumber(seconds) or default) * 1000, 5000, 3600000, math.floor(default * 1000))
end
