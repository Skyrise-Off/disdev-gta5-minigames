-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Fingerprint (docs/minigames/fingerprint.md): the two fingerprint hacks of GTA Online, drawn with the game's own
-- textures, sounds and movies.
--   style 'casino' (default): The Diamond Casino Heist clone; pick the 4 tiles of the print (shared/rules/print_match.lua)
--   style 'island': The Cayo Perico Heist scanner; line up the 8 slices of the print (shared/rules/print_slices.lua)
-- Options: style, prints, lives (casino), seconds, scramble, resetChance (casino), movies (default true), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Screen, Device, Pc = MG.Util, MG.Screen, MG.HackingDevice, MG.HackingPc
local Match, Slices = MG.Rules.PrintMatch, MG.Rules.PrintSlices

local UP, DOWN, LEFT, RIGHT = { 188, 172, 32 }, { 187, 173, 33 }, { 189, 174, 34 }, { 190, 175, 35 }
local CHECK = { 204 } -- Tab, pad Y
local HINT_MOVE = { 190, 189, 187, 188 }

---@type { sound: integer?, hum: integer?, bank: string?, scene: string?, textures: string[]? }
local live = {}

local function stopSounds()
    Util.stopSound(live.sound)
    Util.stopSound(live.hum)
    live.sound, live.hum = nil, nil
end

local function release()
    stopSounds()
    if live.scene then
        Screen.stopScene(live.scene)
    end
    if live.bank then
        ReleaseNamedScriptAudioBank(live.bank)
    end
    if live.textures then
        Screen.releaseTextures(live.textures)
    end
    live = {}
end

---@param name string
---@param sounds string
local function sound(name, sounds)
    PlaySoundFrontend(-1, name, sounds, true)
end

---Plays a sound on the minigame's own sound id (one at a time, like the game's processing sound).
---@param name string
---@param sounds string
local function soundOn(name, sounds)
    Util.stopSound(live.sound)
    live.sound = GetSoundId()
    PlaySoundFrontend(live.sound, name, sounds, true)
end

---@param sounds string
local function hum(sounds)
    if not live.hum then
        live.hum = GetSoundId()
    end
    if HasSoundFinished(live.hum) then
        PlaySoundFrontend(live.hum, 'Background_Hum', sounds, true)
    end
end

---@param controls integer[]
---@return boolean
local function pressed(controls)
    return Util.anyPressed(controls)
end

---The game's own key hints, redrawn when they change or when the player switches between keyboard and pad.
---@param help integer?
---@param state { key: string? }
---@param key string
---@param slots table
local function hints(help, state, key, slots)
    if not help then
        return
    end
    local full = key .. tostring(IsUsingKeyboard(Util.PLAYER))
    if state.key ~= full then
        state.key = full
        Util.hints(help, slots)
    end
    DrawScaleformMovieFullscreen(help, 255, 255, 255, 255, 0)
end

-- The casino clone -------------------------------------------------------------------------------------------------

local CASINO = {
    minBuild = 2060, -- The Diamond Casino Heist
    sounds = 'DLC_H3_Cas_Finger_Minigame_Sounds',
    bank = 'DLC_HEIST3/Fingerprint_Match',
    scene = 'DLC_H3_Fingerprint_Hack_Scene',
    intro = 'Intro_FC',
    success = 'Success_FC',
    fail = 'Fail_FC',
    movieMs = 4000,
    textures = {
        'MPFClone_Common',
        'MPFClone_Grid',
        'MPFClone_Grid1',
        'MPFClone_Grid2',
        'MPFClone_GridDetails',
        'MPFClone_Decor',
        'MPFClone_Decor1',
    },
}
-- grid positions of the 8 tiles, and x of the 4 « decipher » lights
local TILE_POS = {
    [0] = { 0.105, 0.306 },
    { 0.239, 0.306 },
    { 0.105, 0.439 },
    { 0.239, 0.439 },
    { 0.105, 0.572 },
    { 0.239, 0.572 },
    { 0.105, 0.706 },
    { 0.239, 0.706 },
}
local DECIPHER_X = { 0.536, 0.662, 0.782, 0.905 }

