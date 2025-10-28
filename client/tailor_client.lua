---------------------------------------------------------------------------
---------------------------------------------------------------------------
local OldInterior = 0
local WoolMissionDetails = nil
local DeliveryMissionDetails = nil
local missionstage = 0
local missionname = ""
local woolpickup = nil
local woolconvert = nil
local wooldropoff = nil
local woolVeh = nil
local woolVehPlate = nil
local failState = nil
local elapsed_time = 0
local outsideVeh = 0
local woolBlip = nil
local WoolMissionPZ = nil
local isinMissionPZ = false
local WoolDeliveryPZ = nil
local isinDeliveryPZ = false
local DeliveryDriver = nil
local DeliveryOffers = nil
local DeliveryAccepted = nil
local TailorStash = nil
local FailedAttemps = 0
local SucceededAttempts = 0
local NeededAttempts = 0
local isinSewingRange = false
local isinIroningRange = false
local taskInProcess = false
tZones = {
    ['sewing'] = {},
    ['ironing'] = {}
}
CONTROLS = {
    next = 187, --INPUT_FRONTEND_DOWN
    prev = 188, --INPUT_FRONTEND_UP
    exit = 194, --INPUT_FRONTEND_RRIGHT
    accept = 201, --INPUT_FRONTEND_ACCEPT
    cancel = 202, --INPUT_FRONTEND_CANCEL
    enter = 23 -- INPUT_ENTER
}
---------------------------------------------------------------------------
---------------------------------------------------------------------------
tMenu = MenuV:CreateMenu(TextMessages['menua_head1'], 'Please Choose an Option', 'center', 183, 218, 85, 'size-175', 'default', 'menuv', 'mkTailor_namespace', 'TailorMenu')
advMenu = MenuV:CreateMenu(TextMessages['menub_head1'], TextMessages['menub_head2'], 'center', 183, 218, 85, 'size-175', 'default', 'menuv', 'mkTailor2_namespace', 'AdvTailorMenu')
sewMenu = MenuV:CreateMenu('Sewing Machine', 'Please Choose an Option', 'center', 183, 218, 85, 'size-175', 'default', 'menuv', 'mkTailor3_namespace', 'SewTailorMenu')
ironMenu = MenuV:CreateMenu('Ironing Board', 'Please Choose an Option', 'center', 183, 218, 85, 'size-175', 'default', 'menuv', 'mkTailor4_namespace', 'ironTailorMenu')
deliveryMenu = MenuV:CreateMenu('Delivery Offer', 'Please Choose an Option', 'center', 183, 218, 85, 'size-175', 'default', 'menuv', 'mkTailor5_namespace', 'ironTailorMenu')
---------------------------------------------------------------------------
---------------------------------------------------------------------------
function makeFivemInstructionalScaleform(keysTable)
    local scaleform = RequestScaleformMovie("instructional_buttons")
    while not HasScaleformMovieLoaded(scaleform) do
        Wait(10)
    end
    BeginScaleformMovieMethod(scaleform, "CLEAR_ALL")
    EndScaleformMovieMethod()
    BeginScaleformMovieMethod(scaleform, "SET_CLEAR_SPACE")
    ScaleformMovieMethodAddParamInt(200)
    EndScaleformMovieMethod()
    for btnIndex, keyData in ipairs(keysTable) do
        local btn = GetControlInstructionalButton(0, keyData[2], true)
        BeginScaleformMovieMethod(scaleform, "SET_DATA_SLOT")
        ScaleformMovieMethodAddParamInt(btnIndex - 1)
        ScaleformMovieMethodAddParamPlayerNameString(btn)
        BeginTextCommandScaleformString("STRING")
        AddTextComponentSubstringKeyboardDisplay(keyData[1])
        EndTextCommandScaleformString()
        EndScaleformMovieMethod()
    end
    BeginScaleformMovieMethod(scaleform, "DRAW_INSTRUCTIONAL_BUTTONS")
    EndScaleformMovieMethod()
    BeginScaleformMovieMethod(scaleform, "SET_BACKGROUND_COLOUR")
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(0)
    ScaleformMovieMethodAddParamInt(10)
    EndScaleformMovieMethod()
    return scaleform
end
----
function SMS_Message(NotiPic, SenderName, Subject, MessageText, IconType, PlaySound)
    local handle = RegisterPedheadshot(PlayerPedId())
    while not IsPedheadshotReady(handle) or not IsPedheadshotValid(handle) do
        Citizen.Wait(0)
    end
    local txd = GetPedheadshotTxdString(handle)
    if NotiPic ~= "CHAR_MULTIPLAYER" then
        txd = NotiPic
    end
    BeginTextCommandThefeedPost("STRING")
    AddTextComponentSubstringPlayerName(MessageText)
    local title = SenderName
    local subtitle = Subject
    local iconType = IconType
    local flash = false
    EndTextCommandThefeedPostMessagetext(txd, txd, flash, iconType, title, subtitle)
    local showInBrief = true
    local blink = false
    EndTextCommandThefeedPostTicker(blink, showInBrief)
    UnregisterPedheadshot(handle)
    if PlaySound then PlaySoundFrontend(GetSoundId(), "Text_Arrive_Tone", "Phone_SoundSet_Default", true) end
end
----
function SpawnDeliveryDriver() 
    RequestModel(TailorBuilding.PedModel.DeliveryDriver)
    while not HasModelLoaded(TailorBuilding.PedModel.DeliveryDriver) do
        Wait(0)
    end
    DeliveryDriver = CreatePed(0, TailorBuilding.PedModel.DeliveryDriver, TailorBuilding.Coords.DeliveryDriver[1], TailorBuilding.Coords.DeliveryDriver[2], (TailorBuilding.Coords.DeliveryDriver[3]-1.0), TailorBuilding.Coords.DeliveryDriver[4], false, false)
    FreezeEntityPosition(DeliveryDriver, true)
    SetEntityInvincible(DeliveryDriver, true)
    SetBlockingOfNonTemporaryEvents(DeliveryDriver, true)
    PlaceObjectOnGroundProperly(DeliveryDriver)		
end
----
function DeleteDeliveryDriver()	
    if DeliveryDriver ~= nil then DeletePed(DeliveryDriver) end
end
----
function createTailoring()
    CreateThread(function()
       
    end)
end
----
function clearTailoring()
    ClearGpsMultiRoute()
    if woolBlip ~= nil then
        RemoveBlip(woolBlip)
    end
    if WoolDeliveryPZ ~= nil then
        WoolDeliveryPZ:destroy()
        WoolDeliveryPZ = nil
    end
    if WoolMissionPZ ~= nil then
        WoolMissionPZ:destroy()
        WoolMissionPZ = nil
    end
    Wait(10)
