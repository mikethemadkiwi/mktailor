---------------------------------------------------------------------------
---------------------------------------------------------------------------
local WoolDriver = {}
local GoodsDriver = {}
local Tailors = {}
local GoodsOffers = {}
local GoodsAccepted = {}
local uuidList = {}
---------------------------------------------------------------------------
---------------------------------------------------------------------------
Strip_Control_and_Extended_Codes = function( str )
	local s = ""
	for i = 1, str:len() do
		if str:byte(i) >= 32 and str:byte(i) <= 126 then
			s = s .. str:sub(i,i)
		end
	end
	return s
 end
----
 Strip_Control_Codes = function( str )
	local s = ""
	for i in str:gmatch( "%C+" ) do
		 s = s .. i
	end
	return s
 end
----
getUserIdentifiers = function(source)
	local name = GetPlayerName(source)
	local firstStrip = Strip_Control_Codes(name)
	local stripName = Strip_Control_and_Extended_Codes(firstStrip)
	local ids = {}  
	ids.fivem = nil
	ids.steam  = nil
	ids.license  = nil
	ids.discord  = nil
	ids.xbl      = nil
	ids.live   = nil
	ids.ip       = nil
	ids.other = {}
	ids.lastlogin = os.time()
	ids.name = stripName
	for k,v in pairs(GetPlayerIdentifiers(source))do  
		if string.sub(v, 1, string.len("steam:")) == "steam:" then
			ids.steam = v      
		elseif string.sub(v, 1, string.len("fivem:")) == "fivem:" then
			ids.fivem = v
		elseif string.sub(v, 1, string.len("license:")) == "license:" then
			ids.license = v
		elseif string.sub(v, 1, string.len("license2:")) == "license2:" then
			ids.license2 = v
		elseif string.sub(v, 1, string.len("xbl:")) == "xbl:" then
			ids.xbl  = v
		elseif string.sub(v, 1, string.len("ip:")) == "ip:" then
			ids.ip = v
		elseif string.sub(v, 1, string.len("discord:")) == "discord:" then
			ids.discord = v
		elseif string.sub(v, 1, string.len("live:")) == "live:" then
			ids.live = v
		else
			table.insert(ids.other, v)
		end    
	end
	return ids
 end
