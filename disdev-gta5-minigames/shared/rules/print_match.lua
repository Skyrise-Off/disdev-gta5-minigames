-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Rules of the casino fingerprint clone (no native: tested by tests/run.lua), read from the game's mission controller
-- (docs/minigames/fingerprint.md). Each print is cut into 8 tiles shown in a 2 x 4 grid; 4 of them belong to the
-- target print. Select 4 tiles, then check: a match moves to the next print, a wrong check costs a life. A scrambler
-- shuffles the grid at regular intervals (and may clear the selection).
--   Rules.PrintMatch.new(opts, rand) -> state      opts: prints, lives, seconds, scramble, resetChance
--   Rules.PrintMatch.move(state, dir)              dir 'up' | 'down' | 'left' | 'right'
--   Rules.PrintMatch.toggle(state) -> 'select' | 'deselect' | nil
--   Rules.PrintMatch.check(state) -> boolean        true = the check started (4 tiles selected)
--   Rules.PrintMatch.step(state, ms) -> event?      'shuffle', 'resume', 'match', 'nomatch', 'retry', 'next',
--                                                   'success', 'failed', 'timeout'

MG = MG or {}
MG.Rules = MG.Rules or {}

local PrintMatch = {}
MG.Rules.PrintMatch = PrintMatch

PrintMatch.TILES = 8 -- tiles in the grid (2 columns, 4 rows)
PrintMatch.PRINTS = 4 -- casino prints in the game (textures mpfclone_print0 to 3)
PrintMatch.NEEDED = 4 -- tiles to select before a check
PrintMatch.PROCESS_MS = 2000 -- the loading bar of a check
PrintMatch.RESULT_MS = 4000 -- the check result stays on screen until this time
PrintMatch.SHUFFLE_MS = 4000 -- the grid scrambles this long
-- tiles (0-7) that belong to each print, as in the game
PrintMatch.CORRECT = {
    [0] = { [0] = true, [3] = true, [5] = true, [6] = true },
    [1] = { [0] = true, [1] = true, [2] = true, [3] = true },
    [2] = { [0] = true, [1] = true, [2] = true, [3] = true },
    [3] = { [0] = true, [1] = true, [2] = true, [3] = true },
}

---@class PrintTile
---@field pos integer grid position 0-7 (even = left column)
---@field selected boolean
---@field correct boolean

---@class PrintMatchState
---@field prints integer
---@field lives integer
---@field totalMs integer
---@field scrambleMs integer
---@field resetChance integer
---@field order integer[] print ids (0-3) in the order they are played
---@field tiles PrintTile[][] tiles[print][tile + 1]
---@field current integer index in order of the print on screen
---@field cursor integer grid position 0-7
---@field chosen integer selected tiles of the current print
---@field phase 'play'|'shuffle'|'process'|'over'
---@field phaseMs integer
---@field elapsed integer
---@field scrambleElapsed integer
---@field matched boolean? result of the running check
---@field rand fun(m: integer, n: integer): integer

local permutation, clamp, ms = MG.Rules.Common.permutation, MG.Rules.Common.clamp, MG.Rules.Common.ms

---Places the tiles of a print at random grid positions; `reset` also clears the selection.
---@param s PrintMatchState
---@param p integer
---@param reset boolean
local function shuffle(s, p, reset)
    local positions = permutation(PrintMatch.TILES, s.rand)
    for i, tile in ipairs(s.tiles[p]) do
        tile.pos = positions[i]
        if reset then
            tile.selected = false
        end
    end
    if reset and p == s.current then
        s.chosen = 0
    end
end

---@param opts table
---@param rand? fun(m: integer, n: integer): integer defaults to math.random
---@return PrintMatchState
function PrintMatch.new(opts, rand)
    rand = rand or math.random
    local s = {
        prints = clamp(opts.prints, 1, PrintMatch.PRINTS, 3),
        lives = clamp(opts.lives, 1, 10, 6),
        totalMs = ms(opts.seconds, 240),
        scrambleMs = ms(opts.scramble, 110),
        resetChance = clamp(opts.resetChance, 0, 100, 5),
        order = {},
        tiles = {},
        current = 1,
        cursor = 0,
        chosen = 0,
        phase = 'play',
        phaseMs = 0,
        elapsed = 0,
        scrambleElapsed = 0,
        rand = rand,
    }
    local ids = permutation(PrintMatch.PRINTS, rand)
    for p = 1, s.prints do
        s.order[p] = ids[p]
        local tiles = {}
        for i = 1, PrintMatch.TILES do
            tiles[i] = { pos = i - 1, selected = false, correct = PrintMatch.CORRECT[ids[p]][i - 1] == true }
        end
        s.tiles[p] = tiles
        shuffle(s, p, false)
    end
    return s
