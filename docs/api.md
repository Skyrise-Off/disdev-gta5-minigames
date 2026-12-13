# API

Every export is **client side**. The resource name is `disdev_minigames`.

## Play a minigame

Two ways to call each one:

```lua
-- 1. Wait for the end (call it from a thread: a command, an event handler, CreateThread...)
local success, result = exports.disdev_minigames:BruteForce({ difficulty = 'hard' })

-- 2. Callback: returns at once, calls you back at the end
exports.disdev_minigames:Drilling({ style = 'fleeca' }, function(success, result)
    print(success, result)
end)
```

| Export | Minigame | Docs |
|---|---|---|
| `BruteForce(opts?, cb?)` | Password cracker of the hacking computer | [bruteforce.md](minigames/bruteforce.md) |
| `HackConnect(opts?, cb?)` | IP finder of the hacking computer (experimental) | [hack-connect.md](minigames/hack-connect.md) |
| `DataCrack(opts?, cb?)` | hackingNG download hack (experimental) | [data-crack.md](minigames/data-crack.md) |
| `Drilling(opts?, cb?)` | Fleeca drill, casino vault drill and laser drill | [drilling.md](minigames/drilling.md) |
| `SafeCrack(opts?, cb?)` | Dial safe (experimental) | [safe-crack.md](minigames/safe-crack.md) |
| `Play(name, opts?, cb?)` | Any of them by name: `'bruteforce'`, `'hackconnect'`, `'datacrack'`, `'drilling'`, `'safecrack'` | |

### Results

`success` is `true` only for `'success'`. `result` is one of:

| Result | Meaning |
|---|---|
| `'success'` | Solved |
| `'failed'` | Out of lives, jams or misses |
| `'timeout'` | The countdown ended |
| `'cancelled'` | The player quit, or `Cancel()` was called |
| `'unavailable'` | The game build is too old, or a movie / texture did not load within 5 s |
| `'busy'` | Another minigame is already on screen |
| `'error'` | Unexpected error (printed in the F8 console) |

### Common options

| Option | Meaning |
|---|---|
| `difficulty` | `'easy'`, `'normal'` (default) or `'hard'`: a preset, see each page |
| any preset value | Overrides the preset: `{ difficulty = 'hard', lives = 4 }` |
| `texts` | Overrides texts shown on screen: `{ texts = { granted = 'ACCÈS AUTORISÉ' } }` (keys in `client/core/config.lua`) |

## Other exports

| Export | Returns |
|---|---|
| `Cancel()` | Stops the minigame on screen (result `'cancelled'`). Call it when the player dies or walks away |
| `IsBusy()` | `true` while a minigame is on screen |
| `List()` | Names accepted by `Play` |

## Security: never trust the result

The minigame runs on the player's computer; a cheater can make any export return `true`. Use the result for the gameplay, and let **your server** decide the reward: check the distance, the item, the time since the attempt started (each minigame has a minimum human duration) and rate-limit attempts.

```lua
-- client
local success = exports.disdev_minigames:BruteForce({ difficulty = 'normal' })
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

Off by default. Add `setr disdev_minigames_demo true` to `server.cfg`, restart, then type `/minigame <name> [easy|normal|hard] [style]`, for example `/minigame drilling hard laser`.