----
execQuery = function(fn, query, parameters)
    local start = os.nanotime()
    local result = fn(query, parameters)
    local finish = os.nanotime()
    -- print('DB: '.. query ..'\n' .. (type(query) == 'string' and 1 or #query) .. ' queries in ' .. (finish - start) / 1e6 .. 'ms') 
    return result
end
----
function GetTime()
	local timestamp = os.time()
	local day = tonumber(os.date('*t', timestamp).wday)
	local hour = tonumber(os.date('%H', timestamp))
	local min = tonumber(os.date('%M', timestamp))
    local sec = tonumber(os.date('%S', timestamp))
	return {day = day, hour = hour, min = min, sec = sec}
end
----
function CheckWoolTimes()
    local CurrTime = os.time()
    for k,v in pairs(WoolDriver) do
        elapsed_time = os.difftime(v.StageFail, CurrTime) 
        if elapsed_time <= 0 then 
            if v.failsent == false then      
                TriggerClientEvent('mkjobs:WoolFailMission', v.pSrc, TextMessages['failduration'])
                v.failsent = true
            end
        end
    end
end
----
function CheckDeliveryTimes()
    local CurrTime = os.time()
    for k,v in pairs(GoodsDriver) do
        elapsed_time = os.difftime(v.StageFail, CurrTime) 
        if elapsed_time <= 0 then 
            if v.failsent == false then      
                TriggerClientEvent('mkjobs:DeliveryFailMission', v.pSrc, TextMessages['failduration'])
                v.failsent = true
            end
        end
    end
end
----
function CreateWoolMission(psrc, vehData)
    local goalDate = os.time()+StageTimes[1]
    local wUser = {
        ['pSrc'] = psrc,
        ['Stage'] = 1,
        ['StageFail'] = goalDate,
        ['StageTime'] = StageTimes[1],
        ['wVeh'] = vehData,
        ['failsent'] = false
    }
    return wUser
end
----
function CreateDelivery(psrc, vehData)
    local goalDate = os.time()+DeliveryTimes[1]
    local wUser = {
        ['pSrc'] = psrc,
        ['Stage'] = 1,
        ['StageFail'] = goalDate,
        ['StageTime'] = DeliveryTimes[1],
        ['wVeh'] = vehData,
        ['offer'] = GoodsAccepted[psrc],
        ['failsent'] = false
    }
    return wUser
end
----
function calcRandCostTotals(numitems)
    local tCash = 0
    local a = 0
    while( a < numitems ) do
        local nCash = math.random(RewardPerDeliveryItem.min, RewardPerDeliveryItem.max)
        tCash = (tCash + nCash)
        a = a+1
    end
    return tCash
end
----
function calculatePlayerAuto()
    for key, tObj in pairs(Tailors) do
        if GetPlayerEndpoint(key) ~= nil then
            local userIDs = getUserIdentifiers(key)
            if Tailors[key].unlocked == 1 then
                if Tailors[key].autoenabled == 1 then
                    if Tailors[key].packaged >= tObj.delivery then
                        if Tailors[key].packaged > 0 then
                            local ranval = calcRandCostTotals(tObj.delivery)
                            Tailors[key].waitingcash = (Tailors[key].waitingcash+ranval)
                            Tailors[key].packaged = (tObj.packaged-tObj.delivery)
                            if Tailors[key].waitingcash > 2500 then
                                Tailors[key].waitingcash = 2500
                                TriggerClientEvent('mkjobs:notenoughitems', key, "Tailor: You factory is at Max waiting Cash: $"..Tailors[key].waitingcash.."")
                            end
                        end
                    end
                    if Tailors[key].shirt >= tObj.ironing then
                        Tailors[key].packaged = (tObj.packaged+tObj.ironing)
                        if Tailors[key].packaged >= 25 then 
                            Tailors[key].packaged = 25 
                        else
                            Tailors[key].shirt = (tObj.shirt-tObj.ironing)
                        end
                    end
                    if Tailors[key].wool >= tObj.seamstress then
                        Tailors[key].shirt = (tObj.shirt+tObj.seamstress)
                        if Tailors[key].shirt >= 25 then 
                            Tailors[key].shirt = 25
                        else
                            Tailors[key].wool = (tObj.wool-tObj.seamstress)
                        end
                    end
                    Tailors[key].wool = (tObj.wool+tObj.driver)            
                    if Tailors[key].wool > 25 then 
                        Tailors[key].wool = 25 
                    end
                    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `wool` = ?, `shirt` = ?, `packaged` = ?, `waitingcash` = ? WHERE `uuid` = ?', { Tailors[key].wool, Tailors[key].shirt, Tailors[key].packaged, Tailors[key].waitingcash, uuidList[userIDs.license]})
                end
            end
        else
            Tailors[key] = nil
        end
    end
end
---------------------------------------------------------------------------
---------------------------------------------------------------------------
AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then
        print('Tailoring Module Loaded.')
    end
end)
----
RegisterServerEvent('mkjobs:requestTailorStash', function()
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    -- if uuidList[userIDs.license] == nil then
        uuidList[userIDs.license] = FetchUserUUID(userIDs)
    -- end
    local dbUser = execQuery(MySQL.query.await, 'SELECT * FROM `_mkJobs` WHERE `uuid` = ?', { uuidList[userIDs.license] })
	if dbUser[1] == nil then
        local newUser = execQuery(MySQL.query.await, 'INSERT INTO `_mkJobs` (license, name, uuid) VALUES (?,?,?)', { userIDs.license, userIDs.name, uuidList[userIDs.license] })
        dbUser = execQuery(MySQL.query.await, 'SELECT * FROM `_mkJobs` WHERE `uuid` = ?', { uuidList[userIDs.license] })
	end
    Tailors[pSrc] = dbUser[1]
    TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
end)
----
RegisterServerEvent('mkjobs:onMission', function(VehicleData)
    local pSrc = source
    WoolDriver[pSrc] = CreateWoolMission(pSrc, VehicleData)
    TriggerClientEvent('mkjobs:WoolStartMission', pSrc, WoolDriver[pSrc])
end)
----
RegisterServerEvent('mkjobs:adv:setauto', function(auto)
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    Tailors[pSrc].autoenabled = auto
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `autoenabled` = ? WHERE `uuid` = ?', { Tailors[pSrc].autoenabled, uuidList[userIDs.license]})
    TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
    Wait(100)
    TriggerClientEvent('mkjobs:tailormenu', pSrc)
end)
----
RegisterServerEvent('mkjobs:loadwoolcomplete', function()
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    Tailors[pSrc].wool = (Tailors[pSrc].wool+1)
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `wool` = ? WHERE `uuid` = ?', { Tailors[pSrc].wool, uuidList[userIDs.license]})
    print('Added 1 Wool to: ', uuidList[userIDs.license])
    WoolDriver[pSrc].Stage = 2     
    WoolDriver[pSrc].StageFail = os.time()+StageTimes[2]    
    WoolDriver[pSrc].StageTime = StageTimes[2]
    TriggerClientEvent('mkjobs:WoolConvertMission', pSrc, WoolDriver[pSrc])
end)
----
RegisterServerEvent('mkjobs:convertwoolcomplete', function()
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    Tailors[pSrc].wool = (Tailors[pSrc].wool+1)
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `wool` = ? WHERE `uuid` = ?', { Tailors[pSrc].wool, uuidList[userIDs.license]})
    print('Added 1 Wool to: ', uuidList[userIDs.license])
    WoolDriver[pSrc].Stage = 3     
    WoolDriver[pSrc].StageFail = os.time()+StageTimes[3]    
    WoolDriver[pSrc].StageTime = StageTimes[3]
    TriggerClientEvent('mkjobs:WoolDropOffMission', pSrc, WoolDriver[pSrc])
end)
----
RegisterServerEvent('mkjobs:dropoffwoolcomplete', function()
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    Tailors[pSrc].wool = (Tailors[pSrc].wool+1)
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `wool` = ? WHERE `uuid` = ?', { Tailors[pSrc].wool, uuidList[userIDs.license]})
    print('Added 1 Wool to: ', uuidList[userIDs.license])
    TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc]) 
    TriggerClientEvent('mkjobs:WoolEndMission', pSrc) 
    Tailors[pSrc].xp = (Tailors[pSrc].xp+10)
    Tailors[pSrc].waitingcash = (Tailors[pSrc].waitingcash+50)
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `xp` = ?, advxp = ?, waitingcash = ? WHERE `uuid` = ?', { Tailors[pSrc].xp, Tailors[pSrc].advxp, Tailors[pSrc].waitingcash, uuidList[userIDs.license]})    
    print('Added 10 xp & 1 advxp to: ', uuidList[userIDs.license])  
