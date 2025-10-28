function FetchUserUUID(playerIds)
    -- function designed to fetch the user's unique character ID. DOESA NOT have a format... 
    -- just expects a unique ID that YOU can match to the player's game license.
    local tmpUUID = MySQL.query.await('SELECT * FROM `_mkAccount` WHERE `license` = ?', { playerIds.license })
    return tmpUUID[1].current_player
end

function RewardPlayer(pSrc, amount)
    TriggerEvent('mkstats:client:inccash', {pSrc, amount})
end