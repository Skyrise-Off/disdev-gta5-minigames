-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Difficulty presets and default texts. A call picks a preset with `difficulty` ('easy', 'normal', 'hard') and can
-- override any single value: exports['disdev-gta5-minigames']:BruteForce({ difficulty = 'hard', lives = 4 }).
-- `normal` is the game's own value wherever the game's value is known (see each docs/minigames/*.md).

MG = MG or {}

MG.Config = {
    defaultDifficulty = 'normal',
    loadTimeoutMs = 5000, -- a movie, texture or animation that does not load in time = result 'unavailable'
    outcomeMs = 2000, -- the « access granted / denied » screen stays this long
    hideHud = true, -- hide the HUD and radar while a minigame is on screen

    presets = {
        -- HACKING_PC « BruteForce »: The Bureau Raid uses 5 lives, a 60 s countdown and a column speed of 50 to 77
        bruteforce = {
            easy = { lives = 7, seconds = 90, speed = 40 },
            normal = { lives = 5, seconds = 60, speed = 50 },
            hard = { lives = 3, seconds = 45, speed = 77 },
        },
        -- HACKING_PC « HackConnect »: same lives, countdown and speed as the BruteForce of The Bureau Raid
        hackconnect = {
            easy = { lives = 7, seconds = 90, speed = 40 },
            normal = { lives = 5, seconds = 60, speed = 50 },
            hard = { lives = 3, seconds = 45, speed = 77 },
        },
        -- hackingNG data crack: the game uses speed 0.55, no time limit, no miss limit
        datacrack = {
            easy = { speed = 0.45 },
            normal = { speed = 0.55 },
            hard = { speed = 0.7, misses = 6 },
        },
        -- DRILLING / VAULT_DRILL / VAULT_LASER: DisDev rules (the game's tuning is not public)
        drilling = {
            easy = { seconds = 15, jams = 3, pins = 3 },
            normal = { seconds = 25, jams = 2, pins = 3 },
            hard = { seconds = 35, jams = 0, pins = 4 },
        },
        -- MPSafeCracking dial: 3 numbers as in the game; tolerance and hold time are DisDev values
        safecrack = {
            easy = { locks = 3, tolerance = 7.2, holdMs = 300 },
            normal = { locks = 3, tolerance = 3.6, holdMs = 500 },
            hard = { locks = 3, tolerance = 1.8, holdMs = 700, seconds = 60 },
        },
    },

    -- Words for the BruteForce: 8 letters, one per column of the movie
    words = {
        'FIREWALL',
        'DATABASE',
        'PASSWORD',
        'KEYBOARD',
        'SECURITY',
        'PROTOCOL',
        'OVERRIDE',
        'TERMINAL',
        'BACKDOOR',
        'HARDWARE',
        'SOFTWARE',
        'DOWNLOAD',
        'SKELETON',
        'PRIORITY',
        'GATEWAYS',
        'NETWORKS',
    },

    -- Every text shown on screen. Override per call with `texts = { granted = '...' }`.
    texts = {
        labelDisk = 'Local Disk (C:)',
        labelNetwork = 'Network',
        labelDevice = 'External Device (D:)',
        labelConnect = 'HackConnect.exe',
        labelCrack = 'BruteForce.exe',
        programComputer = 'My Computer',
        programPowerOff = 'Power Off',
        granted = 'ACCESS GRANTED',
        denied = 'ACCESS DENIED',
        ipFound = 'CONNECTED',
        ipLost = 'CONNECTION LOST',
        locks = 'Locks: %d / %d',
        hintCancel = 'Cancel',
        hintSpeed = 'Speed',
        hintPush = 'Push',
        hintTurn = 'Turn the dial',
    },
}
