local function DebugPrint(msg)
    if Config.Debug then
        print('^3[ap_notify:SERVER:DEBUG]^7 ' .. msg)
    end
end

exports('showNotify', function(source, data)
    if source == nil or source == -1 then 
        DebugPrint('Invalid source passed to showNotify export.')
        return 
    end
    TriggerClientEvent('ap_notify:showNotify', source, data)
end)

RegisterNetEvent('ap_notify:server:send', function(targetId, data)
    local src = source
    
    if targetId == -1 then
        DebugPrint('Broadcasting notification from source ' .. src)
        TriggerClientEvent('ap_notify:showNotify', -1, data)
    else
        DebugPrint('Sending notification from source ' .. src .. ' to target ' .. targetId)
        TriggerClientEvent('ap_notify:showNotify', targetId, data)
    end
end)
