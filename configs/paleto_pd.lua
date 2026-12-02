-- Paleto Bay Sheriff's Office.

-- Bureau Paleto Bay
Config.DoorList['paleto-pd-entrance'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_ph_gendoor002', objYaw = -135.0, objCoords = vec3(-436.5157, 6007.844, 28.1384) },
        { objName = 'v_ilev_ph_gendoor002', objYaw = 45.0, objCoords = vec3(-434.6776, 6009.681, 28.1384) },
    },
    textCoords = vec3(-435.57, 6008.76, 27.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- Back door left
Config.DoorList['paleto-pd-backleft'] = {
    objName = 'v_ilev_rc_door2',
    objCoords = vec3(-450.9664, 6006.086, 31.99),
    objYaw = 135.0,
    textCoords = vec3(-451.38, 6006.55, 31.84),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Back door right
Config.DoorList['paleto-pd-backright'] = {
    objName = 'v_ilev_rc_door2',
    objCoords = vec3(-447.2363, 6002.317, 31.84),
    objYaw = -45.0,
    textCoords = vec3(-446.77, 6001.84, 31.68),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Locker room
Config.DoorList['paleto-pd-locker1'] = {
    objName = 'v_ilev_rc_door2',
    objCoords = vec3(-450.7136, 6016.371, 31.8652),
    objYaw = -45.0,
    textCoords = vec3(-450.15, 6015.96, 31.71),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Locker room 2
Config.DoorList['paleto-pd-locker2'] = {
    objName = 'v_ilev_rc_door2',
    objCoords = vec3(-454.0435, 6010.243, 31.8611),
    objYaw = 45.0,
    textCoords = vec3(-453.56, 6010.73, 31.71),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Armory
Config.DoorList['paleto-pd-armory'] = {
    objName = 'v_ilev_arm_secdoor',
    objCoords = vec3(-439.1576, 5998.157, 31.8681),
    objYaw = -135.0,
    textCoords = vec3(-438.64, 5998.51, 31.71),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Interrogation room
Config.DoorList['paleto-pd-interrogation'] = {
    objName = 'v_ilev_arm_secdoor',
    objCoords = vec3(-436.6276, 6002.548, 28.1406),
    objYaw = 45.0,
    textCoords = vec3(-437.09, 6002.1, 27.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Entrance cells 1
Config.DoorList['paleto-pd-cellsentrance1'] = {
    objName = 'v_ilev_ph_cellgate1',
    objCoords = vec3(-438.228, 6006.167, 28.1356),
    objYaw = 45.0,
    textCoords = vec3(-438.61, 6005.64, 27.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Entrance cells 2
Config.DoorList['paleto-pd-cellsentrance2'] = {
    objName = 'v_ilev_ph_cellgate1',
    objCoords = vec3(-442.1082, 6010.052, 28.1356),
    objYaw = 45.0,
    textCoords = vec3(-442.55, 6009.61, 27.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Cel
Config.DoorList['paleto-pd-cell'] = {
    objName = 'v_ilev_ph_cellgate1',
    objCoords = vec3(-444.3682, 6012.223, 28.1356),
    objYaw = 45.0,
    textCoords = vec3(-444.77, 6011.74, 27.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Hallway (double doors)
Config.DoorList['paleto-pd-hallway'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_rc_door2', objYaw = 225.0, objCoords = vec3(-441.0185, 6012.795, 31.8652) },
        { objName = 'v_ilev_rc_door2', objYaw = 45.0, objCoords = vec3(-442.8578, 6010.958, 31.8652) },
    },
    textCoords = vec3(-442.09, 6011.93, 31.8652),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- Hallway to the back (double doors)
Config.DoorList['paleto-pd-hallwayback'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_rc_door2', objYaw = 135.0, objCoords = vec3(-447.7283, 6006.702, 31.8652) },
        { objName = 'v_ilev_rc_door2', objYaw = -45.0, objCoords = vec3(-449.5656, 6008.538, 31.8652) },
    },
    textCoords = vec3(-448.67, 6007.52, 31.8652),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}
