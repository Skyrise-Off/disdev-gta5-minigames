# Data crack (hackingNG)

> Status: **implemented, tested in game** (FiveM, game build 3889). Every value comes from the game's script.

The download hack shown over the hacking computer. Eight blocks move up and down, each one faster than the one before; the highlighted block must be locked while it crosses the window in the middle. A miss unlocks the previous block. All eight locked = the data is cracked.

```lua
local success, result = exports['disdev-gta5-minigames']:DataCrack({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `speed` | 0.55 | Speed factor of every block (0.55 = the game) |
| `seconds` | none | Optional time limit (the game has none) |
| `misses` | none | Optional number of misses that fails the hack (the game has none) |
| `hints` | `true` | Key hints bottom right (2.3.0), in the player's game language: Quit (Escape, or Cancel with your `cancelKey`) and Select. `'cancel'` = only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once on the first lock press (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | speed | misses |
|---|:-:|:-:|
| easy | 0.45 | - |
| normal | 0.55 | - |
| hard | 0.7 | 6 |

Controls: left click, Enter or the cursor click to lock, Escape or Backspace to quit.

## Where the game uses it

| Mission | Script | Notes |
|---|---|---|
| **The Bureau Raid** (story, roof approach) | `agency_heist3b` | Downloading the data from the FIB server, after HackConnect and BruteForce |
| The Humane Labs Raid preparation | `fm_mission_controller` | The sound set is `DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS` (« biolab prep ») |
| Other GTA Online content | `fm_content_island_heist`, `gb_casino_heist`, `fm_mission_controller_2020` | Load `hackingNG` |

## Animations

None on the player during the minigame in The Bureau Raid (scripted scene). See [BruteForce](bruteforce.md#animations).

## The game's values (`agency_heist3b`)

| Value | Game |
|---|---|
| Texture dictionary | `hackingNG`: `DHMain` (frame), `DHComp` (block), `DHCompHi` (current block) |
| Frame | `DHMain` at 0.5, 0.5, size 0.731 × 1.306 |
| Blocks | x = 0.35, 0.39, 0.43, 0.47, 0.51, 0.55, 0.59, 0.63; size 0.4 × 0.4 |
| Travel | y from 0.744 (phase 0) to 0.4 (phase 1), cosine ease |
| Speeds | 0.02, 0.025, 0.03, 0.035, 0.04, 0.045, 0.048, 0.05, × 0.55, × 25 × frame time |
| Window | 0.53 ≤ y ≤ 0.6; a locked block sits at y = 0.572 |
| Miss | previous block unlocked, red screen `DRAW_RECT(0.5, 0.5, 4, 4, 255, 0, 0, 100)`, pad shake 100 / 100, presses ignored for 300 ms |
| Background | `HACKING_PC` with `SET_CURSOR_VISIBILITY(false)` |
| Sounds | `Pin_Movement` (loop, variable `PinMovementY`), `Pin_Centred`, `Pin_Good`, `Pin_Bad`, `Hack_Success`, set `DLC_HEIST_BIOLAB_PREP_HACKING_SOUNDS` |

Differences: the game shows the red screen for one frame, we keep it 120 ms so it is visible; the optional time and miss limits are ours.

Game build: any (base game).
