# Keypad (casino door hack)

> Status: **implemented, not tested in game yet**. Every value comes from the game's script (build 3889); the code is ours.

The door keypad hack of The Diamond Casino Heist (« order unlock » in the game's files), drawn sprite by sprite on the hacking device with the game's own textures, sounds and movies. A grid of 6 columns × 5 rows: the pattern flashes, then enter it column by column, one dot per column. Each pattern found lights one digit of the door code. A wrong dot costs a life; the scrambler draws a new pattern for the columns not entered yet and shows it again.

```lua
local success, result = exports['disdev-gta5-minigames']:Keypad({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `stages` | 3 | Patterns to find = digits of the code, 1-4 |
| `lives` | 6 | Wrong dots allowed, 1-10 |
| `seconds` | 240 | Countdown; it starts when the first pattern has been shown |
| `scramble` | 110 | Seconds between two scrambles |
| `resetChance` | 5 | Chance (%) that a scramble restarts the pattern from the first column |
| `movies` | `true` | Play the game's intro and result movies; `false` skips them |
| `hints` | `true` | The game's key hints bottom right; `'cancel'` shows only the cancel key; `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`: `73` = X. Escape and Backspace keep working |
| `onStart` | none | Called once on the first move or selection (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | stages | seconds | scramble | lives | resetChance |
|---|:-:|:-:|:-:|:-:|:-:|
| easy | 2 | 300 | 110 | 6 | 0 |
| normal | 3 | 240 | 110 | 6 | 5 |
| hard | 4 | 120 | 40 | 3 | 40 |

Controls: up / down (arrows or W / S) to move in the column, Enter or left click to enter a dot, Escape or Backspace to quit.

## Where the game uses it

| Content | Script | Notes |
|---|---|---|
| **The Diamond Casino Heist** (security doors) | `fm_mission_controller` | On the hacking device; the mission chooses it or the fingerprint clone |

## The game's values

| Value | Game |
|---|---|
| Textures | `MPOrderUnlock`, `MPOrderUnlock_Decor` (+1), plus the hacking device set `MPHackingGame*`, `mphackinggameoverlay` (+1) |
| Sounds | set `DLC_H3_Cas_Door_Minigame_Sounds`, bank `DLC_HEIST3/Door_Hacking`, scene `DLC_H3_Door_Hack_Scene` |
| Movies | `Intro_OU`, `Success_OU`, `Fail_OU` (4 s at most) |
| Grid | dots at x 0.073 + 0.1 × column, y 0.317 + 0.1 × row; `inner_circles` 128, `correct_circles` 100, `incorrect_circles` 32, `selector` 128 |
| Code | 4 digits 0-8; keypad digits `Keypad_<d>` 100 px around 0.878, 0.433 (step 0.0944); feedback row at 0.777 + 0.067 × i, 0.773 |
| Pattern | one dot per column on any row; a middle column equal to a neighbour is drawn once more |
| Show | 2 s of random dots, then 2 s of the pattern flashing (blink 365 ms) |
| Play | a right dot moves to the next column; it and the new column blink 825 ms each; a wrong dot stays marked |
| Stage done | « correct » window 2.5 s, the digit lights up |
| Scramble | columns not entered get a new row (never the bottom row), their marks are cleared, the show plays again |
| Tuning table | the same as the fingerprint clone: **240 s / 110 s / 6 lives / 5 %** by default |

Differences: the game holds Delete or B 1.5 s to quit, we use Escape / Backspace like every minigame of this resource.

Game build: 2060. An older build returns `unavailable`.