end

---@param s PrintMatchState
---@return boolean the player can move, select and check
function PrintMatch.active(s)
    return s.phase == 'play'
end

---@param s PrintMatchState
---@param pos integer
---@return integer? tile index (1-8) at a grid position
function PrintMatch.tileAt(s, pos)
    for i, tile in ipairs(s.tiles[s.current]) do
        if tile.pos == pos then
            return i
        end
    end
    return nil
end

---Moves the selector as the game does: up / down jump a row (2 positions), left / right one position, wrapping.
---@param s PrintMatchState
---@param dir 'up'|'down'|'left'|'right'
---@return boolean moved
function PrintMatch.move(s, dir)
    if not PrintMatch.active(s) then
        return false
    end
    local c = s.cursor
    if dir == 'up' then
        c = c - 2
        if c < 0 then
            c = c + PrintMatch.TILES
        end
    elseif dir == 'down' then
        c = c + 2
        if c >= PrintMatch.TILES then
            c = c - PrintMatch.TILES
        end
    elseif dir == 'left' then
        c = c > 0 and c - 1 or PrintMatch.TILES - 1
    elseif dir == 'right' then
        c = c < PrintMatch.TILES - 1 and c + 1 or 0
    else
        return false
    end
    s.cursor = c
    return true
end

---@param s PrintMatchState
---@return 'select'|'deselect'|nil
function PrintMatch.toggle(s)
    if not PrintMatch.active(s) then
        return nil
    end
    local i = PrintMatch.tileAt(s, s.cursor)
    local tile = i and s.tiles[s.current][i]
    if not tile then
        return nil
    end
    if tile.selected then
        tile.selected = false
        s.chosen = s.chosen - 1
        return 'deselect'
    end
    if s.chosen >= PrintMatch.NEEDED then
        return nil
    end
    tile.selected = true
    s.chosen = s.chosen + 1
    return 'select'
end

---@param s PrintMatchState
---@return boolean started
function PrintMatch.check(s)
    if not PrintMatch.active(s) or s.chosen < PrintMatch.NEEDED then
        return false
    end
    local good = 0
    for _, tile in ipairs(s.tiles[s.current]) do
        if tile.selected and tile.correct then
            good = good + 1
        end
    end
    s.matched = good >= PrintMatch.NEEDED
    s.phase, s.phaseMs = 'process', 0
    return true
end

---@param s PrintMatchState
---@return integer ms left on the countdown
function PrintMatch.remaining(s)
    return math.max(0, s.totalMs - s.elapsed)
end

---@param s PrintMatchState
---@return number 0-1 part of the scrambler bar still full (1 while the player cannot play)
function PrintMatch.scrambler(s)
    if s.phase ~= 'play' then
        return 1.0
    end
    return math.max(0.0, 1.0 - s.scrambleElapsed / s.scrambleMs)
end

---The result of a check, once its loading bar is over.
---@param s PrintMatchState
---@return string event
local function resolve(s)
    s.phase, s.phaseMs, s.scrambleElapsed, s.cursor = 'play', 0, 0, 0
    if not s.matched then
        s.lives = s.lives - 1
        if s.lives <= 0 then
            s.phase = 'over'
            return 'failed'
        end
        return 'retry'
    end
    if s.current >= s.prints then
        s.phase = 'over'
        return 'success'
    end
    s.current, s.chosen = s.current + 1, 0
    return 'next'
end

---@param s PrintMatchState
---@param ms integer time since the last step
---@return string? event
function PrintMatch.step(s, ms)
    if s.phase == 'over' then
        return nil
    end
    s.elapsed = s.elapsed + ms
    if s.elapsed >= s.totalMs then
        s.phase = 'over'
        return 'timeout'
    end
    if s.phase == 'play' then
        s.scrambleElapsed = s.scrambleElapsed + ms
        if s.scrambleElapsed >= s.scrambleMs then
            s.phase, s.phaseMs, s.cursor = 'shuffle', 0, 0
            shuffle(s, s.current, s.rand(0, 99) < s.resetChance)
            return 'shuffle'
        end
        return nil
    end
    local before = s.phaseMs
    s.phaseMs = s.phaseMs + ms
    if s.phase == 'shuffle' then
        if s.phaseMs >= PrintMatch.SHUFFLE_MS then
            s.phase, s.phaseMs, s.scrambleElapsed = 'play', 0, 0
            return 'resume'
        end
    elseif s.phase == 'process' then
        if s.phaseMs >= PrintMatch.RESULT_MS then
            return resolve(s)
        end
        if before < PrintMatch.PROCESS_MS and s.phaseMs >= PrintMatch.PROCESS_MS then
            return s.matched and 'match' or 'nomatch'
        end
    end
    return nil
end