end
----
function smallestAngleDiff( target, source )
    local a = target - source    
    if (a > 180) then
        a = a - 360
    elseif (a < -180) then
        a = a + 360
    end    
    return a
end
----
local function loadModel(model)
    while not HasModelLoaded(model) do
        Wait(0)
        RequestModel(model)
    end
    return model
end
----
local function loadDict(dict, anim)
    while not HasAnimDictLoaded(dict) do
        Wait(0)
        RequestAnimDict(dict)
    end
    return dict
end
----
function unloadHeadingCheck(vehTar, wVeh)
    local vehHeading = GetEntityHeading(wVeh)
    local tarHeading = vehTar[4]
    local VehV3 = GetEntityCoords(wVeh)
    local anglediff = (tarHeading- vehHeading)
    if (anglediff > 180) then
        anglediff = anglediff - 360
    elseif (anglediff < -180) then
        anglediff = anglediff + 360
    end 
    local shouldUnload = { 
        ['loadanglefound'] = false,
        ['angle'] = anglediff
    }
    if anglediff >= -30 and anglediff <= 30 then
        shouldUnload['loadanglefound'] = true
    end
    return shouldUnload
end
----
function EnumerateEntitiesWithinDistance(entities, isPlayerEntities, coords, maxDistance)
	local nearbyEntities = {}
	if coords then
		coords = vector3(coords.x, coords.y, coords.z)
	else
		local playerPed = PlayerPedId()
		coords = GetEntityCoords(playerPed)
	end
	for k, entity in pairs(entities) do
		local distance = #(coords - GetEntityCoords(entity))
		if distance <= maxDistance then
			nearbyEntities[#nearbyEntities+1] = isPlayerEntities and k or entity
            SetVehicleForwardSpeed(entity, 1.0) -- this moves the vehicle out of the way?!?
		end
	end
	return nearbyEntities
end
----
function GetVehiclesInArea(coords, maxDistance) -- Vehicle inspection in designated area
	return EnumerateEntitiesWithinDistance(GetGamePool('CVehicle'), false, coords, maxDistance)
end
----
function IsSpawnPointClear(coords, maxDistance) -- Check the spawn point to see if it's empty or not:
	return #GetVehiclesInArea(coords, maxDistance) == 0
end
----
function CreateWoolPickupRoute()
    ClearGpsMultiRoute()
    StartGpsMultiRoute(6, false, true)
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['TruckSpawn'][1], TailorBuilding['Coords']['TruckSpawn'][2], TailorBuilding['Coords']['TruckSpawn'][3])
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['WoolPickup'][1],TailorBuilding['Coords']['WoolPickup'][2],TailorBuilding['Coords']['WoolPickup'][3])
    SetGpsMultiRouteRender(true)
end
----
function CreateWoolConvertRoute()
    ClearGpsMultiRoute()
    StartGpsMultiRoute(6, false, true)
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['WoolPickup'][1],TailorBuilding['Coords']['WoolPickup'][2],TailorBuilding['Coords']['WoolPickup'][3])
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['SoylentTextile'][1],TailorBuilding['Coords']['SoylentTextile'][2],TailorBuilding['Coords']['SoylentTextile'][3])
    SetGpsMultiRouteRender(true)
end
----
function CreateWoolDropoffRoute()
    ClearGpsMultiRoute()
    StartGpsMultiRoute(6, false, true)
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['SoylentTextile'][1],TailorBuilding['Coords']['SoylentTextile'][2],TailorBuilding['Coords']['SoylentTextile'][3])
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['TruckDropoff'][1],TailorBuilding['Coords']['TruckDropoff'][2],TailorBuilding['Coords']['TruckDropoff'][3])
    SetGpsMultiRouteRender(true)
end
----
function CreateDeliveryRoute(DropoffLocation)
    ClearGpsMultiRoute()
    StartGpsMultiRoute(6, false, true)
    AddPointToGpsMultiRoute(TailorBuilding['Coords']['TruckSpawn'][1], TailorBuilding['Coords']['TruckSpawn'][2], TailorBuilding['Coords']['TruckSpawn'][3])
    AddPointToGpsMultiRoute(DropoffLocation[1],DropoffLocation[2],DropoffLocation[3])
    SetGpsMultiRouteRender(true)
end
----
function draw2screen(text, r, g, b, a, x, y, scale)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextScale(scale, scale)
    SetTextColour(r, g, b, a)
    SetTextDropShadow(0, 0, 0, 0, 255)
    SetTextEdge(1, 0, 0, 0, 255)
    SetTextDropShadow()
    SetTextOutline()
    BeginTextCommandDisplayText("STRING")
    AddTextComponentSubstringPlayerName(text)
    EndTextCommandDisplayText(x, y)
end
----
function openGui(time)
    SetNuiFocus(true, false)
    SendNUIMessage({type = "open", time = time})
end 
----
function closeMenu(type)
    SetNuiFocus(false, false)
    status = type
    taskInProcess = false
end
----
function taskBar(difficulty)
    if taskInProcess then return end
    taskInProcess = true
    openGui(difficulty)
    while taskInProcess do 
        local playerPed = PlayerPedId()
        if IsPedRagdoll(playerPed) or IsPedBeingStunned(playerPed) then 
            SetNuiFocus(false, false)
            SendNUIMessage({type = "close"})
            taskInProcess = false
            return false
        end
        Citizen.Wait(0) 
    end
    Citizen.Wait(200)
    if status == "success" then
        return true
    else
        return false
    end
end
---------------------------------------------------------------------------
---------------------------------------------------------------------------
AddEventHandler('onResourceStart', function(resource)
    if resource == GetCurrentResourceName() then    
        DeleteDeliveryDriver()
        SpawnDeliveryDriver()
        Citizen.Wait(100)
        createTailoring()
        print('Tailoring Module Loaded.')        
        TriggerServerEvent('mkplayers:uuidrequest')
    end
end)
----
AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() then
        DeleteDeliveryDriver()
        clearTailoring()
    end
