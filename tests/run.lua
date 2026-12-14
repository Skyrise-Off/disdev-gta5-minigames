-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Tests of the game rules (shared/rules/*.lua), the shared options (shared/options.lua) and the key hint words
-- (shared/hint_texts.lua), which use no native.
-- Run from the repository root with Lua 5.4:
--   lua tests/run.lua

local root = (arg and arg[0] or ''):match('^(.*)[/\\]tests[/\\]') or '.'
for _, file in ipairs({ 'common', 'drill', 'safe', 'pulse', 'print_match', 'print_slices', 'keypad', 'voltage' }) do
    dofile(root .. '/disdev-gta5-minigames/shared/rules/' .. file .. '.lua')
end
dofile(root .. '/disdev-gta5-minigames/shared/options.lua')
dofile(root .. '/disdev-gta5-minigames/shared/hint_texts.lua')
local Drill, Safe, Pulse, Options = MG.Rules.Drill, MG.Rules.Safe, MG.Rules.Pulse, MG.Options
local HintTexts = MG.HintTexts
local Common, Match, Slices = MG.Rules.Common, MG.Rules.PrintMatch, MG.Rules.PrintSlices
local Keypad, Voltage = MG.Rules.Keypad, MG.Rules.Voltage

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

test('options: hideHud is the caller choice, else nil (the minigame decides)', function()
    check(Options.read({}).hideHud == nil)
    check(Options.read({ hideHud = true }).hideHud == true)
    check(Options.read({ hideHud = false }).hideHud == false)
    check(Options.read({ hideHud = 'no' }).hideHud == nil and Options.read({ hideHud = 0 }).hideHud == nil)
end)

test('options: hidesHud hides on screen minigames, keeps it on the drill, the caller wins', function()
    check(Options.hidesHud(nil, nil, true) == true, 'screen minigame hides by default')
    check(Options.hidesHud(nil, true, true) == false, 'the drill keeps the HUD by default')
    check(Options.hidesHud(true, true, true) == true, 'the caller can hide it on the drill')
    check(Options.hidesHud(false, nil, true) == false, 'the caller can keep it on a screen')
    check(Options.hidesHud(nil, nil, false) == false, 'MG.Config.hideHud = false keeps it everywhere')
end)

test('options: lockInventory is on unless the caller turns it off with false', function()
    check(Options.read({}).lockInventory == true and Options.read(nil).lockInventory == true)
    check(Options.read({ lockInventory = false }).lockInventory == false)
    check(Options.read({ lockInventory = 'no' }).lockInventory == true)
end)

-- Common ---------------------------------------------------------------------------------------------------------
test('common: permutation holds each value once', function()
    local p = Common.permutation(8, math.random)
    local seen = {}
    for i = 1, 8 do
        check(p[i] >= 0 and p[i] <= 7 and not seen[p[i]])
        seen[p[i]] = true
    end
end)

test('common: clamp rounds, bounds and falls back on bad values', function()
    check(Common.clamp(2.6, 1, 4, 3) == 3 and Common.clamp(9, 1, 4, 3) == 4 and Common.clamp(-1, 1, 4, 3) == 1)
    check(Common.clamp('x', 1, 4, 3) == 3 and Common.clamp(0 / 0, 1, 4, 3) == 3 and Common.clamp(nil, 1, 4, 2) == 2)
    check(Common.ms(1, 240) == 5000 and Common.ms(nil, 240) == 240000 and Common.ms(30, 240) == 30000)
end)

-- Fingerprint (casino) -------------------------------------------------------------------------------------------
---Selects the 4 right tiles of the print on screen, moving the cursor like a player would.
local function selectRight(s)
    for _, tile in ipairs(s.tiles[s.current]) do
        if tile.correct and not tile.selected then
            s.cursor = tile.pos
            check(Match.toggle(s) == 'select')
        end
    end
end

---Runs the clock until an event comes out.
local function until_(step, s, ms, limit)
    for _ = 1, limit or 10000 do
        local e = step(s, ms)
        if e then
            return e
        end
    end
end

test('fingerprint: presets are clamped', function()
    local s = Match.new({ prints = 9, lives = 0, seconds = 1, resetChance = 500 })
    check(s.prints == Match.PRINTS and s.lives == 1 and s.totalMs == 5000 and s.resetChance == 100)
end)

test('fingerprint: each print has 4 right tiles among 8', function()
    local s = Match.new({ prints = 4 })
    for p = 1, 4 do
        local right = 0
        for _, tile in ipairs(s.tiles[p]) do
            right = right + (tile.correct and 1 or 0)
        end
        check(#s.tiles[p] == 8 and right == 4, 'print ' .. p)
    end
end)

test('fingerprint: cursor wraps like the game (left/right in a row, up/down by rows)', function()
    local s = Match.new({})
    s.cursor = 0
    Match.move(s, 'left')
    check(s.cursor == 7, 'left from 0 = ' .. s.cursor)
    Match.move(s, 'up')
    check(s.cursor == 5)
    s.cursor = 6
    Match.move(s, 'down')
    check(s.cursor == 0)
end)

test('fingerprint: a check needs 4 tiles; 5th selection refused', function()
    local s = Match.new({})
    check(not Match.check(s))
    local n = 0
    for pos = 0, 7 do
        s.cursor = pos
        if Match.toggle(s) == 'select' then
            n = n + 1
        end
    end
    check(n == 4 and s.chosen == 4)
end)

test('fingerprint: right tiles match, then the next print, then success', function()
    local s = Match.new({ prints = 2, resetChance = 0 })
    selectRight(s)
    check(Match.check(s) and s.phase == 'process')
    check(until_(Match.step, s, 100) == 'match')
    check(until_(Match.step, s, 100) == 'next' and s.current == 2 and s.chosen == 0)
    selectRight(s)
    check(Match.check(s))
    check(until_(Match.step, s, 100) == 'match')
    check(until_(Match.step, s, 100) == 'success')
end)

test('fingerprint: a wrong check costs a life; the last life fails', function()
    local s = Match.new({ lives = 2 })
    local function wrong()
        local n = 0
        for _, tile in ipairs(s.tiles[s.current]) do
            if tile.selected then
                s.cursor = tile.pos
                Match.toggle(s)
            end
        end
        for _, tile in ipairs(s.tiles[s.current]) do
            if n < 4 and (not tile.correct or n < 3) then
                s.cursor = tile.pos
                Match.toggle(s)
                n = n + 1
            end
        end
        check(Match.check(s))
    end
    wrong()
    check(until_(Match.step, s, 100) == 'nomatch')
    check(until_(Match.step, s, 100) == 'retry' and s.lives == 1)
    wrong()
    check(until_(Match.step, s, 100) == 'nomatch')
    check(until_(Match.step, s, 100) == 'failed')
end)

test('fingerprint: the scrambler shuffles, then play resumes; the clock times out', function()
    local s = Match.new({ seconds = 30, scramble = 10, resetChance = 0 })
    check(until_(Match.step, s, 100) == 'shuffle' and not Match.active(s))
    check(until_(Match.step, s, 100) == 'resume' and Match.active(s))
    local e
    for _ = 1, 10000 do
        e = Match.step(s, 100)
        if e == 'timeout' then
            break
        end
    end
    check(e == 'timeout')
    check(Match.remaining(s) == 0)
end)

-- Fingerprint (island) -------------------------------------------------------------------------------------------
test('fingerprint island: never starts solved; turning every row right solves it', function()
    for _ = 1, 50 do
        local s = Slices.new({ prints = 1 })
        check(not Slices.solved(s.rows[1]))
        local done = false
        for row = 0, Slices.ROWS - 1 do
            s.cursor = row
            while s.rows[s.current][row + 1] ~= row and not done do
                done = Slices.turn(s, 1)
            end
        end
        check(done and s.phase == 'process')
        check(until_(Slices.step, s, 100) == 'match')
        check(until_(Slices.step, s, 100) == 'success')
    end
end)

test('fingerprint island: turning wraps both ways, the clock pauses during a check', function()
    local s = Slices.new({ prints = 2 })
    s.cursor = 0
    local first = s.rows[s.current][1]
    Slices.turn(s, -1)
    check(s.rows[s.current][1] == (first - 1) % 8 or s.phase == 'process')
    Slices.move(s, 'up')
    check(s.cursor == 7)
    s.phase, s.phaseMs = 'process', 0
    local before = s.elapsed
    Slices.step(s, 500)
    check(s.elapsed == before)
end)

-- Keypad -----------------------------------------------------------------------------------------------------------
---Walks the keypad to its play phase.
local function toPlay(s)
    check(until_(Keypad.step, s, 100) == 'show')
    check(until_(Keypad.step, s, 100) == 'play' and Keypad.active(s) and s.started)
end

test('keypad: code digits 0-8, pattern rows on the grid', function()
    local s = Keypad.new({ stages = 4 })
    for i = 1, 4 do
        check(s.code[i] >= 0 and s.code[i] <= 8)
        for c = 1, Keypad.COLUMNS do
            local r = s.pattern[i][c]
            check(r >= 1 and r <= Keypad.ROWS)
        end
    end
end)

test('keypad: the countdown waits for the end of the first pattern', function()
    local s = Keypad.new({})
    Keypad.step(s, 1000)
    check(s.elapsed == 0 and Keypad.remaining(s) == s.totalMs)
    toPlay(s)
    Keypad.step(s, 1000)
    check(s.elapsed == 1000)
end)

test('keypad: entering every pattern reveals the code and succeeds', function()
    local s = Keypad.new({ stages = 2, resetChance = 0, scramble = 600 })
    for stage = 1, 2 do
        toPlay(s)
        for c = 1, Keypad.COLUMNS do
            s.cursor = s.pattern[stage][c]
            check(Keypad.choose(s) == 'good')
            check(Keypad.choose(s) == nil, 'no input while the dot blinks')
            local e = Keypad.step(s, Keypad.FLASH_MS)
            if c == Keypad.COLUMNS then
                check(e == 'stagedone', tostring(e))
            else
                check(e == nil and s.phase == 'line' and not Keypad.active(s))
                Keypad.step(s, Keypad.FLASH_MS)
                check(Keypad.active(s) and s.column == c + 1)
            end
        end
        check(until_(Keypad.step, s, 100) == (stage == 2 and 'success' or 'stage'))
    end
end)

test('keypad: a wrong dot costs a life and is refused twice; the last life fails', function()
    local s = Keypad.new({ lives = 2 })
    toPlay(s)
    s.cursor = s.pattern[1][1] % Keypad.ROWS + 1
    check(Keypad.choose(s) == 'bad' and s.lives == 1)
    check(Keypad.choose(s) == nil and s.lives == 1)
    s.cursor = s.cursor % Keypad.ROWS + 1
    if s.cursor == s.pattern[1][1] then
        s.cursor = s.cursor % Keypad.ROWS + 1
    end
    check(Keypad.choose(s) == 'failed')
end)

test('keypad: the scrambler redraws the columns left, never on the bottom row', function()
    local s = Keypad.new({ scramble = 5, resetChance = 0 })
    toPlay(s)
    s.cursor = s.pattern[1][1]
    Keypad.choose(s)
    local kept = s.pattern[1][1]
    local e
    for _ = 1, 10000 do
        e = Keypad.step(s, 100)
        if e == 'scramble' then
            break
        end
    end
    check(s.column == 2 and s.pattern[1][1] == kept and s.phase == 'scramble')
    for c = 2, Keypad.COLUMNS do
        check(s.pattern[1][c] < Keypad.ROWS)
    end
end)

-- Voltage ----------------------------------------------------------------------------------------------------------
test('voltage: puzzles are solvable and follow the game', function()
    for _ = 1, 200 do
        local s = Voltage.new({})
        check(s.numbers[1] ~= s.numbers[2] and s.numbers[2] ~= s.numbers[3])
        local seen = {}
        for i = 1, 3 do
            seen[s.multipliers[i]] = true
        end
        check(seen[1] and seen[2] and seen[10])
        local found = false
        for _, p in ipairs({ { 1, 2, 3 }, { 1, 3, 2 }, { 2, 1, 3 }, { 2, 3, 1 }, { 3, 1, 2 }, { 3, 2, 1 } }) do
            local sum = 0
            for i = 1, 3 do
                sum = sum + s.numbers[i] * s.multipliers[p[i]]
            end
            found = found or sum == s.target
        end
        check(found)
    end
end)

test('voltage: wiring, preview total, unplug and the right answer', function()
    local s = Voltage.new({})
    s.numbers, s.multipliers, s.target = { 3, 5, 7 }, { 1, 2, 10 }, 3 * 10 + 5 * 1 + 7 * 2
    check(Voltage.total(s, 1, 3) == 30 and Voltage.total(s) == 0)
    check(Voltage.link(s, 1, 1) == 'linked')
    check(Voltage.link(s, 2, 1) == nil, 'a multiplier takes one wire')
    check(Voltage.unlink(s) == 1 and next(s.links) == nil)
    check(Voltage.link(s, 1, 3) == 'linked' and Voltage.link(s, 2, 1) == 'linked')
    check(Voltage.link(s, 3, 2) == 'correct')
end)

test('voltage: a wrong total redraws without lives, fails with them', function()
    local s = Voltage.new({})
    s.numbers, s.multipliers, s.target = { 1, 2, 3 }, { 1, 2, 10 }, 999
    Voltage.link(s, 1, 1)
    Voltage.link(s, 2, 2)
    check(Voltage.link(s, 3, 3) == 'wrong')
    local l = Voltage.new({ lives = 1 })
    l.numbers, l.multipliers, l.target = { 1, 2, 3 }, { 1, 2, 10 }, 999
    Voltage.link(l, 1, 1)
    Voltage.link(l, 2, 2)
    check(Voltage.link(l, 3, 3) == 'failed')
end)

test('voltage: wire routes start left, end right and only turn at right angles', function()
    for _, from in ipairs(Voltage.GRID_ROWS) do
        for _, to in ipairs(Voltage.GRID_ROWS) do
            for wire = 1, 3 do
                local p = Voltage.path(from, to, wire)
                check(p[1][1] == 0 and p[1][2] == from and p[#p][1] == Voltage.LAST_COLUMN and p[#p][2] == to)
                for i = 2, #p do
                    check(p[i][1] == p[i - 1][1] or p[i][2] == p[i - 1][2])
                    check(p[i][2] >= 0 and p[i][2] <= 10 and p[i][1] >= p[i - 1][1])
                end
            end
        end
    end
    check(#Voltage.path(5, 5, 1) == 2 and #Voltage.path(1, 5, 1) == 4 and #Voltage.path(9, 1, 2) == 6)
end)

test('voltage: the countdown ends the game', function()
    local s = Voltage.new({ seconds = 10 })
    check(until_(Voltage.step, s, 1000) == 'timeout' and Voltage.remaining(s) == 0)
end)

-- Key hint words ------------------------------------------------------------------------------------------------
test('hint texts: every game language has every word, nothing empty', function()
    check(#HintTexts.ids == 13, 'GET_CURRENT_LANGUAGE has 13 languages')
    for _, code in ipairs(HintTexts.ids) do
        local words = HintTexts.languages[code]
        check(words, 'missing language ' .. code)
        for key in pairs(HintTexts.languages.en) do
            check(type(words[key]) == 'string' and words[key] ~= '', code .. ' misses ' .. key)
        end
        for key in pairs(words) do
            check(HintTexts.languages.en[key], code .. ' has an unknown key ' .. key)
        end
    end
end)

test('hint texts: the game language picks the words, unknown = English', function()
    check(HintTexts.resolve(1).hintCancel == 'Annuler' and HintTexts.resolve(1).hintMove == 'Déplacer')
    check(HintTexts.resolve(2).hintCancel == 'Abbrechen')
    check(HintTexts.resolve(0).hintExit == 'Quit')
    check(HintTexts.resolve(nil).hintCancel == 'Cancel')
    for _, id in ipairs({ -1, 13, 99, 1.5, 'fr' }) do
        check(HintTexts.resolve(id).hintCancel == 'Cancel', 'fallback for ' .. tostring(id))
    end
end)

test('hint texts: the game own words win where the game has them', function()
    local asked = {}
    local t = HintTexts.resolve(1, function(label)
        asked[label] = true
        return label == 'HUD_INPUT2' and 'Choisir' or nil
    end)
    check(asked.HUD_INPUT2 and asked.IB_QUIT)
    check(t.hintSelect == 'Choisir' and t.hintExit == 'Quitter' and t.hintCancel == 'Annuler')
    check(HintTexts.resolve(1, function()
        return ''
    end).hintSelect == 'Sélectionner', 'an empty game text is ignored')
end)

print(('%d passed, %d failed'):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
