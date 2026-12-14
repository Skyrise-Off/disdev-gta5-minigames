# BruteForce (hacking computer)

> Status: **implemented, tested in game** (the same movie calls ship in two DisDev heist scripts on game build 3889).

The password cracker of the game's hacking computer. The player double-clicks **BruteForce.exe** on the desktop. Each of the 8 columns scrolls letters; one letter of the password passes in each column and the player clicks it while it is inside the window. A wrong letter costs a life. All 8 letters before the countdown ends = access granted.

```lua
local success, result = exports['disdev-gta5-minigames']:BruteForce({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` (see the presets below) |
| `lives` | 5 | Wrong clicks allowed |
| `seconds` | 60 | Countdown |
| `speed` | 50 | Column speed, 0 to 255, every column |
| `speeds` | - | 8 speeds, one per column (overrides `speed`) |
| `word` | random | The password: 8 letters A-Z. Any other value picks a random word from `Config.words` |
| `texts` | English | `labelDisk`, `labelNetwork`, `labelDevice`, `labelConnect`, `labelCrack`, `programComputer`, `programPowerOff`, `granted`, `denied`, `hintCancel` |
| `hints` | `true` | Key hints bottom right (2.3.0), in the player's game language: Quit (Escape, or Cancel with your `cancelKey`) and Select, the keys the game explains in its help text. `'cancel'` = only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once when the player opens BruteForce.exe on the desktop (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | lives | seconds | speed |
|---|:-:|:-:|:-:|
| easy | 7 | 90 | 40 |
| normal | 5 | 60 | 50 |
| hard | 3 | 45 | 77 |

`normal` is the game's own setting: The Bureau Raid calls its hacking routine with 5 lives, a 60 000 ms countdown and a speed of 50 (70 and 77 on later calls).

Controls: mouse to move the cursor, left click or Enter to select, Escape or Backspace to quit (result `cancelled`).

## Where the game uses it

| Mission | Script | Notes |
|---|---|---|
| **The Bureau Raid** (story, roof approach) | `agency_heist3b` | Michael hacks the FIB server; HackConnect then BruteForce, followed by the data crack (`hackingNG`) download |
| GTA Online heists | `fm_mission_controller`, `fm_mission_controller_2020` | Same routine and the same method names as `agency_heist3b` |
| The Diamond Casino Heist preparations | `gb_casino_heist` | Loads `HACKING_PC` |
| The Cayo Perico Heist | `fm_content_island_heist` | Loads `HACKING_PC` |

Why: it is the game's « break into a computer » moment. The story uses it once, when the crew must reach the FIB servers; GTA Online reuses the same computer wherever a heist needs a PC hacked.

## Animations

The Bureau Raid plays the hack in a scripted scene (`missheistfbi3b_*` dictionaries); we could not isolate a clip that loops on the player during the minigame, so this resource plays **no animation** for it. Clips the game uses around computer hacks in GTA Online, if you want one:

| Dictionary | Clips | Used for |
|---|---|---|
| `anim@heists@ornate_bank@hack` | `hack_enter`, `hack_loop`, `hack_exit` (+ `_bag`, `_laptop`, `_card` variants) | The Pacific Standard laptop hack |
| `anim@heists@humane_labs@emp@hack_door` | `hack_intro`, `hack_loop`, `hack_outro` | Humane Labs door hack |
| `anim@scripted@ulp_missions@computerhack@male@` | (see the dump) | Recent contact missions |

## How it is driven

Movie `HACKING_PC`, requested with `RequestScaleformMovieSkipRenderWhilePaused` (the game's call) and drawn full screen.

| Step | Calls |
|---|---|
| Desktop | `SET_LABELS(5 texts)`, `SET_BACKGROUND(1)`, `ADD_PROGRAM(1.0, 4.0, text)`, `ADD_PROGRAM(6.0, 6.0, text)` |
| Cursor | `SET_CURSOR(x, y)` from controls 239 / 240, only when the mouse moved |
| Click | `SET_INPUT_EVENT_SELECT` with a return value; answers: `82` HackConnect icon, `83` BruteForce icon, `6` power off |
| Open the cracker | `SET_LIVES(lives, lives)`, `SET_COLUMN_SPEED(column 0-7, speed)`, `RUN_PROGRAM(83.0)`, `SET_ROULETTE_WORD(word)` |
| Countdown | `SET_COUNTDOWN(minutes, seconds, ms)` |
| Answers during the game | `92` good letter, `87` wrong letter, `86` word found |
| End | `SET_ROULETTE_OUTCOME(won, text)`, then `CLOSE_APP` |

The game itself opens the cracker with `SET_LIVES`, `SET_SPEED`, `SET_COLUMN_SPEED` × 8 and `OPEN_APP(1)` (`RUN_PROGRAM(4)` first in one branch). We keep `RUN_PROGRAM(83.0)`, the call validated in game by our heist scripts (the columns only open once the icon has been clicked).

Sounds (frontend, default sound set): `HACKING_CLICK`, `HACKING_CLICK_GOOD`, `HACKING_CLICK_BAD`, `HACKING_SUCCESS`, `HACKING_FAILURE`, `HACKING_COUNTDOWN_CRACK_PASS`.

Game build: any (base game).
