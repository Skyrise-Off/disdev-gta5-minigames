-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'disdev-gta5-minigames'
author 'DisDev'
description 'The minigames of GTA V, ready to use in any FiveM script (standalone)'
version '2.1.0'
repository 'https://github.com/Skyrise-Off/disdev-gta5-minigames'

client_scripts {
    'shared/rules/*.lua', -- pure game rules, no native (also run by tests/run.lua)
    'shared/options.lua', -- shared options of every minigame, no native (also run by tests/run.lua)
    'client/core/config.lua',
    'client/core/util.lua',
    'client/core/session.lua',
    'client/core/hacking_pc.lua',
    'client/games/*.lua',
    'client/api.lua',
    'client/demo.lua',
}
