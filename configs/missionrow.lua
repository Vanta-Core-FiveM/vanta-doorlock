-- Mission Row Police Department.

-- Front doors
Config.DoorList['missionrow-front'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_ph_door01', objYaw = -90.0, objCoords = vec3(434.7, -980.6, 30.8) },
        { objName = 'v_ilev_ph_door002', objYaw = -90.0, objCoords = vec3(434.7, -983.2, 30.8) },
    },
    textCoords = vec3(434.81, -981.93, 30.89),
    authorizedJobs = { police = 0 },
    locked = false,
    distance = 2.5,
}

Config.DoorList['missionrow-frontdesk'] = {
    objName = 'v_ilev_ph_gendoor004',
    objCoords = vec3(450.13, -986.88, 30.69),
    objYaw = 90.0,
    textCoords = vec3(450.13, -986.88, 30.69),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Rooftop
Config.DoorList['missionrow-rooftop'] = {
    objName = 'v_ilev_gtdoor02',
    objCoords = vec3(464.3, -984.6, 43.8),
    objYaw = 90.0,
    textCoords = vec3(464.38, -983.64, 43.8),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Hallway to roof
Config.DoorList['missionrow-roofhall'] = {
    objName = 'v_ilev_arm_secdoor',
    objCoords = vec3(461.32, -986.38, 30.69),
    objYaw = 90.0,
    textCoords = vec3(461.32, -986.38, 30.69),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Armory
Config.DoorList['missionrow-armory'] = {
    objName = 'v_ilev_arm_secdoor',
    objCoords = vec3(452.6, -982.7, 30.6),
    objYaw = -90.0,
    textCoords = vec3(452.95, -982.16, 30.99),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- Captain Office
Config.DoorList['missionrow-captain'] = {
    objName = 'v_ilev_ph_gendoor002',
    objCoords = vec3(447.72, -980.17, 30.81),
    objYaw = -180.0,
    textCoords = vec3(447.72, -980.17, 30.81),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- To downstairs (double doors)
Config.DoorList['missionrow-downstairs'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_ph_gendoor005', objYaw = 180.0, objCoords = vec3(443.9, -989.0, 30.6) },
        { objName = 'v_ilev_ph_gendoor005', objYaw = 0.0, objCoords = vec3(445.3, -988.7, 30.6) },
    },
    textCoords = vec3(444.71, -989.43, 30.92),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Mission Row Cells / Main Cells
Config.DoorList['missionrow-maincells'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(463.45, -992.6, 25.1),
    objYaw = 0.0,
    textCoords = vec3(463.45, -992.6, 25.1),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- Cell 1
Config.DoorList['missionrow-cell1'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(461.89, -993.31, 25.13),
    objYaw = -90.0,
    textCoords = vec3(461.89, -993.31, 25.13),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- Cell 2
Config.DoorList['missionrow-cell2'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(461.89, -998.81, 25.13),
    objYaw = 90.0,
    textCoords = vec3(461.89, -998.81, 25.13),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- Cell 3
Config.DoorList['missionrow-cell3'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(461.89, -1002.44, 25.13),
    objYaw = 90.0,
    textCoords = vec3(461.89, -1002.44, 25.13),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Back
Config.DoorList['missionrow-toback'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(464.61, -1003.64, 24.98),
    objYaw = 0.0,
    textCoords = vec3(464.61, -1003.64, 24.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- Mission Row Back / Back (double doors)
Config.DoorList['missionrow-backdoors'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_rc_door2', objYaw = 0.0, objCoords = vec3(467.3, -1014.4, 26.5) },
        { objName = 'v_ilev_rc_door2', objYaw = 180.0, objCoords = vec3(469.9, -1014.4, 26.5) },
    },
    textCoords = vec3(468.67, -1014.43, 26.48),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- Back Gate
Config.DoorList['missionrow-backgate'] = {
    objName = 'hei_prop_station_gate',
    objCoords = vec3(488.8, -1017.2, 27.1),
    objYaw = 90.0,
    textCoords = vec3(488.8, -1020.2, 30.0),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 14,
}

-- Mission Row Extension / Briefing room
Config.DoorList['missionrow-briefing'] = {
    doorType = 'double',
    doors = {
        { objName = 'v_ilev_ph_gendoor005', objYaw = 90.0, objCoords = vec3(455.94, -980.57, 26.67) },
        { objName = 'v_ilev_ph_gendoor005', objYaw = 270.0, objCoords = vec3(455.85, -982.14, 26.67) },
    },
    textCoords = vec3(455.86, -981.31, 26.86),
    authorizedJobs = { police = 0 },
    locked = false,
    distance = 2.5,
}

-- To Breakrooms
Config.DoorList['missionrow-breakrooms'] = {
    objName = 'v_ilev_ph_gendoor005',
    objCoords = vec3(465.62, -985.93, 25.74),
    objYaw = 90.0,
    textCoords = vec3(465.62, -985.93, 25.74),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- New Cell 1
Config.DoorList['missionrow-newcell1'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(468.57, -999.44, 25.07),
    objYaw = 180.0,
    textCoords = vec3(468.57, -999.44, 25.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- New Cell 2
Config.DoorList['missionrow-newcell2'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(472.16, -999.47, 25.05),
    objYaw = 180.0,
    textCoords = vec3(472.16, -999.47, 25.05),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- New Cell 3
Config.DoorList['missionrow-newcell3'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(476.4, -1007.68, 24.41),
    objYaw = 180.0,
    textCoords = vec3(476.4, -1007.68, 24.41),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- New Cell 4
Config.DoorList['missionrow-newcell4'] = {
    objName = 'v_ilev_ph_cellgate',
    objCoords = vec3(480.0, -1007.7, 24.41),
    objYaw = 180.0,
    textCoords = vec3(480.0, -1007.7, 24.41),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Photoroom
Config.DoorList['missionrow-photoroom'] = {
    objName = 'v_ilev_ph_gendoor006',
    objCoords = vec3(475.05, -995.08, 24.46),
    objYaw = 0.0,
    textCoords = vec3(475.05, -995.08, 24.46),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Standplace
Config.DoorList['missionrow-lineup'] = {
    objName = 'v_ilev_ph_gendoor006',
    objCoords = vec3(485.71, -996.08, 24.45),
    objYaw = 180.0,
    textCoords = vec3(485.71, -996.08, 24.45),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Interigation 1
Config.DoorList['missionrow-interrogation1'] = {
    objName = 'v_ilev_ph_gendoor005',
    objCoords = vec3(484.63, -999.74, 24.46),
    objYaw = 180.0,
    textCoords = vec3(484.63, -999.74, 24.46),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Interigation 2
Config.DoorList['missionrow-interrogation2'] = {
    objName = 'v_ilev_ph_gendoor005',
    objCoords = vec3(491.37, -999.81, 24.46),
    objYaw = 180.0,
    textCoords = vec3(491.37, -999.81, 24.46),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To Evidence
Config.DoorList['missionrow-evidence'] = {
    objName = 'v_ilev_ph_gendoor005',
    objCoords = vec3(470.78, -992.21, 25.12),
    objYaw = 180.0,
    textCoords = vec3(470.78, -992.21, 25.12),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- Police front gate
Config.DoorList['missionrow-frontgate'] = {
    objName = 'prop_facgate_07b',
    objCoords = vec3(419.99, -1025.0, 28.99),
    objYaw = -90.0,
    textCoords = vec3(419.9, -1021.04, 30.5),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 20,
}
