Config = {}

-- ── Interaction ────────────────────────────────────────────────────────────
-- Target (vanta-target) is the default. Set the convar UseTarget to false for the [E] prompt instead.
Config.UseTarget = GetConvar('UseTarget', 'true') ~= 'false' and GetResourceState('vanta-target') ~= 'missing'
Config.ShowStatus = true             -- show "Locked" / "Unlocked" in the corner when you're at a door (always on without target)
Config.UseDoorLabelText = false      -- show the door's doorLabel instead of Locked / Unlocked
Config.EnableSounds = true           -- door sounds (server scripts can turn them off per change)
Config.EnableAnimation = true        -- keycard animation for the player who changed the door
Config.RemoteTriggerDistance = 15.0  -- how far you can aim to remote trigger a door with remoteTrigger = true (H)
Config.RemoteTriggerMinDistance = 5.0

-- ── Server rules ───────────────────────────────────────────────────────────
Config.FallbackDistance = 3.0        -- a door's distance when it has none
Config.DistanceSlack = 2.0           -- metres added to a door's distance on the server (lag, the text spot vs the door)
Config.RequireDuty = false           -- true: job access only while on duty (a door can set requireDuty itself)
Config.ToggleCooldown = 500          -- ms between two door requests from one player
Config.RateLimit = { count = 15, window = 10000 } -- more requests than this in the window are dropped and logged
Config.AdminAccess = false           -- admins can open any door
Config.AdminPermission = 'god'
Config.CommandPermission = 'admin'   -- /newdoor and /doordebug
Config.Warnings = true               -- log refused requests in the server console
Config.Consumables = { ticket = 1, paperclip = 1 } -- items used up when they open a door that needs them

-- Lockpicking a door with pickable = true (lockpick / advancedlockpick, made usable by vanta-smallresources)
Config.Lockpick = {
    MinTime = 1500,                                       -- ms the skill check must take at least (checked by the server)
    Cooldown = 3000,                                      -- ms between attempts
    BreakChance = { lockpick = 0.5, advancedlockpick = 0.17 }, -- chance the pick breaks, on success or not
    Difficulty = { lockpick = 'medium', advancedlockpick = 'easy' },
    AlertChance = 0.5,                                    -- chance the police are told (vanta-policejob)
    PoliceAlertEvent = 'vanta-policejob:server:Alert',
}

-- Police stormram (police_stormram, from the police armory): breaks a locked door open
Config.StormRam = {
    Item = 'police_stormram',
    Jobs = { police = true },   -- jobs that may use it (must be on duty)
    Duration = 8000,            -- ms of ramming (timed by the server)
    Distance = 2.5,             -- how close to the door (metres, plus DistanceSlack)
    Cooldown = 15000,
}

-- Saved door states (saves/doorstates.json) so locks survive a restart
Config.PersistentDoorStates = false
Config.PersistentSaveInterval = 60000

Config.DoorDebug = false
Config.SaveDoorDialog = true         -- the /newdoor form remembers what you typed last

--[[ Door options (put doors in configs/*.lua):
Config.DoorList['file-identifier'] = {
    alias = 16,                         -- optional numeric id other resources can use (unique)
    objName = 'v_ilev_ph_gendoor004',   -- model name or hash
    objCoords = vec3(x, y, z),
    objYaw = 0.0,                       -- optional heading
    -- double doors: doorType = 'double', doors = { { objName, objCoords, objYaw }, { objName, objCoords, objYaw } }
    doorType = 'door',                  -- door, double, sliding, doublesliding, garage
    textCoords = vec3(x, y, z),         -- where the prompt is, and the spot the server measures distance from
    distance = 2.0,                     -- interaction distance
    locked = true,                      -- state at start
    allAuthorized = true,               -- anyone can use it
    authorizedJobs = { police = 0 },    -- job = minimum grade
    requireDuty = true,                 -- job access only on duty
    authorizedGangs = { ballas = 0 },
    authorizedCitizenIDs = { ABC12345 = true },
    items = { 'keycard' },              -- items (checked by the server); needsAllItems = false for any of them
    pickable = true,                    -- can be lockpicked
    stormram = false,                   -- can't be broken open with the police stormram
    cantUnlock = true,                  -- players can lock it but only scripts unlock it
    autoLock = 5000,                    -- relocks this many ms after it opens (server timer)
    hideLabel = true,                   -- no prompt
    doorLabel = 'Cloakroom',
    remoteTrigger = true,               -- can be toggled from a distance with H
    audioRemote = true,                 -- remote beep instead of a bolt
    audioLock = { file = 'metal-locker.ogg', volume = 0.6 },
    audioUnlock = { file = 'metallic-creak.ogg', volume = 0.7 },
    doorRate = 1.0,                     -- sliding / garage door speed
    fixText = false,                    -- flip the guessed text position to the other side
}
]]

Config.DoorList = {}
