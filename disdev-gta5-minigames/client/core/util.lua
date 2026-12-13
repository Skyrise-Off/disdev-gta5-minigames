-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Small helpers shared by every minigame: call a method of a scaleform movie, load what the game needs (with a time
-- limit), draw one frame with the controls disabled. Everything is loaded BY ITS NAME from the player's own copy of
-- the game: this resource ships no file of the game.

MG = MG or {}
local Util = {}
MG.Util = Util

local PLAYER, FRONTEND = 0, 2 -- control groups
local PUSH_TO_TALK = 249
Util.PLAYER, Util.FRONTEND = PLAYER, FRONTEND
Util.HELP = 'INSTRUCTIONAL_BUTTONS' -- the game's key hints movie (bottom right)
Util.ESCAPE = 202 -- frontend cancel (Escape)

---Calls a method of a scaleform movie. Integers, decimals, booleans and texts are sent with their own type.
---@param handle integer
---@param name string
---@param ... any
function Util.invoke(handle, name, ...)
    BeginScaleformMovieMethod(handle, name)
    for i = 1, select('#', ...) do
        local v = select(i, ...)
        if math.type(v) == 'integer' then
            ScaleformMovieMethodAddParamInt(v)
        elseif math.type(v) == 'float' then
            ScaleformMovieMethodAddParamFloat(v)
        elseif type(v) == 'boolean' then
            ScaleformMovieMethodAddParamBool(v)
        else
            ScaleformMovieMethodAddParamTextureNameString(tostring(v))
        end
    end
    EndScaleformMovieMethod()
end

---Calls a method and returns the handle of its answer (read it with Util.answer).
---@param handle integer
---@param name string
---@return integer
function Util.ask(handle, name)
    BeginScaleformMovieMethod(handle, name)
    return EndScaleformMovieMethodReturnValue()
end

---@param pending integer?
---@return integer? value the answer, nil while it is not ready
function Util.answer(pending)
    if pending and IsScaleformMovieMethodReturnValueReady(pending) then
        return GetScaleformMovieMethodReturnValueInt(pending)
    end
    return nil
end

---Waits until `ready()` is true, at most MG.Config.loadTimeoutMs.
---@param ready fun(): boolean
---@return boolean
local function waitFor(ready)
    local deadline = GetGameTimer() + MG.Config.loadTimeoutMs
    while not ready() do
        if GetGameTimer() > deadline then
            return false
        end
        Wait(50)
    end
    return true
end

---@param name string
---@param interactive? boolean true for the movies that use the mouse cursor (HACKING_PC)
---@return integer? handle nil = not loaded in time
function Util.loadMovie(name, interactive)
    local handle = interactive and RequestScaleformMovieSkipRenderWhilePaused(name) or RequestScaleformMovie(name)
    if waitFor(function()
        return HasScaleformMovieLoaded(handle)
    end) then
        return handle
    end
    SetScaleformMovieAsNoLongerNeeded(handle)
    return nil
end

---@param dict string
---@return boolean
function Util.loadTextures(dict)
    RequestStreamedTextureDict(dict, false)
    return waitFor(function()
        return HasStreamedTextureDictLoaded(dict)
    end)
end

---@param dict string
---@return boolean
function Util.loadAnim(dict)
    if not DoesAnimDictExist(dict) then
        return false
    end
    RequestAnimDict(dict)
    return waitFor(function()
        return HasAnimDictLoaded(dict)
    end)
end

---@param model string
---@return integer? hash nil = not in the game or not loaded in time
function Util.loadModel(model)
    local hash = joaat(model)
    if not IsModelInCdimage(hash) then
        return nil
    end
    RequestModel(hash)
    if waitFor(function()
        return HasModelLoaded(hash)
    end) then
        return hash
    end
    return nil
end

---@param asset string
---@return boolean
function Util.loadFx(asset)
    RequestNamedPtfxAsset(asset)
    return waitFor(function()
        return HasNamedPtfxAssetLoaded(asset)
    end)
end

---@param build integer
---@return boolean the player's game is at least this build
function Util.hasBuild(build)
    return GetGameBuildNumber() >= build