end)
----
RegisterNUICallback('fail', function(data, cb)
    closeMenu("fail")
end)
----
RegisterNUICallback('success', function(data, cb)
    closeMenu("success")
end)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
RegisterNetEvent('mkjobs:tailormenu', function()    
    if not tMenu.IsOpen then
        tMenu:ClearItems()
        tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menua_begin1'], value = 'n', description = TextMessages['menua_begin2'], select = function(i)
            TriggerEvent('mkjobs:beginwooldelivery')
            MenuV:CloseAll()
        end })
        tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Collect Tailor Income', value = 'n', description = 'Currently Waiting: $'..TailorStash.waitingcash..'', select = function(i)
            MenuV:CloseAll()
            TriggerServerEvent('mkjobs:collecttailorincome')
        end })
        if TailorStash.unlocked == 1 then            
            tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = '-= TailorBucks: '..TailorStash.advxp..' =-', value = 'n', description = 'The Amount of Upgrade Credits you have', select = function(i) end })
            tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Drivers: '..TailorStash.driver..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                TriggerServerEvent('mkjobs:buydriver', (TailorStash.driver+1))
            end })
            tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Seamstress: '..TailorStash.seamstress..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                TriggerServerEvent('mkjobs:buyseamstress', (TailorStash.seamstress+1))
            end })
            tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Ironing Worker: '..TailorStash.ironing..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                TriggerServerEvent('mkjobs:buyironing', (TailorStash.ironing+1))
            end })
            if TailorStash.autoenabled == 1 then      
                tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Auto: Enabled', value = 'n', description = 'Select to disable Automode.', select = function(i)
                    TriggerServerEvent('mkjobs:adv:setauto', 0)
                    MenuV:CloseAll()
                end })
            else      
                tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Auto: Disabled', value = 'n', description = 'Select to enable Automode.', select = function(i)
                    TriggerServerEvent('mkjobs:adv:setauto', 1)
                    MenuV:CloseAll()
                end })
            end
        else
            tMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = "Unlock Advanced Features", value = 'n', description = "Unlocks Adv Features. Cost : 1 TailorBuck", select = function(i)
                MenuV:CloseAll()
                Citizen.Wait(100)
                TriggerServerEvent('mkjobs:unlockadvanced')
            end })
        end
        MenuV:OpenMenu(tMenu)
    end
end)
----
RegisterNetEvent('mkjobs:advancedtailoring', function()
    if not advMenu.IsOpen then
        -- MenuV:CloseAll(function()
            advMenu:SetSubtitle(TextMessages['menub_head2']..TailorStash.advxp..'')
            advMenu:ClearItems() 
            advMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Drivers: '..TailorStash.driver..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                print('this DEFINATELY ran')
                TriggerServerEvent('mkjobs:buydriver')
            end })
            advMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Seamstress: '..TailorStash.seamstress..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                TriggerServerEvent('mkjobs:buyseamstress')
            end })
            advMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = 'Ironing Worker: '..TailorStash.ironing..'', value = 'n', description = 'Purchase More for 1 TailorBuck', select = function(i) 
                MenuV:CloseAll()
                TriggerServerEvent('mkjobs:buyironing')
            end })
            MenuV:OpenMenu(advMenu)
        -- end)
    end
end)
----
RegisterNetEvent('mkjobs:sewingmenu', function()
    sewMenu:ClearItems()    
    if TailorStash.unlocked == 1 then
        local sewStr = "Wool: "..TailorStash.wool.." Incoming: "..TailorStash.driver.." Outgoing: "..TailorStash.seamstress.. ""
        sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = sewStr, value = 'n', description = 'Values are Items-per-minute', select = function(i) end })
    else
        local sewStr = "Wool: "..TailorStash.wool..""
        sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = sewStr, value = 'n', description = 'Upgrade to AutoIncrease Items. Visit the Laptop', select = function(i) end })
    end
    if TailorStash.wool < 5 then
        if TailorStash.wool > 0 then
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item1head'], value = 'n', description = TextMessages['menuc_item1txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 1)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(sewMenu)
        else
            MenuV:CloseAll()
            SMS_Message('CHAR_MULTIPLAYER', "System", "Error", 'You do not have enough Wool to Sew', 1, true)
        end
    else
        if TailorStash.wool < 10 then
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item1head'], value = 'n', description = TextMessages['menuc_item1txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 1)
                MenuV:CloseAll()
            end })
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item2head'], value = 'n', description = TextMessages['menuc_item2txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 5)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(sewMenu)
        else
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item1head'], value = 'n', description = TextMessages['menuc_item1txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 1)
                MenuV:CloseAll()
            end })
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item2head'], value = 'n', description = TextMessages['menuc_item2txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 5)
                MenuV:CloseAll()
            end })
            sewMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menuc_item3head'], value = 'n', description = TextMessages['menuc_item3txt'], select = function(i)
                TriggerEvent('mkjobs:makeitem', 10)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(sewMenu)
        end
    end
end)
----
RegisterNetEvent('mkjobs:ironingmenu', function()
    ironMenu:ClearItems()  
    if TailorStash.unlocked == 1 then
        local ironStr = "Shirt: "..TailorStash.shirt.." Incoming: "..TailorStash.seamstress.." Outgoing: "..TailorStash.ironing.. ""
        ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = ironStr, value = 'n', description = 'Values are Items-per-minute', select = function(i) end })
    else
        local ironStr = "Shirt: "..TailorStash.shirt..""
        ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = ironStr, value = 'n', description = 'Upgrade to AutoIncrease Items. Visit the Laptop', select = function(i) end })
    end
    if TailorStash.shirt < 5 then 
        if TailorStash.shirt > 0 then
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item1head'], value = 'n', description = TextMessages['menud_item1txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 1)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(ironMenu)
        else
            MenuV:CloseAll()
            SMS_Message('CHAR_MULTIPLAYER', "System", "Error", 'You do not have enough Shirts to Iron', 1, true)
        end
    else
        if TailorStash.shirt < 10 then
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item1head'], value = 'n', description = TextMessages['menud_item1txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 1)
                MenuV:CloseAll()
            end })
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item2head'], value = 'n', description = TextMessages['menud_item2txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 5)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(ironMenu)
        else
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item1head'], value = 'n', description = TextMessages['menud_item1txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 1)
                MenuV:CloseAll()
            end })
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item2head'], value = 'n', description = TextMessages['menud_item2txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 5)
                MenuV:CloseAll()
            end })
            ironMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = TextMessages['menud_item3head'], value = 'n', description = TextMessages['menud_item3txt'], select = function(i)
                TriggerEvent('mkjobs:ironitem', 10)
                MenuV:CloseAll()
            end })
            MenuV:OpenMenu(ironMenu)
        end
    end
