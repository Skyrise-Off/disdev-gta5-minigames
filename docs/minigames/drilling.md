# Drilling (Fleeca drill, casino vault drill, laser drill)

> Status: `fleeca`, `vault` and `laser` **implemented, tested in game** (FiveM, game build 3889).

The player holds the drill against the lock. Hold the left mouse button (right trigger) to spin it, push with W / S (left stick). Pushing heats the bit; too hot and it jams. Reach the end of the hole to win.

```lua
local success, result = exports['disdev-gta5-minigames']:Drilling({ style = 'fleeca', difficulty = 'normal' })
```

## Options

| Option | Default (`normal`) | Meaning |
|---|---|---|
| `style` | `'fleeca'` | `'fleeca'` (`DRILLING`), `'vault'` (`VAULT_DRILL`), `'laser'` (`VAULT_LASER`) |
| `difficulty` | `'normal'` | `'easy'`, `'normal'`, `'hard'` |
| `seconds` | 25 | Shortest drilling time at full speed and full push |
| `jams` | 2 | Overheats allowed; 0 = the first one fails |
| `pins` | 3 | Pins along the hole (discs on the vault styles) |
| `animation` | `true` | The player holds the drill (prop, clip, sparks); `false` = screen only |
| `texts` | English | `hintCancel`, `hintSpeed`, `hintPush` |
| `hints` | `true` | Key hints bottom right: Cancel, Speed, Push. `'cancel'` = only the cancel key (X, or your `cancelKey`); `false` = none |
| `hideHud` | `false` | The drill is played in the world: the HUD and radar stay unless you pass `hideHud = true` (2.3.0) |
| `cancelKey` | none | Extra control (or list) that quits, result `cancelled`. X and Escape keep working |
| `onStart` | none | Called once when the player first spins or pushes the drill (see [API: started](../api.md#started-or-closed-before-starting)) |

| Preset | seconds | jams | pins |
|---|:-:|:-:|:-:|
| easy | 15 | 3 | 3 |
| normal | 25 | 2 | 3 |
| hard | 35 | 0 | 4 |

These rules are DisDev's (the game's own heat and speed tuning lives in its mission data and is not public). The screen, the drill, its sounds and its sparks are the game's.

Controls: left click / right trigger to spin, W / S / left stick to push, X or Escape to quit.

## Where the game uses it

| Style | Content | Script | Why |
|---|---|---|---|
| `fleeca` | **The Fleeca Job** (GTA Online heist) and other 2015 heist content | `fm_mission_controller`, `fm_mission_controller_2020` | Drilling the safety deposit boxes in the vault (`anim@heists@fleeca_bank@drilling` has `safety_boxintro` / `safety_boxoutro`) |
| `vault` | **The Diamond Casino Heist** finale | `fm_mission_controller_2020` | Drilling the vault door (`hs3f` = heist 3 finale, `ch_prop_ch_vaultdoor01x` clips) |
| `laser` | **The Diamond Casino Heist** finale | `fm_mission_controller_2020` | The laser drill variant of the vault door |

The story mode has no drilling minigame.

## Animations

| Style | Dictionary | Clips used here | Other clips |
|---|---|---|---|
| `fleeca` | `anim@heists@fleeca_bank@drilling` | `drill_straight_idle` (loop), `drill_straight_fail` | `intro`, `outro`, `drill_straight_start`, `drill_straight_end`, `drill_left*`, `drill_right*`, `bag_*`, `*_no_armour`, `safety_boxintro`, `safety_boxoutro`; `*_drill_bit` and `*_door` for the prop and the door |
| `vault` | `anim_heist@hs3f@ig9_vault_drill@drill@` | `drill_straight_idle`, `drill_straight_fail` | `intro`, `exit`, `drill_straight_start`, `drill_straight_end`, `*_nobag`, `*_cam`, `*_facial`, `*_ch_prop_ch_vaultdoor01x` |
| `laser` | `anim_heist@hs3f@ig9_vault_drill@laser_drill@` | `drill_straight_idle`, `drill_straight_fail` | same names as `vault` |

Props: `hei_prop_heist_drill` (fleeca), `ch_prop_ch_heist_drill` (vault), `ch_prop_laserdrill_01a` (laser), attached to bone 28422. The game also uses `hei_prop_hei_drill_hole`.

## How it is driven

| Style | Movie | Every frame | Effects | Sounds |
|---|---|---|---|---|
| `fleeca` | `DRILLING` | `SET_SPEED`, `SET_DRILL_POSITION`, `SET_TEMPERATURE`, `SET_HOLE_DEPTH` (positions × 0.775, the bottom of the hole on screen) | `fm_mission_controler`: `scr_drill_debris`, `scr_drill_overheat` | `Drill` (loop), `Drill_Pin_Break`, `Drill_Jam`, set `DLC_HEIST_FLEECA_SOUNDSET`, banks `DLC_MPHEIST\HEIST_FLEECA_DRILL`, `..._DRILL_2` |
| `vault` | `VAULT_DRILL` | once `REVEAL`; then `SET_POSITION(1.0, 0.725)`, `SET_NUM_DISCS(n)`, `SET_SPEED(speed × 0.79)`, `SET_DRILL_POSITION`, `SET_TEMPERATURE`, `SET_HOLE_DEPTH(depth - 0.09)` | `scr_ch_finale`: `scr_ch_finale_drill_sparks`, `scr_ch_finale_drill_overheat` | same as `fleeca` (the game loads the Fleeca banks for it) |
| `laser` | `VAULT_LASER` | as `vault`, plus `SET_LASER_VISIBLE(bool)` and `SET_LASER_WIDTH(speed)` | `scr_ch_finale_laser_sparks` | `laser_drill` (loop), `laser_pin_break`, `laser_overheat`, set `dlc_ch_heist_finale_laser_drill_sounds`, bank `DLC_HEIST3\HEIST_FINALE_LASER_DRILL` |

The `vault` call order is the one read in `fm_mission_controller_2020`; the game sends `SET_HOLE_DEPTH` once at `REVEAL`, we send it every frame. **To confirm in game** for `vault` and `laser`.

Game build: `fleeca` any; `vault` and `laser` 2060 or later (The Diamond Casino Heist). On an older build the call returns `unavailable`.
