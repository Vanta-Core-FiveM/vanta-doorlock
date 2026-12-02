-- Banks. Doors 1-15 keep the numeric ids qb-doorlock gave them (alias = n), which vanta-bankrobbery
-- (Config.Banks: 1-3 Pacific, 4-5 Paleto) and older resources use. Don't change the aliases.

-- Pacific Standard: card reader gate (vanta-bankrobbery door 1)
Config.DoorList['banks-pacific-cardgate'] = {
    alias = 1,
    objName = 'hei_v_ilev_bk_gate2_pris',
    objCoords = vec3(261.83, 221.39, 106.41),
    objYaw = -110.0,
    textCoords = vec3(261.83, 221.39, 106.41),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Pacific Standard: thermite gate by the vault (vanta-bankrobbery door 2)
Config.DoorList['banks-pacific-thermite1'] = {
    alias = 2,
    objName = 'hei_v_ilev_bk_safegate_pris',
    objCoords = vec3(252.98, 220.65, 101.8),
    objYaw = 160.0,
    textCoords = vec3(252.98, 220.65, 101.8),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Pacific Standard: thermite gate past the vault (vanta-bankrobbery door 3)
Config.DoorList['banks-pacific-thermite2'] = {
    alias = 3,
    objName = 'hei_v_ilev_bk_safegate_pris',
    objCoords = vec3(261.68, 215.62, 101.81),
    objYaw = -110.0,
    textCoords = vec3(261.68, 215.62, 101.81),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Paleto bank: card reader gate (vanta-bankrobbery door 4)
Config.DoorList['banks-paleto-cardgate'] = {
    alias = 4,
    objName = 'v_ilev_cbankvaulgate01',
    objCoords = vec3(-105.77, 6472.59, 31.81),
    objYaw = 45.0,
    textCoords = vec3(-105.77, 6472.59, 31.81),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Paleto bank: thermite gate (vanta-bankrobbery door 5)
Config.DoorList['banks-paleto-thermite'] = {
    alias = 5,
    objName = 'v_ilev_cbankvaulgate02',
    objCoords = vec3(-106.26, 6476.01, 31.98),
    objYaw = -45.0,
    textCoords = vec3(-105.5, 6475.08, 31.99),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Pacific Standard: lobby gate (lockpick)
Config.DoorList['banks-pacific-lobbygate'] = {
    alias = 6,
    objName = 'hei_v_ilev_bk_gate_pris',
    objCoords = vec3(257.41, 220.25, 106.4),
    objYaw = -20.0,
    textCoords = vec3(257.41, 220.25, 106.4),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Pacific Standard: upstairs door (lockpick)
Config.DoorList['banks-pacific-upstairs'] = {
    alias = 7,
    objName = 'v_ilev_bk_door',
    objCoords = vec3(265.19, 217.84, 110.28),
    objYaw = -20.0,
    textCoords = vec3(265.19, 217.84, 110.28),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Fleeca Hawick Ave: vault bars (lockpick)
Config.DoorList['banks-fleeca-hawick'] = {
    alias = 8,
    objName = 'v_ilev_gb_vaubar',
    objCoords = vec3(314.61, -285.82, 54.49),
    textCoords = vec3(313.3, -285.45, 54.49),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Fleeca Legion Square: vault bars (lockpick)
Config.DoorList['banks-fleeca-legion'] = {
    alias = 9,
    objName = 'v_ilev_gb_vaubar',
    objCoords = vec3(148.96, -1047.12, 29.7),
    textCoords = vec3(148.96, -1047.12, 29.7),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Fleeca Rockford Hills: vault bars (lockpick)
Config.DoorList['banks-fleeca-rockford'] = {
    alias = 10,
    objName = 'v_ilev_gb_vaubar',
    objCoords = vec3(-351.7, -56.28, 49.38),
    textCoords = vec3(-351.7, -56.28, 49.38),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Fleeca Del Perro: vault bars (lockpick)
Config.DoorList['banks-fleeca-delperro'] = {
    alias = 11,
    objName = 'v_ilev_gb_vaubar',
    objCoords = vec3(-1208.12, -335.586, 37.759),
    textCoords = vec3(-1208.12, -335.586, 37.759),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}

-- Fleeca Great Ocean Hwy: vault bars (lockpick)
Config.DoorList['banks-fleeca-greatocean'] = {
    alias = 12,
    objName = 'v_ilev_gb_vaubar',
    objCoords = vec3(-2956.18, 483.96, 16.02),
    textCoords = vec3(-2956.18, 483.96, 16.02),
    authorizedJobs = { police = 0 },
    locked = true,
    pickable = true,
    distance = 1.5,
}
