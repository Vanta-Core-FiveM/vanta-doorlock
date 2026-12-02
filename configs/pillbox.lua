-- Pillbox Hill Medical Center (ambulance job).
-- These are the lower-floor fire doors of the Pillbox Hospital interior (MLO) that qb-ambulancejob's
-- locations are made for, taken from that MLO's community door list. If your Pillbox is a different
-- interior (for example Gabz), replace them with /newdoor: a door whose model isn't at these
-- coordinates is simply never found, so wrong entries do no harm.

Config.DoorList['pillbox-lower-hall1'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(333.7885, -593.4055, 28.8028) },
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(334.5754, -591.2445, 28.8028) },
    },
    textCoords = vec3(334.2, -592.3, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['pillbox-lower-wide'] = {
    objName = 'v_ilev_cor_firedoorwide',
    objCoords = vec3(337.2274, -584.0469, 28.8149),
    textCoords = vec3(337.5, -583.28, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['pillbox-lower-hall2'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(341.392, -572.5071, 28.819) },
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(342.1784, -570.3473, 28.819) },
    },
    textCoords = vec3(341.8, -571.4, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['pillbox-lower-garage'] = {
    doorType = 'double',
    doors = {
        { objName = 'hei_prop_heist_cutscene_doorc_r', objCoords = vec3(321.0088, -559.9609, 28.8803) },
        { objName = 'hei_prop_heist_cutscene_doorc_r', objCoords = vec3(318.7677, -561.0198, 28.8803) },
    },
    textCoords = vec3(319.9, -560.5, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['pillbox-lower-hall3'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(345.0586, -567.9648, 28.8205) },
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(347.2267, -568.7333, 28.8205) },
    },
    textCoords = vec3(346.1, -568.4, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['pillbox-lower-hall4'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(346.8181, -572.0256, 28.7973) },
        { objName = 'v_ilev_cor_firedoor', objCoords = vec3(346.031, -574.1888, 28.7973) },
    },
    textCoords = vec3(346.4, -573.1, 29.3),
    authorizedJobs = { ambulance = 0 },
    locked = true,
    distance = 2.5,
}
