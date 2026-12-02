-- vanta-doorlock client: puts nearby doors in GTA's door system and applies the states the server sends,
-- shows the door prompt / target options, and asks the server to lock, unlock, pick or ram a door.
-- It decides nothing: the server checks every request and broadcasts the result.

local nearby = {}       -- [id] = true: doors registered in the door system right now
local zones = {}        -- [id] = zone name (vanta-target)
local closest = {}      -- { id, data, distance }
local lastScan = nil
local scannedAt = 0
local busy = false      -- lockpicking or ramming
local synced = false
local myServerId = GetPlayerServerId(PlayerId())

local function playerData() return Core.Functions.GetPlayerData() or {} end

local function door(id) return Config.DoorList[id] end

-- ── GTA door system ────────────────────────────────────────────────────────

local function partHash(id, k) return k and ('vdl_%s_%d'):format(id, k) or ('vdl_%s'):format(id) end

local function parts(id, data)
    if data.doors then
        local list = {}
        for k, v in ipairs(data.doors) do list[k] = { hash = partHash(id, k), model = v.objName or v.objHash, coords = v.objCoords, src = v } end
        return list
    end
    return { { hash = partHash(id), model = data.objName or data.objHash, coords = data.objCoords, src = data } }
end

local function modelOf(m) return type(m) == 'string' and joaat(m) or m end

local function sliding(data)
    local t = data.doorType
    return t == 'sliding' or t == 'garage' or t == 'doublesliding'
end

--- Applies the lock state to a registered door. Locking forces it shut first (state 4), then locks it.
local function apply(id)
    local data = door(id)
    if not data or not nearby[id] then return end
    for _, p in ipairs(parts(id, data)) do
        if IsDoorRegisteredWithSystem(p.hash) then
            if sliding(data) then
                DoorSystemSetAutomaticRate(p.hash, data.doorRate or 1.0, false, false)
                DoorSystemSetAutomaticDistance(p.hash, data.locked and 0.0 or 30.0, false, false)
            end
            if data.locked then
                DoorSystemSetDoorState(p.hash, 4, false, false)
                DoorSystemSetDoorState(p.hash, 1, false, false)
            else
                DoorSystemSetDoorState(p.hash, 0, false, false)
            end
        end
    end
end

--- The prompt / target spot: the config's textCoords, else guessed from the door models in the world.
local function textCoords(id, data)
    if data.textCoords then return data.textCoords end
    if data._text then return data._text end
    local ps = parts(id, data)
    if #ps == 2 then
        local a, b = ps[1].coords, ps[2].coords
        data._text = vector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
    else
        local p = ps[1]
        local obj = p.src._object
        if obj and DoesEntityExist(obj) and not sliding(data) then
            local min, max = GetModelDimensions(GetEntityModel(obj))
            local dx = max.x - min.x
            if math.abs(max.y - min.y) >= 1 then dx = max.y - min.y end
            data._text = GetOffsetFromEntityInWorldCoords(obj, (data.fixText and 1 or -1) * dx / 2, 0.0, 0.0)
        else
            data._text = p.coords
        end
        if sliding(data) and obj and DoesEntityExist(obj) and GetEntityHeightAboveGround(obj) < 1 then
            data._text = vector3(data._text.x, data._text.y, data._text.z + 1.6)
        end
    end
    return data._text
end

--- Client-side guess of access, only to choose what to show. The server checks for real.
local function maybeAllowed(data)
    if data.items then return true end
    return Doors.Allowed(data, playerData())
end

local function toggle(id, locked, remote)
    TriggerServerEvent('vanta-doorlock:server:Toggle', id, locked, remote == true)
end

local function addZone(id, data)
    if not Config.UseTarget or zones[id] or data.hideLabel then return end
    local name = 'vanta-doorlock:' .. tostring(id)
    local radius = (sliding(data) or Doors.Distance(data) > 5) and 2.5 or 1.0
    exports['vanta-target']:AddCircleZone(name, textCoords(id, data), radius, { name = name, useZ = true }, {
        options = {
            {
                icon = 'fas fa-door-open', label = Lang:t('target.unlock'),
                action = function() toggle(id, false) end,
                canInteract = function() return data.locked and not data.cantUnlock and maybeAllowed(data) end,
            },
            {
                icon = 'fas fa-door-closed', label = Lang:t('target.lock'),
                action = function() toggle(id, true) end,
                canInteract = function() return not data.locked and maybeAllowed(data) end,
            },
        },
        distance = Doors.Distance(data),
    })
    zones[id] = name
