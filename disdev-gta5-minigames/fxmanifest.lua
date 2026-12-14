-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'disdev-gta5-minigames'
author 'DisDev'
description 'The minigames of GTA V, ready to use in any FiveM script (standalone)'
version '2.3.0'
repository 'https://github.com/Skyrise-Off/disdev-gta5-minigames'
disdev_kind 'library' -- free MIT library of DisDev: never sold, never escrowed

client_scripts {
    -- pure game rules, no native (also run by tests/run.lua); common.lua first: the others use it
    'shared/rules/common.lua',
    'shared/rules/drill.lua',
    'shared/rules/pulse.lua',
    'shared/rules/safe.lua',
    'shared/rules/print_match.lua',
    'shared/rules/print_slices.lua',
    'shared/rules/keypad.lua',
    'shared/rules/voltage.lua',
    'shared/options.lua', -- shared options of every minigame, no native (also run by tests/run.lua)
    'shared/hint_texts.lua', -- key hint words in every game language, no native (also run by tests/run.lua)
    'client/core/config.lua',
    'client/core/util.lua',
    'client/core/hud.lua', -- HUD and ox_inventory put aside while a minigame is on screen
    'client/core/session.lua',
    'client/core/hacking_pc.lua',
    'client/core/screen.lua', -- sprite drawing on the game's 16:9 layout, movies, audio banks
    'client/core/hacking_device.lua', -- the casino hacking device (fingerprint, keypad)
    'client/games/*.lua',
    'client/api.lua',
    'client/demo.lua',
}