end

---@param name string
---@param set? string sound set ('' = the default set)
function Util.sound(name, set)
    PlaySoundFrontend(-1, name, set or '', true)
end

---Stops and frees a sound id (nil is ignored).
---@param id integer?
function Util.stopSound(id)
    if id then
        StopSound(id)
        ReleaseSoundId(id)
    end
end

---One frame of a minigame: waits for the next frame, disables every control (push to talk stays) and hides the HUD
---unless the call keeps it (option hideHud, client/core/hud.lua). Called only while a minigame is on screen: nothing
---runs at rest.
---@param keep? integer[] controls that stay enabled (look around...)
function Util.frame(keep)
    Wait(0) -- frame: only while a minigame is on screen
    DisableAllControlActions(PLAYER)
    DisableAllControlActions(FRONTEND)
    EnableControlAction(PLAYER, PUSH_TO_TALK, true)
    if keep then
        for i = 1, #keep do
            EnableControlAction(PLAYER, keep[i], true)
        end
    end
    if MG.Hud.hideThisFrame then
        HideHudAndRadarThisFrame()
    end
end

---@param control integer
---@return boolean
function Util.pressed(control)
    return IsDisabledControlJustPressed(PLAYER, control)
end

---@param controls integer[]
---@return boolean any of them was just pressed
function Util.anyPressed(controls)
    for i = 1, #controls do
        if IsDisabledControlJustPressed(PLAYER, controls[i]) then
            return true
        end
    end
    return false
end

---The player quits: one of the minigame's own quit keys, or a cancel key given by the caller (opts.cancelKey).
---@param session MGSession
---@param controls integer[] the minigame's own quit keys
---@return boolean
function Util.quit(session, controls)
    return Util.anyPressed(controls) or Util.anyPressed(session.cancelKeys)
end

---Draws the key hints of the session, bottom right: the minigame's own (hints = true, def.hintSlots) or only the
---cancel key (hints = 'cancel'). Redrawn when the player switches between keyboard and pad or the stage of the game
---changes (session.hintStage). Call it after drawing the screen.
---@param session MGSession
function Util.drawHints(session)
    local help = session.help
    if not help then
        return
    end
    local keyboard = IsUsingKeyboard(PLAYER)
    local drawn = ('%s:%s'):format(keyboard and 'keyboard' or 'pad', tostring(session.hintStage))
    if drawn ~= session.hintsDrawn then
        session.hintsDrawn = drawn
        local slots = session.hintSlots and session.hintSlots(session, keyboard)
        Util.hints(help, slots or { { session.cancelHint, session.cancelText } })
    end
    DrawScaleformMovieFullscreen(help, 255, 255, 255, 255, 0)
end

---Fills the INSTRUCTIONAL_BUTTONS movie (bottom right key hints).
---@param movie integer
---@param slots { [1]: integer|integer[], [2]: string }[] control (or two controls) and text, first slot on the right
function Util.hints(movie, slots)
    Util.invoke(movie, 'CLEAR_ALL')
    Util.invoke(movie, 'SET_CLEAR_SPACE', 200)
    for i, slot in ipairs(slots) do
        local first = slot[1]
        ---@type integer[]
        local controls = type(first) == 'table' and first or { first }
        BeginScaleformMovieMethod(movie, 'SET_DATA_SLOT')
        ScaleformMovieMethodAddParamInt(i - 1)
        for j = #controls, 1, -1 do
            ScaleformMovieMethodAddParamTextureNameString(GetControlInstructionalButton(PLAYER, controls[j], true))
        end
        ScaleformMovieMethodAddParamTextureNameString(slot[2])
        EndScaleformMovieMethod()
    end
    Util.invoke(movie, 'DRAW_INSTRUCTIONAL_BUTTONS')
end

---Simple centred text (our own texts only).
---@param text string
---@param x number
---@param y number
---@param scale number
function Util.text(text, x, y, scale)
    SetTextFont(4)
    SetTextScale(scale, scale)
    SetTextColour(255, 255, 255, 230)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end
