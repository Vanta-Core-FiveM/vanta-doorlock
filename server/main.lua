-- vanta-doorlock server. It owns every door's state and decides every change. Clients only ask:
-- the server checks distance (from the door's config coords), access (job, grade, duty, gang, citizenid,
-- items in the inventory), rate limits and timing, rolls the lockpick chances itself, and then tells every
-- client the new state. Server scripts can change doors directly (they are trusted).

Core = exports['vanta-core']:GetCoreObject()

local DL = {}
DoorLock = DL -- for the tests

local created = {}   -- [id] = door: doors added with /newdoor since the resource started
local defaults = {}  -- [id] = locked at start, for the saved states
local autoTokens = {} -- [id] = n: the latest autolock timer for a door (older timers do nothing)
local pending = {}   -- [src] = { kind = 'pick'|'ram', id, startedAt, duration, item }
local cooldown = {}  -- [src] = { [kind] = ms }
local lastRequest = {} -- [src] = ms
local requests = {}  -- [src] = { start = ms, count = n }
local dirty = false

local function now() return GetGameTimer() end

local function warn(msg, ...)
    if Config.Warnings then print(('^3[vanta-doorlock] ' .. msg .. '^0'):format(...)) end
end

local function notify(src, key, kind, subs)
    if not src or src == 0 then return end
    Core.Functions.Notify(src, Lang:t(key, subs), kind or 'primary')
end

local function who(src)
    return ('%s (%s)'):format(GetPlayerName(src) or '?', tostring(src))
end

local function inventory()
    local name = Core.Config and Core.Config.Integrations and Core.Config.Integrations.Inventory or 'vanta-inventory'
    if GetResourceState(name) ~= 'started' then return nil end
    return exports[name]
end

local function hasItem(src, item, amount)
    local inv = inventory()
    if not inv then return false end
    local ok, has = pcall(function() return inv:HasItem(src, item, amount or 1) end)
    return ok and has == true
end

local function removeItem(src, item, amount, reason)
    local inv = inventory()
    if not inv then return false end
    local ok, done = pcall(function() return inv:RemoveItem(src, item, amount or 1, false, reason) end)
    if ok and done ~= false then
        TriggerClientEvent('vanta-inventory:client:ItemBox', src, Core.Shared.Items[item], 'remove')
        return true
    end
    return false
end

for id, door in pairs(Config.DoorList) do defaults[id] = door.locked == true end

-- ── State ──────────────────────────────────────────────────────────────────

--- Changes a door and tells everyone. Trusted: only call it after the checks (or from server code).
--- info: { by = player id or nil, sounds = bool, anim = bool }
function DL.SetState(id, locked, info)
    info = info or {}
    local door, real = Doors.Get(id)
    if not door or type(locked) ~= 'boolean' then return false end
    door.locked = locked
    dirty = true
    autoTokens[real] = (autoTokens[real] or 0) + 1 -- any change cancels a pending autolock
    local by = tonumber(info.by) or 0
    TriggerClientEvent('vanta-doorlock:client:setState', -1, real, locked, by, info.sounds ~= false, info.anim == true)
    TriggerEvent('vanta-doorlock:server:DoorChanged', real, locked, by ~= 0 and by or nil, door.alias)
    if not locked and tonumber(door.autoLock) then
        local token = autoTokens[real]
        SetTimeout(tonumber(door.autoLock), function()
            if autoTokens[real] == token and not door.locked then DL.SetState(real, true, { sounds = true }) end
        end)
    end
    return true
end

function DL.GetState(id)
    local door = Doors.Get(id)
    if not door then return nil end
    return door.locked == true
end

-- ── Checks ─────────────────────────────────────────────────────────────────

local function isServer(src)
    return src == nil or src == '' or tonumber(src) == 0
end

