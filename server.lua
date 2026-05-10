local activeBlips = {}

local function syncBlips(target)
    for civico, data in pairs(activeBlips) do
        TriggerClientEvent('bg_interdetto:showBlip', target, civico, data.interdetto, data.coords, Config.Blip.Radius)
    end
end

lib.callback.register('bg_interdetto:hasAllowedJob', function(source)
    return BG.HasAllowedJob(source)
end)

RegisterNetEvent('bg_interdetto:requestSync', function()
    syncBlips(source)
end)

RegisterNetEvent('bg_interdetto:createBlip', function(civico, interdetto)
    local source = source

    if not BG.HasAllowedJob(source) then
        BG.Notify(source, 'Accesso Negato', Config.Messages.NoPermission, 'error')
        return
    end

    if not civici[civico] then
        BG.Notify(source, 'Errore', Config.Messages.CivicoNotFound, 'error')
        return
    end

    local coords = vector3(civici[civico].x, civici[civico].y, civici[civico].z or 0.0)

    activeBlips[civico] = {
        coords = coords,
        interdetto = interdetto == true,
        expireAt = os.time() + Config.Blip.ExpiryTime
    }

    TriggerClientEvent('bg_interdetto:showBlip', -1, civico, activeBlips[civico].interdetto, coords, Config.Blip.Radius)
    BG.Notify(source, 'Blip Interdetto', Config.Messages.CivicoSet, 'success')

    if Config.Announcement and Config.Announcement.Enabled ~= false then
        local message = (Config.Announcement.Message or 'Civico %s interdetto.'):format(civico)
        BG.Announce(Config.Announcement.Title or '[POLICE]', message, Config.Announcement.Type or 'inform')
    end

    CreateThread(function()
        local currentCivico = civico
        local currentExpireAt = activeBlips[currentCivico].expireAt

        Wait(Config.Blip.ExpiryTime * 1000)

        if activeBlips[currentCivico] and activeBlips[currentCivico].expireAt == currentExpireAt and os.time() >= currentExpireAt then
            activeBlips[currentCivico] = nil
            TriggerClientEvent('bg_interdetto:removeBlip', -1, currentCivico)
        end
    end)
end)

RegisterNetEvent('bg_interdetto:removeBlip', function(civico)
    local source = source

    if not BG.HasAllowedJob(source) then
        BG.Notify(source, 'Accesso Negato', Config.Messages.RemoveNoPermission, 'error')
        return
    end

    if activeBlips[civico] then
        activeBlips[civico] = nil
        TriggerClientEvent('bg_interdetto:removeBlip', -1, civico)
        BG.Notify(source, 'Blip Interdetto', Config.Messages.BlipRemoved, 'success')
    else
        BG.Notify(source, 'Errore', Config.Messages.BlipNotFound, 'error')
    end
end)

RegisterNetEvent('bg_interdetto:openMenu', function()
    local source = source

    if not BG.HasAllowedJob(source) then
        BG.Notify(source, 'Accesso Negato', Config.Messages.NoPermission, 'error')
        return
    end

    syncBlips(source)
    TriggerClientEvent('bg_interdetto:menu', source, activeBlips)
end)
