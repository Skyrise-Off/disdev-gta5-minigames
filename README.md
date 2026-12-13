<div align="center">

# DisDev Minigames

[![Minigames](https://img.shields.io/badge/minigames-5%20%2B%203%20styles-7C3AED?style=for-the-badge)](#minigames)
[![License](https://img.shields.io/badge/license-MIT-7C3AED?style=for-the-badge)](LICENSE)
[![Standalone](https://img.shields.io/badge/framework-standalone-7C3AED?style=for-the-badge)](#quick-start)
[![Discord](https://img.shields.io/badge/Discord-join%20us-5865F2?style=for-the-badge&logo=discord&logoColor=white)](https://discord.gg/DrSNm7w7tP)
[![Patreon](https://img.shields.io/badge/Patreon-support-F96854?style=for-the-badge&logo=patreon&logoColor=white)](https://www.patreon.com/disdevoff)

[![Release](https://img.shields.io/github/v/release/Skyrise-Off/gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/releases/latest)
[![Downloads](https://img.shields.io/github/downloads/Skyrise-Off/gta5-minigames/total?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/releases)
[![Stars](https://img.shields.io/github/stars/Skyrise-Off/gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/stargazers)
[![Forks](https://img.shields.io/github/forks/Skyrise-Off/gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/forks)
[![Last commit](https://img.shields.io/github/last-commit/Skyrise-Off/gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/commits/main)
[![Open issues](https://img.shields.io/github/issues/Skyrise-Off/gta5-minigames?style=flat-square&labelColor=23252f&color=7c3aed)](https://github.com/Skyrise-Off/gta5-minigames/issues)
[![Visitors](https://hits.sh/github.com/Skyrise-Off/gta5-minigames.svg?style=flat-square&label=visitors&labelColor=%2323252f&color=%237c3aed)](https://github.com/Skyrise-Off/gta5-minigames)

**The minigames of GTA V, ready to drop into any FiveM script. One line of Lua, the game's own screens.**

[Quick start](#quick-start) · [Minigames](#minigames) · [API](docs/api.md) · [Planned](docs/planned.md) · [Research](docs/research.md) · [Discord](https://discord.gg/DrSNm7w7tP)

</div>

> [!NOTE]
> Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive. Grand Theft Auto, GTA V, GTA Online and every name quoted belong to their owners. This resource ships **no file of the game**: every screen, texture, sound and animation is loaded by its name from the player's own copy of GTA V.

## What it is

The hacking computer, the drill, the safe dial: the screens you know from the story and GTA Online heists, wrapped in one standalone resource with a simple API.

- **The real thing.** The game's scaleform movies (`HACKING_PC`, `DRILLING`, `VAULT_DRILL`, `VAULT_LASER`) and textures (`hackingNG`, `MPSafeCracking`), with the game's sounds, props, particles and animations.
- **One call.** `local success = exports.disdev_minigames:BruteForce()`: waits and returns, or calls you back.
- **Difficulty in one word.** `'easy'`, `'normal'`, `'hard'`; `normal` uses the game's own values where they are known. Every value can be overridden.
- **Standalone.** No framework, no ox_lib, no NUI. ESX, QBCore, Qbox, vRP or your own: it does not care.
- **0.00 ms at rest.** No thread runs until a minigame is on screen; everything is freed when it ends.
- **Documented from the source.** For each minigame: which missions use it and why, the animations they play, and how the movie is driven, all read from the game's scripts.
- **MIT.** Use it in free and paid scripts.

## Quick start

1. Download the [latest release](https://github.com/Skyrise-Off/gta5-minigames/releases/latest) and put the `disdev_minigames` folder in your `resources`.
2. Add `ensure disdev_minigames` to your `server.cfg`.
3. Call it from any client script:

```lua
local success, result = exports.disdev_minigames:BruteForce({ difficulty = 'normal' })
if success then
    TriggerServerEvent('myheist:hacked') -- the server checks everything again
end
```

> [!IMPORTANT]
> The result is decided on the player's computer. Never give a reward on it alone: your server must check the distance, the item, the time and the cooldown. See [API: security](docs/api.md#security-never-trust-the-result).

Want to try them first? Add `setr disdev_minigames_demo true` to `server.cfg` and type `/minigame drilling` in game.

## Minigames

| Minigame | Export | Where the game uses it | Status |
|---|---|---|---|
| [BruteForce](docs/minigames/bruteforce.md) | `BruteForce` | The Bureau Raid (story), GTA Online heists | Tested in game |
| [HackConnect](docs/minigames/hack-connect.md) | `HackConnect` | The Bureau Raid (story), GTA Online heists | Experimental |
| [Data crack](docs/minigames/data-crack.md) | `DataCrack` | The Bureau Raid (story), Humane Labs preparation | Experimental |
| [Drilling: Fleeca](docs/minigames/drilling.md) | `Drilling` `style = 'fleeca'` | The Fleeca Job | Tested in game |
| [Drilling: vault, laser](docs/minigames/drilling.md) | `Drilling` `style = 'vault'` / `'laser'` | The Diamond Casino Heist (build 2060+) | Experimental |
| [Safe cracking](docs/minigames/safe-crack.md) | `SafeCrack` | Biker work, casino heist, Tuners robberies | Experimental |

**Tested in game**: the same movie calls run in DisDev heist scripts on game build 3889. **Experimental**: driven exactly as the game's scripts drive it, waiting for confirmation in game: [tell us](https://github.com/Skyrise-Off/gta5-minigames/issues/new/choose) if one misbehaves.

**Planned** (sprite-based screens that need their full logic rewritten): fingerprint clone, keypad order, voltage, circuit snake, hotwire, and the two 2024 hacks. What we already know about each is in [docs/planned.md](docs/planned.md), along with the moments GTA V plays as animations only (thermite, keycard, lockpick): there is no lockpicking screen in the game.

## Examples

```lua
-- Callback form, from anywhere
exports.disdev_minigames:Drilling({ style = 'fleeca', difficulty = 'hard' }, function(success, result)
    print('drill:', result) -- success, failed, cancelled...
end)

-- Your own texts and values
local ok = exports.disdev_minigames:BruteForce({
    lives = 3,
    seconds = 40,
    word = 'BLACKBOX',
    texts = { granted = 'ACCÈS AUTORISÉ', denied = 'ACCÈS REFUSÉ' },
})

-- Stop it when the player dies or walks away
exports.disdev_minigames:Cancel()
```

Full reference: [docs/api.md](docs/api.md).

## Repository layout

```text
disdev_minigames/             the resource (drop this folder in your resources)
  client/api.lua              the exports
  client/core/                config (presets, texts), helpers, session, hacking computer
  client/games/               one file per minigame
  shared/rules/               game rules without natives (drill, safe, data crack)
docs/                         API, one page per minigame, planned minigames, research
tests/run.lua                 tests of the rules: lua tests/run.lua
```

## Contributing

Bug reports, in-game confirmations of the experimental minigames and pull requests are welcome: read [CONTRIBUTING.md](CONTRIBUTING.md). Each release is listed in the [changelog](CHANGELOG.md). Everyone follows our [code of conduct](CODE_OF_CONDUCT.md).

## Help

- **Question:** open a ticket on our [Discord](https://discord.gg/DrSNm7w7tP).
- **Bug:** [open an issue](https://github.com/Skyrise-Off/gta5-minigames/issues/new/choose).

If this resource is useful to you, a star helps others find it. You can also support our free work on [Patreon](https://www.patreon.com/disdevoff): it is optional, and the resource stays free for everyone.

## License

[MIT](LICENSE) © 2026 [DisDev](https://discord.gg/DrSNm7w7tP). Keep the licence notice in copies of the code. The game's movies, textures, sounds and animations are not part of this repository and are not covered by the licence: they belong to Rockstar Games and are loaded from each player's own game. See [THIRD-PARTY-NOTICES.md](THIRD-PARTY-NOTICES.md).

<div align="center">
<sub>Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.</sub>
</div>
