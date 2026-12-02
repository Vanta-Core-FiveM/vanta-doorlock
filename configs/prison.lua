-- Bolingbroke Penitentiary. Gates 13-15 are opened by vanta-prison (Config.Gates gatekey = alias).

-- Bolingbroke: gate 1 (vanta-prison gate 13)
Config.DoorList['prison-gate1'] = {
    alias = 13,
    objName = 'prop_gate_prison_01',
    objCoords = vec3(1844.9, 2604.8, 44.6),
    textCoords = vec3(1844.9, 2608.5, 48.0),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 13,
}

-- Bolingbroke: gate 2 (vanta-prison gate 14)
Config.DoorList['prison-gate2'] = {
    alias = 14,
    objName = 'prop_gate_prison_01',
    objCoords = vec3(1818.5, 2604.8, 44.6),
    textCoords = vec3(1818.5, 2608.4, 48.0),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 13,
}

-- Bolingbroke: gate 3 (vanta-prison gate 15)
Config.DoorList['prison-gate3'] = {
    alias = 15,
    objName = 'prop_gate_prison_01',
    objCoords = vec3(1799.237, 2616.303, 44.6),
    textCoords = vec3(1795.941, 2616.969, 48.0),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 10,
}

-- outside doors
Config.DoorList['prison-yardgate'] = {
    objName = 'prop_fnclink_03gate5',
    objCoords = vec3(1796.322, 2596.574, 45.565),
    textCoords = vec3(1796.322, 2596.574, 45.965),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower1'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1821.677, 2477.265, 45.945),
    textCoords = vec3(1821.677, 2477.265, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower2'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1760.692, 2413.251, 45.945),
    textCoords = vec3(1760.692, 2413.251, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower3'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1543.58, 2470.252, 45.945),
    textCoords = vec3(1543.58, 2470.25, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower4'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1659.733, 2397.475, 45.945),
    textCoords = vec3(1659.733, 2397.475, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower5'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1537.731, 2584.842, 45.945),
    textCoords = vec3(1537.731, 2584.842, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower6'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1571.964, 2678.354, 45.945),
    textCoords = vec3(1571.964, 2678.354, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower7'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1650.18, 2755.104, 45.945),
    textCoords = vec3(1650.18, 2755.104, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower8'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1771.98, 2759.98, 45.945),
    textCoords = vec3(1771.98, 2759.98, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower9'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1845.7, 2699.79, 45.945),
    textCoords = vec3(1845.7, 2699.79, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-tower10'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1820.68, 2621.95, 45.945),
    textCoords = vec3(1820.68, 2621.95, 45.945),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- Bolingbroke Extra / To Offices
Config.DoorList['prison-offices'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1819.129, 2593.64, 46.0993),
    objYaw = 90.0,
    textCoords = vec3(1843.3, 2579.39, 45.98),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- To Changingroom
Config.DoorList['prison-changing'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1827.365, 2587.547, 46.0993),
    objYaw = 360.0,
    textCoords = vec3(1835.76, 2583.15, 45.95),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- To CrimChangingroom
Config.DoorList['prison-crimchanging'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1826.466, 2585.271, 46.0993),
    objYaw = 90.0,
    textCoords = vec3(1835.77, 2589.76, 45.95),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- To CheckingRoom
Config.DoorList['prison-checking'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1827.521, 2583.905, 45.2858),
    objYaw = 0.0,
    textCoords = vec3(1828.638, 2584.675, 45.9523),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2,
}

-- Checking Gate
Config.DoorList['prison-checkgate'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1837.714, 2595.185, 46.0993),
    objYaw = 270.0,
    textCoords = vec3(1837.714, 2595.185, 46.0993),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- To CheckingRoomFromCheck
Config.DoorList['prison-checkfromcheck'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1837.697, 2585.24, 46.0993),
    objYaw = 90.0,
    textCoords = vec3(1837.697, 2585.24, 46.0993),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.5,
}

-- To SecondCheckGate
Config.DoorList['prison-secondcheck'] = {
    objName = 'v_ilev_gtdoor',
    objCoords = vec3(1845.198, 2585.24, 46.0993),
    objYaw = 90.0,
    textCoords = vec3(1845.198, 2585.24, 46.0993),
    authorizedJobs = { police = 0 },
    locked = false,
    distance = 1.5,
}

-- To MainHall
Config.DoorList['prison-mainhall'] = {
    objName = 'v_ilev_ph_door002',
    objCoords = vec3(1791.18, 2593.11, 46.15),
    objYaw = 90.0,
    textCoords = vec3(1791.18, 2593.11, 546.15),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- To VisitorRoom
Config.DoorList['prison-visitor'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1784, 2599, 46),
    objYaw = 90.0,
    textCoords = vec3(1785.808, 2590.02, 44.797),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-visitor2'] = {
    objName = 'prison_prop_door1',
    objCoords = vec3(1786, 2600, 46),
    objYaw = 0.0,
    textCoords = vec3(1785.808, 2590.02, 44.797),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-visitor3'] = {
    doorType = 'double',
    doors = {
        { objName = 'prison_prop_door1', objYaw = 182.0, objCoords = vec3(1785, 2610, 46) },
        { objName = 'prison_prop_door1a', objYaw = 0.0, objCoords = vec3(1787, 2610, 46) },
    },
    textCoords = vec3(1785.83, 2609.59, 45.99),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-upper1'] = {
    doorType = 'double',
    doors = {
        { objName = 'prison_prop_door2', objYaw = 1.5, objCoords = vec3(1781, 2602, 51) },
        { objName = 'prison_prop_door2', objYaw = 180.0, objCoords = vec3(1778, 2602, 51) },
    },
    textCoords = vec3(1779.67, 2601.83, 50.71),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

Config.DoorList['prison-upper2'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1780, 2596, 51),
    objYaw = 0.0,
    textCoords = vec3(1785.808, 2590.02, 44.797),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-visitor4'] = {
    objName = 'prison_prop_door1',
    objCoords = vec3(1787, 2621, 46),
    objYaw = 0.0,
    textCoords = vec3(1785.808, 2590.02, 44.797),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-upper3'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1788, 2606, 51),
    objYaw = 270.0,
    textCoords = vec3(1785.808, 2590.02, 44.797),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-mainhall2'] = {
    doorType = 'double',
    doors = {
        { objName = 'prison_prop_door1', objYaw = 272.0, objCoords = vec3(1791.114, 2592.5039, 46.3132) },
        { objName = 'prison_prop_door1a', objYaw = 90.0, objCoords = vec3(1791, 2595, 46) },
    },
    textCoords = vec3(1791.08, 2593.76, 46.18),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- To DoctorRoom
Config.DoorList['prison-doctor'] = {
    objName = 'v_ilev_ph_gendoor002',
    objCoords = vec3(1786.4, 2579.8, 45.97),
    objYaw = 90.0,
    textCoords = vec3(1786.4, 2579.8, 45.97),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 1.0,
}

-- HallGate
Config.DoorList['prison-hallgate'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1786, 2567, 46),
    objYaw = 0.0,
    textCoords = vec3(1778.91, 2568.91, 46.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- HallGate 2
Config.DoorList['prison-hallgate2'] = {
    objName = 'prison_prop_door1',
    objCoords = vec3(1792, 2551, 46),
    objYaw = 270.0,
    textCoords = vec3(1773.49, 2568.9, 46.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-cellsupper'] = {
    doorType = 'double',
    doors = {
        { objName = 'prison_prop_door2', objYaw = 269.5, objCoords = vec3(1782, 2551, 50) },
        { objName = 'prison_prop_door2', objYaw = 90.0, objCoords = vec3(1782, 2553, 50) },
    },
    textCoords = vec3(1781.72, 2552.07, 49.57),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.5,
}

-- Gate To Work
Config.DoorList['prison-worksgate'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1786, 2552, 50),
    objYaw = 90.0,
    textCoords = vec3(1760.89, 2578.51, 46.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

-- Cell Maindoor
Config.DoorList['prison-cellmain'] = {
    objName = 'prison_prop_door2',
    objCoords = vec3(1785, 2550, 46),
    objYaw = 180.0,
    textCoords = vec3(1760.89, 2578.51, 46.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}

Config.DoorList['prison-cellside'] = {
    objName = 'prison_prop_door1a',
    objCoords = vec3(1776, 2551, 46),
    objYaw = 270.0,
    textCoords = vec3(1760.89, 2578.51, 46.07),
    authorizedJobs = { police = 0 },
    locked = true,
    distance = 2.0,
}
