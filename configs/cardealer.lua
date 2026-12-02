-- Luxury Autos and the Pickle Rental (cardealer job).

-- Luxury Cars / Entrance Doors
Config.DoorList['cardealer-luxury-entrance'] = {
    doorType = 'double',
    doors = {
        { objName = 'prop_doorluxyry2', objYaw = 120.0, objCoords = vec3(-803.0223, -222.5841, 37.8798) },
        { objName = 'prop_doorluxyry2', objYaw = -60.0, objCoords = vec3(-801.9622, -224.5203, 37.8798) },
    },
    textCoords = vec3(-803.0223, -223.8222, 37.8798),
    authorizedJobs = { cardealer = 0, police = 0 },
    locked = true,
    distance = 3.5,
}

-- Side Entrance Doors
Config.DoorList['cardealer-luxury-side'] = {
    doorType = 'double',
    doors = {
        { objName = 'prop_doorluxyry', objYaw = -160.0, objCoords = vec3(-778.1855, -244.3013, 37.3339) },
        { objName = 'prop_doorluxyry', objYaw = 23.0, objCoords = vec3(-776.1591, -243.5013, 37.3339) },
    },
    textCoords = vec3(-777.1855, -244.0013, 37.3339),
    authorizedJobs = { cardealer = 0, police = 0 },
    locked = true,
    distance = 3.5,
}

-- Garage Doors
Config.DoorList['cardealer-luxury-garage'] = {
    doorType = 'double',
    doors = {
        { objName = 'prop_autodoor', objYaw = 0.0, objCoords = vec3(-770.6311, -240.0069, 37.4325) },
        { objName = 'prop_autodoor', objYaw = 0.0, objCoords = vec3(-765.6217, -237.9405, 37.4325) },
    },
    textCoords = vec3(-768.1264, -238.9737, 37.4325),
    authorizedJobs = { cardealer = 0, police = 0 },
    locked = true,
    distance = 13.0,
}

-- Pickle Rental / Front door 1
Config.DoorList['cardealer-pickle-front1'] = {
    objName = 'apa_prop_apa_cutscene_doorb',
    objCoords = vec3(-21.7128, -1392.778, 29.6385),
    objYaw = -180.0,
    textCoords = vec3(-22.3128, -1392.778, 29.6385),
    authorizedJobs = { cardealer = 0 },
    locked = true,
    distance = 2.5,
}

-- Front door 2
Config.DoorList['cardealer-pickle-front2'] = {
    objName = 'apa_prop_apa_cutscene_doorb',
    objCoords = vec3(-32.6799, -1392.064, 29.6385),
    objYaw = 0.0,
    textCoords = vec3(-32.1099, -1392.064, 29.6385),
    authorizedJobs = { cardealer = 0 },
    locked = true,
    distance = 2.5,
}

-- Door to cellar
Config.DoorList['cardealer-pickle-cellar'] = {
    objName = 'apa_prop_apa_cutscene_doorb',
    objCoords = vec3(-24.2267, -1403.067, 29.6385),
    objYaw = 90.0,
    textCoords = vec3(-24.2267, -1402.537, 29.6385),
    authorizedJobs = { cardealer = 0 },
    locked = true,
    distance = 1.5,
}

-- Back door
Config.DoorList['cardealer-pickle-back'] = {
    objName = 'apa_prop_apa_cutscene_doorb',
    objCoords = vec3(-21.2711, -1406.845, 29.6385),
    objYaw = 90.0,
    textCoords = vec3(-21.2711, -1406.245, 29.6385),
    authorizedJobs = { cardealer = 0 },
    locked = true,
    distance = 2.0,
}
