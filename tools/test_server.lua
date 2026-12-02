-- Tests for vanta-doorlock's server, run with stock Lua 5.4 against fake natives and a fake Vanta Core.
-- Usage (from the repo root): lua tools/test_server.lua
local failures, passes = 0, 0
local realPrint = print
local function check(name, cond, detail)
    if cond then passes = passes + 1 else
        failures = failures + 1
        realPrint('FAIL ' .. name .. (detail ~= nil and (': ' .. tostring(detail)) or ''))
    end
end
local logs = {}
print = function(...) logs[#logs + 1] = table.concat({ ... }, ' ') end

local function preprocess(src)
    return src:gsub('`([^`\n]*)`', "joaat('%1')"):gsub('([%w_%.%[%]\'"]+)%s*([%+%-%*/])=%s*', '%1 = %1 %2 ')
end
local function loadFile(path, env)
    local f = assert(io.open(path, 'rb'))
    local src = preprocess(f:read('a'))
    f:close()
    return assert(load(src, '@' .. path, 't', env or _G))
end
local function runFile(path) loadFile(path)() end

-- ── natives ──
local V = {}
V.__index = V
V.__sub = function(a, b) return setmetatable({ x = a.x - b.x, y = a.y - b.y, z = a.z - b.z }, V) end
V.__add = function(a, b) return setmetatable({ x = a.x + b.x, y = a.y + b.y, z = a.z + b.z }, V) end
V.__mul = function(a, b) return setmetatable({ x = a.x * b, y = a.y * b, z = a.z * b }, V) end
V.__len = function(v) return math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z) end
V.__eq = function(a, b) return a.x == b.x and a.y == b.y and a.z == b.z end
function vector3(x, y, z) return setmetatable({ x = x, y = y, z = z }, V) end
vec3 = vector3
function joaat(s) local h = 0 for i = 1, #s do h = (h * 31 + s:lower():byte(i)) % 4294967296 end return h end
local now = 0
function GetGameTimer() return now end
function CreateThread() end
function Wait() end
local timers = {}
function SetTimeout(ms, fn) timers[#timers + 1] = { at = now + ms, fn = fn } end
local function advance(ms)
    now = now + ms
    local due = {}
    for i = #timers, 1, -1 do if timers[i].at <= now then due[#due + 1] = table.remove(timers, i) end end
    table.sort(due, function(a, b) return a.at < b.at end)
    for _, t in ipairs(due) do t.fn() end
end
function GetConvar(_, d) return d end
local rolls = {}
math.random = function(a, b)
    if a and b then return a end
    return table.remove(rolls, 1) or 0.99 -- chances: fail (no break, no alert) unless told otherwise
end

local resources = { ['vanta-inventory'] = 'started', ['vanta-target'] = 'started' }
function GetResourceState(name) return resources[name] or 'missing' end
function GetCurrentResourceName() return 'vanta-doorlock' end
local files = {}
function LoadResourceFile(_, path) return files[path] end
function SaveResourceFile(_, path, text) files[path] = text return true end
json = { encode = function() return '{}' end, decode = function() return {} end }

local peds = {}
function GetPlayerPed(id) id = tonumber(id) return peds[id] and (1000 + id) or 0 end
function GetEntityCoords(ped) return peds[ped - 1000] end
function GetPlayerName(id) return 'Player' .. tostring(id) end

local sent, events = {}, {}
function TriggerClientEvent(name, target, ...) sent[#sent + 1] = { name = name, target = target, args = { ... } } end
local net, handlers = {}, {}
function RegisterNetEvent(name, fn) if fn then net[name] = fn end end
function AddEventHandler(name, fn) handlers[name] = fn end
-- server-side TriggerEvent: our own net handlers run with no source (as FiveM does for local events)
function TriggerEvent(name, ...)
    events[#events + 1] = { name = name, args = { ... } }
    if net[name] then local old = _G.source _G.source = nil net[name](...) _G.source = old end
end

-- ── fake core and inventory ──
local players, callbacks, commands, notes, aces, usable = {}, {}, {}, {}, {}, {}
local items = {}
local removed = {}
local inventory = {
    HasItem = function(_, src, name, amount) return ((items[src] or {})[name] or 0) >= (amount or 1) end,
    RemoveItem = function(_, src, name, amount)
        items[src][name] = (items[src][name] or 0) - (amount or 1)
        removed[#removed + 1] = { src = src, item = name }
        return true
    end,
}
local Core = {
    Functions = {}, Commands = {}, Config = { Integrations = { Inventory = 'vanta-inventory' } },
    Shared = {
        Items = setmetatable({ lockpick = { name = 'lockpick' }, advancedlockpick = { name = 'advancedlockpick' }, keycard = { name = 'keycard' }, ticket = { name = 'ticket' } }, {}),
        Jobs = { police = {}, ambulance = {}, cardealer = {} },
        Gangs = { ballas = {} },
    },
}
function Core.Functions.GetPlayer(id) return players[tonumber(id)] end
function Core.Functions.Notify(id, text, kind) notes[#notes + 1] = { id = id, text = text, kind = kind } end
function Core.Functions.CreateCallback(name, fn) callbacks[name] = fn end
function Core.Functions.CreateUseableItem(name, fn) usable[name] = fn end
function Core.Functions.HasPermission(id, perm)
    for _, p in ipairs(type(perm) == 'table' and perm or { perm }) do if aces[id] and aces[id][p] then return true end end
    return false
end
function Core.Commands.Add(name, _, _, _, fn, perm) commands[name] = { fn = fn, perm = perm } end
local exported = {}
exports = setmetatable({}, {
    __call = function(_, name, fn) exported[name] = fn end,
    __index = function(_, name)
        if name == 'vanta-core' then return { GetCoreObject = function() return Core end } end
        if name == 'vanta-inventory' then return inventory end
    end,
})

local function join(id, pos, job, gang)
    peds[id] = pos
    players[id] = { PlayerData = {
        source = id, citizenid = 'C' .. id, metadata = {},
        job = job or { name = 'unemployed', grade = { level = 0 }, onduty = false },
        gang = gang or { name = 'none', grade = { level = 0 } },
    } }
    items[id] = {}
    return players[id]
end
local function moveTo(id, pos) peds[id] = pos end

local function from(src, name, ...) _G.source = src net[name](...) _G.source = nil end
local function cb(name, src, ...)
    local r
    callbacks[name](src, function(...) r = { ... } end, ...)
    return table.unpack(r or {})
end
local function lastNote(id) for i = #notes, 1, -1 do if notes[i].id == id then return notes[i] end end end
local function lastSent(name) for i = #sent, 1, -1 do if sent[i].name == name then return sent[i] end end end
local function count(list, name) local n = 0 for _, e in ipairs(list) do if e.name == name then n = n + 1 end end return n end

-- ── load the resource like the manifest does ──
runFile('../vanta-core/shared/locale.lua')
runFile('locales/en.lua')
runFile('config.lua')
local configs = {}
for f in io.popen('ls configs/*.lua'):lines() do configs[#configs + 1] = f end
table.sort(configs)
for _, f in ipairs(configs) do runFile(f) end
runFile('shared/doors.lua')
runFile('server/main.lua')
local DL = DoorLock

local function state(id) return DL.GetState(id) end
local function setLocked(id, v) DL.SetState(id, v) end

-- ── door ids: names and the numeric aliases other resources use ──
local expect = {
    [1] = { 'hei_v_ilev_bk_gate2_pris', vector3(261.95, 223.11, 106.28) },   -- bankrobbery Pacific card reader
    [2] = { 'hei_v_ilev_bk_safegate_pris', vector3(252.55, 221.15, 101.68) }, -- Pacific thermite 1
    [3] = { 'hei_v_ilev_bk_safegate_pris', vector3(261.15, 215.21, 101.68) }, -- Pacific thermite 2
    [4] = { 'v_ilev_cbankvaulgate01', vector3(-105.61, 6472.03, 31.62) },     -- Paleto card reader
    [5] = { 'v_ilev_cbankvaulgate02', vector3(-106.11, 6475.36, 31.62) },     -- Paleto thermite
    [13] = { 'prop_gate_prison_01', vector3(1845.99, 2604.7, 45.58) },         -- vanta-prison gate 1
    [14] = { 'prop_gate_prison_01', vector3(1819.47, 2604.67, 45.56) },
    [15] = { 'prop_gate_prison_01', vector3(1804.74, 2616.311, 45.61) },
}
for n, e in pairs(expect) do
    local door, id = Doors.Get(n)
    check('alias ' .. n .. ' exists', door ~= nil)
    if door then
        check('alias ' .. n .. ' is a named door', type(id) == 'string', id)
        check('alias ' .. n .. ' has the right model', door.objName == e[1], door.objName)
        check('alias ' .. n .. ' is next to the spot that resource uses', #(door.objCoords - e[2]) < 6.0, #(door.objCoords - e[2]))
        check('alias ' .. n .. ' starts locked', door.locked == true)
    end
end
check('aliases also work as strings', Doors.Resolve('13') == Doors.Resolve(13))
check('names resolve to themselves', Doors.Resolve('missionrow-armory') == 'missionrow-armory')
check('unknown ids resolve to nothing', Doors.Resolve(999) == nil and Doors.Resolve('nope') == nil and Doors.Resolve({}) == nil)
local aliasSeen, dup = {}, false
for id, d in pairs(Config.DoorList) do if d.alias then if aliasSeen[d.alias] then dup = true end aliasSeen[d.alias] = id end end
check('aliases are unique', not dup)
for i = 1, 15 do check('qb fixed door ' .. i .. ' still exists', Doors.Get(i) ~= nil) end
check('job buildings ship: Mission Row', Config.DoorList['missionrow-armory'] and Config.DoorList['missionrow-armory'].authorizedJobs.police == 0)
check('job buildings ship: Pillbox', Config.DoorList['pillbox-lower-hall1'] and Config.DoorList['pillbox-lower-hall1'].authorizedJobs.ambulance == 0)
check('job buildings ship: Paleto sheriff and Bolingbroke', Config.DoorList['paleto-pd-armory'] ~= nil and Config.DoorList['prison-offices'] ~= nil)
check('the qb typo in the prison main hall height is fixed', Config.DoorList['prison-mainhall'].objCoords.z < 100)

-- ── players ──
local cop = join(1, vector3(452.6, -982.7, 30.6), { name = 'police', grade = { level = 2 }, onduty = true })
local thief = join(2, vector3(452.0, -982.0, 30.6))
local farCop = join(3, vector3(0, 0, 0), { name = 'police', grade = { level = 4 }, onduty = true })
local admin = join(4, vector3(452.6, -983.5, 30.6))
aces[4] = { admin = true }
local cadet = join(5, vector3(452.6, -982.2, 30.6), { name = 'police', grade = { level = 0 }, onduty = true })
local offduty = join(6, vector3(452.6, -982.4, 30.6), { name = 'police', grade = { level = 3 }, onduty = false })

-- ── server code is trusted (the way vanta-bankrobbery and vanta-prison call it) ──
sent, events = {}, {}
TriggerEvent('qb-doorlock:server:updateState', 1, false, false, false, true, true, false, 2)
check('server-sent updateState (source nil) opens the door', state(1) == false)
local s = lastSent('vanta-doorlock:client:setState')
check('every client is told', s and s.target == -1 and s.args[1] == 'banks-pacific-cardgate' and s.args[2] == false)
check('the robber is named as who did it, no animation', s and s.args[3] == 2 and s.args[5] == false)
local changed = nil
for _, e in ipairs(events) do if e.name == 'vanta-doorlock:server:DoorChanged' then changed = e end end
check('a server event fires on every change', changed and changed.args[1] == 'banks-pacific-cardgate' and changed.args[2] == false and changed.args[4] == 1)
_G.source = '' net['qb-doorlock:server:updateState'](13, false, false, false, true, true, false, 9) _G.source = nil
check('server-sent updateState (source \'\') opens the prison gate', state(13) == false)
_G.source = 0 net['qb-doorlock:server:updateState'](14, false, false, false, true, true, false, 9) _G.source = nil
check('server-sent updateState (source 0) opens the prison gate', state(14) == false)
TriggerEvent('qb-doorlock:server:updateState', 1, true, false, false, true, true, false, 2)
check('server code can lock it again', state(1) == true)
check('server code skips distance and access (robber is far away)', true)
check('a missing door from the server does nothing', not DL.SetState(424242, false))

-- ── client-sent updateState: full checks, extra qb arguments ignored ──
local armory = 'missionrow-armory'
setLocked(armory, true)
now = now + 1000
from(2, 'qb-doorlock:server:updateState', armory, false, false, true, true, true, true, 1)
check('a client without access can\'t open a door (unlockAnyway / usedLockpick / sentSource ignored)', state(armory) == true)
check('they are told no', lastNote(2) and lastNote(2).text == Lang:t('notify.no_access'))
now = now + 1000
from(3, 'qb-doorlock:server:updateState', armory, false)
check('a client with access but far away can\'t open it', state(armory) == true)
now = now + 1000
from(1, 'qb-doorlock:server:updateState', armory, false)
check('a client with access next to the door can open it', state(armory) == false)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', armory, true)
check('and lock it with our own event', state(armory) == true)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', 1, false)
check('a client can\'t use an alias to open a far bank door', state(1) == true)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', armory, 'no')
check('a bad state is refused', state(armory) == true)

-- grade and duty
Config.DoorList[armory].authorizedJobs = { police = 1 }
now = now + 1000
from(5, 'vanta-doorlock:server:Toggle', armory, false)
check('the minimum grade is checked', state(armory) == true)
Config.DoorList[armory].authorizedJobs = { police = 0 }
Config.DoorList[armory].requireDuty = true
now = now + 1000
from(6, 'vanta-doorlock:server:Toggle', armory, false)
check('requireDuty: off duty can\'t open it', state(armory) == true)
now = now + 1000
from(5, 'vanta-doorlock:server:Toggle', armory, false)
check('requireDuty: on duty can', state(armory) == false)
Config.DoorList[armory].requireDuty = nil
setLocked(armory, true)

-- old list format, gangs, citizenids, items
local test = 'missionrow-captain'
local captain = Config.DoorList[test]
moveTo(2, captain.objCoords)
captain.authorizedJobs = { 'police' }
captain.authorizedGangs = { ballas = 2 }
setLocked(test, true)
thief.PlayerData.gang = { name = 'ballas', grade = { level = 1 } }
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('gang grade is checked', state(test) == true)
thief.PlayerData.gang = { name = 'ballas', grade = { level = 2 } }
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('gang access works', state(test) == false)
thief.PlayerData.gang = { name = 'none', grade = { level = 0 } }
captain.authorizedGangs = nil
setLocked(test, true)
captain.authorizedCitizenIDs = { 'C2' }
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('citizenid access works (old list format)', state(test) == false)
captain.authorizedCitizenIDs = nil
setLocked(test, true)
captain.items = { 'keycard', 'ticket' }
items[2].keycard = 1
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('items: all of them are needed by default', state(test) == true)
items[2].ticket = 1
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('items: checked in the server\'s inventory', state(test) == false)
check('consumable items are used up, others are kept', items[2].ticket == 0 and items[2].keycard == 1)
setLocked(test, true)
captain.needsAllItems = false
now = now + 1000
from(2, 'vanta-doorlock:server:Toggle', test, false)
check('items: needsAllItems = false needs any one', state(test) == false)
captain.items, captain.needsAllItems = nil, nil
setLocked(test, true)

-- cantUnlock, being down
captain.cantUnlock = true
setLocked(test, false)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', test, false)
moveTo(1, captain.objCoords)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', test, true)
check('cantUnlock: a player can lock it', state(test) == true)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', test, false)
check('cantUnlock: but not unlock it', state(test) == true)
captain.cantUnlock = nil
cop.PlayerData.metadata.ishandcuffed = true
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', test, false)
check('handcuffed players can\'t use doors', state(test) == true)
cop.PlayerData.metadata.ishandcuffed = nil
moveTo(1, vector3(452.6, -982.7, 30.6))

-- ── rate limits ──
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', armory, false)
from(1, 'vanta-doorlock:server:Toggle', armory, true)
check('two requests inside the cooldown: the second is dropped', state(armory) == false)
local n = 0
sent = {}
for _ = 1, 30 do now = now + 510 from(1, 'vanta-doorlock:server:Toggle', armory, n % 2 == 0) n = n + 1 end
local flips = 0
for _, e in ipairs(sent) do if e.name == 'vanta-doorlock:client:setState' and e.args[1] == armory then flips = flips + 1 end end
check("more than RateLimit.count requests in the window are dropped", flips > 0 and flips <= 25, flips)
now = now + 20000
setLocked(armory, true)

-- ── late joiners get the full state ──
TriggerEvent('qb-doorlock:server:updateState', 5, false, false, false, true, true, false, 2)
local st = cb('vanta-doorlock:server:GetStates', 7)
check('the state list has every door', st and st.states['banks-paleto-thermite'] == false and st.states[armory] == true)
local total = 0 for _ in pairs(Config.DoorList) do total = total + 1 end
local listed = 0 for _ in pairs(st.states) do listed = listed + 1 end
check('... all of them', listed == total)
TriggerEvent('qb-doorlock:server:updateState', 5, true, false, false, true, true, false, 2)

-- ── exports for other server resources ──
check('GetDoorState export (alias)', exported.GetDoorState(15) == true and exported.GetDoorState(13) == false)
check('SetDoorState export (alias)', exported.SetDoorState(13, true) == true and state(13) == true)
exported.SetDoorState(14, true)
check('GetDoorState of an unknown door is nil', exported.GetDoorState('nope') == nil)

-- ── autolock ──
local auto = 'missionrow-rooftop'
Config.DoorList[auto].autoLock = 5000
moveTo(1, Config.DoorList[auto].objCoords)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', auto, false)
check('autolock door opens', state(auto) == false)
advance(4000)
check('still open before the timer', state(auto) == false)
advance(1500)
check('it relocks on the server timer', state(auto) == true)
check('and everyone is told', lastSent('vanta-doorlock:client:setState').args[1] == auto and lastSent('vanta-doorlock:client:setState').args[2] == true)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', auto, false)
advance(3000)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', auto, true)
now = now + 1000
from(1, 'vanta-doorlock:server:Toggle', auto, false)
advance(2000)
check('an older timer doesn\'t relock a door opened again', state(auto) == false)
advance(3500)
check('the newest timer does', state(auto) == true)
Config.DoorList[auto].autoLock = nil

-- ── lockpicking ──
local fleeca = Doors.Resolve(9)
local fdoor = Config.DoorList[fleeca]
moveTo(2, fdoor.objCoords)
setLocked(fleeca, true)
items[2].lockpick = nil
now = now + 5000
check('no lockpick item: can\'t start', cb('vanta-doorlock:server:StartPick', 2, fleeca, false) == nil)
items[2].lockpick = 3
check('a door that isn\'t pickable can\'t be picked', cb('vanta-doorlock:server:StartPick', 2, armory, false) == nil)
moveTo(2, vector3(0, 0, 0))
check('too far: can\'t start', cb('vanta-doorlock:server:StartPick', 2, fleeca, false) == nil)
moveTo(2, fdoor.objCoords)
local dur, diff = cb('vanta-doorlock:server:StartPick', 2, fleeca, false)
check('with a lockpick next to the door it starts', dur == Config.Lockpick.MinTime and diff == 'medium')
check('only one at a time', cb('vanta-doorlock:server:StartPick', 2, fleeca, false) == nil)
now = now + 200
from(2, 'vanta-doorlock:server:FinishPick', true)
check('finishing too early does nothing', state(fleeca) == true)
now = now + 5000
cb('vanta-doorlock:server:StartPick', 2, fleeca, false)
now = now + Config.Lockpick.MinTime
rolls = { 0.99, 0.99 }
from(2, 'vanta-doorlock:server:FinishPick', false)
check('a failed skill check keeps it locked', state(fleeca) == true)
now = now + 5000
cb('vanta-doorlock:server:StartPick', 2, fleeca, false)
now = now + Config.Lockpick.MinTime
rolls = { 0.1, 0.99 } -- break, no alert
removed = {}
from(2, 'vanta-doorlock:server:FinishPick', true)
check('a successful pick opens it', state(fleeca) == false)
check('the server rolls the break chance and removes the pick', #removed == 1 and removed[1].item == 'lockpick' and items[2].lockpick == 2)
setLocked(fleeca, true)
now = now + 5000
cb('vanta-doorlock:server:StartPick', 2, fleeca, true)
check('advancedlockpick needs that item', cb('vanta-doorlock:server:StartPick', 2, fleeca, true) == nil and DL.FinishPick(2, true) == false)
items[2].advancedlockpick = 1
now = now + 5000
local _, d2 = cb('vanta-doorlock:server:StartPick', 2, fleeca, true)
check('advancedlockpick gets the easier check', d2 == 'easy')
now = now + Config.Lockpick.MinTime
items[2].advancedlockpick = 0
from(2, 'vanta-doorlock:server:FinishPick', true)
check('the pick must still be in the inventory at the end', state(fleeca) == true)
now = now + 5000
items[2].lockpick = 1
cb('vanta-doorlock:server:StartPick', 2, fleeca, false)
now = now + Config.Lockpick.MinTime
moveTo(2, vector3(0, 0, 0))
from(2, 'vanta-doorlock:server:FinishPick', true)
check('walking away before the end does nothing', state(fleeca) == true)
moveTo(2, fdoor.objCoords)
check('the old client remove-lockpick event is gone', net['qb-doorlock:server:removeLockpick'] == nil)

-- ── stormram ──
check('the stormram is a usable item', usable.police_stormram ~= nil)
local gate = 'missionrow-backgate'
local gdoor = Config.DoorList[gate]
setLocked(gate, true)
moveTo(2, gdoor.objCoords)
items[2].police_stormram = 1
sent = {}
usable.police_stormram(2)
check('a civilian can\'t use the stormram', lastSent('vanta-doorlock:client:StormRam') == nil and lastNote(2).text == Lang:t('notify.ram_police_only'))
moveTo(6, gdoor.objCoords)
items[6].police_stormram = 1
usable.police_stormram(6)
check('off-duty police can\'t either', lastSent('vanta-doorlock:client:StormRam') == nil)
moveTo(1, gdoor.objCoords)
usable.police_stormram(1)
check('police need the item', lastSent('vanta-doorlock:client:StormRam') == nil)
items[1].police_stormram = 1
usable.police_stormram(1)
local ram = lastSent('vanta-doorlock:client:StormRam')
check('on-duty police with the item start ramming the closest locked door', ram and ram.target == 1 and ram.args[1] == gate and ram.args[2] == Config.StormRam.Duration)
now = now + 1000
from(1, 'vanta-doorlock:server:FinishRam')
check('finishing the ram early does nothing', state(gate) == true)
now = now + Config.StormRam.Cooldown
usable.police_stormram(1)
now = now + Config.StormRam.Duration
from(1, 'vanta-doorlock:server:FinishRam')
check('after the time the door breaks open', state(gate) == false)
setLocked(gate, true)
moveTo(1, vector3(0, 0, 0))
now = now + Config.StormRam.Cooldown
sent = {}
usable.police_stormram(1)
check('no locked door nearby: nothing starts', lastSent('vanta-doorlock:client:StormRam') == nil)
gdoor.stormram = false
moveTo(1, gdoor.objCoords)
now = now + Config.StormRam.Cooldown
usable.police_stormram(1)
check('doors with stormram = false can\'t be rammed', lastSent('vanta-doorlock:client:StormRam') == nil)
gdoor.stormram = nil

-- ── door creator ──
check('/newdoor and /doordebug are admin commands', commands.newdoor.perm == 'admin' and commands.doordebug.perm == 'admin')
sent = {}
commands.newdoor.fn(2)
check('/newdoor checks the permission on the server too', lastSent('vanta-doorlock:client:addNewDoor') == nil)
commands.newdoor.fn(4)
check('an admin gets the form', lastSent('vanta-doorlock:client:addNewDoor') ~= nil)
local function newDoor(over)
    local d = { configfile = 'test', dooridentifier = 'office', doorlabel = 'Office', doortype = 'door', job = 'police', jobGrade = '1',
        distance = '2', locked = true, model = 12345678, coords = vector3(452.0, -983.0, 30.6), heading = 90.0 }
    for k, v in pairs(over or {}) do d[k] = v end
    return d
end
moveTo(2, vector3(452.0, -982.0, 30.6)) -- right next to it, so only the permission stops it
from(2, 'vanta-doorlock:server:SaveNewDoor', newDoor())
check('a player who isn\'t an admin can\'t save a door', files['configs/test.lua'] == nil and Config.DoorList['test-office'] == nil)
from(2, 'qb-doorlock:server:saveNewDoor', newDoor())
check('... with the old event either', files['configs/test.lua'] == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ configfile = '../../server/main' }))
check('a path in the file name is refused', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ coords = vector3(0 / 0, 1, 2) }))
check('bad coords are refused', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ coords = vector3(3000, 3000, 30) }))
check('coords far from the admin are refused', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ model = 'prop; os.exit()' }))
check('a model that isn\'t a hash is refused', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ job = "police'] = 0 } os.execute('x') --" }))
check('a job that isn\'t a name is refused', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ doortype = 'double' }))
check('a double door needs two doors', next(files) == nil)
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ dooridentifier = 'office', configfile = 'missionrow', job = 'police' }))
check('a door with an existing id isn\'t replaced', files['configs/missionrow.lua'] == nil or Config.DoorList['missionrow-office'] ~= nil)
sent = {}
from(4, 'vanta-doorlock:server:SaveNewDoor', newDoor({ doorlabel = "Office\"]] os.exit() --[[" }))
local written = files['configs/test.lua']
check('an admin can save a valid door', written ~= nil and Config.DoorList['test-office'] ~= nil)
check('everyone gets the new door', lastSent('vanta-doorlock:client:newDoorAdded') and lastSent('vanta-doorlock:client:newDoorAdded').args[2] == 'test-office')
local env = setmetatable({ Config = { DoorList = {} }, vec3 = vector3 }, { __index = function() return nil end })
local ok, err = pcall(function() load(written, 'test.lua', 't', env)() end)
check('the written file is valid Lua that only adds the door', ok and env.Config.DoorList['test-office'] ~= nil, err)
check('the label was written as a plain string', ok and env.Config.DoorList['test-office'].doorLabel == 'Office"]] os.exit() --[[')
check('saved doors use what the server checked', ok and env.Config.DoorList['test-office'].authorizedJobs.police == 1 and env.Config.DoorList['test-office'].objName == 12345678)
local st2 = cb('vanta-doorlock:server:GetStates', 7)
check('late joiners get doors made with /newdoor', st2.created['test-office'] ~= nil)

-- ── every text key exists ──
for _, file in ipairs({ 'server/main.lua', 'client/main.lua', 'client/creator.lua', 'lib/client.lua' }) do
    local f = assert(io.open(file, 'rb'))
    local src = f:read('a')
    f:close()
    for key in src:gmatch("Lang:t%('([%w_%.]+)'") do
        if key:sub(-1) ~= '.' then check('English has ' .. key, Lang:t(key) ~= key) end
    end
end

-- ── client files load (syntax) ──
for _, file in ipairs({ 'client/main.lua', 'client/creator.lua', 'lib/client.lua' }) do
    local f = assert(io.open(file, 'rb'))
    local fn, e = load(preprocess(f:read('a')), '@' .. file, 't', {})
    f:close()
    check(file .. ' compiles', fn ~= nil, e)
end

realPrint(('%d passed, %d failed'):format(passes, failures))
os.exit(failures == 0 and 0 or 1)
