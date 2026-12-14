# HackConnect (hacking computer)

> Status: **implemented, tested in game** (FiveM, game build 3889). Every value comes from the game's script.

The IP finder of the game's hacking computer. The player double-clicks **HackConnect.exe**; a grid of numbers scrolls and the player moves the selector onto the IP address and confirms before the countdown ends. A wrong pick costs a life.

```lua
local success, result = exports['disdev-gta5-minigames']:HackConnect({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `lives` | 5 | Wrong picks allowed |
| `seconds` | 60 | Countdown |
| `speed` | 50 | Scroll speed (`SET_SPEED`) |
| `texts` | English | Desktop texts, `ipFound`, `ipLost`, `hintCancel` |
| `hints` | `true` | Key hints bottom right (2.3.0), in the player's game language: Quit (Escape, or Cancel with your `cancelKey`), Select, and Move once the grid is open. `'cancel'` = only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once when the player opens HackConnect.exe on the desktop (see [API: started](../api.md#started-or-closed-before-starting)) |

Presets: same as the [BruteForce](bruteforce.md) (easy 7 / 90 / 40, normal 5 / 60 / 50, hard 3 / 45 / 77). The Bureau Raid passes the same speed to `SET_SPEED` for this program as to the BruteForce columns.

Controls: W A S D or the arrow keys (or the mouse, averaged over 0.15 s as the game does) to move, left click or Enter to confirm, Escape or Backspace to quit.

## Where the game uses it

| Mission | Script | Notes |
|---|---|---|
| **The Bureau Raid** (story, roof approach) | `agency_heist3b` | First step of the FIB server hack: connect to the IP, then crack the password |
| GTA Online heists | `fm_mission_controller`, `fm_mission_controller_2020` | Same routine |

Why: it is the « find the right server » half of the hacking computer, played before the BruteForce in The Bureau Raid.

## Animations

None on the player during the minigame (see [BruteForce](bruteforce.md#animations) for computer-hack clips you can add).

## How it is driven

| Step | Calls (read in `agency_heist3b`) |
|---|---|
| Desktop | as the [BruteForce](bruteforce.md#how-it-is-driven) |
| Open | after the icon answers `82`: `SET_LIVES(lives)`, `SET_SPEED(speed)`, `OPEN_APP(0)`, sound `HACKING_COUNTDOWN_IP_FIND` |
| Move | `SET_INPUT_EVENT(8)` up, `(9)` down, `(10)` left, `(11)` right, sound `HACKING_MOVE_CURSOR`. Keyboard: controls 32-35 or 172-175 |
| Confirm | `SET_INPUT_EVENT_SELECT` with a return value: `84` IP found, `85` wrong pick |
| Countdown | `SET_COUNTDOWN(minutes, seconds, ms)` |
| End | `SET_IP_OUTCOME(won, text)`, then `CLOSE_APP` |

The game also reads `90` (countdown restarted) and `91` (closed); this resource keeps its own countdown instead.

**To confirm in game:** that `OPEN_APP(0)` opens the grid after the desktop click, and the meaning of `SET_SPEED` values. If it does not open, the call returns `failed`/`cancelled` and nothing else breaks.

Game build: any (base game).
