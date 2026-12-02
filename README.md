# vanta-doorlock

Door locks for [Vanta Core](https://github.com/Vanta-Core-FiveM/vanta-core). Forked from qb-doorlock.

- **Server-owned doors:** every door's state lives on the server and is sent to every client; players who join
  late get the full list. Doors with `autoLock` relock on a server timer.
- **Interaction:** target (vanta-target) by default, with Lock / Unlock options on each door. Without target
  (`setr UseTarget false`) a Vanta prompt shows `[E] Locked` / `[E] Unlocked`. `H` remote-triggers doors that
  allow it (gates you drive up to).
- **Access:** jobs (minimum grade, and on duty if `requireDuty`), gangs, citizen ids and items (checked in the
  inventory; tickets and paperclips are used up).
- **Lockpicking:** doors with `pickable = true` can be opened with a `lockpick` or `advancedlockpick` and the
  Vanta skill check (the same one as vanta-vehiclekeys). Picks can break and the police can be alerted.
- **Stormram:** on-duty police can use the `police_stormram` from the armory to break open the locked door in
  front of them.
- **Door creator:** `/newdoor` (admins) opens a Vanta form, then you look at the door and press E. The server
  checks it and writes it to `configs/<file>.lua`. `/doordebug` shows door ids.
- **Doors included:** Pacific Standard, Paleto and Fleeca banks, Bolingbroke Penitentiary, Mission Row PD,
  Paleto Bay Sheriff's Office, Pillbox Hill Medical Center (lower floor of the Pillbox MLO), Luxury Autos and the
  Pickle Rental.

## Requirements

- [vanta-core](https://github.com/Vanta-Core-FiveM/vanta-core)
- [vanta-inventory](https://github.com/Vanta-Core-FiveM/vanta-inventory), for item doors, lockpicks and the stormram
- [vanta-target](https://github.com/Vanta-Core-FiveM/vanta-target) (optional; without it the [E] prompt is used)
- [vanta-smallresources](https://github.com/Vanta-Core-FiveM/vanta-smallresources), which makes lockpicks usable

## Installation

Put this folder in your `resources` directory and add, after `vanta-core`:

```cfg
ensure vanta-doorlock
```

It also answers to the `qb-doorlock` name. Settings are in `config.lua`, doors in `configs/*.lua`.

### Door ids

Doors have names (`Config.DoorList['missionrow-armory']`) and can also have a numeric `alias`. Doors 1-15 keep
the numbers qb-doorlock gave them, which other resources use:

| Alias | Door | Used by |
|---|---|---|
| 1, 2, 3 | Pacific Standard: card gate, two thermite gates | vanta-bankrobbery |
| 4, 5 | Paleto bank: card gate, thermite gate | vanta-bankrobbery |
| 6, 7 | Pacific Standard: lobby gate, upstairs door (lockpick) | |
| 8-12 | Fleeca vault bars (lockpick) | |
| 13, 14, 15 | Bolingbroke gates | vanta-prison |

### For other resources

From **server** code, change doors with the export (an id or an alias):

```lua
exports['vanta-doorlock']:SetDoorState('missionrow-armory', false) -- unlock
exports['vanta-doorlock']:SetDoorState(13, true)                     -- lock prison gate 1
exports['vanta-doorlock']:GetDoorState(13)                           -- true / false, nil if no such door
```

qb-doorlock's event still works from server code and is trusted there:

```lua
TriggerEvent('qb-doorlock:server:updateState', doorId, locked, false, false, true, true, false, src)
```

Every change fires `vanta-doorlock:server:DoorChanged` (doorId, locked, playerId or nil, alias) on the server.

On the client, `GetClosestDoor`, `GetNearbyDoors`, `GetDoorList` and `GetDoorStates` work as in qb-doorlock.

## Security

The server owns every door. A client can only ask, and every request from a player is checked on the server:

- **Distance:** the player's ped (on the server) must be within the door's distance of its config coords.
- **Access:** job and grade (and duty when the door asks for it), gang and grade, citizen id, or items in the
  player's inventory.
- **Rate limits:** one request every 500 ms, and no more than 15 in 10 seconds.
- **Lockpicking:** the door must be pickable and locked, the player next to it with the pick in their inventory.
  The server times the attempt, refuses a finish that comes too early or from too far, and rolls the break chance
  and the police alert itself. (The skill check itself runs on the client.)
- **Stormram:** police only, on duty, carrying the item, at a locked door the server finds itself; timed on the
  server.
- **Door creator:** the command and the save are both admin-only on the server. File names, ids, models, coords,
  jobs, gangs, items and labels are checked, and the file is written by the server with every value quoted.
- `qb-doorlock:server:updateState` is trusted only when it comes from server code. Sent by a client, all its
  extra arguments are ignored and it gets the checks above.

### Changes from qb-doorlock

- **Anyone could open any door from anywhere.** `qb-doorlock:server:updateState` took an `unlockAnyway` argument
  from the client that skipped every check, and a `usedLockpick` argument that counted as access to any pickable
  door (every bank door). Now a client's extra arguments are ignored; only server code is trusted.
- **Anyone could act as another player:** the same event took a `sentSource` from the client and checked that
  player's job instead. Ignored now.
- **No distance check:** doors could be opened from across the map. The server now measures it.
- **Lockpicking was decided on the client:** the skill check result, the time it took and whether the pick broke.
  Now the server times it, checks the pick and the door, and rolls the break itself.
- **`qb-doorlock:server:removeLockpick`** was sent by the client only when it chose to, so a cheater never lost a
  pick; removed.
- **The door list callback sent every door's full config** (including citizen ids with access) to any client;
  clients now get only the states and doors added at runtime.
- **The door creator wrote whatever the client sent into Lua files** that run on the next start: a file name with
  `../` could write anywhere in the resource, and the label, job, gang, item and citizen id were pasted into code
  unquoted. Now everything is checked and quoted by the server, and the save is admin-only.
- **No rate limit:** a client could flood door changes to every player. Now limited per player.
- Duty was never checked for job doors (`requireDuty` is new).
- `autoLock` timers stacked: an old timer could relock a door someone had just opened again. Now only the newest
  timer counts.
- The prison main hall door's height was 546.15 (a typo for 46.15).
- Replaced: Vue and Google Fonts from CDNs, `qb-input`, `qb-minigames`, the NUI text box, with the Vanta UI.
  No external scripts or CDNs. Translations other than English were dropped (the texts changed).
- New: the police stormram, numeric aliases for any door, the `SetDoorState` / `GetDoorState` exports and the
  `DoorChanged` event, target interaction, and door configs split by building.

## Testing

```sh
lua tools/test_server.lua
```

Runs the server code against fake natives (164 checks: the numeric aliases and their models, server-sent
updates, client-sent updates with no access, out of range and with access, grades, duty, gangs, citizen ids,
items, cantUnlock, rate limits, the late-join state, the exports, autolock timers, lockpicking timing, items and
breaking, the stormram, the admin-only door creator and its file writing, every text key, and that the client
files compile). Also `node --check html/app.js`.

## Credits

Based on qb-doorlock by Kakarot and the QBCore Framework team; their history is kept in this repository's git log.

## License

GPL-3.0, like qb-doorlock (see LICENSE).