end)
----
RegisterNetEvent('mkjobs:makeitem', function(itemnum)
    if TailorStash.wool > 0 then
        local finished = taskBar(30000)
        if not finished then
            isActive = false
        else  
            local finished = taskBar(15000)
            if not finished then
                isActive = false
            else   
                TriggerServerEvent('mkjobs:server:makeitem', itemnum)
                SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Shirts: "..(TailorStash.shirt+itemnum).." Total. Remaining Wool: ["..(TailorStash.wool-itemnum).."]", 1, true)
            end
        end
    else
        TriggerEvent('mkjobs:notenoughitems', "You don't have enough Wool")
    end
end)
----
RegisterNetEvent('mkjobs:ironitem', function(itemnum)
    if TailorStash.shirt > 0 then
        local finished = taskBar(30000)
        if not finished then
            isActive = false
        else  
            local finished = taskBar(15000)
            if not finished then
                isActive = false
            else   
                TriggerServerEvent('mkjobs:server:ironitem', itemnum)
                SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Packaged: "..(TailorStash.packaged+itemnum).." Total. Remaining Shirts: ["..(TailorStash.shirt-itemnum).."]", 1, true)
            end
        end
    else
        TriggerEvent('mkjobs:notenoughitems', "You don't have enough Shirts")
    end
end)
----
RegisterNetEvent('mkjobs:notenoughitems', function(neimsg)
    SMS_Message('CHAR_MULTIPLAYER', "System", "Notification", neimsg, 1, true)
end)
----
RegisterNetEvent('mkjobs:beginwooldelivery', function()
    if WoolMissionDetails == nil then
        local isclear = IsSpawnPointClear(TailorBuilding['Coords']['TruckSpawn'], 10.0)
        if isclear == false then
            SMS_Message('CHAR_MULTIPLAYER', "System", "Error", "Vehicle Spawn Occupied. Try Again in a few moments", 1, true)
        else
            --- fade em out here
            SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['TruckSpawn'][1]+1.25, TailorBuilding['Coords']['TruckSpawn'][2]+1.25,TailorBuilding['Coords']['TruckSpawn'][3], false, false, false, true)
            local ModelHash = TailorBuilding['Truck']
            if not IsModelInCdimage(ModelHash) then return end
            RequestModel(ModelHash)
            while not HasModelLoaded(ModelHash) do
                Wait(0)
            end
            woolVeh = CreateVehicle(ModelHash, TailorBuilding['Coords']['TruckSpawn'], TailorBuilding['Coords']['TruckSpawn'][4], true, true) -- Spawns a networked vehicle on your current coords
            SetModelAsNoLongerNeeded(ModelHash)
            TaskWarpPedIntoVehicle(PlayerPedId(), woolVeh, -1)
            woolVehPlate = TextMessages['veh_plate']..''..tostring(math.random(1000, 9999))
            Wait(10)
            SetVehicleNumberPlateText(woolVeh, woolVehPlate)
            --- fade em in here
            Wait(10)
            SetVehicleEngineOn(woolVeh, true, true)
            Wait(10)
            TriggerServerEvent('mkjobs:onMission', woolVeh)            
            SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Head to Wool Pickup", 1, true)
        end    
    else
        print('How did this trigger?? you shouldnt be able to see this menu to trigger it. error[69-1337]')
    end
end)
----
RegisterNetEvent('mkjobs:WoolStartMission', function(MissionDetails)
    WoolMissionDetails = MissionDetails
    elapsed_time = MissionDetails.StageTime
    clearTailoring()
    CreateWoolPickupRoute()
    WoolMissionPZ = CircleZone:Create(vector3(TailorBuilding['Coords']['WoolPickup'][1],TailorBuilding['Coords']['WoolPickup'][2],TailorBuilding['Coords']['WoolPickup'][3]), 3.0, {
        name="woolpickup",
        debugPoly=false,
    })
end)
----
RegisterNetEvent('mkjobs:WoolPickup', function()
    local hc = unloadHeadingCheck(TailorBuilding['Coords']['WoolPickup'], woolVeh)
    if hc['loadanglefound'] == true then
        local finished = taskBar(10000)
        if not finished then
            isActive = false
        else  
            local finished = taskBar(10000)
            if not finished then
                isActive = false
            else   
                TriggerServerEvent('mkjobs:loadwoolcomplete')
                SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Head to Wool Processing", 1, true)
            end
        end
    else
        SMS_Message('CHAR_MULTIPLAYER', "System", "Error", TextMessages['failangle'], 1, true)
    end
end)
----
RegisterNetEvent('mkjobs:WoolConvertMission', function(MissionDetails)
    WoolMissionDetails = MissionDetails
    elapsed_time = MissionDetails.StageTime
    clearTailoring()
    CreateWoolConvertRoute()
    WoolMissionPZ = CircleZone:Create(vector3(TailorBuilding['Coords']['SoylentTextile'][1],TailorBuilding['Coords']['SoylentTextile'][2],TailorBuilding['Coords']['SoylentTextile'][3]), 3.0, {
        name="woolconvert",
        debugPoly=false,
    })   
end)
----
RegisterNetEvent('mkjobs:WoolConvert', function()
    local hc = unloadHeadingCheck(TailorBuilding['Coords']['SoylentTextile'], woolVeh)
    if hc['loadanglefound'] == true then
        local finished = taskBar(10000)
        if not finished then
            isActive = false
        else  
            local finished = taskBar(10000)
            if not finished then
                isActive = false
            else
                TriggerServerEvent('mkjobs:convertwoolcomplete')
                SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Head to Unloading Dock", 1, true)
            end
        end
    else
        SMS_Message('CHAR_MULTIPLAYER', "System", "Error", TextMessages['failangle'], 1, true)
    end
end)
----
RegisterNetEvent('mkjobs:WoolDropOffMission', function(MissionDetails)
    WoolMissionDetails = MissionDetails
    elapsed_time = MissionDetails.StageTime
    clearTailoring()
    CreateWoolDropoffRoute()
    WoolMissionPZ = CircleZone:Create(vector3(TailorBuilding['Coords']['TruckDropoff'][1],TailorBuilding['Coords']['TruckDropoff'][2],TailorBuilding['Coords']['TruckDropoff'][3]), 3.0, {
        name="wooldropoff",
        debugPoly=false,
    })  
end)
----
RegisterNetEvent('mkjobs:WoolDropoff', function()
    local hc = unloadHeadingCheck(TailorBuilding['Coords']['TruckDropoff'], woolVeh)
    if hc['loadanglefound'] == true then   
        local finished = taskBar(10000)
        if not finished then
            isActive = false
        else  
            local finished = taskBar(10000)
            if not finished then
                isActive = false
            else   
                TriggerServerEvent('mkjobs:dropoffwoolcomplete')
                SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Wool Delivered.", 1, true)
            end
        end
    else
        SMS_Message('CHAR_MULTIPLAYER', "System", "Error", TextMessages['failangle'], 1, true)
    end
end)
----
RegisterNetEvent('mkjobs:WoolEndMission', function()
    DoScreenFadeOut(1000)
    while IsScreenFadingOut() do
        Wait(100)
    end
    NetworkFadeOutEntity(woolVeh, true, true); 
    while NetworkIsEntityFading(woolVeh) do
        Wait(10)
    end
    clearTailoring()
    WoolMissionDetails = nil
    TriggerServerEvent('mkjobs:esif')
end)
----
RegisterNetEvent('mkjobs:WoolFailMission', function(Reason)
    WoolMissionDetails = nil        
    TriggerServerEvent('mkjobs:esif')
    failState = Reason
    DoScreenFadeOut(1000)
    while IsScreenFadingOut() do
        Wait(100)
    end
    NetworkFadeOutEntity(woolVeh, true, true); 
    while NetworkIsEntityFading(woolVeh) do
        Wait(10)
    end
    clearTailoring()
end)
----
RegisterNetEvent('mkjobs:WoolResetPlayer', function()
    DeleteVehicle(woolVeh)
    FreezeEntityPosition(PlayerPedId(), true);
    if failState ~= nil then
        if returnOnFail == true then
            SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3], false, false, false, true)
            SetEntityHeading(PlayerPedId(), TailorBuilding['Coords']['Supply'][4])
            RequestCollisionAtCoord(TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3])
            while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
                Wait(10)
            end
        end
    else
        SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3], false, false, false, true)
        SetEntityHeading(PlayerPedId(), TailorBuilding['Coords']['Supply'][4])
        RequestCollisionAtCoord(TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3])
        while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
            Wait(10)
        end
    end
    FreezeEntityPosition(PlayerPedId(), false);
    DoScreenFadeIn(1000);
    while IsScreenFadingIn() do
        Wait(100)
    end
    createTailoring()
    Wait(5000)
    failState = nil   