end)
----
RegisterServerEvent('mkjobs:esif', function()
    local pSrc = source
    local pVeh = NetworkGetEntityFromNetworkId(WoolDriver[pSrc].wVeh)
    DeleteEntity(pVeh)
    WoolDriver[pSrc] = nil
    TriggerClientEvent('mkjobs:WoolResetPlayer', pSrc)
end)
----
RegisterServerEvent('mkjobs:server:makeitem', function(numitems)    
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].wool > 0 then
        Tailors[pSrc].wool = (Tailors[pSrc].wool-numitems)
        Tailors[pSrc].shirt = (Tailors[pSrc].shirt+numitems)    
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `wool` = ?, shirt = ? WHERE `uuid` = ?', { Tailors[pSrc].wool, Tailors[pSrc].shirt, uuidList[userIDs.license]})
        print('Added Shirt & Removed Wool: ', uuidList[userIDs.license], numitems)
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have enough Wool")
    end
end)
----
RegisterServerEvent('mkjobs:server:ironitem', function(numitems)        
    local pSrc = source
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].shirt > 0 then
        Tailors[pSrc].shirt = (Tailors[pSrc].shirt-numitems)
        Tailors[pSrc].packaged = (Tailors[pSrc].packaged+numitems)    
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `shirt` = ?, packaged = ? WHERE `uuid` = ?', { Tailors[pSrc].shirt, Tailors[pSrc].packaged, uuidList[userIDs.license]})
        print('Added Packaged & Removed Shirt: ', uuidList[userIDs.license], numitems)
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have enough Shirts")
    end
