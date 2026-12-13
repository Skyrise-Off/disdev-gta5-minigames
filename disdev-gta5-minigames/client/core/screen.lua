-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Drawing helpers for the minigames the game draws sprite by sprite (fingerprint, keypad, voltage). The game places
-- these screens on a 1920 x 1080 layout kept at 16:9 in the middle of any screen: x is measured from the centre in
-- screen heights, sizes are in pixels. Also: the game's animation clock, its full screen movies (Bink) and the
-- texture, audio bank and audio scene loading. Everything is loaded BY ITS NAME from the player's own game.

MG = MG or {}
local Util = MG.Util
local Screen = {}
MG.Screen = Screen

local aspect, widthScale = 16 / 9, 1.0

---Reads the screen shape; call it once per frame before drawing.
function Screen.update()
    local a = GetAspectRatio(false)
    if a >= 4.0 then
        a = a / 3.0 -- three screens side by side: the game keeps to the middle one
    end
    aspect, widthScale = a, 1.778 / a
end

---@return number
function Screen.aspect()
    return aspect
end

---@param x number game layout x (0.5 = centre, measured in screen heights)
---@return number screen x
function Screen.x(x)
    return 0.5 - (0.5 - x) / aspect
end

---A sprite placed as the game does: x, y on the layout, width and height in pixels of a 1920 x 1080 screen.
---@param dict string
---@param name string
---@param x number
---@param y number
---@param w number
---@param h number
---@param r integer
---@param g integer
---@param b integer
---@param a integer
---@param heading? number
function Screen.sprite(dict, name, x, y, w, h, r, g, b, a, heading)
    DrawSprite(dict, name, Screen.x(x), y, w / 1920 * widthScale, h / 1080, heading or 0.0, r, g, b, a)
end

---@param x number
---@param y number
---@param w number pixels
---@param h number pixels
---@param r integer
---@param g integer
---@param b integer
---@param a integer
function Screen.rect(x, y, w, h, r, g, b, a)
    DrawRect(Screen.x(x), y, w / 1920 * widthScale, h / 1080, r, g, b, a)
end

---Layout x and y from a pixel position on the 1920 x 1080 screen (the voltage hack places everything this way).
---@param px number
---@param py number
---@return number x
---@return number y
function Screen.px(px, py)
    return (px - 420) / 1080, py / 1080
end

-- The game's animation clock: every frame it counts how many periods of 365, 311, 155, 67 and 33 ms went by, and
-- animated sprites move one picture per period.
Screen.PERIODS = { slow = 365, mid = 311, fast = 155, faster = 67, fastest = 33 }

---@class MGClock
---@field acc table<string, integer>
---@field ticks table<string, integer> periods elapsed during the last frame
---@field frames table<string, integer> running picture counters

---@return MGClock
function Screen.clock()
    local c = { acc = {}, ticks = {}, frames = {} }
    for k in pairs(Screen.PERIODS) do
        c.acc[k], c.ticks[k] = 0, 0
    end
    return c
end

---@param c MGClock
---@param ms integer
function Screen.tick(c, ms)
    for k, period in pairs(Screen.PERIODS) do
        local acc = c.acc[k] + ms
        local n = acc // period
        c.acc[k], c.ticks[k] = acc - n * period, n
    end
end

---An animated sprite: the picture number (suffix of the name) moves on with the clock and wraps at `count`.
---@param c MGClock
---@param key string a name for this animation
---@param count integer pictures in the animation
---@param speed string a key of Screen.PERIODS
---@return integer picture 0 .. count-1
function Screen.frame(c, key, count, speed)
    local n = ((c.frames[key] or 0) + c.ticks[speed]) % count
    c.frames[key] = n
    return n
end

---Loads every texture dictionary of the list.
---@param dicts string[]
---@return boolean all loaded in time
function Screen.loadTextures(dicts)
    for i = 1, #dicts do
        if not Util.loadTextures(dicts[i]) then
            return false
        end
    end
    return true
end

---@param dicts string[]
function Screen.releaseTextures(dicts)
    for i = 1, #dicts do
        SetStreamedTextureDictAsNoLongerNeeded(dicts[i])
    end
end

---Asks for an audio bank and waits for it a short while; the minigame plays without its sounds when it is missing.
---@param bank string
---@return boolean
function Screen.loadBank(bank)
    local deadline = GetGameTimer() + 2000
    while not RequestScriptAudioBank(bank, false) do
        if GetGameTimer() > deadline then
            return false
        end
        Wait(0) -- slice: waits 2 s at most for the audio bank
    end
    return true
end

---@param scene string
function Screen.startScene(scene)
    if not IsAudioSceneActive(scene) then
        StartAudioScene(scene)
    end
end

---@param scene string
function Screen.stopScene(scene)
    if IsAudioSceneActive(scene) then
        StopAudioScene(scene)
    end
end

---Plays one of the game's full screen movies (Bink) until it ends, at most `maxMs`. A movie that does not start
---within a second is skipped. Returns false when the player quit.
---@param name string
---@param maxMs integer
---@param session MGSession
---@param quit integer[]
---@param onFrame? fun(time: number) called each frame with the movie position (0-100)
---@return boolean
function Screen.movie(name, maxMs, session, quit, onFrame)
    local bink = SetBinkMovie(name)
    local started = GetGameTimer()
    local ok = true
    while true do
        Util.frame()
        Screen.update()
        if session.cancelled or Util.quit(session, quit) then
            ok = false
            break
        end
        PlayBinkMovie(bink)
        DrawBinkMovie(bink, Screen.x(0.5), 0.5, widthScale, 1.0, 0.0, 255, 255, 255, 255)
        SetBinkShouldSkip(bink, true)
        local t = GetBinkMovieTime(bink)
        if onFrame then
            onFrame(t)
        end
        Util.cancelHelp(session)
        local elapsed = GetGameTimer() - started
        if t >= 99.0 or elapsed >= maxMs or (t <= 0.0 and elapsed > 1000) then
            break
        end
    end
    StopBinkMovie(bink)
    ReleaseBinkMovie(bink)
    return ok
end

---The countdown of the hacking device: mm:ss:cc drawn with the game's digit sprites.
---@param dict string
---@param prefix string digit sprites are prefix .. 0-9
---@param colon string
---@param ms integer
---@param x number
---@param y number
---@param w number
---@param h number
---@param step number space between two digits (layout units)
---@param color integer[] r, g, b, a
---@param colonSize? number[] w, h of the colon (default: the digit size)
function Screen.countdown(dict, prefix, colon, ms, x, y, w, h, step, color, colonSize)
    ms = math.max(0, math.floor(ms))
    local minutes = ms // 60000
    local seconds = (ms - minutes * 60000) // 1000
    local rest = ms - (minutes * 60 + seconds) * 1000
    local r, g, b, a = color[1], color[2], color[3], color[4]
    local cw, ch = w, h
    if colonSize then
        cw, ch = colonSize[1], colonSize[2]
    end
    local function digit(n, dx)
        Screen.sprite(dict, prefix .. math.max(0, math.min(9, n)), x + step * dx, y, w, h, r, g, b, a)
    end
    digit((minutes // 10) % 10, -2)
    digit(minutes % 10, -1)
    Screen.sprite(dict, colon, x, y, cw, ch, r, g, b, a)
    digit(seconds // 10, 1)
    digit(seconds % 10, 2)
    Screen.sprite(dict, colon, x + step * 3, y, cw, ch, r, g, b, a)
    -- the game shows the milliseconds' last two digits in this order: they flicker like a fast counter
    digit(rest % 10, 4)
    digit((rest // 10) % 10, 5)
end
