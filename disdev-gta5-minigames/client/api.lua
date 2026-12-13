-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- The public API (docs/api.md). Every minigame can be called two ways:
--   local success, result = exports['disdev-gta5-minigames']:BruteForce(opts)        -- waits for the end (call it from a thread)
--   exports['disdev-gta5-minigames']:BruteForce(opts, function(success, result) end) -- returns at once, calls back at the end
-- success: true / false. result: 'success', 'failed', 'timeout', 'cancelled', 'unavailable', 'busy' or 'error'.
-- started (third value, 2.1.0): true once the player made his first input that plays (false = closed before starting).
-- The result is decided on the player's computer: a server must never give a reward on this answer alone.

---@param name string
---@param opts table?
---@param cb any function (or function reference from another resource) called with success, result, started
---@return boolean? success nil when a callback was given
---@return string? result
---@return boolean? started
local function run(name, opts, cb)
    if cb ~= nil then
        CreateThread(function()
            local success, result, started = MG.play(name, opts)
            cb(success, result, started)
        end)
        return nil, nil, nil
    end
    return MG.play(name, opts)
end

---@param name string
---@param opts table?
---@param cb any
exports('Play', function(name, opts, cb)
    return run(tostring(name):lower(), opts, cb)
end)

exports('BruteForce', function(opts, cb)
    return run('bruteforce', opts, cb)
end)

exports('HackConnect', function(opts, cb)
    return run('hackconnect', opts, cb)
end)

exports('DataCrack', function(opts, cb)
    return run('datacrack', opts, cb)
end)

exports('Drilling', function(opts, cb)
    return run('drilling', opts, cb)
end)

exports('SafeCrack', function(opts, cb)
    return run('safecrack', opts, cb)
end)

exports('Fingerprint', function(opts, cb)
    return run('fingerprint', opts, cb)
end)

exports('Keypad', function(opts, cb)
    return run('keypad', opts, cb)
end)

exports('Voltage', function(opts, cb)
    return run('voltage', opts, cb)
end)

---Stops the minigame on screen (its result is 'cancelled').
exports('Cancel', function()
    MG.cancel()
end)

---@return boolean a minigame is on screen
exports('IsBusy', function()
    return MG.busy()
end)

---@return string[] names accepted by Play
exports('List', function()
    local names = {}
    for name in pairs(MG.games) do
        names[#names + 1] = name
    end
    table.sort(names)
    return names
end)
