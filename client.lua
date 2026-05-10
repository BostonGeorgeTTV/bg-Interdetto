local activeBlips = {}

local function removeLocalBlip(civico)
    if activeBlips[civico] then
        RemoveBlip(activeBlips[civico].zone)
        RemoveBlip(activeBlips[civico].icon)
        activeBlips[civico] = nil
    end
end

local function hasAllowedJob()
    return lib.callback.await('bg_interdetto:hasAllowedJob', false) == true
end

local function notifyNoPermission()
    BG.Notify('Accesso Negato', Config.Messages.NoPermission, 'error')
end

CreateThread(function()
    Wait(1500)
    TriggerServerEvent('bg_interdetto:requestSync')
end)

RegisterCommand(Config.Commands.create, function()
    if not hasAllowedJob() then
        notifyNoPermission()
        return
    end

    local input = lib.inputDialog('Blip Interdetto', {
        { type = 'number', label = 'Civico', description = 'Inserisci il civico', required = true },
        { type = 'checkbox', label = 'Zona interdetta', description = 'Spuntare se la zona è interdetta' }
    })

    if input then
        local civico = tostring(math.floor(input[1]))
        local interdetto = input[2] or false
        TriggerServerEvent('bg_interdetto:createBlip', civico, interdetto)
    end
end)

RegisterCommand(Config.Commands.remove, function()
    if not hasAllowedJob() then
        notifyNoPermission()
        return
    end

    local input = lib.inputDialog('Rimuovi Blip', {
        { type = 'number', label = 'Civico', description = 'Inserisci il civico da rimuovere', required = true }
    })

    if input then
        local civico = tostring(math.floor(input[1]))
        TriggerServerEvent('bg_interdetto:removeBlip', civico)
    end
end)

RegisterCommand(Config.Commands.menu, function()
    if not hasAllowedJob() then
        notifyNoPermission()
        return
    end

    TriggerServerEvent('bg_interdetto:openMenu')
end)

RegisterNetEvent('bg_interdetto:showBlip', function(civico, interdetto, coords, radius)
    removeLocalBlip(civico)

    local zoneBlip = AddBlipForRadius(coords.x, coords.y, coords.z or 0.0, radius)
    SetBlipColour(zoneBlip, interdetto and Config.Blip.Zone.ColorInterdetto or Config.Blip.Zone.ColorNormale)
    SetBlipAlpha(zoneBlip, Config.Blip.Zone.Alpha)

    local iconBlip = AddBlipForCoord(coords.x, coords.y, coords.z or 0.0)
    SetBlipSprite(iconBlip, Config.Blip.Icon.Sprite)
    SetBlipScale(iconBlip, Config.Blip.Icon.Scale)
    SetBlipColour(iconBlip, interdetto and Config.Blip.Icon.ColorInterdetto or Config.Blip.Icon.ColorNormale)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentString(('Civico %s%s'):format(civico, interdetto and ' - INTERDETTO' or ''))
    EndTextCommandSetBlipName(iconBlip)

    activeBlips[civico] = { zone = zoneBlip, icon = iconBlip }
end)

RegisterNetEvent('bg_interdetto:removeBlip', function(civico)
    removeLocalBlip(civico)
end)

RegisterNetEvent('bg_interdetto:menu', function(blipList)
    local options = {}

    if next(blipList) == nil then
        BG.Notify('Gestione Blip', Config.Messages.NoActiveBlips, 'error')
        return
    end

    for civico, data in pairs(blipList) do
        options[#options + 1] = {
            title = ('Civico %s'):format(civico),
            description = data.interdetto and 'INTERDETTO' or 'Aperto',
            icon = data.interdetto and 'ban' or 'circle',
            onSelect = function()
                TriggerServerEvent('bg_interdetto:removeBlip', civico)
            end
        }
    end

    lib.registerContext({
        id = 'gestione_blip_menu',
        title = 'Gestione Blip Interdetti',
        options = options
    })

    lib.showContext('gestione_blip_menu')
end)
