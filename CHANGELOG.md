# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/):
a new minigame or option makes a minor release (1.1.0…), a fix a patch release (1.0.1…), a change that breaks a call a major release.

## [Unreleased]

## [2.3.0] - 2026-12-16

### Added

- `hideHud` option on every minigame. When it is on, the game's HUD, the radar and `esx_hud` (if it runs) are hidden while the minigame is on screen. Default: hidden on screen minigames, kept on Drilling, which is played in the world. `false` keeps the HUD on any minigame; `true` hides it on the drill.
- `lockInventory` option on every minigame, on by default. While the minigame is on screen, `ox_inventory` can't be opened and its hotbar (Tab) and hotkeys 1-5 are off. They are given back as they were. The lock uses local state bag values (`invBusy`, `invHotkeys`), which work with `sv_stateBagStrictMode`. `false` leaves the inventory alone.
- Key hints on BruteForce, HackConnect and DataCrack (`hints = true`, the default). They show Quit (Escape) and Select, and Move on the HackConnect grid: the keys the game explains in its help text while the hacking computer is on screen. Pass `hints = false` to hide them, as before.
- Default text `hintExit` ('Quit').
- Key hints in the player's game language, on every minigame: the 13 languages of GTA V (`GET_CURRENT_LANGUAGE`), in `shared/hint_texts.lua`. Select and Quit are the game's own words (text labels `HUD_INPUT2` and `IB_QUIT`), the others come from our table for each language, English when the language is unknown. A `hint*` text set in `MG.Config.texts` or in the `texts` option still replaces the word in every language.
- Tests of the key hint words (`lua tests/run.lua`): every language has every word.
- The `/minigame` test command shows its result with ox_lib's notification when ox_lib is started, instead of the game's feed (without ox_lib: the F8 console line only; ox_lib stays optional).

### Changed

- The key hint words left `MG.Config.texts` for `shared/hint_texts.lua` (one table per game language). Setting one in `MG.Config.texts` still works.
- Every key hint is drawn by `Util.drawHints` (renamed from `Util.cancelHelp`, internal). A minigame can give its own hints with `hintSlots`.
- `MG.Config.hideHud` is now the default of the `hideHud` option.

## [2.2.0] - 2026-12-13

### Added

- `Fingerprint` export: the fingerprint clone of The Diamond Casino Heist (default, build 2060+) and, with `style = 'island'`, the fingerprint scanner of The Cayo Perico Heist (build 2189+). Options `prints`, `lives`, `seconds`, `scramble`, `resetChance`, `movies`.
- `Keypad` export: the door keypad hack of The Diamond Casino Heist (build 2060+). Options `stages`, `lives`, `seconds`, `scramble`, `resetChance`, `movies`.
- `Voltage` export: the voltage hack of The Cayo Perico Heist (build 2189+). Options `seconds`, `lives` (optional), `movies`.
- The three are drawn with the game's own textures, sounds and movies, loaded by name; their rules are rewritten from the game's scripts (build 3889). Not tested in game yet: [tell us](https://github.com/Skyrise-Off/disdev-gta5-minigames/issues/new/choose) if one misbehaves.
- A style can have its own difficulty presets (`MG.Config.presets.fingerprint_island`).
- Tests of the new rules (`lua tests/run.lua`).

### Fixed

- 2.0.0 notes named the demo convar `disdev_minigames_demo`; the real name is `disdev_gta5_minigames_demo` (corrected below).

## [2.1.0] - 2026-12-13

### Added

- `hints` option on every minigame: `true` (default, unchanged) shows the minigame's own key hints, `'cancel'` shows only the cancel key hint bottom right, `false` shows no key hint at all (Drilling's Cancel / Speed / Push included).
- `cancelKey` option on every minigame: a control index, or a list of them, that also cancels (for example `73`, X). The minigame's own quit keys keep working; by default nothing changes.
- `onStart` option on every minigame: a function called once on the player's first input that plays (opening the program, first lock press, first spin or push, first turn of the dial).
- Third return value `started` (also the third argument of the callback): `true` when the player started playing, `false` when the minigame was closed before. The first two values are unchanged.
- Tests of the shared options (`lua tests/run.lua`).

## [2.0.0] - 2026-12-13

### Changed

- Renamed repository and resource to `disdev-gta5-minigames`; exports and demo convar renamed. **Breaking:** the resource folder is now `disdev-gta5-minigames` (`ensure disdev-gta5-minigames`), calls become `exports['disdev-gta5-minigames']:BruteForce(...)` instead of `exports.disdev_minigames:BruteForce(...)`, and the test command is turned on with `setr disdev_gta5_minigames_demo true`.
- Display name: DisDev GTA5 Minigames.

## [1.0.0] - 2026-12-13

### Added

- Standalone resource `disdev_minigames`: exports `BruteForce`, `HackConnect`, `DataCrack`, `Drilling`, `SafeCrack`, `Play`, `Cancel`, `IsBusy`, `List`; wait-and-return or callback; results `success`, `failed`, `timeout`, `cancelled`, `unavailable`, `busy`, `error`.
- BruteForce and HackConnect on the game's hacking computer (`HACKING_PC`).
- Data crack (`hackingNG`) with the values of The Bureau Raid.
- Drilling in three styles: Fleeca (`DRILLING`), casino vault (`VAULT_DRILL`) and laser (`VAULT_LASER`), with the drill prop, animations, sparks and sounds.
- Safe cracking on the game's dial (`MPSafeCracking`) with its rules, sounds and animations.
- Difficulty presets `easy`, `normal`, `hard`; every value and text can be overridden per call.
- `/minigame` test command, off by default (`setr disdev_gta5_minigames_demo true`).
- Documentation: API, one page per minigame (missions, animations, how the movie is driven), planned minigames, research and sources.
- Tests of the game rules (`lua tests/run.lua`).
- Every minigame tested in game on FiveM, game build 3889.

[Unreleased]: https://github.com/Skyrise-Off/disdev-gta5-minigames/compare/v2.3.0...HEAD
[2.3.0]: https://github.com/Skyrise-Off/disdev-gta5-minigames/compare/v2.2.0...v2.3.0
[2.2.0]: https://github.com/Skyrise-Off/disdev-gta5-minigames/compare/v2.1.0...v2.2.0
[2.1.0]: https://github.com/Skyrise-Off/disdev-gta5-minigames/compare/v2.0.0...v2.1.0
[2.0.0]: https://github.com/Skyrise-Off/disdev-gta5-minigames/compare/v1.0.0...v2.0.0
[1.0.0]: https://github.com/Skyrise-Off/disdev-gta5-minigames/releases/tag/v1.0.0
