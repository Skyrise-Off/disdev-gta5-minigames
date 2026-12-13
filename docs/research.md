# Research: method, sources and existing projects

Checked on 13/12/2026. Facts only: names of movies, methods, textures, sounds, animations, values and timings. No code of the game is copied, and no file of the game is shipped.

## Method

1. **The game's scripts.** The public decompiled scripts ([calamity-inc/GTA-V-Decompiled-Scripts](https://github.com/calamity-inc/GTA-V-Decompiled-Scripts), branch `senpai`) were searched for every minigame asset: `HACKING_PC`, `DRILLING`, `VAULT_DRILL`, `VAULT_LASER`, `hackingNG`, `MPSafeCracking`, `MPFClone_Common`, `mporderunlock`, `MPCircuitHack`, `MPHotwire`, the sound sets and the animation dictionaries. Scripts read: the story heists (`agency_heist3a/3b`, `jewelry_heist`, `docks_heista/b`, `rural_bank_heist`, `finale_heist2a/2b` and their setups and preps), `fm_mission_controller`, `fm_mission_controller_2020`, `fm_content_island_heist`, `gb_casino_heist`, `fm_content_tuner_robbery`, `gb_biker_safecracker`, `am_mp_hotwire`, `circuitblockhack`, `word_hack`. For the fingerprint clone, the Cayo Perico scanner, the keypad and the voltage hack (2.2.0), their full drawing and rules were read at build 3889 (`fm_mission_controller`, `fm_content_island_heist`) and rewritten in our own code.
2. **Game data dumps.** Animation dictionaries and clips, sound names and audio banks were checked in the [GTA V data dumps](https://github.com/DurtyFree/gta-v-data-dumps) (build 3717).
3. **Natives.** Every native used was checked in the FiveM native reference.
4. **Existing FiveM projects.** Read to learn what works in FiveM and to avoid duplicating; their licences decide what may be reused.

## Which game content uses which minigame

| Minigame | Story mode | GTA Online |
|---|---|---|
| HACKING_PC (HackConnect, BruteForce) | The Bureau Raid, roof approach (`agency_heist3b`) | heists (`fm_mission_controller*`), casino preps (`gb_casino_heist`), Cayo Perico (`fm_content_island_heist`) |
| Data crack (`hackingNG`) | The Bureau Raid (`agency_heist3b`) | Humane Labs preparation (sound set `..._BIOLAB_PREP_...`), other heists |
| DRILLING | none | The Fleeca Job and 2015 heist content |
| VAULT_DRILL / VAULT_LASER | none | The Diamond Casino Heist finale |
| Dial safe (`MPSafeCracking`) | none | biker work `gb_biker_safecracker`, casino heist, Tuners robberies |
| Fingerprint, keypad | none | The Diamond Casino Heist (also Cayo Perico for the fingerprint) |
| Voltage | none | The Cayo Perico Heist |
| Circuit snake | none | heists (`fm_mission_controller`) |

Of the story heists only The Bureau Raid has a minigame: `jewelry_heist`, `docks_heist*`, `rural_bank_heist` and `finale_heist2*` load none of these assets (the game data has a `missheist_jewel@hacking` animation dictionary, but no minigame screen is loaded by the jewel store scripts).

## Existing projects

| Project | What it does | Licence | Use here |
|---|---|---|---|
| [VHall1/pd-safe](https://github.com/VHall1/pd-safe) | Dial safe with the game's `MPSafeCracking` textures and `SAFE_CRACK_SOUNDSET` | MIT | Read: confirms the textures and sounds load in FiveM. No code reused |
| [rosenqvist/Hacking_PC](https://github.com/rosenqvist/Hacking_PC) ([forum](https://forum.cfx.re/t/release-hacking-pc-scaleform/831421)) | BruteForce on `HACKING_PC` | none | Read only |
| [utkuali/datacrack](https://github.com/utkuali/datacrack) | Data crack on `hackingNG` | GPL-3.0 | Read only (incompatible with MIT reuse) |
| [utkuali/Finger-Print-Hacking-Game](https://github.com/utkuali/Finger-Print-Hacking-Game) | Casino fingerprint | « Utk Open License », non-commercial; ships recordings of the game | Read only |
| [meta-hub/fivem-drilling](https://github.com/meta-hub/fivem-drilling) | `DRILLING` | GPL-3.0 | Read only |
| [ultrahacx/ultra-voltlab](https://github.com/ultrahacx/ultra-voltlab), [ultra-keypackhack](https://github.com/ultrahacx/ultra-keypackhack) | Voltage, keypad | no resale; ship the game's `.ytd` and audio files | Not used: redistributing game files is not allowed |
| [CritteRo/fivem-scaleform-lib](https://github.com/CritteRo/fivem-scaleform-lib) | Generic scaleform helpers | none | Read only |
| NUI minigame packs ([bl_ui](https://github.com/Byte-Labs-Studio/bl_ui), [glow_minigames](https://github.com/christikat/glow_minigames)…) | Custom web minigames | MIT | Not the game's minigames: out of scope |
| [Scaleform list](https://vespura.com/fivem/scaleform/), [list of projects](https://gist.github.com/alberttheprince/be6ab0ba4e3b1ba2c01d1af677a4e9af) | References | - | Method names cross-checked |

No existing project offers the game's minigames together, with one API, standalone and under a permissive licence. That is the gap this repository fills.

## Code reused

- DisDev's own code: the BruteForce and Fleeca drill modules come from DisDev heist scripts (written by DisDev, validated in game on build 3889), relicensed here under MIT.
- No third-party code.
