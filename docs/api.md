# API

Every export is **client side**. The resource name is `disdev-gta5-minigames`.

## Play a minigame

Two ways to call each one:

```lua
-- 1. Wait for the end (call it from a thread: a command, an event handler, CreateThread...)
local success, result, started = exports['disdev-gta5-minigames']:BruteForce({ difficulty = 'hard' })

-- 2. Callback: returns at once, calls you back at the end
exports['disdev-gta5-minigames']:Drilling({ style = 'fleeca' }, function(success, result, started)
    print(success, result, started)
end)
```

| Export | Minigame | Docs |
|---|---|---|
| `BruteForce(opts?, cb?)` | Password cracker of the hacking computer | [bruteforce.md](minigames/bruteforce.md) |
| `HackConnect(opts?, cb?)` | IP finder of the hacking computer | [hack-connect.md](minigames/hack-connect.md) |
| `DataCrack(opts?, cb?)` | hackingNG download hack | [data-crack.md](minigames/data-crack.md) |
| `Drilling(opts?, cb?)` | Fleeca drill, casino vault drill and laser drill | [drilling.md](minigames/drilling.md) |
| `SafeCrack(opts?, cb?)` | Dial safe | [safe-crack.md](minigames/safe-crack.md) |
| `Fingerprint(opts?, cb?)` | Casino fingerprint clone, Cayo Perico fingerprint scanner (2.2.0) | [fingerprint.md](minigames/fingerprint.md) |
| `Keypad(opts?, cb?)` | Casino door keypad hack (2.2.0) | [keypad.md](minigames/keypad.md) |
| `Voltage(opts?, cb?)` | Cayo Perico voltage hack (2.2.0) | [voltage.md](minigames/voltage.md) |
| `Play(name, opts?, cb?)` | Any of them by name: `'bruteforce'`, `'hackconnect'`, `'datacrack'`, `'drilling'`, `'safecrack'`, `'fingerprint'`, `'keypad'`, `'voltage'` | |

### Results

`success` is `true` only for `'success'`. `started` (since 2.1.0) is explained [below](#started-or-closed-before-starting). `result` is one of:

| Result | Meaning |
|---|---|
| `'success'` | Solved |
| `'failed'` | Out of lives, jams or misses |
| `'timeout'` | The countdown ended |
| `'cancelled'` | The player quit, or `Cancel()` was called |
| `'unavailable'` | The game build is too old, or a movie / texture did not load within 5 s |
| `'busy'` | Another minigame is already on screen |
| `'error'` | Unexpected error (printed in the F8 console) |

### Started or closed before starting

Every export also gives a third value, `started` (since 2.1.0): `true` once the player made his first input that plays, `false` when the minigame ended before that (closed at once, `busy`, `unavailable`). Use it to tell « closed before starting » (give the item back, no cooldown) from « failed after starting ».

```lua
local success, result, started = exports['disdev-gta5-minigames']:Drilling({
    hints = 'cancel', -- only the cancel key hint
    cancelKey = 73, -- X also cancels
    onStart = function(name)
        TriggerServerEvent('myheist:drillStarted') -- the server notes the time, the attempt counts from here
    end,
})
if not started then
    return -- the player closed it before playing
end
```

With a callback, `started` is its third argument: `function(success, result, started) end`.

What counts as the first input:

| Minigame | First input |
|---|---|
| BruteForce, HackConnect | Opening the program on the desktop |
| DataCrack | The first lock press |
| Drilling | The first spin or push of the drill |
| SafeCrack | The first turn of the dial |
| Fingerprint | The first move of the cursor, selection or turn of a slice |
| Keypad | The first move or dot entered |
| Voltage | The first move or wire taken |

`onStart(name)` is called once at that moment, in its own thread: it may wait or call the server without slowing the minigame, and an error in it is printed in the F8 console without stopping the game.

### Common options

| Option | Meaning |
|---|---|
| `difficulty` | `'easy'`, `'normal'` (default) or `'hard'`: a preset, see each page |
| any preset value | Overrides the preset: `{ difficulty = 'hard', lives = 4 }` |
| `texts` | Overrides texts shown on screen: `{ texts = { granted = 'ACCÈS AUTORISÉ' } }` (keys in `client/core/config.lua`). The key hint words (`hintCancel`, `hintSelect`, `hintExit`, `hintMove`…) are already in the player's game language (the 13 languages of GTA V, `shared/hint_texts.lua`; Select and Quit are the game's own words): set them only to change the word |
| `hints` | `true` (default): the minigame's own key hints (all but SafeCrack have some; BruteForce, HackConnect and DataCrack since 2.3.0). `'cancel'`: only the cancel key hint, bottom right, on every minigame. `false`: no key hint at all |
| `hideHud` | 2.3.0. `true`: the game's HUD, the radar and `esx_hud` are hidden while the minigame is on screen; `false`: they stay. Default: hidden, except on Drilling (played in the world). `MG.Config.hideHud = false` keeps them everywhere |
| `lockInventory` | 2.3.0. `true` (default): `ox_inventory` can't be opened and its hotbar (Tab) and hotkeys 1-5 are off while the minigame is on screen, then given back as they were. `false`: untouched. Written as local state bag values (`invBusy`, `invHotkeys`), allowed with `sv_stateBagStrictMode`. qb-inventory locks on the server only (`Player(src).state.inv_busy`): lock it from your server script if you need it |
| `cancelKey` | A control index, or a list of them, that also cancels (result `'cancelled'`), for example `73` (X). The minigame's own quit keys keep working. Default: none. The cancel key hint shows the first one |
| `onStart` | `function(name)` called once on the player's first input that plays, see [Started or closed before starting](#started-or-closed-before-starting) |

## Other exports

| Export | Returns |
|---|---|
| `Cancel()` | Stops the minigame on screen (result `'cancelled'`). Call it when the player dies or walks away |
| `IsBusy()` | `true` while a minigame is on screen |
| `List()` | Names accepted by `Play` |

## Security: never trust the result

The minigame runs on the player's computer; a cheater can make any export return `true` (and `started` or `onStart` say anything). Use the result for the gameplay, and let **your server** decide the reward: check the distance, the item, the time since the attempt started (each minigame has a minimum human duration) and rate-limit attempts.

```lua
-- client
local success = exports['disdev-gta5-minigames']:BruteForce({ difficulty = 'normal' })
TriggerServerEvent('myheist:hackDone', success)

-- server: decide here, never only from `success`
RegisterNetEvent('myheist:hackDone', function(success)
    local src = source
    if not success or not MyHeist.canFinishHack(src) then -- distance, started at, cooldown...
        return
    end
    MyHeist.openDoor(src)
end)
```

## Performance

Nothing runs while no minigame is on screen (no thread, no loop: 0.00 ms). While one is open, a single per-frame loop draws it and is stopped at the end; movies, textures, animations, effects and sounds are released at the end and when the resource stops.

## Test command

Off by default. Add `setr disdev_gta5_minigames_demo true` to `server.cfg`, restart, then type `/minigame <name> [easy|normal|hard] [style]`, for example `/minigame drilling hard laser` or `/minigame fingerprint normal island`.