end)
----
RegisterNetEvent('mkjobs:DeliveryOffer', function(dOffer)
    if not deliveryMenu.IsOpen then
        deliveryMenu:ClearItems()
        if TailorStash.unlocked == 1 then
            local ironStr = "Goods: "..TailorStash.packaged.." Incoming: "..TailorStash.ironing.." Outgoing: "..TailorStash.delivery.. ""
            deliveryMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = ironStr, value = 'n', description = 'Values are Items-per-minute.', select = function(i) end })
        else
            local ironStr = "Goods: "..TailorStash.packaged..""
            deliveryMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = ironStr, value = 'n', description = 'Upgrade to AutoIncrease Items. Visit the Laptop', select = function(i) end })
        end
        if TailorStash.packaged >= 5 then
            for key, offer in pairs(dOffer) do
                local zName = GetNameOfZone(offer.location[1],offer.location[2],offer.location[3])
                local zonetxt = "Deliver to ["..zName.."]"
                local paytxt = ""..offer.itemnum.." Goods for $"..offer.cash..""
                if TailorStash.packaged >= offer.itemnum then
                    deliveryMenu:AddButton({ ignoreUpdate = i ~= 10, icon = '👁️', label = zonetxt, value = 'n', description = paytxt, select = function(i)
                        TriggerServerEvent('mkjobs:server:deliveryaccepted', offer)
                        MenuV:CloseAll()
                    end })
                end 
            end
            MenuV:OpenMenu(deliveryMenu) 
        else    
            TriggerEvent('mkjobs:notenoughitems', "You don't have enough Packaged Goods")
        end 
    end
end)
                
----
RegisterNetEvent('mkjobs:DeliveryAccepted', function(dObject)
    if DeliveryMissionDetails == nil then
        local isclear = IsSpawnPointClear(TailorBuilding['Coords']['TruckSpawn'], 10.0)
        if isclear == false then
            SMS_Message('CHAR_MULTIPLAYER', "System", "Error", "Vehicle Spawn Occupied. Try Again in a few moments", 1, true)
        else
            --- fade em out here
            SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['TruckSpawn'][1]+1.25, TailorBuilding['Coords']['TruckSpawn'][2]+1.25,TailorBuilding['Coords']['TruckSpawn'][3], false, false, false, true)
            local ModelHash = TailorBuilding['Truck']
            if not IsModelInCdimage(ModelHash) then return end
            RequestModel(ModelHash)
            while not HasModelLoaded(ModelHash) do
                Wait(0)
            end
            woolVeh = CreateVehicle(ModelHash, TailorBuilding['Coords']['TruckSpawn'], TailorBuilding['Coords']['TruckSpawn'][4], true, true) -- Spawns a networked vehicle on your current coords
            SetModelAsNoLongerNeeded(ModelHash)
            TaskWarpPedIntoVehicle(PlayerPedId(), woolVeh, -1)
            woolVehPlate = TextMessages['veh_plate2']..''..tostring(math.random(1000, 9999))
            Wait(10)
            SetVehicleNumberPlateText(woolVeh, woolVehPlate)
            --- fade em in here
            Wait(10)
            SetVehicleEngineOn(woolVeh, true, true)
            Wait(10)
            TriggerServerEvent('mkjobs:onDelivery', woolVeh)    
            SMS_Message('CHAR_MULTIPLAYER', "Mission", "Objective", "Head to Delivery Location", 1, true)
        end
    else
        print('How did this trigger?? you shouldnt be able to see this menu to trigger it. error[69-1337]')
    end
end)
----
RegisterNetEvent('mkjobs:StartDelivery', function(MissionDetails)
    WoolMissionDetails = MissionDetails
    elapsed_time = MissionDetails.StageTime
end)
----
RegisterNetEvent('mkjobs:dismissdelivery', function()
    -- TriggerEvent('qb-menu:client:closeMenu',{})   
end)
----
RegisterNetEvent('mkjobs:DeliveryStartMission', function(MissionDetails)
    DeliveryMissionDetails = MissionDetails
    elapsed_time = MissionDetails.StageTime
    clearTailoring()
    CreateDeliveryRoute(MissionDetails.offer.location)
    WoolDeliveryPZ = CircleZone:Create(vector3(MissionDetails.offer.location[1],MissionDetails.offer.location[2],MissionDetails.offer.location[3]), 35.0, {
        name="deliverypoint",
        debugPoly=false,
    })
    WoolSalePZ = CircleZone:Create(vector3(MissionDetails.offer.location[1],MissionDetails.offer.location[2],MissionDetails.offer.location[3]), 1.0, {
        name="salepoint",
        debugPoly=false,
    })  
end)
----
RegisterNetEvent('mkjobs:DeliveryComplete', function()
    TriggerServerEvent('mkjobs:server:deliverycomplete')
end)
----
RegisterNetEvent('mkjobs:DeliveryEndMission', function()
    DoScreenFadeOut(1000)
    while IsScreenFadingOut() do
        Wait(100)
    end
    NetworkFadeOutEntity(woolVeh, true, true); 
    while NetworkIsEntityFading(woolVeh) do
        Wait(10)
    end
    clearTailoring()
    DeliveryMissionDetails = nil
    TriggerServerEvent('mkjobs:esol')
end)
----
RegisterNetEvent('mkjobs:DeliveryFailMission', function(Reason)
    DeliveryMissionDetails = nil        
    TriggerServerEvent('mkjobs:esol')
    failState = Reason
    DoScreenFadeOut(1000)
    while IsScreenFadingOut() do
        Wait(100)
    end
    NetworkFadeOutEntity(woolVeh, true, true); 
    while NetworkIsEntityFading(woolVeh) do
        Wait(10)
    end
    clearTailoring()
end)
----
RegisterNetEvent('mkjobs:DeliveryResetPlayer', function()
    DeleteVehicle(woolVeh)
    FreezeEntityPosition(PlayerPedId(), true);
    if failState ~= nil then
        if returnOnFail == true then
            SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3], false, false, false, true)
            SetEntityHeading(PlayerPedId(), TailorBuilding['Coords']['Supply'][4])
            RequestCollisionAtCoord(TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3])
            while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
                Wait(10)
            end
        end
    else
        SetEntityCoords(PlayerPedId(), TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3], false, false, false, true)
        SetEntityHeading(PlayerPedId(), TailorBuilding['Coords']['Supply'][4])
        RequestCollisionAtCoord(TailorBuilding['Coords']['Supply'][1], TailorBuilding['Coords']['Supply'][2], TailorBuilding['Coords']['Supply'][3])
        while not HasCollisionLoadedAroundEntity(PlayerPedId()) do
            Wait(10)
        end
    end
    FreezeEntityPosition(PlayerPedId(), false);
    DoScreenFadeIn(1000);
    while IsScreenFadingIn() do
        Wait(100)
    end
    createTailoring()
    Wait(5000)
    failState = nil   