end

local function removeZone(id)
    if zones[id] then exports['vanta-target']:RemoveZone(zones[id]) end
    zones[id] = nil
end

--- Registers doors within 40 m with the door system (and removes the far ones).
local function scan()
    local here = GetEntityCoords(PlayerPedId())
    lastScan = here
    for id, data in pairs(Config.DoorList) do
        local center = Doors.Center(data)
        local near = center and #(here - center) < 40.0
        if near and not nearby[id] then
            local found = true
            for _, p in ipairs(parts(id, data)) do
                local c = p.coords
                local radius = sliding(data) and 5.0 or 1.0
                local obj = GetClosestObjectOfType(c.x, c.y, c.z, radius, modelOf(p.model), false, false, false)
                if obj and obj ~= 0 then
                    p.src._object = obj
                    -- the entity's own coords are what the door system matches on
                    local at = GetEntityCoords(obj)
                    if not IsDoorRegisteredWithSystem(p.hash) then
                        AddDoorToSystem(p.hash, modelOf(p.model), at.x, at.y, at.z, false, false, false)
                    end
                else
                    found = false
                end
            end
            if found then
                nearby[id] = true
                apply(id)
                addZone(id, data)
            end
        elseif not near and nearby[id] then
            for _, p in ipairs(parts(id, data)) do
                if IsDoorRegisteredWithSystem(p.hash) then RemoveDoorFromSystem(p.hash) end
                p.src._object = nil
            end
            nearby[id] = nil
            data._text = nil
            removeZone(id)
        end
    end
end

-- ── Sync with the server ───────────────────────────────────────────────────

local function sync()
    local result = Core.Functions.TriggerCallback('vanta-doorlock:server:GetStates')
    if type(result) ~= 'table' then return end
    for id, data in pairs(result.created or {}) do
        if not Config.DoorList[id] then Config.DoorList[id] = data end
    end
    Doors.Index()
    for id, locked in pairs(result.states or {}) do
        local data = door(id)
        if data then data.locked = locked end
    end
    synced = true
    for id in pairs(nearby) do apply(id) end
end

RegisterNetEvent('Vanta:Client:OnPlayerLoaded', function()
    myServerId = GetPlayerServerId(PlayerId())
    sync()
end)

AddEventHandler('onResourceStart', function(name)
    if name == GetCurrentResourceName() and LocalPlayer.state.isLoggedIn then sync() end
end)

local function playSound(data, by)
    if not Config.EnableSounds then return end
    local here = GetEntityCoords(PlayerPedId())
    local origin = data.textCoords or data._text or Doors.Center(data)
    if data.audioRemote and by and by ~= 0 then
        local player = GetPlayerFromServerId(by)
        if player ~= -1 then origin = GetEntityCoords(GetPlayerPed(player)) end
    end
    local distance = #(here - origin)
    if distance > 10.0 then return end
    local sound = data.locked and data.audioLock or data.audioUnlock
    if not sound then
        sound = data.audioRemote and { file = 'button-remote.ogg', volume = 0.08 } or { file = 'door-bolt-4.ogg', volume = 0.1 }
    end
    SendNUIMessage({ action = 'audio', file = sound.file or sound['file'], volume = sound.volume, distance = distance, sfx = GetProfileSetting(300) })
end

local function keycardAnim()
    if not Config.EnableAnimation then return end
    CreateThread(function()
        local ped = PlayerPedId()
        if not Util.LoadAnimDict('anim@heists@keycard@') then return end
        TaskPlayAnim(ped, 'anim@heists@keycard@', 'exit', 8.0, 1.0, -1, 48, 0, false, false, false)
        Wait(550)
        StopAnimTask(ped, 'anim@heists@keycard@', 'exit', 1.0)
    end)
end

