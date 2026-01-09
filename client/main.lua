local function DebugPrint(msg)
    if Config.Debug then
        print('^3[ap_notify:DEBUG]^7 ' .. msg)
    end
end

RegisterNetEvent('ap_notify:showNotify', function(data)
    exports['ap_notify']:showNotify(data)
end)

AddEventHandler('onClientResourceStart', function(resourceName)
    if GetCurrentResourceName() ~= resourceName then return end
    SetNuiFocus(false, false)
    SetNuiFocusKeepInput(true)
    DebugPrint('Resource started. NUI focus reset.')
end)

local function sendNuiMessage(action, data)
    SendNUIMessage({
        action = action,
        data = data or {}
    })
end

exports('showNotify', function(data)
    if not data or not data.message then
        DebugPrint('Error: showNotify called without a message.')
        return
    end

    local notifyData = {
        type = data.type or 'info',
        duration = data.duration or Config.Notify.duration,
        title = data.title,
        message = data.message,
        icon = data.icon,
        sound = data.sound,
        tag = data.tag 
    }

    local typeDefaults = Config.Notify.types[notifyData.type]
    if typeDefaults then
        notifyData.title = notifyData.title or typeDefaults.title
        notifyData.icon = notifyData.icon or typeDefaults.icon
        if notifyData.sound == nil then
            notifyData.sound = typeDefaults.sound
        end
    end
    
    DebugPrint('Sending notification: ' .. notifyData.message)
    sendNuiMessage('showNotification', notifyData)
end)

local isProgressBarActive = false

exports('showProgressBar', function(duration, label, options, onFinish, onCancel)
    if isProgressBarActive then 
        DebugPrint('Progress bar already active. Ignoring request.')
        return 
    end
    isProgressBarActive = true

    options = options or {}
    local canCancel = options.canCancel ~= false

    sendNuiMessage('showProgressBar', {
        duration = duration,
        label = label
    })

    local ped = PlayerPedId()
    local propObj = nil

    if options.anim then
        RequestAnimDict(options.anim.dict)
        while not HasAnimDictLoaded(options.anim.dict) do Wait(10) end
        TaskPlayAnim(ped, options.anim.dict, options.anim.clip, 8.0, -8.0, duration, options.anim.flag or 49, 0, false, false, false)
    end

    if options.prop then
        local model = options.prop.model
        RequestModel(model)
        while not HasModelLoaded(model) do Wait(10) end
        
        local pCoords = GetEntityCoords(ped)
        propObj = CreateObject(GetHashKey(model), pCoords.x, pCoords.y, pCoords.z, true, true, true)
        
        local boneIndex = GetPedBoneIndex(ped, options.prop.bone or 60309)
        local pos = options.prop.pos or vec3(0.0, 0.0, 0.0)
        local rot = options.prop.rot or vec3(0.0, 0.0, 0.0)
        
        AttachEntityToEntity(propObj, ped, boneIndex, pos.x, pos.y, pos.z, rot.x, rot.y, rot.z, true, true, false, true, 1, true)
    end

    CreateThread(function()
        local endTime = GetGameTimer() + duration
        local cancelled = false

        while GetGameTimer() < endTime and isProgressBarActive do
            if options.disable then
                if options.disable.move then
                    DisableControlAction(0, 30, true)
                    DisableControlAction(0, 31, true)
                end
                if options.disable.mouse then
                    DisableControlAction(0, 1, true)
                    DisableControlAction(0, 2, true)
                end
                if options.disable.combat then
                    DisablePlayerFiring(PlayerId(), true)
                    DisableControlAction(0, 24, true)
                    DisableControlAction(0, 25, true)
                end
                if options.disable.car then
                     DisableControlAction(0, 75, true)
                end
            end

            if canCancel then
                if IsControlPressed(0, 73) then
                    cancelled = true
                    break
                end
            end
            
            if not options.useWhileDead and (IsPedDeadOrDying(ped) or IsPedRagdoll(ped)) then
                cancelled = true
                break
            end

            Wait(0)
        end

        if options.anim then
            ClearPedTasks(ped)
        end
        
        if propObj then
            DeleteObject(propObj)
        end
        
        sendNuiMessage('hideProgressBar')
        isProgressBarActive = false
        Wait(500) 

        if cancelled then
            DebugPrint('Progress bar cancelled.')
            if onCancel then onCancel() end
        else
            DebugPrint('Progress bar finished.')
            if onFinish then onFinish() end
        end
    end)
end)

if Config.EnableCompatibility then
    RegisterNetEvent('QBCore:Notify', function(text, type, length)
        DebugPrint('Handling QBCore:Notify event')
        local nType = type or 'info'
        if nType == 'primary' then nType = 'info' end
        
        exports['ap_notify']:showNotify({
            message = text,
            type = nType,
            duration = length
        })
    end)

    RegisterNetEvent('esx:showNotification', function(msg, type, length)
        DebugPrint('Handling esx:showNotification event')
        exports['ap_notify']:showNotify({
            message = msg,
            type = type or 'info',
            duration = length
        })
    end)
    
    RegisterNetEvent('ox_lib:notify', function(data)
        DebugPrint('Handling ox_lib:notify event')
        if not data then return end
        exports['ap_notify']:showNotify({
            title = data.title,
            message = data.description,
            type = data.type,
            duration = data.duration,
            icon = data.icon
        })
    end)
end

RegisterCommand('testui', function()
    exports['ap_notify']:showNotify({ 
        type = 'success', 
        message = 'Weekly salary of $5,000 has been received.',
        tag = 'GOVERNMENT'
    })
    Wait(1000)
    
    exports['ap_notify']:showNotify({ 
        type = 'error', 
        message = 'Insufficient funds for this transaction.',
        tag = 'FLECCA BANK'
    })
end, false)

RegisterCommand('testbar', function()
    exports['ap_notify']:showProgressBar(5000, "REPAIRING VEHICLE", {
        anim = { dict = 'mini@repair', clip = 'fixing_a_ped' },
        prop = { model = 'prop_tool_wrench', bone = 28422, pos = vec3(0.0, 0.0, 0.0), rot = vec3(0.0, 0.0, 0.0) },
        disable = { move = true, combat = true },
        canCancel = true
    }, function()
        exports['ap_notify']:showNotify({ type = 'success', message = 'Vehicle Repaired!' })
    end, function()
        exports['ap_notify']:showNotify({ type = 'error', message = 'Cancelled!' })
    end)
end, false)
