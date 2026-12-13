# Voltage (Cayo Perico)

> Status: **implemented, not tested in game yet**. Every value comes from the game's script (build 3889); the code is ours.

The voltage hack of The Cayo Perico Heist, drawn sprite by sprite with the game's own textures, sounds and movies. Three numbers on the left (1-9), three multipliers on the right (×1, ×2, ×10). Wire each number to one multiplier so that the sum reaches the target voltage. The total updates while a wire is being placed; the last wire can be unplugged. A wrong total draws a new puzzle.

```lua
local success, result = exports['disdev-gta5-minigames']:Voltage({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `seconds` | 120 | Countdown (6 bars of 20 s in the game) |
| `lives` | none | Wrong totals allowed before failing (the game has none: a new puzzle each time) |
| `movies` | `true` | Play the game's intro and result movies; `false` skips them |
| `hints` | `true` | The game's key hints bottom right; `'cancel'` shows only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once on the first move or selection (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | seconds | lives |
|---|:-:|:-:|
| easy | 180 | - |
| normal | 120 | - |
| hard | 90 | 3 |

Controls: up / down to choose a number, Enter or left click to take its wire; up / down to choose the multiplier, Enter or left click to plug it. Right click or Space (pad X) unplugs the last wire, or drops the wire in hand. Escape or Backspace quits.

## Where the game uses it

| Content | Script | Notes |
|---|---|---|
| **The Cayo Perico Heist** (compound) | `fm_content_island_heist` | Drawn as a phone screen (`PHONE_BACKGROUND`) |

## The game's values

| Value | Game |
|---|---|
| Textures | `MPIsland_Voltage`, `MPIsland_Voltage_BG` |
| Sounds | set `DLC_H4_Voltage_Minigame_Sounds`, bank `DLC_HEI4/DLC_HEI4_V_MG`, scene `DLC_H4_Voltage_Hack_Scene`; loop `Background_loop` with the variables `Timebar`, `Voltage_Current`, `Voltage_Target`, `Glitch` |
| Movies | `Voltage_Intro`, `Voltage_Success`, `Voltage_Fail` (4 s at most) |
| Puzzle | numbers 1-9, never twice in a row; target = sum of number × multiplier for a random wiring |
| Board | 13 × 11 points: x = 585 + 59.33 × column, y = 248 + 58.33 × row (pixels of 1920 × 1080); nodes on rows 1, 5, 9 |
| Wires | orange 255, 171, 0 / red 255, 10, 10 / blue 50, 30, 255 for numbers 1 / 2 / 3; 4 px lines with a 20 px square at each bend; routed with one bend (short way down) or two bends, each wire in its own columns |
| Result | grey 160, 160, 160 below the target, red 231, 99, 99 above, green 93, 234, 154 equal; the display moves 50 units per second |
| Timing | a new wire blinks 1.25 s; a full wiring shows its result until 2.5 s; 120 s in all |
| Timer bars | 6 / 5 / 4 bars green, 3 yellow, 2 red blinking every 500 ms, 1 red blinking every 250 ms |

Differences: the game can show the same multiplier twice (its draw repeats), we always show ×1, ×2 and ×10 once; the game unplugs with B, which quits here like every minigame of this resource, so unplugging uses right click or Space / pad X.

Game build: 2189. An older build returns `unavailable`.
