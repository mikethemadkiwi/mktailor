---------------------------------------------------------------
-- Tailoring Building Guff
---------------------------------------------------------------
StageDelay = 5000 -- time taken to load/unload/sort
OutsideVehiclePenaltyTime = 10 -- how long in seconds can player be out of vehicle before fail
returnOnFail = false -- if true, player returns to tailoring building on failstate
StageTimes = { -- time allowed per stage in seconds
    [1] = 500,
    [2] = 500,
    [3] = 240
}
DeliveryTimes = { -- time allowed per stage in seconds
    [1] = 800
}
RewardPerDeliveryItem = {
    min = 1,
    max = 2
}
DeliveryOfferTimeout = (5 * 60) -- 5 x 1 min
---------------------------------------------------------------
TextMessages = {
    ['veh_plate'] = 'WOOL',  -- WHOLE STRING must not be more than 5 characters or will break
    ['veh_plate2'] = 'SELL',
    -- Stage Descriptions
    ['stagename1'] = 'Pickup Wool From Barn',
    ['stagename2'] = 'Drive Wool to Soylent Textiles',
    ['stagename3'] = 'Drive Fabric to Tailor Building',
    -- Fail States
    ['failvehicle'] = 'You Exited The Vehicle!',
    ['failduration'] = 'You Took Too Long!',
    ['failangle'] = 'You are Facing the Wrong Way!',
    ['failspawn'] = 'Vehicle Spawn Blocked!',
    -- Proccessing Zone
    ['pb_loadwool'] = 'Loading Unprocessed Wool',
    ['pb_convertwool'] = 'Processing Wool to Fabric',
    ['pb_unloadfabric'] = 'Unloading Fabric',
    -- Tailor Menu
    ['menua_head1'] = '🧵 Tailor Menu 🧵',
    ['menua_head2'] = 'Pick an option:',
    ['menua_close1'] = '❌ Close Menu',
    ['menua_close2'] = 'Closes the tailor menu',
    ['menua_begin1'] = '🐑 Start Wool Pickup Mission',
    ['menua_begin2'] = 'Vehicle Mission: Drive wool to Factory',
    ['menua_adv1'] = '💳 Purchase Tailor Features',
    ['menua_adv2'] = 'Get Employees and Steady Income!',
    -- Advanced Tailor Menu
    ['menub_head1'] = '💳🧵 Advanced Tailor Menu 🧵💳',
    ['menub_head2'] = 'TailorBucks: ',
    ['menub_close1'] = '❌ Close Menu',
    ['menub_close2'] = 'Closes the tailor menu',
    ['menub_item1head'] = 'Purchase Items',
    ['menub_item1txt'] = 'get food/cash/items etc for Tailorbucks',
    ['menub_item2head'] = 'Purchase a Wool Driver',
    ['menub_item2txt'] = 'Supplies 1 Wool every 1 minutes',
    ['menub_item3head'] = 'Purchase a Seamstress',
    ['menub_item3txt'] = 'Makes 1 Shirt every 1 minutes',
    ['menub_item4head'] = 'Purchase an Ironing Worker',
    ['menub_item4txt'] = 'Irons 1 PackagedGoods every 1 minutes',
    ['menub_item5head'] = 'Purchase a Delivery Driver',
    ['menub_item5txt'] = 'Delivers 1 PackagedGoods every 1 minutes',
    -- Sewing Tailor Menu
    ['menuc_head1'] = '🧵 Sewing Tailor Menu 🧵',
    ['menuc_head2'] = 'Wool Left in Storage: ',
    ['menuc_close1'] = '❌ Close Menu',
    ['menuc_close2'] = 'Closes the tailor menu',
    ['menuc_item1head'] = 'Craft a Shirt',
    ['menuc_item1txt'] = 'Uses 1 Wool',
    ['menuc_item2head'] = 'Craft 5 Shirts',
    ['menuc_item2txt'] = 'Uses 5 Wool',
    ['menuc_item3head'] = 'Craft 10 Shirts',
    ['menuc_item3txt'] = 'Uses 10 Wool',
    -- Ironing Tailor Menu
    ['menud_head1'] = '🧵 Ironing Tailor Menu 🧵',
    ['menud_head2'] = 'Shirts Left in Storage: ',
    ['menud_close1'] = '❌ Close Menu',
    ['menud_close2'] = 'Closes the tailor menu',
    ['menud_item1head'] = 'Package 1 Goods',
    ['menud_item1txt'] = 'Uses 1 Shirt',
    ['menud_item2head'] = 'Package 5 Goods',
    ['menud_item2txt'] = 'Uses 5 Shirts',
    ['menud_item3head'] = 'Package 10 Goods',
    ['menud_item3txt'] = 'Uses 10 Shirts',
    -- Mission Display -- ( contains message display syntax. be cautious altering this )
    ['mission1'] = '~g~Mission Stage:~y~ ',
    ['mission2'] = '/3 ~g~- ~y~',
    ['mission3'] = '~g~Remaining Time [ ~o~',
    ['mission4'] = ' secs~g~]',
    ['delivery1'] = '~g~Delivery Stage:~y~ ',
    ['delivery2'] = ' ~g~- ~y~',
    ['delivery3'] = '~g~Remaining Time [ ~o~',
    ['delivery4'] = ' secs~g~]',
    ['failstate1'] = '~r~Mission Failed. Reason[ ~w~',
    ['failstate2'] = '~r~ ]',
    ['notinveh1'] = '~r~RETURN TO YOUR VEHICLE. Mission Fail: [',
    ['notinveh2'] = ']'
}
---------------------------------------------------------------
OnscreenMessageLoc = { 
    -- HPOS, VPOS, SIZE 
    -- || POS || 0.00 - 1.00 = 0-100% of screen 
    -- || SIZE || 0.0-1.0 = float % of standard font size 
    ['Fail'] = {0.25, 0.03, 0.6},
    ['Mission'] = {0.25, 0.03, 0.5},
    ['Mission2'] = {0.25, 0.06, 0.5},
    ['NotInVeh'] = {0.25, 0.1, 0.8},
    ['Stash'] = {0.75, 0.1, 0.8},
    ['Stash2'] = {0.75, 0.2, 0.8},
    ['Stash3'] = {0.75, 0.3, 0.8},
    ['Stash4'] = {0.75, 0.4, 0.8},
    ['Stash5'] = {0.75, 0.5, 0.8}
}
---------------------------------------------------------------
TailorBuilding = {
    ['Interior'] = 92674,
    ['Room'] = {
        ['Entrance'] = -1869811752,
        ['Main'] = -1906407714
    },
    ['PedModel'] = {
        ['DeliveryDriver'] = 's_f_m_sweatshop_01',
    },
    ['Truck'] = -16948145, -- bison
    ['Truck2'] = -810318068, -- speedo
    ['Coords'] = {
        ['Entrance'] = vector4(717.85, -974.17, 24.91, 20.23),
        ['Office'] = vector4(707.22, -965.18, 30.41, 166.05),
        ['Main'] = vector4(719.79, -964.97, 30.4, 85.53),
        ['Supply'] = vector4(705.91, -960.38, 30.4, 5.03),
        ['TruckSpawn'] = vector4(689.36, -966.89, 23.49, 180.65),
        ['Truck2Spawn'] = vector4(689.25, -967.24, 23.22, 183.32),
        ['Truck2Rot'] = vector3(0.5, 4.67, -176.67),
        -- ['WoolPickup'] = vector4(707.63, -986.69, 24.1, 273.04), -- debug spot
        -- ['SoylentTextile'] = vector4(758.57, -981.87, 25.47, 280.21), -- debug spot
        ['WoolPickup'] = vector4(2308.88, 4886.51, 41.35, 45.55),
        ['SoylentTextile'] = vector4(731.58, -1290.9, 25.82, 89.74),
        ['TruckDropoff'] = vector4(741.53, -955.14, 24.04, 268.96),
        ['DeliveryDriver'] = vector4(720.12, -970.49, 30.4, 2.24),
        ['Delivery'] = {
            vector4(429.48, -807.78, 29.49, 3.74), -- textile city
            vector4(71.71, -1391.39, 29.38, 252.18), -- across from unicorn
            vector4(-822.73, -1069.49, 11.33, 210.34), -- vespucci canals
            vector4(-1181.15, -764.15, 17.33, 305.53), -- del pierro
            vector4(-1447.27, -240.59, 49.82, 178.87), --Morningwood
            vector4(-705.98, -150.88, 37.42, 222.98), -- rockford
            vector4(-167.61, -300.93, 39.73, 131.59), --burton
            vector4(117.76, -233.81, 54.56, 158.96), -- alta
            vector4(-3179.21, 1034.45, 20.86, 152.66), -- chumash
            vector4(-1102.82, 2714.22, 19.11, 307.1), -- zancudo river
            vector4(617.39, 2775.28, 42.09, 188.51), --  Route 68 west
            vector4(1198.03, 2713.93, 38.22, 260.42), -- Route 68 east
            vector4(1697.67, 4821.75, 42.06, 268.32), -- grapeseed/dixon
            vector4(6.12, 6508.54, 31.88, 311.19) -- paleto bay
        }
    },
    ['Laptop'] =  {
        ['Hash'] = 1385417869,
        ['Location'] = vector3(707.304,-967.646,30.0)
    },
    ['Sewing'] = {
        ['modelhash'] = 262461191,
        ['modelname'] = 'prop_sewing_machine',
        ['location'] = {
            vector4(714.83, -972.11, 30.4, 92.22),
            vector4(714.86, -969.93, 30.4, 88.44),
            vector4(714.84, -967.73, 30.4, 89.06),
            vector4(718.8, -962.57, 30.4, 177.03),
            vector4(715.99, -962.44, 30.4, 176.51),
            vector4(718.75, -960.0, 30.4, 176.09),
            vector4(716.24, -960.04, 30.4, 175.26),
            vector4(713.69, -959.95, 30.4, 186.3)
        }
    },
    ['Ironing'] = {
        ['modelhash'] = -249304586,
        ['modelname'] ='prop_iron_01',
        ['location'] = {
            vector4(712.89, -970.81, 30.4, 87.32),
            vector4(712.86, -967.99, 30.4, 87.73)
        }
    }
}
---------------------------------------------------------------