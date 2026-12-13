# Planned minigames and research notes

These minigames exist in GTA V / GTA Online but are **not implemented yet**. They are not scaleform movies: the game draws them sprite by sprite from texture dictionaries and runs their logic in its mission scripts, so a faithful version means rewriting that logic and placing every sprite as the game does. We would rather ship nothing than a look-alike: each one below lists what is already known, and what is missing before it can be written.

Every name below was read in the public decompiled scripts or in a game data dump (see [research.md](research.md)). Nothing here is shipped: the textures and sounds would be loaded by name from the player's own game.

| Minigame | Where | Technique | Game build | Status |
|---|---|---|---|---|
| [Fingerprint clone](#fingerprint-clone) | The Diamond Casino Heist, The Cayo Perico Heist | sprites | 2060 | planned |
| [Keypad order](#keypad-order) | The Diamond Casino Heist | sprites | 2060 | planned |
| [Voltage](#voltage) | The Cayo Perico Heist | sprites | 2189 | planned |
| [Circuit (snake)](#circuit-snake) | GTA Online heists | sprites | 1604 (FiveM default) | planned |
| [Hotwire](#hotwire) | GTA Online (`am_mp_hotwire`) | sprites | to confirm | planned |
| [Circuit board, password](#circuit-board-and-password-agents-of-sabotage) | Agents of Sabotage (2024) | script-drawn | 3407 | planned |

## Fingerprint clone

The player picks, in a grid of 8 pieces, the 4 that make up the target fingerprint before the scrambler ends; lives and a timer; 1 to 4 prints in a row.

| Fact | Value | Source |
|---|---|---|
| Scripts | `fm_mission_controller`, `fm_mission_controller_2020`, `fm_content_island_heist` (`mphackinggame*`) | decompiled scripts |
| Textures | `MPFClone_Common` (`background_layout` at 0.5, 0.5 drawn at 1264 × 940 px, `disc_A` / `disc_B` / `disc_C`, `selectorFrame`, `Decyphered_Selector`, `Disabled_Signal`, `comp_blank`), `mpfclone_decor`, `mpfclone_print0` to `3`, `mphackinggamebg`, `mphackinggame`, `mphackinggamewin*`, `mphackinggameoverlay*` | `fm_mission_controller`; research of 05/12/2026 |
| Sounds | set `DLC_H3_Cas_Finger_Minigame_Sounds`; audio scene `DLC_H3_Fingerprint_Hack_Scene` | `fm_mission_controller` |
| Animations | `anim_heist@hs3f@ig1_hack_keypad@male@` / `@female@`: `action`, `hack_loop`, `hack_loop_var_01`/`_02`, `success_react_exit_var_01`/`_02`, `fail_react`, `fail_react_quick`, `reattempt`, `exit`, `wait_idle` (+ `_ch_prop_ch_usb_drive01x` and `_prop_phone_ing` for the device) | dump + scripts |

Missing: the grid layout (sprite positions are in pixels, converted by a helper we have not traced yet), the scrambler timing and the controls mapping.

## Keypad order

A pattern lights up on the keypad among decoys; the player enters it in order, 5 stages.

| Fact | Value |
|---|---|
| Scripts | `fm_mission_controller`, `fm_mission_controller_2020` |
| Textures | `mporderunlock` (`Disabled_Digit`, `Keypad_Feedback_Box`, keypad digits; feedback row at x = 0.777 + 0.067 × i, y = 0.773, 64 × 64 px), `mporderunlock_decor` |
| Sounds | audio scene `DLC_H3_Door_Hack_Scene`; the scripts also request the bank `DLC_HEIST3/Door_Hacking` (link to this game to confirm) |
| Animations | same keypad clips as the fingerprint clone (`anim_heist@hs3f@ig1_hack_keypad@...`) |

Missing: the keypad grid positions (`func` that maps a digit to x / y), the pattern generation and timings.

## Voltage

Link each number on the left to a multiplier on the right to reach the target voltage; links are final; timer.

| Fact | Value |
|---|---|
| Scripts | `fm_content_island_heist`, `fm_mission_controller_2020` |
| Textures | `mpisland_voltage`, `mpisland_voltage_bg` (names from FiveM projects, to confirm in the scripts) |
| Sounds | set `DLC_H4_Voltage_Minigame_Sounds`; audio scene `DLC_H4_Voltage_Hack_Scene` |
| Animations | `anim@scripted@cayo@ig1_hack_radar@male@` (radar), others to trace |

Missing: the whole logic and layout. Existing FiveM versions redistribute the game's `.ytd` and audio files: we will not.

## Circuit (snake)

Steer a line through a circuit board to the exit without touching the walls.

| Fact | Value |
|---|---|
| Scripts | `fm_mission_controller` |
| Textures | `MPCircuitHack`, `MPCircuitHack2`, `MPCircuitHack3` (+ `TimerBars`) |
| Sounds | set `DLC_HEIST_HACKING_SNAKE_SOUNDS`: `Start`, `Trail_Custom`, `Turn`, `Goal`, `Crash`, `Success`, `Failure`, `Background`, `Beep_Red`, `Beep_Green`, `Click`, `Power_Down`; bank `DLC_MPHEIST/HEIST_HACK_SNAKE` |

Missing: the board layouts (walls are data in the script) and the movement rules. We have not confirmed which heist mission plays it.

## Hotwire

Connect the matching wires before the time ends.

| Fact | Value |
|---|---|
| Script | `am_mp_hotwire` |
| Textures | `MPHotwire`: `bg`, `leftnode`, `leftnode_roll`, `rightnode`, `rightnode_roll`, `Cursor_0`, `correctlight`, `wronglight`, `lifelight`, `load_bar`, `passed`, `failed` |
| Movie | `HACKING_MESSAGE` for the result |

Missing: which content launches it, its rules and layout.

## Circuit board and password (Agents of Sabotage)

Two hacks of the 2024 update, each in its own script.

| Script | Sounds |
|---|---|
| `circuitblockhack` | set `DLC_24-2_Hack_Circuit_Board`: `Move_Circuit_Up`, `Move_Circuit_Down`, `Nav`, `Test`, `Error`, `Success`, `Fail`; bank `DLC_24-2/DLC_24-2_Circuit_Hack` |
| `word_hack` | set `DLC_24-2_Hack_Password`: `Set_Char`, `Remove_Char`, `Bad_Guess`, `Nav`, `Success`, `Fail` |

Both are small scripts (45 kB and 81 kB decompiled): the best next candidates. Missing: their drawing code has not been read yet.

## Not minigames in GTA V

These moments are often called minigames in FiveM, but the game plays them as **animations**, with no screen to solve. Use the clips below in your own script.

| Moment | Where | Dictionary and clips | Extras |
|---|---|---|---|
| **Thermite / thermal charge** | Pacific Standard, The Diamond Casino Heist | `anim@heists@ornate_bank@thermal_charge`: `thermal_charge`, `bag_thermal_charge`, `cover_eyes_intro`, `cover_eyes_loop`, `cover_eyes_exit` (+ `_heels` dictionary); casino: `anim_heist@hs3f@ig13_thermal_charge@thermal_charge@male@` / `@female@` | props `hei_prop_heist_thermite`, `hei_prop_heist_thermite_flash`; effects `scr_ornate_heist`: `scr_heist_ornate_thermal_burn`, `scr_heist_ornate_thermal_burn_patch`; casino `scr_ch_finale_thermal_burn` |
| **Keycard swipe** | Humane Labs, Pacific Standard | `anim@heists@keycard@`: `enter`, `idle_a`, `exit`; `anim@heists@humane_labs@finale@keycards` | - |
| **Keypad** | 2015 heists | `anim@heists@keypad@`: `enter`, `idle_a`, `exit` | - |
| **Lockpick** | recent GTA Online content | `anim@scripted@tycoon@bt1@ig3_lckp@male@`: `enter_lockpick_left`/`_right`, `action_lockpick_left`/`_right`, `exit_lockpick_left`/`_right` (+ `@heeled@`, `_alt`) | no lockpick screen in the game |
| **Door hack (USB / phone)** | Los Santos Tuners (`tunf` = tuner finale) | `anim@scripted@player@mission@tunf_hack_keypad@male@`: `action`, `hack_loop`, `exit` (+ `_usb_drive`, `_phone`) | - |

GTA V has no lockpicking screen: a lockpick minigame in a FiveM server is always a custom one.
