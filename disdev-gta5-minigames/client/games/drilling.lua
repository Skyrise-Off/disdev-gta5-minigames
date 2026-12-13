-- DisDev GTA5 Minigames - GTA V minigames for FiveM scripts
-- By DisDev - Discord: https://discord.gg/DrSNm7w7tP - https://github.com/Skyrise-Off/disdev-gta5-minigames
-- MIT License - see LICENSE. Not affiliated with or endorsed by Rockstar Games or Take-Two Interactive.

-- Drilling (docs/minigames/drilling.md): the game's drill screen with the drill in the player's hands, its sound and
-- its sparks. Hold the left mouse button (right trigger) to spin the drill, push forward with W / S (left stick).
-- Too hot = the bit jams. Rules: shared/rules/drill.lua.
-- Styles: 'fleeca' (DRILLING movie, safety deposit boxes of The Fleeca Job), 'vault' (VAULT_DRILL, casino vault door)
-- and 'laser' (VAULT_LASER, casino vault door).
-- Options: style, seconds, jams, pins, animation (default true: the player holds the drill), texts,
-- plus the common options hints, cancelKey and onStart (docs/api.md).

local Util, Rules = MG.Util, MG.Rules.Drill

local PUSH, TRIGGER, QUIT = 31, 24, 73 -- move up/down (W/S, left stick), attack (left click, right trigger), X
local QUIT_ALT = 202 -- Escape
local QUITS = { QUIT, QUIT_ALT }
local LOOK_X, LOOK_Y = 1, 2
local KEY_FORWARD, KEY_BACK = 32, 33 -- what the hints show on a keyboard
local DEAD_ZONE = 0.1
local FRAME_MAX_S = 0.1 -- a long frame never counts for more
local HAND = 28422 -- bone the drill is held with

local STYLES = {
    fleeca = {
        movie = 'DRILLING',
        minBuild = 0,
        bottom = 0.775, -- where the hole of the movie ends
        dict = 'anim@heists@fleeca_bank@drilling',
        idle = 'drill_straight_idle',
        fail = 'drill_straight_fail',
        model = 'hei_prop_heist_drill',
        fx = 'fm_mission_controler', -- (sic) the game's asset name
        sparks = 'scr_drill_debris',
        smoke = 'scr_drill_overheat',
        soundSet = 'DLC_HEIST_FLEECA_SOUNDSET',
        loop = 'Drill',
        pinSound = 'Drill_Pin_Break',
        jamSound = 'Drill_Jam',
        banks = { 'DLC_MPHEIST\\HEIST_FLEECA_DRILL', 'DLC_MPHEIST\\HEIST_FLEECA_DRILL_2' },
    },
    vault = {
        movie = 'VAULT_DRILL',
        minBuild = 2060, -- The Diamond Casino Heist
        dict = 'anim_heist@hs3f@ig9_vault_drill@drill@',
        idle = 'drill_straight_idle',
        fail = 'drill_straight_fail',
        model = 'ch_prop_ch_heist_drill',
        fx = 'scr_ch_finale',
        sparks = 'scr_ch_finale_drill_sparks',
        smoke = 'scr_ch_finale_drill_overheat',
        soundSet = 'DLC_HEIST_FLEECA_SOUNDSET',
        loop = 'Drill',
        pinSound = 'Drill_Pin_Break',
        jamSound = 'Drill_Jam',
        banks = { 'DLC_MPHEIST\\HEIST_FLEECA_DRILL', 'DLC_MPHEIST\\HEIST_FLEECA_DRILL_2' },
        vault = true,
    },
    laser = {
        movie = 'VAULT_LASER',
        minBuild = 2060,
        dict = 'anim_heist@hs3f@ig9_vault_drill@laser_drill@',
        idle = 'drill_straight_idle',
        fail = 'drill_straight_fail',
        model = 'ch_prop_laserdrill_01a',
        fx = 'scr_ch_finale',
        sparks = 'scr_ch_finale_laser_sparks',
        smoke = 'scr_ch_finale_drill_overheat',
        soundSet = 'dlc_ch_heist_finale_laser_drill_sounds',
        loop = 'laser_drill',
        pinSound = 'laser_pin_break',
        jamSound = 'laser_overheat',
        banks = { 'DLC_HEIST3\\HEIST_FINALE_LASER_DRILL' },
        vault = true,
        laser = true,
    },
}

