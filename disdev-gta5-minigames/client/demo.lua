-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Test command, OFF by default. Turn it on in server.cfg with:  setr disdev_gta5_minigames_demo true
--   /minigame <name> [easy|normal|hard] [style]     e.g. /minigame drilling hard laser, /minigame fingerprint normal island
-- Nothing is registered when the convar is off.

if GetConvar('disdev_gta5_minigames_demo', 'false') ~= 'true' then
    return
end

RegisterCommand('minigame', function(_, args)
    local name = args[1] or 'bruteforce'
    local success, result, started = MG.play(name, { difficulty = args[2], style = args[3] })
    local outcome = success and 'success' or 'fail'
    print(('[disdev-gta5-minigames] %s: %s (%s, started: %s)'):format(name, outcome, result, started))
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(('%s: %s'):format(name, result))
    EndTextCommandThefeedPostTicker(false, false)
end, false)
