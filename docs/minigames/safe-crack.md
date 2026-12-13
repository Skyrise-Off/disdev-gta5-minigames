# Safe cracking (dial)

> Status: **implemented, tested in game** (FiveM, game build 3889). Every value comes from the game's script.

A combination dial of 100 numbers. Turn it with A / D (left stick); the closer the dial is to the number, the more it shakes and the higher the tumbler sound. Stay on the number to drop the pin. After each pin, turn **the other way**: turning the same way sends you back to the first number. Three pins = the safe opens.

```lua
local success, result = exports['disdev-gta5-minigames']:SafeCrack({ difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `locks` | 3 | Numbers to find, 1 to 3 (the game uses 3) |
| `tolerance` | 3.6 | Degrees around the number that count as « on it » (3.6 = one number) |
| `holdMs` | 500 | Time to stay on the number before the pin drops |
| `seconds` | none | Optional time limit |
| `animation` | `true` | Plays the safe-cracking clips on the player |
| `texts` | English | `locks` (`'Locks: %d / %d'`), `hintCancel` |
| `hints` | `true` | This screen shows no key hint (the lock counter stays); `'cancel'` adds the cancel key bottom right (X, or your `cancelKey`); `false` = none |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`. Escape, Backspace and X keep working |
| `onStart` | none | Called once on the first turn of the dial (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | tolerance | holdMs | seconds |
|---|:-:|:-:|:-:|
| easy | 7.2 | 300 | - |
| normal | 3.6 | 500 | - |
| hard | 1.8 | 700 | 60 |

Tolerance and hold time are DisDev values: in the game they come from a variable we could not trace to a fixed number.

Controls: A / D or the left stick to turn (a held key turns one number every 70 ms, as in the game), Escape, Backspace or X to quit.

## Where the game uses it

| Content | Script | Notes |
|---|---|---|
| Biker business work « safecracker » | `gb_biker_safecracker` | The full minigame read for this resource |
| The Diamond Casino Heist | `gb_casino_heist` | Uses `mini@safe_cracking` |
| Los Santos Tuners robbery contracts | `fm_content_tuner_robbery` | Uses `mini@safe_cracking` |
| GTA Online heists | `fm_mission_controller`, `fm_mission_controller_2020` | Use `mini@safe_cracking` |

Why: the « crack a safe by ear » moment of GTA Online. The story mode has no dial safe minigame.

## Animations

Dictionary `mini@safe_cracking`:

| Moment | Clip |
|---|---|
| Start | `step_into` |
| Waiting | `idle_base`, `idle_heavy_breathe`, `idle_look_around` |
| Turning left / right | `dial_turn_clock_fast` / `dial_turn_anti_fast` (also `_slow`, `_normal`, `_1` to `_3`) |
| Pin found / missed | `dial_turn_succeed_1` to `_4`, `dial_turn_fail_1` to `_4` |
| Open | `door_open_succeed_stand` on the player, `door_open_succeed_stand_safe` on the safe (synchronised scene) |
| Leave | `step_out` |

The game plays them with `TASK_PLAY_ANIM_ADVANCED` from an offset of the safe; this resource plays them where the player stands. Recent content also has `anim@scripted@player@freemode@ig5_safe_crack@male@` and `anim@scripted@heist@ig15_safe_crack@male@` (keypad safes).

## The game's rules (`gb_biker_safecracker`)

| Rule | Game |
|---|---|
| Combination | first number: random 60 to 300 degrees; the two others random 45 to 155 degrees away, one on each side, order random |
| Dial | ± 3.6 degrees per step (100 numbers), control 30 (left = value < 100, right = value > 160), one step every 70 ms |
| Direction | after the first pin, the direction just used resets the dial to the first number (sound `TUMBLER_RESET`) |
| Closeness | on the number = distance < tolerance; then four bands of 3.6 degrees: dial jitter ± 0.0007 × band every (100 - 20 × band) ms, pad shake, `TUMBLER_TURN` with variable `TUMBLER_IN_ZONE` 1.0 / 0.8 / 0.6 / 0.4 / 0.2 |
| Pin | stay on the number for a set time: `TUMBLER_PIN_FALL`; last pin `TUMBLER_PIN_FALL_FINAL`, then `SAFE_DOOR_OPEN` |
| Screen | textures `MPSafeCracking`: `Dial_BG` at 0.5, 0.5 (0.298 × 0.495), `Dial` at 0.499, 0.499 (0.15 × 0.25) rotated by the dial angle |
| Audio | ambient bank `SAFE_CRACK`, sound set `SAFE_CRACK_SOUNDSET` |

Game build: any (base game).