end)
----
RegisterServerEvent('mkjobs:server:requestclothingdelivery', function() 
    local pSrc = source    
    if GoodsOffers[pSrc] == nil then
        GoodsOffers[pSrc] = {}
        GoodsOffers[pSrc][1] = {
            itemnum = 5, 
            location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
            cash = calcRandCostTotals(5),
            offertime = os.time()+DeliveryOfferTimeout,
            offeraccepted = false,
            deliverystate = 0,
            deliverytimeout = DeliveryTimes[1]
        }
        GoodsOffers[pSrc][2] = {
            itemnum = 10, 
            location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
            cash = calcRandCostTotals(10),
            offertime = os.time()+DeliveryOfferTimeout,
            offeraccepted = false,
            deliverystate = 0,
            deliverytimeout = DeliveryTimes[1]
        }
        GoodsOffers[pSrc][3] = {
            itemnum = 25, 
            location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
            cash = calcRandCostTotals(25),
            offertime = os.time()+DeliveryOfferTimeout,
            offeraccepted = false,
            deliverystate = 0,
            deliverytimeout = DeliveryTimes[1]
        }
        TriggerClientEvent('mkjobs:DeliveryOffer', pSrc, GoodsOffers[pSrc])
    else
        if GoodsOffers[pSrc][1].offertime < os.time() then
            GoodsOffers[pSrc] = {}
            GoodsOffers[pSrc][1] = {
                itemnum = 5, 
                location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
                cash = calcRandCostTotals(5),
                offertime = os.time()+DeliveryOfferTimeout,
                offeraccepted = false,
                deliverystate = 0,
                deliverytimeout = DeliveryTimes[1]
            }
            GoodsOffers[pSrc][2] = {
                itemnum = 10, 
                location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
                cash = calcRandCostTotals(10),
                offertime = os.time()+DeliveryOfferTimeout,
                offeraccepted = false,
                deliverystate = 0,
                deliverytimeout = DeliveryTimes[1]
            }
            GoodsOffers[pSrc][3] = {
                itemnum = 25, 
                location = TailorBuilding.Coords.Delivery[math.random(#TailorBuilding.Coords.Delivery)], 
                cash = calcRandCostTotals(25),
                offertime = os.time()+DeliveryOfferTimeout,
                offeraccepted = false,
                deliverystate = 0,
                deliverytimeout = DeliveryTimes[1]
            }
            TriggerClientEvent('mkjobs:DeliveryOffer', pSrc, GoodsOffers[pSrc])
        else
            TriggerClientEvent('mkjobs:DeliveryOffer', pSrc, GoodsOffers[pSrc])
        end
    end
end)
----
RegisterServerEvent('mkjobs:server:deliveryaccepted', function(dAccepted)
    local pSrc = source    
    GoodsAccepted[pSrc] = dAccepted
    GoodsAccepted[pSrc].offeraccepted = true
    GoodsAccepted[pSrc].deliverytimeout = os.time()+DeliveryTimes[1]
    TriggerClientEvent('mkjobs:DeliveryAccepted', pSrc, GoodsAccepted[pSrc])
    print(pSrc, GoodsAccepted[pSrc].itemnum, GoodsAccepted[pSrc].cash, GoodsAccepted[pSrc].deliverytimeout, 'Accepted!')
end)
----
RegisterServerEvent('mkjobs:onDelivery', function(VehicleData)
    local pSrc = source    
    GoodsDriver[pSrc] = CreateDelivery(pSrc, VehicleData)
    TriggerClientEvent('mkjobs:DeliveryStartMission', pSrc, GoodsDriver[pSrc])
end)
----
RegisterServerEvent('mkjobs:server:deliverycomplete', function()
    local pSrc = source 
    local userIDs = getUserIdentifiers(pSrc)
    Tailors[pSrc].packaged = (Tailors[pSrc].packaged-GoodsDriver[source].offer.itemnum)
    Tailors[pSrc].xp = (Tailors[pSrc].xp+10)
    Tailors[pSrc].advxp = (Tailors[pSrc].advxp+1)
    Tailors[pSrc].waitingcash = (Tailors[pSrc].waitingcash+GoodsDriver[source].offer.cash)
    local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `xp` = ?, `advxp` = ?, `packaged` = ?, `waitingcash` = ? WHERE `uuid` = ?', { Tailors[pSrc].xp, Tailors[pSrc].advxp, Tailors[pSrc].packaged, Tailors[pSrc].waitingcash, uuidList[userIDs.license]})    
    print('Added 10 xp & 1 advxp to: ', uuidList[userIDs.license])
    TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
    TriggerClientEvent('mkjobs:DeliveryEndMission', pSrc) 
end)
----
RegisterServerEvent('mkjobs:esol', function()
    local pSrc = source 
    local pVeh = NetworkGetEntityFromNetworkId(GoodsDriver[pSrc].wVeh)
    DeleteEntity(pVeh)
    GoodsDriver[pSrc] = nil
    GoodsOffers[pSrc] = nil
    GoodsAccepted[pSrc] = nil
    TriggerClientEvent('mkjobs:DeliveryResetPlayer', pSrc)
end)
----
RegisterServerEvent('mkjobs:collecttailorincome', function()
    local pSrc = source 
    if Tailors[pSrc].waitingcash > 0 then
        local userIDs = getUserIdentifiers(pSrc)
        RewardPlayer(pSrc, Tailors[pSrc].waitingcash)
        Tailors[pSrc].waitingcash = 0
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `waitingcash` = ? WHERE `uuid` = ?', { Tailors[pSrc].waitingcash, uuidList[userIDs.license]}) 
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have anything to collect!")
    end
end)
----
RegisterServerEvent('mkjobs:unlockadvanced', function()
    local pSrc = source 
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].advxp > 0 then
        Tailors[pSrc].advxp = (Tailors[pSrc].advxp-1)
        Tailors[pSrc].unlocked = 1
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `unlocked` = ?, `advxp` = ? WHERE `uuid` = ?', { Tailors[pSrc].unlocked, Tailors[pSrc].advxp, uuidList[userIDs.license]}) 
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
        Wait(100)
        TriggerClientEvent('mkjobs:tailormenu', pSrc)
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have TailorBucks! Go Deliver Goods!")
    end
end)
----
RegisterServerEvent('mkjobs:buydriver', function()
    local pSrc = source 
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].advxp > 0 then
        Tailors[pSrc].advxp = (Tailors[pSrc].advxp-1)
        Tailors[pSrc].driver = (Tailors[pSrc].driver+1)
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `driver` = ?, `advxp` = ? WHERE `uuid` = ?', { Tailors[pSrc].driver, Tailors[pSrc].advxp, uuidList[userIDs.license]}) 
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
        Wait(100)
        TriggerClientEvent('mkjobs:tailormenu', pSrc)
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have TailorBucks! Go Deliver Goods!")
    end
end)
----
RegisterServerEvent('mkjobs:buyseamstress', function()
    local pSrc = source 
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].advxp > 0 then
        Tailors[pSrc].advxp = (Tailors[pSrc].advxp-1)
        Tailors[pSrc].seamstress = (Tailors[pSrc].seamstress+1)
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `seamstress` = ?, `advxp` = ? WHERE `uuid` = ?', { Tailors[pSrc].seamstress, Tailors[pSrc].advxp, uuidList[userIDs.license]}) 
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
        Wait(100)
        TriggerClientEvent('mkjobs:tailormenu', pSrc)
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have TailorBucks! Go Deliver Goods!")
    end
