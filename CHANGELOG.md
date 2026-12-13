# Changelog

All notable changes to this project are listed here.
The format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and the project uses [Semantic Versioning](https://semver.org/):
a new minigame or option makes a minor release (1.1.0…), a fix a patch release (1.0.1…), a change that breaks a call a major release.

## [Unreleased]

## [1.0.0] - 2026-12-13

### Added

- Standalone resource `disdev_minigames`: exports `BruteForce`, `HackConnect`, `DataCrack`, `Drilling`, `SafeCrack`, `Play`, `Cancel`, `IsBusy`, `List`; wait-and-return or callback; results `success`, `failed`, `timeout`, `cancelled`, `unavailable`, `busy`, `error`.
- BruteForce and HackConnect on the game's hacking computer (`HACKING_PC`).
- Data crack (`hackingNG`) with the values of The Bureau Raid.
- Drilling in three styles: Fleeca (`DRILLING`), casino vault (`VAULT_DRILL`) and laser (`VAULT_LASER`), with the drill prop, animations, sparks and sounds.
- Safe cracking on the game's dial (`MPSafeCracking`) with its rules, sounds and animations.
- Difficulty presets `easy`, `normal`, `hard`; every value and text can be overridden per call.
- `/minigame` test command, off by default (`setr disdev_minigames_demo true`).
- Documentation: API, one page per minigame (missions, animations, how the movie is driven), planned minigames, research and sources.
- Tests of the game rules (`lua tests/run.lua`).
- Every minigame tested in game on FiveM, game build 3889.

[Unreleased]: https://github.com/Skyrise-Off/gta5-minigames/compare/v1.0.0...HEAD
[1.0.0]: https://github.com/Skyrise-Off/gta5-minigames/releases/tag/v1.0.0
