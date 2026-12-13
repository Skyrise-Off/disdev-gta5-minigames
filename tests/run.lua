-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Tests of the game rules (shared/rules/*.lua) and of the shared options (shared/options.lua), which use no native.
-- Run from the repository root with Lua 5.4:
--   lua tests/run.lua

local root = (arg and arg[0] or ''):match('^(.*)[/\\]tests[/\\]') or '.'
for _, file in ipairs({ 'drill', 'safe', 'pulse' }) do
    dofile(root .. '/disdev-gta5-minigames/shared/rules/' .. file .. '.lua')
end
dofile(root .. '/disdev-gta5-minigames/shared/options.lua')
local Drill, Safe, Pulse, Options = MG.Rules.Drill, MG.Rules.Safe, MG.Rules.Pulse, MG.Options

local passed, failed = 0, 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then
        passed = passed + 1
    else
        failed = failed + 1
        print(('FAIL %s: %s'):format(name, err))
    end
end
local function check(cond, msg)
    if not cond then
        error(msg or 'check failed', 2)
    end
end

-- Drill ---------------------------------------------------------------------------------------------------------
test('drill: pins are evenly spaced', function()
    local s = Drill.new({ seconds = 10, jams = 1, pins = 3 })
    check(#s.pins == 3 and s.pins[1] == 0.25 and s.pins[3] == 0.75)
end)

test('drill: careful drilling wins in about `seconds` and breaks every pin', function()
    local s = Drill.new({ seconds = 10, jams = 0, pins = 3 })
    local t, pins, event = 0.0, 0, nil
    while t < 120 do
        -- push only while the bit is not too hot
        local push = s.heat < 0.8 and 1.0 or 0.0
        event = Drill.step(s, 0.05, push, true)
        t = t + 0.05
        if event == 'pin' then
            pins = pins + 1
        end
        if event == 'won' or event == 'lost' then
            break
        end
    end
    check(event == 'won', 'expected won, got ' .. tostring(event))
    check(pins == 3, 'pins ' .. pins)
    check(t >= 10, 'too fast: ' .. t)
end)

test('drill: pushing without pause overheats and loses with 0 jams', function()
    local s = Drill.new({ seconds = 60, jams = 0 })
    local event
    for _ = 1, 4000 do
        event = Drill.step(s, 0.05, 1.0, true)
        if event then
            break
        end
    end
    check(event == 'lost', tostring(event))
end)

test('drill: a jam keeps the bit stuck, then it drills again', function()
    local s = Drill.new({ seconds = 60, jams = 1 })
    local event
    repeat
        event = Drill.step(s, 0.05, 1.0, true)
    until event
    check(event == 'jam' and s.locked > 0)
    Drill.step(s, 0.05, 1.0, true)
    check(s.speed == 0.0, 'stuck bit must not turn')
end)

test('drill: nothing is drilled without the trigger', function()
    local s = Drill.new({ seconds = 5, jams = 0 })
    for _ = 1, 200 do
        Drill.step(s, 0.05, 1.0, false)
    end
    check(s.depth == 0.0)
end)

-- Safe ----------------------------------------------------------------------------------------------------------
local function seq(values)
    local i = 0
    return function(m, n)
        i = i + 1
        local v = values[i]
        check(v >= m and v <= n, ('random %d outside %d-%d'):format(v, m, n))
        return v
    end
end

test('safe: combination as in the game (first 60-300, others 45-155 away)', function()
    for _ = 1, 500 do
        local s = Safe.new({ tolerance = 3.6, holdMs = 0 })
        local a, b, c = s.numbers[1], s.numbers[2], s.numbers[3]
        check(a >= 60 and a <= 300)
        for _, n in ipairs({ b, c }) do
            local d = math.abs(((n - a) + 180) % 360 - 180)
            check(d >= 45 and d <= 155, 'distance ' .. d)
        end
    end
end)

---Turns until the dial is on the number of the current lock.
local function dialTo(s, dir)
    for _ = 1, 200 do
        if Safe.closeness(s) == 5 then
            return true
        end
        if Safe.turn(s, dir) == 'reset' then
            return false
        end
    end
    return false
end

test('safe: open by turning left, then right, then left', function()
    local s = Safe.new({ tolerance = 1.9, holdMs = 100 }, seq({ 180, 300, 70, 1 }))
    check(dialTo(s, 1))
    check(Safe.hold(s, 50) == nil, 'needs to hold')
    check(Safe.hold(s, 60) == 'pin')
    check(dialTo(s, -1), 'second number turning right')
    check(Safe.hold(s, 100) == 'pin')
    check(dialTo(s, 1), 'third number turning left')
    check(Safe.hold(s, 100) == 'open')
end)

test('safe: turning the same way after a pin resets to the first number', function()
    local s = Safe.new({ tolerance = 1.9, holdMs = 0 }, seq({ 180, 300, 70, 1 }))
    check(dialTo(s, 1))
    check(Safe.hold(s, 1) == 'pin')
    check(Safe.turn(s, 1) == 'reset' and s.lock == 0)
end)

test('safe: closeness bands of 3.6 degrees', function()
    local s = Safe.new({ tolerance = 3.6, holdMs = 0 }, seq({ 100, 200, 30, 1 }))
    s.angle = 100.0
    check(Safe.closeness(s) == 5)
    s.angle = 100.0 - 5.0
    check(Safe.closeness(s) == 4)
    s.angle = 100.0 - 18.5
    check(Safe.closeness(s) == 0)
    s.angle = 0.0
    check(Safe.number(s) == 0)
    s.angle = 356.4
    check(Safe.number(s) == 99)
end)

-- Pulse ---------------------------------------------------------------------------------------------------------
test('pulse: first four start at the top, last four at the bottom', function()
    local s = Pulse.new({ speed = 0.55 })
    check(s.blocks[1].y == Pulse.TOP and s.blocks[8].y == Pulse.BOTTOM)
end)

test('pulse: pressing in the window locks every block', function()
    local s = Pulse.new({ speed = 0.55 })
    local result
    for _ = 1, 20000 do
        Pulse.step(s, 0.01)
        if Pulse.inWindow(s) then
            result = Pulse.press(s)
            check(result == 'good' or result == 'done', tostring(result))
            if result == 'done' then
                break
            end
        end
    end
    check(result == 'done')
end)

test('pulse: a miss unlocks the block before, presses within 300 ms are ignored', function()
    local s = Pulse.new({ speed = 0.55 })
    repeat
        Pulse.step(s, 0.01)
    until Pulse.inWindow(s)
    check(Pulse.press(s) == 'good' and s.current == 2)
    repeat
        Pulse.step(s, 0.01)
    until not Pulse.inWindow(s)
    check(Pulse.press(s) == 'bad' and s.current == 1 and not s.blocks[1].locked)
    Pulse.step(s, 0.1)
    check(Pulse.press(s) == 'early')
end)

-- Options -------------------------------------------------------------------------------------------------------
test('options: defaults keep the behaviour of 2.0 (own hints, no extra cancel key, no callback)', function()
    for _, opts in ipairs({ {}, false, 'x' }) do
        local o = Options.read(opts)
        check(o.hints == true and #o.cancelKeys == 0 and o.onStart == nil)
    end
    check(Options.read(nil).hints == true)
end)

test('options: hints accepts false and cancel, anything else means the own hints', function()
    check(Options.hints(false) == false)
    check(Options.hints('cancel') == 'cancel')
    check(Options.hints(true) == true and Options.hints(nil) == true)
    check(Options.hints('none') == true and Options.hints(0) == true)
end)

test('options: cancelKey takes a control or a list, drops invalid values', function()
    local one = Options.cancelKeys(73)
    check(#one == 1 and one[1] == 73 and math.type(one[1]) == 'integer')
    local float = Options.cancelKeys(73.0)
    check(#float == 1 and math.type(float[1]) == 'integer')
    local list = Options.cancelKeys({ 73, '177', -1, 2.5, 999, 'X', true })
    check(#list == 2 and list[1] == 73 and list[2] == 177, 'got ' .. #list)
    check(#Options.cancelKeys(nil) == 0 and #Options.cancelKeys('X') == 0)
end)

test('options: onStart takes a function or a callable reference only', function()
    local fn = function() end
    check(Options.callback(fn) == fn)
    local ref = setmetatable({}, { __call = fn })
    check(Options.callback(ref) == ref)
    check(Options.callback({}) == nil and Options.callback('fn') == nil and Options.callback(1) == nil)
    check(Options.read({ onStart = fn, cancelKey = 73, hints = 'cancel' }).onStart == fn)
end)

print(('%d passed, %d failed'):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