end)
----
RegisterServerEvent('mkjobs:buyironing', function()
    local pSrc = source 
    local userIDs = getUserIdentifiers(pSrc)
    if Tailors[pSrc].advxp > 0 then
        Tailors[pSrc].advxp = (Tailors[pSrc].advxp-1)
        Tailors[pSrc].ironing = (Tailors[pSrc].ironing+1)
        local saveGP = execQuery(MySQL.update.await, 'UPDATE `_mkJobs` SET `ironing` = ?, `advxp` = ? WHERE `uuid` = ?', { Tailors[pSrc].ironing, Tailors[pSrc].advxp, uuidList[userIDs.license]}) 
        TriggerClientEvent('mkjobs:woolupdate', pSrc, Tailors[pSrc])
        Wait(100)
        TriggerClientEvent('mkjobs:tailormenu', pSrc)
    else
        TriggerClientEvent('mkjobs:notenoughitems', source, "You don't have TailorBucks! Go Deliver Goods!")
    end
end)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- 1 Second Cycle
CreateThread(function()
	while true do
		CheckWoolTimes()
		CheckDeliveryTimes()
		Wait(1000)
	end
end)
-- 1 Minute Cycle
CreateThread(function()
	while true do
        calculatePlayerAuto()
		Wait((60000))
	end
end)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
-- RegisterNetEvent('mkplayers:server:uuid', function (uuid)
--     uuidList[uuid[1]] = uuid[2]
-- end)