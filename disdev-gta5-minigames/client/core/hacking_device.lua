-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- The hacking device of The Diamond Casino Heist (« mphackinggame » textures): its animated background windows, its
-- countdown, lives, scrambler bar, loading window and « correct / incorrect » banners, shared by the fingerprint
-- clone and the keypad hack. Positions, sizes and timings are the game's (docs/minigames/fingerprint.md).

MG = MG or {}
local Screen = MG.Screen
local Device = {}
MG.HackingDevice = Device

Device.TEXTURES = {
    'MPHackingGame',
    'MPHackingGameBG',
    'MPHackingGameWin',
    'MPHackingGameWin1',
    'MPHackingGameWin2',
    'MPHackingGameWin2_1',
    'MPHackingGameWin2_2',
    'MPHackingGameWin2_3',
    'MPHackingGameWin3',
    'mphackinggameoverlay',
    'mphackinggameoverlay1',
}
Device.WHITE = { 255, 255, 255, 250 }
Device.SCRAMBLER_SEGMENTS = 31

---The animated windows behind the minigame.
---@param clock MGClock
function Device.background(clock)
    Screen.sprite('mphackinggamebg', 'bg', 0.5, 0.5, 1920, 1080, 255, 255, 255, 255)
    local n = Screen.frame(clock, 'tech1', 10, 'mid')
    Screen.sprite(
        n > 4 and 'mphackinggamewin1' or 'mphackinggamewin',
        'tech_1_' .. n,
        1.0,
        0.358,
        780,
        512,
        255,
        255,
        255,
        255
    )
    n = Screen.frame(clock, 'tech2', 11, 'mid')
    local dict = n > 8 and 'mphackinggamewin2_3'
        or n > 5 and 'mphackinggamewin2_2'
        or n > 2 and 'mphackinggamewin2_1'
        or 'mphackinggamewin2'
    Screen.sprite(dict, 'tech_2_' .. n, 0.993, 0.642, 840, 580, 255, 255, 255, 255)
    Screen.sprite('mphackinggamewin', 'tech_3_0', 0.073, 0.489, 980, 780, 255, 255, 255, 255)
    n = Screen.frame(clock, 'tech4', 2, 'mid')
    Screen.sprite('mphackinggamewin3', 'tech_4_' .. n, 0.044, 0.672, 980, 580, 255, 255, 255, 255)
    Screen.sprite('mphackinggame', 'Black_BG', 0.5, 0.5, 1920, 1080, 5, 5, 5, 100)
end

---The decoration drawn over the minigame's frame (the « techaration » pictures of its own dictionary).
---@param clock MGClock
---@param decor string 'MPFClone_Decor' or 'MPOrderUnlock_Decor' (its second half is decor .. '1')
function Device.decor(clock, decor)
    local n = Screen.frame(clock, decor, 4, 'slow')
    Screen.sprite(n > 1 and decor .. '1' or decor, 'techaration_' .. n, 0.5, 0.5, 1264, 940, 255, 255, 255, 250)
end

---The scan lines over everything.
function Device.overlay()
    Screen.sprite('mphackinggameoverlay', 'grid_rgb_pixels', 0.5, 0.5, 1920, 1080, 255, 255, 255, 255)
    Screen.sprite('mphackinggameoverlay1', 'ScreenGrid', 0.5, 0.5, 1920, 1080, 255, 255, 255, 255)
end

---@param ms integer
---@param x number
---@param y number
function Device.countdown(ms, x, y)
    Screen.countdown('mphackinggame', 'Numbers_', 'Numbers_Colon', ms, x, y, 40, 60, 0.031, Device.WHITE)
end

---@param lives integer
---@param x number
---@param y number
---@param vertical boolean
function Device.lives(lives, x, y, vertical)
    for i = 1, lives do
        local lx, ly = x, y
        if vertical then
            ly = y + 0.055 * i
        else
            lx = x + 0.055 * i
        end
        Screen.sprite('mphackinggame', 'Life', lx, ly, 64, 64, 255, 255, 255, 125)
    end
end

---The scrambler bar: 31 segments that empty until the next scramble.
---@param full number 0-1
---@param x number
---@param y number
---@return integer segments drawn
function Device.scrambler(full, x, y)
    Screen.sprite('mphackinggame', 'Scrambler_BG', x, y, 400, 64, 255, 255, 255, 125)
    local segments = math.floor(Device.SCRAMBLER_SEGMENTS * full)
    for i = 1, segments do
        Screen.sprite(
            'mphackinggame',
            'Scrambler_Fill_Segment',
            x - 0.178 + 0.0115 * i,
            y + 0.005,
            12,
            80,
            255,
            255,
            255,
            250
        )
    end
    return segments
end

---The « processing » window and its loading bar (35 segments in 2 s).
---@param progress number 0-1
function Device.loading(progress)
    Screen.sprite('mphackinggame', 'Loading_Window', 0.5, 0.5, 480, 128, 255, 255, 255, 250)
    for i = 1, math.floor(35 * math.min(1.0, progress)) do
        Screen.sprite('mphackinggame', 'Loading_Bar_Segment', 0.32 + 0.01 * i, 0.516, 12, 40, 255, 255, 255, 250)
    end
end

---The blinking « correct » or « incorrect » banner.
---@param clock MGClock
---@param correct boolean
function Device.banner(clock, correct)
    local n = Screen.frame(clock, 'banner', 2, 'slow')
    Screen.sprite(
        'mphackinggame',
        (correct and 'Correct_' or 'Incorrect_') .. n,
        0.5,
        0.5,
        600,
        140,
        255,
        255,
        255,
        250
    )
end

---The sound of the scrambler segments emptying (pitch rises as it empties).
---@param sounds string sound set
---@param segments integer
function Device.scramblerSound(sounds, segments)
    local share = segments / Device.SCRAMBLER_SEGMENTS * 100
    local name = share > 50 and 'Scramble_Countdown_Low'
        or share < 17 and 'Scramble_Countdown_High'
        or 'Scramble_Countdown_Med'
    PlaySoundFrontend(-1, name, sounds, true)
end
