# Fingerprint (casino clone, Cayo Perico scanner)

> Status: **implemented, not tested in game yet**. Every value comes from the game's scripts (build 3889); the code is ours.

The two fingerprint hacks of GTA Online, drawn sprite by sprite with the game's own textures, sounds and movies.

- **`style = 'casino'`** (default): the fingerprint clone of The Diamond Casino Heist. Each print is cut into 8 tiles shown in a 2 × 4 grid; 4 of them belong to the print on the right. Select 4 tiles, then check. A right check moves to the next print; a wrong one costs a life. A scrambler shuffles the grid at regular intervals and may clear the selection.
- **`style = 'island'`**: the fingerprint scanner of The Cayo Perico Heist. The print is cut into 8 horizontal slices; change the slice shown on each row until the whole print is right. The check starts by itself. A scrambler redraws the slices at regular intervals. There are no lives.

```lua
local success, result = exports['disdev-gta5-minigames']:Fingerprint({ difficulty = 'normal' })
local success, result = exports['disdev-gta5-minigames']:Fingerprint({ style = 'island' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `style` | `'casino'` | `'casino'` (build 2060+) or `'island'` (build 2189+) |
| `prints` | 3 | Prints to find, 1-4 |
| `lives` | 6 | Casino only: wrong checks allowed, 1-10 |
| `seconds` | 240 (casino), 300 (island) | Countdown |
| `scramble` | 110 (casino), 90 (island) | Seconds between two scrambles |
| `resetChance` | 5 | Casino only: chance (%) that a scramble also clears the selection |
| `movies` | `true` | Play the game's intro and result movies; `false` skips them |
| `hints` | `true` | The game's key hints bottom right; `'cancel'` shows only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once on the first move or selection (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | prints | seconds | scramble | lives | resetChance |
|---|:-:|:-:|:-:|:-:|:-:|
| casino easy | 2 | 300 | 110 | 6 | 0 |
| casino normal | 3 | 240 | 110 | 6 | 5 |
| casino hard | 4 | 120 | 40 | 3 | 40 |
| island easy | 2 | 300 | 120 | - | - |
| island normal | 3 | 300 | 90 | - | - |
| island hard | 4 | 180 | 60 | - | - |

The island presets live in `MG.Config.presets.fingerprint_island` (a style can have its own presets: `presets[name .. '_' .. style]`).

Controls, casino: arrows or W / S to move, Enter or left click to select a tile, Tab (pad Y) to check. Island: up / down to pick a row, left / right to change its slice. Escape or Backspace quits.

## Where the game uses it

| Content | Script | Notes |
|---|---|---|
| **The Diamond Casino Heist** (security doors) | `fm_mission_controller` | Fingerprint clone on the hacking device; the mission sets 1-4 prints |
| **The Cayo Perico Heist** (compound) | `fm_content_island_heist` | Scanner on the « retro » device |

## The game's values: casino clone

| Value | Game |
|---|---|
| Textures | `MPFClone_Common`, `MPFClone_Grid` (+1, 2), `MPFClone_GridDetails`, `MPFClone_Decor` (+1), `mpfclone_print0` to `3`, plus the hacking device set `MPHackingGame*`, `mphackinggameoverlay` (+1) |
| Sounds | set `DLC_H3_Cas_Finger_Minigame_Sounds`, bank `DLC_HEIST3/Fingerprint_Match`, scene `DLC_H3_Fingerprint_Hack_Scene`, loop `Background_Hum` |
| Movies | `Intro_FC`, `Success_FC`, `Fail_FC` (4 s at most) |
| Layout | 1920 × 1080 kept at 16:9 in the middle of the screen; tiles at x 0.105 / 0.239, y 0.306 / 0.439 / 0.572 / 0.706, 128 px; target print at 0.674, 0.379, 400 × 512 |
| Right tiles | print 0: tiles 0, 3, 5, 6; prints 1-3: tiles 0-3 (then the grid positions are shuffled) |
| Cursor | left / right in the row, up / down by rows, wrapping |
| Check | loading bar 2 s (35 segments), result until 4 s |
| Scramble | the grid scrambles 4 s; the cursor goes back to the first tile |
| Tuning table | 300 s / 30 s / 6 lives / 0 %; 120 / 40 / 3 / 40; 180 / 70 / 4 / 25; 180 / 60 / 5 / 20; **240 / 110 / 6 / 5** (default); 240 / 100 / 6 / 5 |
| Animation clock | pictures step every 365, 311, 155, 67 or 33 ms |

## The game's values: island scanner

| Value | Game |
|---|---|
| Textures | `MPFClone_Retro`, `MPFClone_Retro_BACKGROUND`, `_LOADING`, `_CORRECT`, `_NUMBERS`, `_SCRAMBLER`, `MPFClone_Retro_PrintFull1` to `8` |
| Sounds | set `DLC_H4_Fingerprint_Hack_Minigame_Sounds`, bank `DLC_HEI4/DLC_HEI4_FH_MG`, scene `DLC_H4_Fingerprint_Hack_Scene` |
| Movies | `FingerPrint_Intro`, `FingerPrint_Success`, `FingerPrint_Fail` (8 s at most) |
| Colour | green 41, 194, 82; the selected row in white |
| Rows | x 0.182, y 0.358 + 0.07037 × row, 468 × 72 |
| Timing | 300 s, a scramble every 90 s; the countdown pauses during a check |
| Help start | prints 1-3 start with their bottom rows already right (rows 5-8, 6-8, 7-8) |

Differences: the game holds Delete or B 1.5 s to quit, we use Escape / Backspace like every minigame of this resource.

Game build: 2060 (casino), 2189 (island). An older build returns `unavailable`.