end)
----
RegisterNetEvent('mkjobs:woolupdate', function(TailorObj)
    TailorStash = TailorObj
end)
---------------------------------------------------------------------------
---------------------------------------------------------------------------
Citizen.CreateThread(function() 
    DeleteDeliveryDriver()
    SpawnDeliveryDriver()
    Citizen.Wait(100)
	createTailoring()
end)
----
CreateThread(function()
	while true do
		Wait(1000)
        if NetworkIsPlayerActive(PlayerId()) then
            if elapsed_time > 0 then
            elapsed_time = elapsed_time-1 
            end
            if WoolMissionDetails ~= nil then
                if not IsPedInAnyVehicle(PlayerPedId(), true) then
                    if outsideVeh == OutsideVehiclePenaltyTime then
                        TriggerEvent('mkjobs:WoolFailMission', TextMessages['failvehicle'])
                    else
                        outsideVeh = (outsideVeh+1)
                    end
                else
                    outsideVeh = 0
                end
            end
            if DeliveryMissionDetails ~= nil then
                if not IsPedInAnyVehicle(PlayerPedId(), true) then
                    if isinDeliveryPZ ~= true then
                        if outsideVeh == OutsideVehiclePenaltyTime then
                            TriggerEvent('mkjobs:DeliveryFailMission', TextMessages['failvehicle'])
                        else
                            outsideVeh = (outsideVeh+1)
                        end                        
                    end
                else
                    outsideVeh = 0
                end
            end
        end
    end
end)
--------------BLIP LOOP--------------
Citizen.CreateThread(function()
	while true do
		Citizen.Wait(1000)
        if NetworkIsPlayerActive(PlayerId()) then
            if WoolMissionDetails ~= nil then
                if WoolMissionDetails.Stage == 1 then
                    if not DoesBlipExist(woolBlip) then                    
                        woolBlip = AddBlipForCoord(TailorBuilding['Coords']['WoolPickup'][1], TailorBuilding['Coords']['WoolPickup'][2], TailorBuilding['Coords']['WoolPickup'][3])
                        SetBlipSprite(woolBlip, 605)
                        SetBlipDisplay(woolBlip, 4)
                        SetBlipScale(woolBlip, 1.0)
                        SetBlipColour(woolBlip, 28)
                        SetBlipAsShortRange(woolBlip, true)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString("Wool Stage 1")
                        EndTextCommandSetBlipName(woolBlip)
                    end
                end
                if WoolMissionDetails.Stage == 2 then
                    if not DoesBlipExist(woolBlip) then                    
                        woolBlip = AddBlipForCoord(TailorBuilding['Coords']['SoylentTextile'][1], TailorBuilding['Coords']['SoylentTextile'][2], TailorBuilding['Coords']['SoylentTextile'][3])
                        SetBlipSprite(woolBlip, 605)
                        SetBlipDisplay(woolBlip, 4)
                        SetBlipScale(woolBlip, 1.0)
                        SetBlipColour(woolBlip, 28)
                        SetBlipAsShortRange(woolBlip, true)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString("Wool Stage 2")
                        EndTextCommandSetBlipName(woolBlip)
                    end
                end
                if WoolMissionDetails.Stage == 3 then
                    if not DoesBlipExist(woolBlip) then                    
                        woolBlip = AddBlipForCoord(TailorBuilding['Coords']['TruckDropoff'][1], TailorBuilding['Coords']['TruckDropoff'][2], TailorBuilding['Coords']['TruckDropoff'][3])
                        SetBlipSprite(woolBlip, 605)
                        SetBlipDisplay(woolBlip, 4)
                        SetBlipScale(woolBlip, 1.0)
                        SetBlipColour(woolBlip, 28)
                        SetBlipAsShortRange(woolBlip, true)
                        BeginTextCommandSetBlipName("STRING")
                        AddTextComponentString("Wool Stage 2")
                        EndTextCommandSetBlipName(woolBlip)
                    end
                end

            end
            if DeliveryMissionDetails ~= nil then
                if not DoesBlipExist(woolBlip) then                    
                    woolBlip = AddBlipForCoord(DeliveryMissionDetails.offer.location[1],DeliveryMissionDetails.offer.location[2],DeliveryMissionDetails.offer.location[3])
                    SetBlipSprite(woolBlip, 605)
                    SetBlipDisplay(woolBlip, 4)
                    SetBlipScale(woolBlip, 1.0)
                    SetBlipColour(woolBlip, 28)
                    SetBlipAsShortRange(woolBlip, true)
                    BeginTextCommandSetBlipName("STRING")
                    AddTextComponentString("Goods Sale Zone")
                    EndTextCommandSetBlipName(woolBlip)
                end
            end
        end
    end
end)
----
CreateThread(function()
	while true do
        if NetworkIsPlayerActive(PlayerId()) then
            if GetInteriorFromEntity(pPed) == TailorBuilding['Interior'] then
                TriggerServerEvent('mkjobs:requestTailorStash')
            end
        end
		Wait(5000)
    end
end)
----
CreateThread(function()
    while true do
        if NetworkIsPlayerActive(PlayerId()) then  
            
            if WoolMissionPZ ~= nil then      
                local plyPed = PlayerPedId()
                local coord = GetEntityCoords(plyPed)
                isinMissionPZ = WoolMissionPZ:isPointInside(coord)                
            end
            if WoolDeliveryPZ ~= nil then      
                local plyPed = PlayerPedId()
                local coord = GetEntityCoords(plyPed)
                isinDeliveryPZ = WoolDeliveryPZ:isPointInside(coord)                
            end 
            if WoolSalePZ ~= nil then      
                local plyPed = PlayerPedId()
                local coord = GetEntityCoords(plyPed)
                isinSalePZ = WoolSalePZ:isPointInside(coord) 
            end

        end
        Wait(500)
    end
end)  
----
CreateThread(function()
	while true do
		Wait(1)
        if NetworkIsPlayerActive(PlayerId()) then        
            pPed = PlayerPedId()
            pCoords = GetEntityCoords(pPed)
            if GetInteriorFromEntity(pPed) == TailorBuilding['Interior'] then
                local distcheck = GetDistanceBetweenCoords(TailorBuilding['Coords']['Supply'][1],TailorBuilding['Coords']['Supply'][2],0, pCoords.x, pCoords.y, 0, false)
                if distcheck <= 2.5 then                
                    draw2screen('XP: ['..TailorStash.xp..'] TailorBucks: ['..TailorStash.advxp..']', 255, 255, 255, 0.8, OnscreenMessageLoc['Stash'][1],OnscreenMessageLoc['Stash'][2],OnscreenMessageLoc['Stash'][3])
                    draw2screen('Wool ['..TailorStash.wool..']', 255, 255, 255, 0.8, OnscreenMessageLoc['Stash2'][1],OnscreenMessageLoc['Stash2'][2],OnscreenMessageLoc['Stash2'][3])
                    draw2screen('Shirt: ['..TailorStash.shirt..'] Goods: ['..TailorStash.packaged..']', 255, 255, 255, 0.8, OnscreenMessageLoc['Stash3'][1],OnscreenMessageLoc['Stash3'][2],OnscreenMessageLoc['Stash3'][3])
                    if TailorStash.unlocked == 1 then
                        draw2screen('Drivers: ['..TailorStash.driver..'], Seamstress: ['..TailorStash.seamstress..']', 255, 255, 255, 0.8, OnscreenMessageLoc['Stash4'][1],OnscreenMessageLoc['Stash4'][2],OnscreenMessageLoc['Stash4'][3])            
                        draw2screen('Ironing: ['..TailorStash.ironing..']', 255, 255, 255, 0.8, OnscreenMessageLoc['Stash5'][1],OnscreenMessageLoc['Stash5'][2],OnscreenMessageLoc['Stash5'][3])            
                    end
                else
                    DrawMarker(0, TailorBuilding['Coords']['Supply'][1],TailorBuilding['Coords']['Supply'][2],TailorBuilding['Coords']['Supply'][3]+1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 255, 255, 255, 50, true, true, 2, null, null, false)
                end
                SetScaleformMovieAsNoLongerNeeded()                    
                isinSewingRange = false
                for k, v in pairs(TailorBuilding['Sewing']['location']) do
                    local distcheck3 = GetDistanceBetweenCoords(v[1],v[2],0, pCoords.x, pCoords.y, 0, false)
                    if distcheck3 <= 1.5 then
                        isinSewingRange = true
                    end
                end
                isinIroningRange = false
                for k, v in pairs(TailorBuilding['Ironing']['location']) do
                    local distcheck3 = GetDistanceBetweenCoords(v[1],v[2],0, pCoords.x, pCoords.y, 0, false)
                    if distcheck3 <= 1.5 then
                        isinIroningRange = true
                    end
                end
                if isinSewingRange ~= true then                    
                    for k, v in pairs(TailorBuilding['Sewing']['location']) do
                        DrawMarker(0, v[1],v[2],v[3]+0.7, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 255, 255, 255, 50, true, true, 2, null, null, false)
                    end
                else
                    local fivemScaleform = makeFivemInstructionalScaleform({{'Use Sewing Machine', CONTROLS.accept}})
                    DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)                        
                    if not sewMenu.IsOpen then
                        if IsControlJustPressed(0, CONTROLS.accept) then
                            MenuV:CloseAll(function()
                                TriggerEvent('mkjobs:sewingmenu')
                            end)
                        end
                    end
                end
                if isinIroningRange ~= true then
                    for k, v in pairs(TailorBuilding['Ironing']['location']) do
                        DrawMarker(0, v[1],v[2],v[3]+0.7, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 255, 255, 255, 50, true, true, 2, null, null, false)
                    end
                else
                    local fivemScaleform = makeFivemInstructionalScaleform({{'Use Ironing Board', CONTROLS.accept}})
                    DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)                        
                    if not ironMenu.IsOpen then
                        if IsControlJustPressed(0, CONTROLS.accept) then
                            MenuV:CloseAll(function()
                                TriggerEvent('mkjobs:ironingmenu')
                            end)
                        end
                    end
                end                
                local distcheck2 = GetDistanceBetweenCoords(TailorBuilding['Laptop']['Location'][1],TailorBuilding['Laptop']['Location'][2],0, pCoords.x, pCoords.y, 0, false)
                if distcheck2 >= 1.5 then
                    DrawMarker(0, TailorBuilding['Laptop']['Location'][1],TailorBuilding['Laptop']['Location'][2],TailorBuilding['Laptop']['Location'][3]+1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 255, 255, 255, 50, true, true, 2, null, null, false)
                else
                    
                    local fivemScaleform = makeFivemInstructionalScaleform({{'Use Tailor Laptop', CONTROLS.accept}})
                    DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)
                    if not tMenu.IsOpen then
                        if IsControlJustPressed(0, CONTROLS.accept) then
                            MenuV:CloseAll(function()
                                TriggerEvent('mkjobs:tailormenu')
                            end)
                        end
                    end

                end
                -- DRAWMARKER CHECKS
                local DeliveryguyMarker = GetDistanceBetweenCoords(TailorBuilding['Coords']['DeliveryDriver'][1],TailorBuilding['Coords']['DeliveryDriver'][2],0, pCoords.x, pCoords.y, 0, false)
                if DeliveryguyMarker >= 1.5 then
                    DrawMarker(0, TailorBuilding['Coords']['DeliveryDriver'][1],TailorBuilding['Coords']['DeliveryDriver'][2],TailorBuilding['Coords']['DeliveryDriver'][3]+1.2, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.1, 0.1, 0.1, 255, 255, 255, 50, true, true, 2, null, null, false)
                else
                    local fivemScaleform = makeFivemInstructionalScaleform({{'Request Clothing Delivery', CONTROLS.accept}})
                    DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)                                                
                    if not deliveryMenu.IsOpen then
                        if IsControlJustPressed(0, CONTROLS.accept) then
                            MenuV:CloseAll(function()
                                TriggerServerEvent('mkjobs:server:requestclothingdelivery')
                            end)
                        end
                    end
                end
            end
            if failState ~= nil then
                draw2screen(TextMessages['failstate1']..''..failState..''..TextMessages['failstate2'], 255, 255, 255, 0.8, OnscreenMessageLoc['Fail'][1],OnscreenMessageLoc['Fail'][2],OnscreenMessageLoc['Fail'][3])
            end 
            if WoolMissionDetails ~= nil then
                if WoolMissionDetails.Stage == 1 then 
                    if isinMissionPZ == true then
                        if taskInProcess ~= true then
                            draw2screen('Press "E" to Load Wool', 255, 255, 255, 0.8, 0.45, 0.48, 0.8)
                            if IsControlJustPressed(0,38) then
                                TriggerEvent('mkjobs:WoolPickup')
                            end
                        end
                    else
                        DrawMarker(39, TailorBuilding['Coords']['WoolPickup'][1],TailorBuilding['Coords']['WoolPickup'][2],TailorBuilding['Coords']['WoolPickup'][3]+2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.5, 2.5, 2.5, 186, 218, 85, 50, false, true, 2, null, null, false)
                    end
                    missionname = TextMessages['stagename1']                    
                end

                if WoolMissionDetails.Stage == 2 then 
                    if isinMissionPZ == true then 
                        if taskInProcess ~= true then
                            draw2screen('Press "E" to Convert Wool to Fabric', 255, 255, 255, 0.8, 0.45, 0.48, 0.8)
                            if IsControlJustPressed(0,38) then
                                TriggerEvent('mkjobs:WoolConvert')
                            end
                        end
                    else
                        DrawMarker(39, TailorBuilding['Coords']['SoylentTextile'][1],TailorBuilding['Coords']['SoylentTextile'][2],TailorBuilding['Coords']['SoylentTextile'][3]+2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.5, 2.5, 2.5, 186, 218, 85, 50, false, true, 2, null, null, false)
                    end
                    missionname = TextMessages['stagename2']
                end

                if WoolMissionDetails.Stage == 3 then  
                    if isinMissionPZ == true then 
                        if taskInProcess ~= true then
                            draw2screen('Press "E" to Unload Fabric', 255, 255, 255, 0.8, 0.45, 0.48, 0.8)
                            if IsControlJustPressed(0,38) then
                                TriggerEvent('mkjobs:WoolDropoff')
                            end
                        end
                    else
                        DrawMarker(39, TailorBuilding['Coords']['TruckDropoff'][1],TailorBuilding['Coords']['TruckDropoff'][2],TailorBuilding['Coords']['TruckDropoff'][3]+2.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 2.5, 2.5, 2.5, 186, 218, 85, 50, false, true, 2, null, null, false)
                    end
                    missionname = TextMessages['stagename3']
                end      
                
                if outsideVeh ~= 0 then
                    local tLeft = (OutsideVehiclePenaltyTime-outsideVeh)
                    draw2screen(TextMessages['notinveh1']..''..tLeft..''..TextMessages['notinveh2'], 255, 255, 255, 0.8, OnscreenMessageLoc['NotInVeh'][1],OnscreenMessageLoc['NotInVeh'][2],OnscreenMessageLoc['NotInVeh'][3])
                end
                
                draw2screen(''..TextMessages['mission1']..''..WoolMissionDetails.Stage..''..TextMessages['mission2']..''..missionname..'', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission'][1],OnscreenMessageLoc['Mission'][2],OnscreenMessageLoc['Mission'][3])
                draw2screen(''..TextMessages['mission3']..''..elapsed_time..''..TextMessages['mission4']..'', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission2'][1],OnscreenMessageLoc['Mission2'][2],OnscreenMessageLoc['Mission2'][3])
                
            end
            if DeliveryMissionDetails ~= nil then
                if isinDeliveryPZ == true then 
                    if isinSalePZ == true then 
                        draw2screen(''..TextMessages['delivery1']..'3'..TextMessages['delivery2']..'Sell Goods', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission'][1],OnscreenMessageLoc['Mission'][2],OnscreenMessageLoc['Mission'][3])
                        local fivemScaleform = makeFivemInstructionalScaleform({{'Deliver Goods', CONTROLS.accept}})
                        DrawScaleformMovieFullscreen(fivemScaleform, 255, 255, 255, 255, 0)
                        if IsControlJustPressed(0, CONTROLS.accept) then
                            MenuV:CloseAll(function()
                                TriggerEvent('mkjobs:DeliveryComplete')
                            end)
                        end
                    else
                        DrawMarker(29, DeliveryMissionDetails.offer.location[1],DeliveryMissionDetails.offer.location[2],DeliveryMissionDetails.offer.location[3]+1.0, 0.5, 0.0, 0.0, 0.0, 0.0, 0.0, 0.5, 0.5, 0.5, 186, 218, 85, 50, false, true, 2, null, null, false)
                        draw2screen(''..TextMessages['delivery1']..'2'..TextMessages['delivery2']..'Enter Clothing Store', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission'][1],OnscreenMessageLoc['Mission'][2],OnscreenMessageLoc['Mission'][3])
                        draw2screen('Go inside to sell Goods!', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission2'][1],OnscreenMessageLoc['Mission2'][2]+0.05,OnscreenMessageLoc['Mission2'][3])
                    end
                    draw2screen(''..TextMessages['delivery3']..''..elapsed_time..''..TextMessages['delivery4']..'', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission2'][1],OnscreenMessageLoc['Mission2'][2],OnscreenMessageLoc['Mission2'][3])
                else
                    if outsideVeh ~= 0 then
                        local tLeft = (OutsideVehiclePenaltyTime-outsideVeh)
                        draw2screen(TextMessages['notinveh1']..''..tLeft..''..TextMessages['notinveh2'], 255, 255, 255, 0.8, OnscreenMessageLoc['NotInVeh'][1],OnscreenMessageLoc['NotInVeh'][2],OnscreenMessageLoc['NotInVeh'][3])
                    end
                    draw2screen(''..TextMessages['delivery1']..'1'..TextMessages['delivery2']..'Deliver Goods', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission'][1],OnscreenMessageLoc['Mission'][2],OnscreenMessageLoc['Mission'][3])
                    draw2screen(''..TextMessages['delivery3']..''..elapsed_time..''..TextMessages['delivery4']..'', 255, 255, 255, 0.8, OnscreenMessageLoc['Mission2'][1],OnscreenMessageLoc['Mission2'][2],OnscreenMessageLoc['Mission2'][3])
                end
            end
        end
	end
end)
---------------------------------------------------------------------------
---------------------------------------------------------------------------