---@class DrillTools
---@field style table
---@field animated boolean
---@field prop integer?
---@field sound integer?
---@field fx integer?
---@field sparks boolean?
---@field clip string?

local tools = nil ---@type DrillTools?

---@param t DrillTools
---@param clip string
local function gesture(t, clip)
    if t.animated and clip ~= t.clip then
        t.clip = clip
        local loop = clip == t.style.idle
        TaskPlayAnim(PlayerPedId(), t.style.dict, clip, 4.0, -4.0, -1, loop and 1 or 2, 0.0, false, false, false)
    end
end

---The drill in the hands, its sounds and its sparks. What does not load is left out.
---@param t DrillTools
local function equip(t)
    local st = t.style
    t.animated = t.animated and Util.loadAnim(st.dict)
    if t.animated then
        gesture(t, st.idle)
        local hash = Util.loadModel(st.model)
        if hash then
            local ped = PlayerPedId()
            local c = GetEntityCoords(ped)
            local prop = CreateObjectNoOffset(hash, c.x, c.y, c.z, false, false, false)
            SetEntityCollision(prop, false, false)
            AttachEntityToEntity(
                prop,
                ped,
                GetPedBoneIndex(ped, HAND),
                0.0,
                0.0,
                0.0,
                0.0,
                0.0,
                0.0,
                true,
                true,
                false,
                false,
                2,
                true
            )
            SetModelAsNoLongerNeeded(hash)
            t.prop = prop
            Util.loadFx(st.fx)
        end
    end
    for _, bank in ipairs(st.banks) do
        RequestScriptAudioBank(bank, false)
    end
end

---@param t DrillTools
local function stopFx(t)
    if t.fx then
        StopParticleFxLooped(t.fx, false)
        t.fx, t.sparks = nil, nil
    end
end

---@param t DrillTools
---@param effect string
---@param sparks boolean?
local function startFx(t, effect, sparks)
    stopFx(t)
    if not t.prop or not HasNamedPtfxAssetLoaded(t.style.fx) then
        return
    end
    UseParticleFxAsset(t.style.fx)
    t.fx = StartParticleFxLoopedOnEntity(effect, t.prop, 0.0, -0.55, 0.0, 90.0, 90.0, 90.0, 0.8, false, false, false)
    t.sparks = sparks
end

---@param t DrillTools
---@param name string
local function oneShot(t, name)
    PlaySoundFromEntity(-1, name, PlayerPedId(), t.style.soundSet, false, 0)
end

---The sound and the sparks follow what the drill does.
---@param t DrillTools
---@param s DrillState
local function follow(t, s)
    if s.speed > 0.05 and not t.sound then
        t.sound = GetSoundId()
        PlaySoundFromEntity(t.sound, t.style.loop, PlayerPedId(), t.style.soundSet, false, 0)
    elseif s.speed <= 0.05 and t.sound then
        Util.stopSound(t.sound)
        t.sound = nil
    end
    if t.sound then
        SetVariableOnSound(t.sound, 'DrillState', s.drilling and 1.0 or 0.0)
        SetVariableOnSound(t.sound, 'DrillHeat', s.heat)
    end
    if s.drilling and not t.sparks then
        startFx(t, t.style.sparks, true)
    elseif not s.drilling and t.sparks then
        stopFx(t)
    end
end

---Everything is put away (also when the resource stops).
local function putAway()
    local t = tools
    if not t then
        return
    end
    tools = nil
    Util.stopSound(t.sound)
    stopFx(t)
    if t.prop and DoesEntityExist(t.prop) then
        DeleteEntity(t.prop)
    end
    if t.animated then
        ClearPedTasks(PlayerPedId())
        RemoveAnimDict(t.style.dict)
    end
    RemoveNamedPtfxAsset(t.style.fx)
    for _, bank in ipairs(t.style.banks) do
        ReleaseNamedScriptAudioBank(bank)
    end
end

