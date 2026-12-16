<div align="center">

# DisDev GTA5 Minigames

[![Minigames](https://img.shields.io/badge/minigames-8%20%2B%205%20styles-7C3AED?style=for-the-badge)](#minigames)
[![License](https://img.shields.io/badge/license-MIT-7C3AED?style=for-the-badge)](LICENSE)
[![Standalone](https://img.shields.io/badge/framework-standalone-7C3AED?style=for-the-badge)](#quick-start)
[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/DrSNm7w7tP)
[![Patreon](https://img.shields.io/badge/Patreon-support-F96854?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/disdevoff)

[![Release](https://img.shields.io/github/v/release/Skyrise-Off/disdev-gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/Skyrise-Off/disdev-gta5-minigames/total?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames/releases)
[![Stars](https://img.shields.io/github/stars/Skyrise-Off/disdev-gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames)
[![Forks](https://img.shields.io/github/forks/Skyrise-Off/disdev-gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames/forks)
[![Last commit](https://img.shields.io/github/last-commit/Skyrise-Off/disdev-gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames/commits/main)
[![Open issues](https://img.shields.io/github/issues/Skyrise-Off/disdev-gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames/issues)
[![Visitors](https://hits.sh/github.com/Skyrise-Off/disdev-gta5-minigames.svg?style=flat-square&label=visitors&labelColor=%2323252f&color=%237c3aed)](https://github.com/Skyrise-Off/disdev-gta5-minigames)

**The minigames of GTA V, ready to drop into any FiveM script. One line of Lua, the game's own screens.**

[Quick start](#quick-start) · [Minigames](#minigames) · [API](docs/api.md) · [Planned](docs/planned.md) · [Research](docs/research.md) · [Discord](https://discord.gg/DrSNm7w7tP)

</div>

> [!NOTE]
> Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive. Grand Theft Auto, GTA V, GTA Online and every name quoted belong to their owners. This resource ships **no file of the game**: every screen, texture, sound and animation is loaded by its name from the player's own copy of GTA V.

## What it is

The hacking computer, the drill, the safe dial: the screens you know from the story and GTA Online heists, wrapped in one standalone resource with a simple API.

- **The real thing.** The game's scaleform movies (`HACKING_PC`, `DRILLING`, `VAULT_DRILL`, `VAULT_LASER`) and textures (`hackingNG`, `MPSafeCracking`, `MPFClone_*`, `MPOrderUnlock`, `MPIsland_Voltage`), with the game's sounds, props, particles and animations.
- **One call.** `local success = exports['disdev-gta5-minigames']:BruteForce()`: waits and returns, or calls you back.
- **Difficulty in one word.** `'easy'`, `'normal'`, `'hard'`; `normal` uses the game's own values where they are known. Every value can be overridden.
- **Standalone.** No framework, no ox_lib, no NUI. ESX, QBCore, Qbox, vRP or your own: it does not care.
- **0.00 ms at rest.** No thread runs until a minigame is on screen; everything is freed when it ends.
- **Documented from the source.** For each minigame: which missions use it and why, the animations they play, and how the movie is driven, all read from the game's scripts.
- **MIT.** Use it in free and paid scripts.

## Quick start

1. Download the [latest release](https://github.com/Skyrise-Off/disdev-gta5-minigames/releases/latest) and put the `disdev-gta5-minigames` folder in your `resources`.
2. Add `ensure disdev-gta5-minigames` to your `server.cfg`.
3. Call it from any client script:

```lua
local success, result = exports['disdev-gta5-minigames']:BruteForce({ difficulty = 'normal' })
if success then
    TriggerServerEvent('myheist:hacked') -- the server checks everything again
end
```

> [!IMPORTANT]
> The result is decided on the player's computer. Never give a reward on it alone: your server must check the distance, the item, the time and the cooldown. See [API: security](docs/api.md#security-never-trust-the-result).

Want to try them first? Add `setr disdev_gta5_minigames_demo true` to `server.cfg` and type `/minigame drilling` in game.

## Minigames

| Minigame | Export | Where the game uses it | Status |
|---|---|---|---|
| [BruteForce](docs/minigames/bruteforce.md) | `BruteForce` | The Bureau Raid (story), GTA Online heists | Tested in game |
| [HackConnect](docs/minigames/hack-connect.md) | `HackConnect` | The Bureau Raid (story), GTA Online heists | Tested in game |
| [Data crack](docs/minigames/data-crack.md) | `DataCrack` | The Bureau Raid (story), Humane Labs preparation | Tested in game |
| [Drilling: Fleeca](docs/minigames/drilling.md) | `Drilling` `style = 'fleeca'` | The Fleeca Job | Tested in game |
| [Drilling: vault, laser](docs/minigames/drilling.md) | `Drilling` `style = 'vault'` / `'laser'` | The Diamond Casino Heist (build 2060+) | Tested in game |
| [Safe cracking](docs/minigames/safe-crack.md) | `SafeCrack` | Biker work, casino heist, Tuners robberies | Tested in game |
| [Fingerprint: casino](docs/minigames/fingerprint.md) | `Fingerprint` | The Diamond Casino Heist (build 2060+) | Tested in game |
| [Fingerprint: island](docs/minigames/fingerprint.md) | `Fingerprint` `style = 'island'` | The Cayo Perico Heist (build 2189+) | Tested in game |
| [Keypad](docs/minigames/keypad.md) | `Keypad` | The Diamond Casino Heist (build 2060+) | Tested in game |
| [Voltage](docs/minigames/voltage.md) | `Voltage` | The Cayo Perico Heist (build 2189+) | Tested in game |

**Tested in game**: played on FiveM with game build 3889. [Tell us](https://github.com/Skyrise-Off/disdev-gta5-minigames/issues/new/choose) if one misbehaves on another build.

**Planned** (sprite-based screens that need their full logic rewritten): circuit snake, hotwire, and the two 2024 hacks. What we already know about each is in [docs/planned.md](docs/planned.md), along with the moments GTA V plays as animations only (thermite, keycard, lockpick): there is no lockpicking screen in the game.

## Examples

```lua
-- Callback form, from anywhere
exports['disdev-gta5-minigames']:Drilling({ style = 'fleeca', difficulty = 'hard' }, function(success, result)
    print('drill:', result) -- success, failed, cancelled...
end)

-- Your own texts and values
local ok = exports['disdev-gta5-minigames']:BruteForce({
    lives = 3,
    seconds = 40,
    word = 'BLACKBOX',
    texts = { granted = 'ACCÈS AUTORISÉ', denied = 'ACCÈS REFUSÉ' },
})

-- Only the cancel key hint, X also cancels, and know whether the player started
local drilled, result, started = exports['disdev-gta5-minigames']:Drilling({
    hints = 'cancel', -- or false: no key hint at all
    cancelKey = 73, -- X
    onStart = function() TriggerServerEvent('myheist:drillStarted') end,
})

-- Stop it when the player dies or walks away
exports['disdev-gta5-minigames']:Cancel()
```

While a minigame is on screen, the HUD and radar are hidden (`esx_hud` too) and `ox_inventory` is locked: no inventory, no hotbar on Tab, no hotkeys. Both come back at the end. The drill keeps the HUD, because it is played in the world. Change this per call with `hideHud = true / false` and `lockInventory = false`.

Full reference: [docs/api.md](docs/api.md).

## Repository layout

```text
disdev-gta5-minigames/        the resource (drop this folder in your resources)
  client/api.lua              the exports
  client/core/                config (presets, texts), helpers, session, hacking computer
  client/games/               one file per minigame
  shared/rules/               game rules without natives (drill, safe, data crack)
  shared/options.lua          options shared by every minigame (hints, cancelKey, onStart, hideHud, lockInventory)
  shared/hint_texts.lua       key hint words in the 13 languages of GTA V (the player's game language)
docs/                         API, one page per minigame, planned minigames, research
tests/run.lua                 tests of the rules: lua tests/run.lua
```

## Contributing

Bug reports, pull requests are welcome: read [CONTRIBUTING.md](CONTRIBUTING.md). Each release is listed in the [changelog](CHANGELOG.md). Everyone follows our [code of conduct](CODE_OF_CONDUCT.md).

## Help

- **Question:** open a ticket on our [Discord](https://discord.gg/DrSNm7w7tP).
- **Bug:** [open an issue](https://github.com/Skyrise-Off/disdev-gta5-minigames/issues/new/choose).

If this resource is useful to you, a star helps others find it. You can also support our free work on [Patreon](https://www.patreon.com/disdevoff): it is optional, and the resource stays free for everyone.

## More from DisDev

Free and open source projects from the same team:

- [DisDev IPL](https://github.com/Skyrise-Off/disdev-ipl): every GTA V and GTA Online interior and map state in one free FiveM resource (MIT).
- [DisDev GTA Docs](https://github.com/Skyrise-Off/disdev-gta-docs): documentation for FiveM developers: GTA V game data and FiveM essentials, in 14 languages (CC0).
- [DisDev Item Images](https://github.com/Skyrise-Off/disdev-item-images): free item icons for FiveM inventories (CC0).
- [DisDev ox_target](https://github.com/Skyrise-Off/disdev-ox-target): proximity prompts for ox_target: walk up and press E (MIT).

## License

[MIT](LICENSE) © 2026 [DisDev](https://discord.gg/DrSNm7w7tP). Keep the licence notice in copies of the code. The game's movies, textures, sounds and animations are not part of this repository and are not covered by the licence: they belong to Rockstar Games and are loaded from each player's own game. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

<div align="center">
<sub>Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.</sub>
</div>
