-- Door helpers shared by the server and the client: ids, numeric aliases and where a door is.

Doors = {}

local aliases = {} -- [number] = door id

--- Rebuilds the alias table. A door with a numeric key (old qb-doorlock array configs) answers to that
--- number; any door can also set `alias = n`.
function Doors.Index()
    aliases = {}
    for id, door in pairs(Config.DoorList) do
        if type(id) == 'number' then aliases[id] = id end
    end
    for id, door in pairs(Config.DoorList) do
        local n = tonumber(door.alias)
        if n then
            if aliases[n] and aliases[n] ~= id then
                print(('^3[vanta-doorlock] alias %d is used by both %s and %s^0'):format(n, tostring(aliases[n]), tostring(id)))
            end
            aliases[n] = id
        end
    end
end

--- The real id of a door from an id or a numeric alias (number or numeric string), or nil.
function Doors.Resolve(id)
    local t = type(id)
    if t ~= 'string' and t ~= 'number' then return nil end
    if Config.DoorList[id] then return id end
    local n = tonumber(id)
    if n and aliases[n] then return aliases[n] end
    return nil
end

function Doors.Get(id)
    local real = Doors.Resolve(id)
    return real and Config.DoorList[real], real
end

--- The spot a door is measured from: its text spot, its model's coords, or the middle of a double door.
function Doors.Center(door)
    if door.textCoords then return door.textCoords end
    if door.objCoords then return door.objCoords end
    if door.doors and door.doors[1] and door.doors[2] then
        local a, b = door.doors[1].objCoords, door.doors[2].objCoords
        return vector3((a.x + b.x) / 2, (a.y + b.y) / 2, (a.z + b.z) / 2)
    end
    return nil
end

function Doors.Distance(door)
    return tonumber(door.distance or door.maxDistance) or Config.FallbackDistance
end

local function has(list, value)
    if type(list) ~= 'table' or value == nil then return false end
    if list[value] ~= nil then return true end
    for _, v in pairs(list) do if v == value then return true end end -- old format: { 'police' }
    return false
end

--- Job / gang / citizenid access (no items). Used by the server for real, and by the client only to pick a prompt.
--- data: { job = { name, grade = { level }, onduty }, gang = { name, grade = { level } }, citizenid }
function Doors.Allowed(door, data)
    if door.allAuthorized then return true end
    local job, gang = data.job, data.gang
    if door.authorizedJobs and job then
        local min = door.authorizedJobs[job.name]
        if min ~= nil or has(door.authorizedJobs, job.name) then
            local level = job.grade and tonumber(job.grade.level) or 0
            local needDuty = door.requireDuty
            if needDuty == nil then needDuty = Config.RequireDuty end
            if (type(min) ~= 'number' or level >= min) and (not needDuty or job.onduty) then return true end
        end
    end
    if door.authorizedGangs and gang then
        local min = door.authorizedGangs[gang.name]
        if min ~= nil or has(door.authorizedGangs, gang.name) then
            local level = gang.grade and tonumber(gang.grade.level) or 0
            if type(min) ~= 'number' or level >= min then return true end
        end
    end
    if door.authorizedCitizenIDs and data.citizenid and has(door.authorizedCitizenIDs, data.citizenid) then
        return true
    end
    return false
end

--- The item names a door asks for, as a list.
function Doors.Items(door)
    local items = door.items
    if type(items) == 'string' then return { items } end
    if type(items) ~= 'table' then return {} end
    local list = {}
    for k, v in pairs(items) do
        if type(k) == 'number' then list[#list + 1] = v else list[#list + 1] = k end
    end
    table.sort(list)
    return list
end

Doors.Index()
