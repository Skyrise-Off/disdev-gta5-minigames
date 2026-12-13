# Planned minigames and research notes

These minigames exist in GTA V / GTA Online but are **not implemented yet**. They are not scaleform movies: the game draws them sprite by sprite from texture dictionaries and runs their logic in its mission scripts, so a faithful version means rewriting that logic and placing every sprite as the game does. We would rather ship nothing than a look-alike: each one below lists what is already known, and what is missing before it can be written.

The fingerprint clone, the keypad and the voltage hack left this list in 2.2.0 ([fingerprint](minigames/fingerprint.md), [keypad](minigames/keypad.md), [voltage](minigames/voltage.md)).

Every name below was read in the public decompiled scripts or in a game data dump (see [research.md](research.md)). Nothing here is shipped: the textures and sounds would be loaded by name from the player's own game.

| Minigame | Where | Technique | Game build | Status |
|---|---|---|---|---|
| [Circuit (snake)](#circuit-snake) | GTA Online heists | sprites | 1604 (FiveM default) | planned |
| [Hotwire](#hotwire) | GTA Online (`am_mp_hotwire`) | sprites | to confirm | planned |
| [Circuit board, password](#circuit-board-and-password-agents-of-sabotage) | Agents of Sabotage (2024) | script-drawn | 3407 | planned |

## Circuit (snake)

Steer a line through a circuit board to the exit without touching the walls.

| Fact | Value |
|---|---|
| Scripts | `fm_mission_controller`, `fm_mission_controller_2020`, `fm_content_island_heist` |
| Textures | `MPCircuitHack`, `MPCircuitHack2`, `MPCircuitHack3` (+ `TimerBars`); levels `CBLevel1` to `CBLevel6` |
| Audio | scene `DLC_HEISTS_SNAKE_HACKING_SCENE` |
| Walls | the wall rectangles of the 6 levels are data in `fm_content_island_heist` (build 3889); the head moves at a constant speed and a wall hit is a box test |
| Sounds | set `DLC_HEIST_HACKING_SNAKE_SOUNDS`: `Start`, `Trail_Custom`, `Turn`, `Goal`, `Crash`, `Success`, `Failure`, `Background`, `Beep_Red`, `Beep_Green`, `Click`, `Power_Down`; bank `DLC_MPHEIST/HEIST_HACK_SNAKE` |

Missing: the drawing (head, trail, start and goal), the lives (`Light` sprites) and the flow with the `HACKING_MESSAGE` movie. Next in line.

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