---@class CasinoView
---@field clock MGClock
---@field noise integer[] random tile shown on each slot while the grid scrambles (0 = blank)
---@field alpha integer[] flicker of the print layers during a check
---@field frame integer 0-19, the game's frame counter of these effects
---@field details integer[] start pictures of the two grid details

---@param s PrintMatchState
---@param v CasinoView
local function drawCasino(s, v)
    local clock = v.clock
    Device.background(clock)
    Screen.sprite('MPFClone_Common', 'background_layout', 0.5, 0.5, 1264, 940, 255, 255, 255, 250)
    Device.scrambler(Match.scrambler(s), 0.169, 0.845)
    Device.countdown(Match.remaining(s), 0.122, 0.144)
    Device.lives(s.lives, 0.983, 0.19, true)
    for i, disc in ipairs({ 'disc_A', 'disc_B', 'disc_C' }) do
        local n = Screen.frame(clock, 'disc' .. i, 3, 'mid')
        Screen.sprite('mpfclone_common', disc .. n, 0.983, 0.669, 100, 100, 255, 255, 255, 250)
    end
    Device.decor(clock, 'MPFClone_Decor')

    local id = s.order[s.current]
    local dict, prefix = 'MPFClone_Print' .. id, ('FP%d_'):format(id + 1)
    local shuffling, processing = s.phase == 'shuffle', s.phase == 'process'
    for i, tile in ipairs(s.tiles[s.current]) do
        local pos = TILE_POS[tile.pos]
        if shuffling then
            if v.frame == 0 then
                v.noise[i] = 0
            elseif v.frame + i - 1 == 10 then
                v.noise[i] = math.random(1, 7)
            end
            if v.noise[i] == 0 then
                Screen.sprite('mpfclone_common', 'comp_blank', pos[1], pos[2], 128, 128, 255, 255, 255, 250)
            else
                Screen.sprite(dict, prefix .. 'Comp_' .. v.noise[i], pos[1], pos[2], 128, 128, 63, 63, 63, 250)
            end
        else
            local c = tile.selected and 255 or 63
            Screen.sprite(dict, prefix .. 'Comp_' .. i, pos[1], pos[2], 128, 128, c, c, c, 250)
            if s.cursor == tile.pos then
                Screen.sprite('MPFClone_Common', 'selectorFrame', pos[1], pos[2], 180, 180, 255, 255, 255, 250)
            end
        end
    end
    for k = 1, 8 do
        if processing then
            local f = v.frame
            if f + k - 1 == 0 or f - k + 1 == 5 or f + k - 1 == 10 or f - k + 1 == 15 or f + k - 1 == 20 then
                v.alpha[k] = math.random(127, 255)
            end
            Screen.sprite(dict, prefix .. k, 0.674, 0.379, 400, 512, 255, 255, 255, v.alpha[k])
        else
            Screen.sprite(dict, prefix .. k, 0.674, 0.379, 400, 512, 63, 63, 63, 250)
        end
    end
    for i = 1, 4 do
        if i <= s.prints then
            Screen.sprite('MPFClone_Common', 'Decypher_' .. i, DECIPHER_X[i], 0.832, 128, 128, 255, 255, 255, 125)
            if i == s.current then
                Screen.sprite(
                    'MPFClone_Common',
                    'Decyphered_Selector',
                    DECIPHER_X[i],
                    0.832,
                    180,
                    180,
                    255,
                    255,
                    255,
                    250
                )
            end
        else
            Screen.sprite('MPFClone_Common', 'Disabled_Signal', DECIPHER_X[i], 0.832, 128, 128, 255, 255, 255, 125)
        end
    end
    if processing then
        local n = Screen.frame(clock, 'noise', 7, 'mid')
        local grid = n > 4 and 'MPFClone_Grid2' or n > 2 and 'MPFClone_Grid1' or 'MPFClone_Grid'
        Screen.sprite(grid, 'Grid_Noise_' .. n, 0.653, 0.379, 800, 800, 255, 255, 255, 250)
    end
    local d1 = (Screen.frame(clock, 'details1', 4, 'mid') + v.details[1]) % 4
    local d2 = (Screen.frame(clock, 'details2', 4, 'mid') + v.details[2]) % 4
    Screen.sprite('MPFClone_GridDetails', 'GridDetails_' .. d1, 0.439, 0.379, 16, 512, 255, 255, 255, 250)
    Screen.sprite('MPFClone_GridDetails', 'GridDetails_' .. d2, 0.902, 0.379, 16, 512, 255, 255, 255, 250)
    if processing then
        if s.phaseMs < Match.PROCESS_MS then
            Device.loading(s.phaseMs / Match.PROCESS_MS)
        else
            Device.banner(clock, s.matched == true)
        end
    end
    Device.overlay()
