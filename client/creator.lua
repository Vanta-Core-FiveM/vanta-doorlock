-- The door creator (/newdoor, admins only: the server checks the command and the save). A Vanta form asks
-- for the door's settings, then you look at the door(s) and press E. The server validates and writes it.

local last = {}     -- the form's last values (Config.SaveDoorDialog)
local open = false

local PICK_KEY, CANCEL_KEY = 38, 73 -- E, X

local function lookAt()
    local rot, cam = GetGameplayCamRot(2), GetGameplayCamCoord()
    local rx, rz = math.rad(rot.x), math.rad(rot.z)
    local dir = vector3(-math.sin(rz) * math.abs(math.cos(rx)), math.cos(rz) * math.abs(math.cos(rx)), math.sin(rx))
    local to = cam + dir * 30.0
    local ray = StartShapeTestLosProbe(cam.x, cam.y, cam.z, to.x, to.y, to.z, 16, PlayerPedId(), 0) -- 16: objects
    local result, hit, entity
    repeat
        result, hit, _, _, entity = GetShapeTestResult(ray)
        Wait(0)
    until result ~= 1
    if hit == 1 and entity and entity ~= 0 and GetEntityType(entity) == 3 then return entity end
    return nil
end

--- Lets the admin pick a door object. Returns entity, coords, model, heading or nil if cancelled.
local function pickDoor(hint, skip)
    local outlined = nil
    local picked = nil
    while true do
        local entity = lookAt()
        if entity ~= outlined then
            if outlined then SetEntityDrawOutline(outlined, false) end
            if entity then SetEntityDrawOutline(entity, true) end
            outlined = entity
        end
        local text = hint
        if entity then
            local c = GetEntityCoords(entity)
            text = ('%s · %d · %.1f, %.1f, %.1f'):format(hint, GetEntityModel(entity), c.x, c.y, c.z)
        end
        exports['vanta-core']:DrawText(text, 'left')
        if IsControlJustPressed(0, CANCEL_KEY) then break end
        if entity and entity ~= skip and IsControlJustPressed(0, PICK_KEY) then picked = entity break end
    end
    if outlined then SetEntityDrawOutline(outlined, false) end
    exports['vanta-core']:HideText()
    if not picked then return nil end
    return picked, GetEntityCoords(picked), GetEntityModel(picked), GetEntityHeading(picked)
end

RegisterNetEvent('vanta-doorlock:client:addNewDoor', function()
    if open or DoorClient.IsBusy() then return end
    open = true
    SetNuiFocus(true, true)
    SendNUIMessage({ action = 'creator', open = true, values = Config.SaveDoorDialog and last or {} })
end)

RegisterNUICallback('creatorClose', function(_, cb)
    cb({})
    open = false
    SetNuiFocus(false, false)
end)

RegisterNUICallback('creatorSubmit', function(form, cb)
    cb({})
    open = false
    SetNuiFocus(false, false)
    if type(form) ~= 'table' then return end
    last = form
    local id = tostring(form.configfile) .. '-' .. tostring(form.dooridentifier)
    if Config.DoorList[id] then return Util.Notify(Lang:t('creator.exists', { id = id }), 'error') end
    CreateThread(function()
        DoorClient.SetBusy(true)
        local double = form.doortype == 'double' or form.doortype == 'doublesliding'
        local payload = {
            configfile = form.configfile, dooridentifier = form.dooridentifier, doorlabel = form.doorlabel,
            doortype = form.doortype, job = form.job, jobGrade = form.jobGrade, gang = form.gang,
            gangGrade = form.gangGrade, cid = form.cid, item = form.item, distance = form.distance,
            locked = form.locked, pickable = form.pickable, cantunlock = form.cantunlock, hidelabel = form.hidelabel,
        }
        local first, c1, m1, h1 = pickDoor(Lang:t('creator.aim'))
        if not first then return DoorClient.SetBusy(false) end
        if double then
            Wait(200)
            local second, c2, m2, h2 = pickDoor(Lang:t('creator.aim_second'), first)
            if not second then return DoorClient.SetBusy(false) end
            if second == first then DoorClient.SetBusy(false) return Util.Notify(Lang:t('creator.same_entity'), 'error') end
            payload.model, payload.coords, payload.heading = { m1, m2 }, { c1, c2 }, { h1, h2 }
        else
            payload.model, payload.coords, payload.heading = m1, c1, h1
        end
        local models = type(payload.model) == 'table' and payload.model or { payload.model }
        local spots = type(payload.coords) == 'table' and payload.coords.x == nil and payload.coords or { payload.coords }
        for i = 1, #models do
            if not models[i] or models[i] == 0 then DoorClient.SetBusy(false) return Util.Notify(Lang:t('creator.door_not_found'), 'error') end
            if DoorSystemFindExistingDoor(spots[i].x, spots[i].y, spots[i].z, models[i]) then
                DoorClient.SetBusy(false)
                return Util.Notify(Lang:t('creator.door_registered'), 'error')
            end
        end
        DoorClient.SetBusy(false)
        TriggerServerEvent('vanta-doorlock:server:SaveNewDoor', payload)
    end)
end)