---Sends the state to the movie of the style.
---@param movie integer
---@param st table
---@param s DrillState
local function show(movie, st, s)
    if st.vault then
        -- the casino vault: as the game's scripts call it every frame (docs/minigames/drilling.md)
        Util.invoke(movie, 'SET_POSITION', 1.0, 0.725)
        Util.invoke(movie, 'SET_NUM_DISCS', #s.pins + 0.0)
        Util.invoke(movie, 'SET_SPEED', s.speed * 0.79)
        if st.laser then
            Util.invoke(movie, 'SET_LASER_VISIBLE', s.speed > 0.01)
            Util.invoke(movie, 'SET_LASER_WIDTH', s.speed + 0.0)
        end
        Util.invoke(movie, 'SET_DRILL_POSITION', s.bit + 0.0)
        Util.invoke(movie, 'SET_TEMPERATURE', s.heat + 0.0)
        Util.invoke(movie, 'SET_HOLE_DEPTH', math.max(0.0, s.depth - 0.09))
    else
        Util.invoke(movie, 'SET_SPEED', s.speed + 0.0)
        Util.invoke(movie, 'SET_DRILL_POSITION', s.bit * st.bottom)
        Util.invoke(movie, 'SET_TEMPERATURE', s.heat + 0.0)
        Util.invoke(movie, 'SET_HOLE_DEPTH', s.depth * st.bottom)
    end
end

---@return number push 1 = forward, -1 = back
local function pushed()
    local push = -GetDisabledControlNormal(Util.PLAYER, PUSH)
    return math.abs(push) > DEAD_ZONE and push or 0.0
end

---@param help integer?
---@param session MGSession
---@param texts table
---@param keyboard boolean
local function hints(help, session, texts, keyboard)
    if not help then
        return
    end
    Util.hints(help, {
        { session.cancelHint, texts.hintCancel },
        { TRIGGER, texts.hintSpeed },
        { keyboard and { KEY_FORWARD, KEY_BACK } or PUSH, texts.hintPush },
    })
end

---@param movie integer
---@param help integer? the full key hints (hints = true)
---@param t DrillTools
---@param opts table
---@param session MGSession
---@return string result
local function drill(movie, help, t, opts, session)
    local st = t.style
    local s = Rules.new({ seconds = opts.seconds, jams = opts.jams, pins = opts.pins })
    if st.vault then
        Util.invoke(movie, 'REVEAL')
    end
    local keyboard = nil
    while not session.cancelled do
        Util.frame({ LOOK_X, LOOK_Y })
        if Util.quit(session, QUITS) then
            return 'cancelled'
        end
        if help and IsUsingKeyboard(Util.PLAYER) ~= keyboard then
            keyboard = IsUsingKeyboard(Util.PLAYER)
            hints(help, session, opts.texts, keyboard)
        end
        local dt = math.min(FRAME_MAX_S, GetFrameTime())
        local push, spin = pushed(), IsDisabledControlPressed(Util.PLAYER, TRIGGER)
        if spin or push ~= 0.0 then
            MG.start(session)
        end
        local event = Rules.step(s, dt, push, spin)
        show(movie, st, s)
        follow(t, s)
        DrawScaleformMovieFullscreen(movie, 255, 255, 255, 255, 0)
        if help then
            DrawScaleformMovieFullscreen(help, 255, 255, 255, 255, 0)
        end
        Util.drawHints(session)
        if event == 'won' then
            oneShot(t, st.pinSound)
            return 'success'
        elseif event == 'lost' then
            oneShot(t, st.jamSound)
            return 'failed'
        elseif event == 'pin' then
            oneShot(t, st.pinSound)
        elseif event == 'jam' then
            oneShot(t, st.jamSound)
            startFx(t, st.smoke)
        end
        local clip = s.locked > 0.0 and st.fail or st.idle
        if clip ~= t.clip and clip == st.idle then
            stopFx(t)
        end
        gesture(t, clip)
    end
    return 'cancelled'
end

MG.register('drilling', {
    minBuild = 0,
    cancelHint = QUIT,
    keepsHud = true, -- played in the world with the drill in the hands: the HUD stays unless the call hides it
    play = function(opts, session)
        local st = STYLES[opts.style] or STYLES.fleeca
        if not Util.hasBuild(st.minBuild) then
            return 'unavailable'
        end
        local movie = Util.loadMovie(st.movie)
        if not movie then
            return 'unavailable'
        end
        local help = opts.hints == true and Util.loadMovie(Util.HELP) or nil -- 'cancel' and false: see session.lua
        tools = { style = st, animated = opts.animation ~= false }
        local ok, result = pcall(function()
            equip(tools)
            return drill(movie, help, tools, opts, session)
        end)
        putAway()
        SetScaleformMovieAsNoLongerNeeded(movie)
        if help then
            SetScaleformMovieAsNoLongerNeeded(help)
        end
        if not ok then
            error(result, 0)
        end
        return result
    end,
    cleanup = putAway,
})