--- Is the player's ped within the door's distance (+ extra), measured on the server from the config coords?
function DL.Near(src, door, extra)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return false end
    local here = GetEntityCoords(ped)
    local reach = Doors.Distance(door) + Config.DistanceSlack + (extra or 0)
    local best = math.huge
    local center = Doors.Center(door)
    if center then best = #(here - center) end
    if door.objCoords then best = math.min(best, #(here - door.objCoords)) end
    for _, part in ipairs(door.doors or {}) do
        if part.objCoords then best = math.min(best, #(here - part.objCoords)) end
    end
    return best <= reach
end

local function incapacitated(Player)
    local m = Player.PlayerData.metadata or {}
    return m.isdead or m.inlaststand or m.ishandcuffed
end

--- Items a door asks for. Consumable ones (Config.Consumables) are used up when the door opens.
local function checkItems(src, door)
    local list = Doors.Items(door)
    if #list == 0 then return false end
    local held = {}
    for _, item in ipairs(list) do if hasItem(src, item, 1) then held[#held + 1] = item end end
    if door.needsAllItems == false then
        if #held == 0 then return false end
        held = { held[1] }
    elseif #held < #list then
        return false
    end
    for _, item in ipairs(held) do
        local amount = Config.Consumables[item]
        if amount then removeItem(src, item, amount, 'vanta-doorlock:door') end
    end
    return true
end

--- May this player lock / unlock this door?
function DL.CanUse(src, door)
    local Player = Core.Functions.GetPlayer(src)
    if not Player then return false end
    if Doors.Allowed(door, Player.PlayerData) then return true end
    if Config.AdminAccess and Core.Functions.HasPermission(src, Config.AdminPermission) then
        warn('%s opened a door with admin access', who(src))
        return true
    end
    return checkItems(src, door)
end

--- Too many requests? (one every Config.ToggleCooldown ms, and Config.RateLimit.count per window)
function DL.RateLimited(src)
    local t = now()
    local last = lastRequest[src]
    if last and t - last < Config.ToggleCooldown then return true end
    lastRequest[src] = t
    local r = requests[src]
    if not r or t - r.start > Config.RateLimit.window then
        r = { start = t, count = 0 }
        requests[src] = r
    end
    r.count = r.count + 1
    if r.count > Config.RateLimit.count then
        if r.count == Config.RateLimit.count + 1 then warn('%s is sending too many door requests', who(src)) end
        return true
    end
    return false
end

--- A player asks to lock or unlock a door. Returns true if it changed.
--- opts.remote: aimed from a distance (only doors with remoteTrigger).
function DL.Request(src, id, locked, opts)
    opts = opts or {}
    if DL.RateLimited(src) then return false end
    local door, real = Doors.Get(id)
    if not door then
        warn('%s asked for a door that does not exist (%s)', who(src), tostring(id))
        return false
    end
    if type(locked) ~= 'boolean' then return false end
    local Player = Core.Functions.GetPlayer(src)
    if not Player or incapacitated(Player) then return false end
    local extra = (opts.remote and door.remoteTrigger) and Config.RemoteTriggerDistance or 0
    if not DL.Near(src, door, extra) then
        warn('%s is too far from door %s', who(src), tostring(real))
        return false
    end
    if door.cantUnlock and not locked then
        notify(src, 'notify.cant_unlock', 'error')
        return false
    end
    if not DL.CanUse(src, door) then
        warn('%s tried door %s without access', who(src), tostring(real))
        notify(src, 'notify.no_access', 'error')
        return false
    end
    return DL.SetState(real, locked, { by = src, sounds = true, anim = not opts.remote })
end

-- ── Events ─────────────────────────────────────────────────────────────────

-- Our own client asks here.
RegisterNetEvent('vanta-doorlock:server:Toggle', function(id, locked, remote)
    DL.Request(source, id, locked, { remote = remote == true })
end)

-- qb-doorlock's event. From server code (TriggerEvent: source is nil, '' or 0) it is trusted and keeps
-- qb's arguments: (door, locked, src, usedLockpick, unlockAnyway, enableSounds, enableAnimation, sentSource).
-- From a client every extra argument is ignored and the request gets the full checks.
RegisterNetEvent('qb-doorlock:server:updateState', function(doorID, locked, _, _, _, enableSounds, enableAnimation, sentSource)
    local src = source
    if isServer(src) then
        if not DL.SetState(doorID, locked, { by = sentSource, sounds = enableSounds ~= false, anim = enableAnimation == true }) then
            warn('a server script asked for door %s, which does not exist', tostring(doorID))
        end
        return
    end
    DL.Request(src, doorID, locked)
end)

-- Everything a client needs when it joins (or the resource restarts): every door's state and new doors.
Core.Functions.CreateCallback('vanta-doorlock:server:GetStates', function(_, cb)
    local states = {}
    for id, door in pairs(Config.DoorList) do states[id] = door.locked == true end
    cb({ states = states, created = created })
end)

-- ── Timed actions: lockpicking and the stormram ────────────────────────────

local function busyOrCooling(src, kind, wait)
    if pending[src] then return true end
    cooldown[src] = cooldown[src] or {}
    local last = cooldown[src][kind]
    if last and now() - last < wait then return true end
    return false
end

local function alert(src, door)
    if math.random() > (Config.Lockpick.AlertChance or 0) then return end
    TriggerEvent(Config.Lockpick.PoliceAlertEvent, src, Lang:t('alert.lockpick'), Doors.Center(door))
end

--- Starts picking a door. Returns the minimum time in ms and the skill check difficulty, or nil.
function DL.StartPick(src, id, advanced)
    local door, real = Doors.Get(id)
    if not door or not (door.pickable or door.lockpick) or not door.locked then return nil end
    local Player = Core.Functions.GetPlayer(src)
    if not Player or incapacitated(Player) then return nil end
    if not DL.Near(src, door) then return nil end
    local item = advanced == true and 'advancedlockpick' or 'lockpick'
    if not hasItem(src, item, 1) then return nil end
    if busyOrCooling(src, 'pick', Config.Lockpick.Cooldown) then return nil end
    cooldown[src].pick = now()
    pending[src] = { kind = 'pick', id = real, startedAt = now(), duration = Config.Lockpick.MinTime, item = item }
    return Config.Lockpick.MinTime, Config.Lockpick.Difficulty[item] or 'medium'
end

--- Finishes it. The skill check result comes from the client; everything else is checked again here.
function DL.FinishPick(src, success)
    local p = pending[src]
    if not p or p.kind ~= 'pick' then return false end
    pending[src] = nil
    if now() - p.startedAt < p.duration - 300 then return false end -- too soon: the client skipped the wait
    local door = Doors.Get(p.id)
    if not door or not door.locked or not DL.Near(src, door) or not hasItem(src, p.item, 1) then return false end
    -- the pick can break whether or not it worked
    if math.random() <= (Config.Lockpick.BreakChance[p.item] or 0.5) then
        removeItem(src, p.item, 1, 'vanta-doorlock:lockpick')
        notify(src, 'notify.pick_broke', 'error')
    end
    alert(src, door)
    if success ~= true then
        notify(src, 'notify.pick_fail', 'error')
        return false
    end
    notify(src, 'notify.pick_success', 'success')
    return DL.SetState(p.id, false, { by = src, sounds = true })
end

--- The closest locked door (that a stormram may break) within reach of the player, from the server's coords.
function DL.ClosestLocked(src, reach)
    local ped = GetPlayerPed(src)
    if not ped or ped == 0 then return nil end
    local here = GetEntityCoords(ped)
    local bestId, bestDist
    for id, door in pairs(Config.DoorList) do
        if door.locked and door.stormram ~= false then
            local center = Doors.Center(door)
            local d = center and #(here - center)
            if d and d <= reach + Config.DistanceSlack and (not bestDist or d < bestDist) then bestId, bestDist = id, d end
        end
    end
    return bestId
end

local function policeOnDuty(Player)
    local job = Player and Player.PlayerData.job
    return job ~= nil and Config.StormRam.Jobs[job.name] == true and job.onduty == true
end

--- Starts ramming the closest locked door. Returns the door id and the duration, or nil.
function DL.StartRam(src)
    local Player = Core.Functions.GetPlayer(src)
    if not Player or incapacitated(Player) then return nil end
    if not policeOnDuty(Player) then return notify(src, 'notify.ram_police_only', 'error') end
    if not hasItem(src, Config.StormRam.Item, 1) then return nil end
    if busyOrCooling(src, 'ram', Config.StormRam.Cooldown) then return nil end
    local id = DL.ClosestLocked(src, Config.StormRam.Distance)
    if not id then return notify(src, 'notify.ram_no_door', 'error') end
    cooldown[src].ram = now()
    pending[src] = { kind = 'ram', id = id, startedAt = now(), duration = Config.StormRam.Duration }
    TriggerClientEvent('vanta-doorlock:client:StormRam', src, id, Config.StormRam.Duration)
    return id, Config.StormRam.Duration
end

function DL.FinishRam(src)
    local p = pending[src]
    if not p or p.kind ~= 'ram' then return false end
    pending[src] = nil
    if now() - p.startedAt < p.duration - 300 then return false end
    local Player = Core.Functions.GetPlayer(src)
    if not policeOnDuty(Player) or not hasItem(src, Config.StormRam.Item, 1) then return false end
    local door = Doors.Get(p.id)
    if not door or not door.locked or not DL.Near(src, door, Config.StormRam.Distance) then return false end
    notify(src, 'notify.ram_done', 'success')
    return DL.SetState(p.id, false, { by = src, sounds = true })
end

function DL.Cancel(src) pending[src] = nil end

Core.Functions.CreateCallback('vanta-doorlock:server:StartPick', function(source, cb, id, advanced)
    cb(DL.StartPick(source, id, advanced))
end)
RegisterNetEvent('vanta-doorlock:server:FinishPick', function(success) DL.FinishPick(source, success) end)
RegisterNetEvent('vanta-doorlock:server:FinishRam', function() DL.FinishRam(source) end)
RegisterNetEvent('vanta-doorlock:server:Cancel', function() DL.Cancel(source) end)

Core.Functions.CreateUseableItem(Config.StormRam.Item, function(source) DL.StartRam(source) end)

AddEventHandler('playerDropped', function()
    local src = source
    pending[src], cooldown[src], lastRequest[src], requests[src] = nil, nil, nil, nil
end)

-- ── Door creator (/newdoor) ────────────────────────────────────────────────

function DL.IsAdmin(src)
    if isServer(src) then return true end
    local perms = { Config.CommandPermission, 'god' }
    return Core.Functions.HasPermission(src, perms)
end

local DOOR_TYPES = { door = 1, double = 2, sliding = 1, doublesliding = 2, garage = 1 }
local MAP_LIMIT = 10000.0

local function finite(n) return type(n) == 'number' and n == n and n > -math.huge and n < math.huge end

local function name(s, max)
    return type(s) == 'string' and #s > 0 and #s <= (max or 32) and s:match('^[%w_]+$') ~= nil
end

local function coords(c)
    if type(c) ~= 'table' and type(c) ~= 'vector3' then return nil end
    local x, y, z = tonumber(c.x), tonumber(c.y), tonumber(c.z)
    if not (finite(x) and finite(y) and finite(z)) then return nil end
    if math.abs(x) > MAP_LIMIT or math.abs(y) > MAP_LIMIT or z < -500 or z > 3000 then return nil end
    return vector3(x, y, z)
end

local function model(m)
    m = tonumber(m)
    if not m or m ~= math.floor(m) or m == 0 or m < -2147483648 or m > 4294967295 then return nil end
    return math.floor(m)
end

local function heading(h)
    h = tonumber(h) or 0.0
    if not finite(h) then return nil end
    return h % 360.0
end

local function yes(v) return v == true or v == 'true' end

--- Checks everything the creator form sent and turns it into a door, or returns nil and why.
function DL.ValidateNewDoor(src, data)
    if type(data) ~= 'table' then return nil, 'data' end
    local file, ident = data.configfile, data.dooridentifier
    if not name(file) or not name(ident) then return nil, 'identifier' end
    local id = file .. '-' .. ident
    if Config.DoorList[id] then return nil, 'exists' end
    local doorType = DOOR_TYPES[data.doortype] and data.doortype or nil
    if not doorType then return nil, 'type' end
    local parts = DOOR_TYPES[doorType]
    local ped = GetPlayerPed(src)
    local here = ped and ped ~= 0 and GetEntityCoords(ped)
    local door = { doorType = doorType, locked = yes(data.locked), doorRate = 1.0 }
    local list = {}
    for i = 1, parts do
        local m = model(parts == 1 and data.model or (type(data.model) == 'table' and data.model[i]))
        local c = coords(parts == 1 and data.coords or (type(data.coords) == 'table' and data.coords[i]))
        local h = heading(parts == 1 and data.heading or (type(data.heading) == 'table' and data.heading[i]))
        if not m or not c or not h then return nil, 'door' end
        -- the admin aimed at it, so they must be near it
        if here and src ~= 0 and #(here - c) > 50.0 then return nil, 'far' end
        list[i] = { objName = m, objCoords = c, objYaw = h }
    end
    if parts == 1 then
        door.objName, door.objCoords, door.objYaw = list[1].objName, list[1].objCoords, list[1].objYaw
    else
        if list[1].objCoords == list[2].objCoords then return nil, 'door' end
        door.doors = list
    end
    local distance = tonumber(data.distance) or 2.0
    if not finite(distance) or distance < 0.5 or distance > 30.0 then return nil, 'distance' end
    door.distance = distance
    if data.doorlabel ~= nil and data.doorlabel ~= '' then
        if type(data.doorlabel) ~= 'string' then return nil, 'label' end
        door.doorLabel = data.doorlabel:gsub('[%c\\]', ''):sub(1, 48)
    end
    local function grade(g)
        g = tonumber(g) or 0
        if g ~= math.floor(g) or g < 0 or g > 100 then return nil end
        return math.floor(g)
    end
    if data.job and data.job ~= '' then
        if not name(data.job) or (Core.Shared.Jobs and not Core.Shared.Jobs[data.job]) then return nil, 'job' end
        local g = grade(data.jobGrade)
        if not g then return nil, 'job' end
        door.authorizedJobs = { [data.job] = g }
    end
    if data.gang and data.gang ~= '' then
        if not name(data.gang) or (Core.Shared.Gangs and not Core.Shared.Gangs[data.gang]) then return nil, 'gang' end
        local g = grade(data.gangGrade)
        if not g then return nil, 'gang' end
        door.authorizedGangs = { [data.gang] = g }
    end
    if data.cid and data.cid ~= '' then
        if not name(data.cid, 16) then return nil, 'cid' end
        door.authorizedCitizenIDs = { [data.cid] = true }
    end
    if data.item and data.item ~= '' then
        if not name(data.item, 50) or not rawget(Core.Shared.Items, data.item) then return nil, 'item' end
        door.items = { data.item }
    end
    if yes(data.pickable) then door.pickable = true end
    if yes(data.cantunlock) then door.cantUnlock = true end
    if yes(data.hidelabel) then door.hideLabel = true end
    return door, id, file
end

-- Lua source for a door. Every value is a checked number, boolean or a %q-quoted string: nothing from
-- the form can break out of the table.
local function serialize(v, indent)
    indent = indent or ''
    local t = type(v)
    if t == 'string' then return ('%q'):format(v) end
    if t == 'boolean' then return tostring(v) end
    if t == 'number' then
        if math.type and math.type(v) == 'integer' then return tostring(v) end
        return ('%.4f'):format(v)
    end
    if t == 'vector3' or (t == 'table' and v.x and v.y and v.z and not v[1]) then
        return ('vec3(%.4f, %.4f, %.4f)'):format(v.x, v.y, v.z)
    end
    if t == 'table' then
        local keys = {}
        for k in pairs(v) do keys[#keys + 1] = k end
        table.sort(keys, function(a, b) return tostring(a) < tostring(b) end)
        local out = {}
        for _, k in ipairs(keys) do
            local key = type(k) == 'number' and '' or (k:match('^[%a_][%w_]*$') and (k .. ' = ') or ('[%q] = '):format(k))
            out[#out + 1] = indent .. '    ' .. key .. serialize(v[k], indent .. '    ') .. ','
        end
        return '{\n' .. table.concat(out, '\n') .. '\n' .. indent .. '}'
    end
    return 'nil'
end
DL.Serialize = serialize

--- Saves a door made with /newdoor (admins only) into configs/<file>.lua and adds it right away.
function DL.SaveNewDoor(src, data)
    if not DL.IsAdmin(src) then
        warn('%s tried to save a door without permission', who(src))
        return false
    end
    local door, id, file = DL.ValidateNewDoor(src, data)
    if not door then
        notify(src, 'creator.invalid', 'error', { reason = id })
        warn('%s sent a door that failed the checks (%s)', who(src), tostring(id))
        return false
    end
    local path = ('configs/%s.lua'):format(file)
    local resource = GetCurrentResourceName()
    local old = LoadResourceFile(resource, path) or ''
    local author = (GetPlayerName(src) or 'console'):gsub('[%c\\]', '')
    local text = ('%s\n-- %s, added by %s\nConfig.DoorList[%q] = %s\n'):format(old, id, author, id, serialize(door))
    if not SaveResourceFile(resource, path, text, -1) then
        notify(src, 'creator.write_failed', 'error')
        return false
    end
    Config.DoorList[id] = door
    created[id] = door
    defaults[id] = door.locked
    Doors.Index()
    TriggerClientEvent('vanta-doorlock:client:newDoorAdded', -1, door, id)
    notify(src, 'creator.saved', 'success', { id = id })
    return true, id
end

RegisterNetEvent('vanta-doorlock:server:SaveNewDoor', function(data) DL.SaveNewDoor(source, data) end)
RegisterNetEvent('qb-doorlock:server:saveNewDoor', function(data) DL.SaveNewDoor(source, data) end)

Core.Commands.Add('newdoor', Lang:t('general.newdoor_command_description'), {}, false, function(source)
    if not DL.IsAdmin(source) then return end
    TriggerClientEvent('vanta-doorlock:client:addNewDoor', source)
end, Config.CommandPermission)

Core.Commands.Add('doordebug', Lang:t('general.doordebug_command_description'), {}, false, function(source)
    if not DL.IsAdmin(source) then return end
    TriggerClientEvent('vanta-doorlock:client:ToggleDoorDebug', source)
end, Config.CommandPermission)

-- ── Saved states ───────────────────────────────────────────────────────────

function DL.SaveStates()
    if not Config.PersistentDoorStates then return end
    local out = {}
    for id, door in pairs(Config.DoorList) do
        if defaults[id] ~= nil and (door.locked == true) ~= defaults[id] then out[tostring(id)] = door.locked == true end
    end
    SaveResourceFile(GetCurrentResourceName(), 'saves/doorstates.json', json.encode(out), -1)
    dirty = false
end

function DL.LoadStates()
    if not Config.PersistentDoorStates then return end
    local raw = LoadResourceFile(GetCurrentResourceName(), 'saves/doorstates.json')
    local ok, saved = pcall(json.decode, raw or '{}')
    if not ok or type(saved) ~= 'table' then return end
    for key, locked in pairs(saved) do
        local door = Doors.Get(key)
        if door and type(locked) == 'boolean' then door.locked = locked end
    end
end

DL.LoadStates()

CreateThread(function()
    while Config.PersistentDoorStates do
        Wait(Config.PersistentSaveInterval)
        if dirty then DL.SaveStates() end
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then DL.SaveStates() end
end)

AddEventHandler('txAdmin:events:scheduledRestart', function(eventData)
    if eventData and eventData.secondsRemaining == 60 then SetTimeout(45000, DL.SaveStates) else DL.SaveStates() end
end)

-- ── Exports ────────────────────────────────────────────────────────────────

--- exports['vanta-doorlock']:SetDoorState(doorId, locked[, { sounds = bool }]) (id or numeric alias)
exports('SetDoorState', function(id, locked, opts)
    opts = type(opts) == 'table' and opts or {}
    return DL.SetState(id, locked == true, { sounds = opts.sounds ~= false, by = opts.by })
end)
exports('GetDoorState', DL.GetState)
exports('ResolveDoor', function(id) return Doors.Resolve(id) end)