-- The server changed a door: apply it (it's the only place states come from).
RegisterNetEvent('vanta-doorlock:client:setState', function(id, locked, by, sounds, anim)
    local data = door(id)
    if not data then return end
    data.locked = locked
    if anim and by == myServerId then keycardAnim() end
    apply(id)
    if sounds and nearby[id] then playSound(data, by) end
end)

RegisterNetEvent('vanta-doorlock:client:newDoorAdded', function(data, id)
    if type(data) ~= 'table' then return end
    Config.DoorList[id] = data
    Doors.Index()
    lastScan = nil -- scan again now
end)

-- ── Prompt and keys ────────────────────────────────────────────────────────

local shownText = nil

local function showText(text)
    if text == shownText then return end
    shownText = text
    if text then exports['vanta-core']:DrawText(text, 'left') else exports['vanta-core']:HideText() end
end

local function promptFor(data)
    if data.hideLabel then return nil end
    if not Config.UseTarget and maybeAllowed(data) and not (data.cantUnlock and data.locked) then
        if Config.UseDoorLabelText and data.doorLabel then return '[E] ' .. data.doorLabel end
        return Lang:t(data.locked and 'general.locked_button' or 'general.unlocked_button')
    end
    if not Config.UseTarget or Config.ShowStatus then
        if Config.UseDoorLabelText and data.doorLabel then return data.doorLabel end
        return Lang:t(data.locked and 'general.locked' or 'general.unlocked')
    end
    return nil
end

CreateThread(function()
    if Config.UseTarget then while GetResourceState('vanta-target') ~= 'started' do Wait(100) end end
    while true do
        local sleep = 250
        if LocalPlayer.state.isLoggedIn then
            if not synced then sync() end
            local here = GetEntityCoords(PlayerPedId())
            if not lastScan or #(here - lastScan) > 10.0 or GetGameTimer() - scannedAt > 2000 then scannedAt = GetGameTimer() scan() end
            local best, bestDist
            for id in pairs(nearby) do
                local data = door(id)
                local d = data and #(here - textCoords(id, data))
                if d and d <= Doors.Distance(data) and (not bestDist or d < bestDist) then best, bestDist = id, d end
            end
            closest = best and { id = best, data = door(best), distance = bestDist } or {}
            if busy or IsPauseMenuActive() then showText(nil) else showText(best and promptFor(door(best)) or nil) end
        end
        Wait(sleep)
    end
end)

local function canAct()
    local m = playerData().metadata or {}
    return not (m.isdead or m.inlaststand or m.ishandcuffed) and not busy
end

RegisterCommand('toggledoorlock', function()
    if Config.UseTarget or not closest.id or not canAct() then return end
    local data = closest.data
    if data.cantUnlock and data.locked then return end
    toggle(closest.id, not data.locked)
end, false)
TriggerEvent('chat:removeSuggestion', '/toggledoorlock')
RegisterKeyMapping('toggledoorlock', Lang:t('general.keymapping_description'), 'keyboard', 'E')

local function cameraHit(distance)
    local rot, cam = GetGameplayCamRot(2), GetGameplayCamCoord()
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local to = cam + dir * distance
    local _, hit, at = GetShapeTestResult(StartShapeTestRay(cam.x, cam.y, cam.z, to.x, to.y, to.z, -1, PlayerPedId(), 0))
    return hit == 1, at
end

RegisterCommand('remotetriggerdoor', function()
    if not canAct() then return end
    local hit, at = cameraHit(Config.RemoteTriggerDistance)
    if not hit then return end
    local best, bestDist
    for id in pairs(nearby) do
        local data = door(id)
        if data.remoteTrigger then
            local d = #(at - textCoords(id, data))
            if d < math.max(Doors.Distance(data), Config.RemoteTriggerMinDistance) and (not bestDist or d < bestDist) then best, bestDist = id, d end
        end
    end
    if not best then return end
    local data = door(best)
    if data.cantUnlock and data.locked then return end
    toggle(best, not data.locked, true)
end, false)
TriggerEvent('chat:removeSuggestion', '/remotetriggerdoor')
RegisterKeyMapping('remotetriggerdoor', Lang:t('general.keymapping_remotetriggerdoor'), 'keyboard', 'H')

-- ── Skill check (copied from vanta-vehiclekeys) ────────────────────────────

local skillPromise = nil

local function skillCheck(difficulty)
    skillPromise = promise.new()
    SetNuiFocus(true, false)
    SendNUIMessage({ action = 'skill', difficulty = difficulty })
    local ok = Citizen.Await(skillPromise)
    SetNuiFocus(false, false)
    skillPromise = nil
    return ok == true
end

RegisterNUICallback('skillDone', function(data, cb)
    cb({})
    if skillPromise then skillPromise:resolve(type(data) == 'table' and data.success == true) end
end)

-- ── Lockpicking ────────────────────────────────────────────────────────────
-- vanta-smallresources sends this for every lockpick use, and vehicle keys, store and house robberies
-- listen too: only act when standing at a locked door that can be picked.

local function pickableDoor()
    local here = GetEntityCoords(PlayerPedId())
    local best, bestDist
    for id in pairs(nearby) do
        local data = door(id)
        if (data.pickable or data.lockpick) and data.locked then
            local d = #(here - textCoords(id, data))
            if d <= Doors.Distance(data) + 0.5 and (not bestDist or d < bestDist) then best, bestDist = id, d end
        end
    end
    return best
end

RegisterNetEvent('lockpicks:UseLockpick', function(isAdvanced)
    if not canAct() then return end
    local id = pickableDoor()
    if not id then return end
    busy = true
    local duration, difficulty = Core.Functions.TriggerCallback('vanta-doorlock:server:StartPick', id, isAdvanced == true)
    if not duration then busy = false return end
    local ped = PlayerPedId()
    local c = textCoords(id, door(id))
    TaskTurnPedToFaceCoord(ped, c.x, c.y, c.z, 800)
    local started = GetGameTimer()
    local success = skillCheck(difficulty or 'medium')
    local left = duration - (GetGameTimer() - started)
    if left > 0 then Wait(left) end
    TriggerServerEvent('vanta-doorlock:server:FinishPick', success)
    busy = false
end)

-- ── Stormram (the server starts it after checking job, duty, item and door) ─

RegisterNetEvent('vanta-doorlock:client:StormRam', function(id, duration)
    if busy then return TriggerServerEvent('vanta-doorlock:server:Cancel') end
    busy = true
    local data = door(id)
    if data then
        local c = textCoords(id, data)
        TaskTurnPedToFaceCoord(PlayerPedId(), c.x, c.y, c.z, 800)
    end
    Util.Progress({
        name = 'vanta_doorlock_ram',
        label = Lang:t('progress.ramming'),
        duration = duration,
        anim = { dict = 'missprologuemcs_1', clip = 'kick_down_player_zero', flags = 1 },
        disableMovement = true,
    }, function()
        busy = false
        TriggerServerEvent('vanta-doorlock:server:FinishRam')
    end, function()
        busy = false
        TriggerServerEvent('vanta-doorlock:server:Cancel')
    end)
end)

-- ── Debug ──────────────────────────────────────────────────────────────────

local function draw3d(c, text)
    local onScreen, x, y = World3dToScreen2d(c.x, c.y, c.z)
    if not onScreen then return end
    SetTextScale(0.35, 0.35)
    SetTextFont(4)
    SetTextColour(255, 255, 255, 230)
    SetTextOutline()
    SetTextCentre(true)
    BeginTextCommandDisplayText('STRING')
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end

RegisterNetEvent('vanta-doorlock:client:ToggleDoorDebug', function()
    Config.DoorDebug = not Config.DoorDebug
    if not Config.DoorDebug then return end
    CreateThread(function()
        while Config.DoorDebug do
            for id in pairs(nearby) do
                local data = door(id)
                draw3d(textCoords(id, data), ('%s%s (%s)'):format(tostring(id), data.alias and (' #' .. data.alias) or '', data.locked and 'locked' or 'open'))
            end
            Wait(0)
        end
    end)
end)

-- ── Exports (qb-doorlock names) ────────────────────────────────────────────

exports('GetClosestDoor', function() return closest end)
exports('GetNearbyDoors', function() return nearby end)
exports('GetDoorList', function() return Config.DoorList end)
exports('GetDoorStates', function()
    local states = {}
    for id, data in pairs(Config.DoorList) do states[id] = data.locked == true end
    return states
end)

AddEventHandler('onResourceStop', function(name)
    if name ~= GetCurrentResourceName() then return end
    showText(nil)
    if skillPromise then SetNuiFocus(false, false) end
    for id in pairs(zones) do removeZone(id) end
end)

-- for the door creator (client/creator.lua)
DoorClient = { IsBusy = function() return busy end, SetBusy = function(v) busy = v end, Rescan = function() lastScan = nil end }