end

---@param s PrintMatchState
---@param opts table
---@param session MGSession
---@param help integer?
---@return string result
local function playCasino(s, opts, session, help)
    local st = CASINO
    local v = {
        clock = Screen.clock(),
        noise = {},
        alpha = {},
        frame = 0,
        details = { math.random(0, 3), math.random(0, 3) },
    }
    for k = 1, 8 do
        v.noise[k], v.alpha[k] = 1, 255
    end
    local hintState, segments = {}, Device.SCRAMBLER_SEGMENTS
    sound('Print_Appears', st.sounds)
    while not session.cancelled do
        Util.frame()
        Screen.update()
        local ms = math.floor(GetFrameTime() * 1000 + 0.5)
        Screen.tick(v.clock, ms)
        v.frame = (v.frame + 1) % 20
        hum(st.sounds)
        if Util.quit(session, Pc.QUIT) then
            return 'cancelled'
        end
        if Match.active(s) then
            local dir = pressed(UP) and 'up'
                or pressed(DOWN) and 'down'
                or pressed(LEFT) and 'left'
                or pressed(RIGHT) and 'right'
            if dir and Match.move(s, dir) then
                MG.start(session)
                sound('Cursor_Move', st.sounds)
            end
            if pressed(Pc.SELECT) then
                MG.start(session)
                local event = Match.toggle(s)
                if event then
                    sound(event == 'select' and 'Select_Print_Tile' or 'Deselect_Print_Tile', st.sounds)
                end
            end
            if pressed(CHECK) and Match.check(s) then
                sound('Window_Draw', st.sounds)
                soundOn('Processing', st.sounds)
            end
        end
        local event = Match.step(s, ms)
        if event == 'shuffle' then
            sound('Print_Shuffle', st.sounds)
        elseif event == 'match' or event == 'nomatch' then
            soundOn(event == 'match' and 'Target_Match' or 'No_Match', st.sounds)
        elseif event == 'retry' then
            sound('Window_Clear', st.sounds)
        elseif event == 'next' then
            sound('Print_Appears', st.sounds)
            sound('Window_Clear', st.sounds)
        elseif event == 'success' or event == 'failed' or event == 'timeout' then
            return event
        end
        if not IsPauseMenuActive() then
            drawCasino(s, v)
            local now = s.phase == 'play' and math.floor(Device.SCRAMBLER_SEGMENTS * Match.scrambler(s)) or segments
            if now ~= segments and s.phase == 'play' then
                Device.scramblerSound(st.sounds, now)
            end
            segments = now
        end
        local ready = s.chosen >= Match.NEEDED and Match.active(s)
        local slots = { { session.cancelHint, opts.texts.hintCancel } }
        if ready then -- the game shows « check » only once 4 tiles are selected
            slots[#slots + 1] = { CHECK[1], opts.texts.hintCheck }
        end
        slots[#slots + 1] = { 201, opts.texts.hintSelect }
        slots[#slots + 1] = { HINT_MOVE, opts.texts.hintMove }
        hints(help, hintState, ready and 'check' or 'pick', slots)
        Util.cancelHelp(session)
    end
    return 'cancelled'
end

-- The island scanner -----------------------------------------------------------------------------------------------

local GREEN = { 41, 194, 82, 255 }
local ISLAND = {
    minBuild = 2189, -- The Cayo Perico Heist
    sounds = 'DLC_H4_Fingerprint_Hack_Minigame_Sounds',
    bank = 'DLC_HEI4/DLC_HEI4_FH_MG',
    scene = 'DLC_H4_Fingerprint_Hack_Scene',
    intro = 'FingerPrint_Intro',
    success = 'FingerPrint_Success',
    fail = 'FingerPrint_Fail',
    movieMs = 8000,
    textures = {
        'MPFClone_Retro',
        'MPFClone_Retro_BACKGROUND',
        'MPFClone_Retro_LOADING',
        'MPFClone_Retro_CORRECT',
        'MPFClone_Retro_NUMBERS',
        'MPFClone_Retro_SCRAMBLER',
    },
}
local ISLAND_PRINT = 'FINGERPRINT_HACKING_MINIGAME_FINGERPRINTS_0'
local THUMB_X = { 0.581, 0.707, 0.833, 0.959 }
local ISLAND_SEGMENTS = 41

---@param id integer print id 0-7
---@return string
local function islandDict(id)
    return 'MPFClone_Retro_PrintFull' .. (id + 1)
end

---@param s PrintSlicesState
---@param v { clock: MGClock, noise: integer[], frame: integer }
local function drawIsland(s, v)
    local g, w = GREEN, 255
    Screen.sprite(
        'MPFClone_Retro_BACKGROUND',
        'FINGERPRINT_HACKING_MINIGAME_BACKGROUND',
        0.5,
        0.5,
        1980,
        1080,
        g[1],
        g[2],
        g[3],
        255
    )
    Screen.countdown(
        'MPFClone_Retro_NUMBERS',
        'FINGERPRINT_HACKING_MINIGAME_NUMBERS_0',
        'FINGERPRINT_HACKING_MINIGAME_NUMBERS_COLON',
        Slices.remaining(s),
        0.1325,
        0.144,
        30,
        42,
        0.031,
        { w, w, w, 255 },
        { 32, 32 }
    )
    local scrambleBar = 'FINGERPRINT_HACKING_MINIGAME_SCRAMBLER_BACKGROUND'
    Screen.sprite('MPFClone_Retro_SCRAMBLER', scrambleBar, 0.184, 0.235, 500, 28, g[1], g[2], g[3], 127)
    for i = 1, math.floor(ISLAND_SEGMENTS * Slices.scrambler(s)) do
        Screen.rect(0.184 - 0.23337 + 0.01114 * i, 0.235, 8, 18, g[1], g[2], g[3], 255)
    end

    local id = s.order[s.current]
    local dict, name = islandDict(id), ISLAND_PRINT .. (id + 1)
    local processing = s.phase == 'process'
    if processing then
        Screen.sprite(dict, name, 0.75, 0.6, 512, 648, w, w, w, 255)
    else
        Screen.sprite(dict, name, 0.75, 0.6, 512, 648, g[1], g[2], g[3], 255)
    end
    for row = 0, Slices.ROWS - 1 do
        local y = 0.358 + 0.07037 * row
        if s.phase == 'shuffle' then
            local slot = row + 1
            if v.frame == 0 then
                v.noise[slot] = 0
            elseif v.frame + row == 10 then
                v.noise[slot] = math.random(1, 7)
            end
            if v.noise[slot] == 0 then
                Screen.sprite('MPFClone_Retro', 'comp_blank', 0.182, y, 468, 72, w, w, w, 255)
            else
                Screen.sprite(dict, name .. '_SLICE_0' .. v.noise[slot], 0.182, y, 468, 72, g[1], g[2], g[3], 255)
            end
        else
            local slice = name .. '_SLICE_0' .. (s.rows[s.current][row + 1] + 1)
            if row == s.cursor then
                Screen.sprite(dict, slice, 0.182, y, 468, 72, w, w, w, 255)
                Screen.sprite('MPFClone_Retro', 'selectorFrame', 0.182, y, 468, 72, w, w, w, 255)
            else
                Screen.sprite(dict, slice, 0.182, y, 468, 72, g[1], g[2], g[3], 255)
            end
        end
    end
    for i = 1, s.prints do
        -- the game's thumbnails always show its prints 1 to 4, whatever the prints played
        local c = i == s.current and { w, w, w } or g
        Screen.sprite(islandDict(i - 1), ISLAND_PRINT .. i, THUMB_X[i], 0.182, 100, 128, c[1], c[2], c[3], 255)
        Screen.sprite('MPFClone_Retro', 'Decyphered_Selector', THUMB_X[i], 0.182, 128, 128, c[1], c[2], c[3], 255)
    end
    if processing then
        DrawRect(0.5, 0.5, 1.0, 1.0, 0, 0, 0, 215)
        if s.phaseMs < Slices.PROCESS_MS then
            local loading = 'FINGERPRINT_HACKING_MINIGAME_LOADING_WINDOW'
            Screen.sprite('MPFClone_Retro_LOADING', loading, 0.5, 0.5, 512, 120, w, w, w, 255)
            for i = 1, math.floor(17 * s.phaseMs / Slices.PROCESS_MS) do
                local segment = 'FINGERPRINT_HACKING_MINIGAME_LOADING_BAR_SEGMENT'
                Screen.sprite('MPFClone_Retro_LOADING', segment, 0.279 + 0.0245 * i, 0.516, 40, 37, w, w, w, 255)
            end
        else
            local n = Screen.frame(v.clock, 'correct', 2, 'slow')
            local banner = 'FINGERPRINT_HACKING_MINIGAME_MESSAGES_CORRECT_0' .. n
            Screen.sprite('MPFClone_Retro_CORRECT', banner, 0.5, 0.5, 600, 140, w, w, w, 255)
        end
    end
    Screen.sprite('MPFClone_Retro', 'PIXEL_OVERLAY', 0.5, 0.5, 1920, 1080, w, w, w, 255)
end

---@param segments integer
---@param sounds string
local function islandScramblerSound(segments, sounds)
    local band = math.ceil(segments / 10)
    local name = band <= 1 and 'Scramble_Countdown_High'
        or band == 2 and 'Scramble_Countdown_MED'
        or 'Scramble_Countdown_Low'
    PlaySoundFrontend(-1, name, sounds, true)
end

---@param s PrintSlicesState
---@param opts table
---@param session MGSession
---@param help integer?
---@return string result
local function playIsland(s, opts, session, help)
    local st = ISLAND
    local v = { clock = Screen.clock(), noise = { 1, 1, 1, 1, 1, 1, 1, 1 }, frame = 0 }
    local hintState, segments = {}, ISLAND_SEGMENTS
    sound('Pattern_Shift', st.sounds)
    while not session.cancelled do
        Util.frame()
        Screen.update()
        local ms = math.floor(GetFrameTime() * 1000 + 0.5)
        Screen.tick(v.clock, ms)
        v.frame = (v.frame + 1) % 20
        hum(st.sounds)
        if Util.quit(session, Pc.QUIT) then
            return 'cancelled'
        end
        if Slices.active(s) then
            local dir = pressed(UP) and 'up' or pressed(DOWN) and 'down'
            if dir and Slices.move(s, dir) then
                MG.start(session)
                sound('Cursor_Move', st.sounds)
            end
            local turn = pressed(LEFT) and -1 or pressed(RIGHT) and 1
            if turn then
                MG.start(session)
                sound('Tile_select', st.sounds)
                if Slices.turn(s, turn) then
                    sound('Print_Appears', st.sounds)
                    soundOn('Processing', st.sounds)
                end
            end
        end
        local event = Slices.step(s, ms)
        if event == 'shuffle' then
            sound('Pattern_Scramble', st.sounds)
        elseif event == 'match' then
            Util.stopSound(live.sound)
            live.sound = nil
            sound('Print_Match', st.sounds)
        elseif event == 'next' then
            sound('Window_Clear', st.sounds)
        elseif event == 'success' or event == 'timeout' then
            return event
        end
        if not IsPauseMenuActive() then
            drawIsland(s, v)
            local now = s.phase == 'play' and math.floor(ISLAND_SEGMENTS * Slices.scrambler(s)) or segments
            if now ~= segments and s.phase == 'play' then
                islandScramblerSound(now, st.sounds)
            end
            segments = now
        end
        hints(help, hintState, 'island', {
            { session.cancelHint, opts.texts.hintCancel },
            { { 190, 189 }, opts.texts.hintChange },
            { { 187, 188 }, opts.texts.hintMove },
        })
        Util.cancelHelp(session)
    end
    return 'cancelled'
end

-- Shared flow ------------------------------------------------------------------------------------------------------

---@param st table
---@param result string
---@param opts table
---@param session MGSession
local function outro(st, result, opts, session)
    if result == 'cancelled' then
        return
    end
    sound(result == 'success' and 'Hack_Success' or 'Hack_Failed', st.sounds)
    if opts.movies ~= false then
        Screen.movie(result == 'success' and st.success or st.fail, st.movieMs, session, Pc.QUIT)
    end
end

MG.register('fingerprint', {
    minBuild = CASINO.minBuild, -- the island style needs a newer build, checked in play
    cancelHint = Util.ESCAPE,
    play = function(opts, session)
        local island = opts.style == 'island'
        local st = island and ISLAND or CASINO
        if not Util.hasBuild(st.minBuild) then
            return 'unavailable'
        end
        local s = island and Slices.new(opts) or Match.new(opts)
        local textures = {}
        for _, dict in ipairs(st.textures) do
            textures[#textures + 1] = dict
        end
        if island then
            for id = 0, Slices.PRINTS - 1 do
                textures[#textures + 1] = islandDict(id)
            end
        else
            for _, dict in ipairs(Device.TEXTURES) do
                textures[#textures + 1] = dict
            end
            for p = 1, s.prints do
                textures[#textures + 1] = 'MPFClone_Print' .. s.order[p]
            end
        end
        live.textures = textures
        if not Screen.loadTextures(textures) then
            return 'unavailable'
        end
        if Screen.loadBank(st.bank) then
            live.bank = st.bank
        end
        live.scene = st.scene
        Screen.startScene(st.scene)
        local help = opts.hints == true and Util.loadMovie(Util.HELP) or nil -- 'cancel' and false: see session.lua
        local ok, result = pcall(function()
            if opts.movies ~= false then
                local steps = {}
                local played = Screen.movie(st.intro, st.movieMs, session, Pc.QUIT, function(t)
                    if t > 0.1 and not steps[1] then
                        steps[1] = true
                        sound('Startup_Sequence', st.sounds)
                    elseif t > 75.0 and not steps[2] then
                        steps[2] = true
                        sound('Draw_Screen', st.sounds)
                    end
                end)
                if not played then
                    return 'cancelled'
                end
            end
            local r
            if island then
                r = playIsland(s --[[@as PrintSlicesState]], opts, session, help)
            else
                r = playCasino(s --[[@as PrintMatchState]], opts, session, help)
            end
            stopSounds()
            outro(st, r, opts, session)
            return r
        end)
        if help then
            SetScaleformMovieAsNoLongerNeeded(help)
        end
        release()
        if not ok then
            error(result, 0)
        end
        return result
    end,
    cleanup = release,
})
