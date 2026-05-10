BG = BG or {}

local ESX
local QBCore

local function resourceStarted(resource)
    local state = GetResourceState(resource)
    return state == 'started' or state == 'starting'
end

function BG.GetFramework()
    local selected = Config.Framework or 'auto'

    if selected ~= 'auto' then
        return selected
    end

    if resourceStarted('qbx_core') then
        return 'qbox'
    end

    if resourceStarted('qb-core') then
        return 'qbcore'
    end

    if resourceStarted('es_extended') then
        return 'esx'
    end

    return 'standalone'
end

local function getESX()
    if ESX then return ESX end
    if not resourceStarted('es_extended') then return nil end

    local ok, object = pcall(function()
        return exports['es_extended']:getSharedObject()
    end)

    if ok then
        ESX = object
    end

    return ESX
end

local function getQBCore()
    if QBCore then return QBCore end
    if not resourceStarted('qb-core') then return nil end

    local ok, object = pcall(function()
        return exports['qb-core']:GetCoreObject()
    end)

    if ok then
        QBCore = object
    end

    return QBCore
end

local function mapNotifyType(provider, notifyType)
    notifyType = notifyType or 'inform'

    if provider == 'qbcore' and notifyType == 'inform' then
        return 'primary'
    end

    if (provider == 'ox_lib' or provider == 'qbox') and notifyType == 'primary' then
        return 'inform'
    end

    return notifyType
end

local function getJobGrade(job)
    if not job then return 0 end

    if type(job.grade) == 'table' then
        return tonumber(job.grade.level or job.grade.grade or job.grade.id or job.grade[1]) or 0
    end

    return tonumber(job.grade) or 0
end

local function isAllowedJob(job)
    if not job or not job.name then return false end

    local allowed = Config.AllowedJobs or {}
    local rule = allowed[job.name]

    if rule == nil or rule == false then
        return false
    end

    if rule == true then
        return true
    end

    local grade = getJobGrade(job)

    if type(rule) == 'number' then
        return grade >= rule
    end

    if type(rule) == 'table' then
        if rule.minGrade and grade < rule.minGrade then
            return false
        end

        if rule.grades then
            return rule.grades[grade] == true
        end

        return true
    end

    return false
end

if IsDuplicityVersion() then
    function BG.GetPlayer(source)
        local framework = BG.GetFramework()

        if framework == 'esx' then
            local esx = getESX()
            return esx and esx.GetPlayerFromId(source) or nil
        end

        if framework == 'qbcore' then
            local qb = getQBCore()
            return qb and qb.Functions.GetPlayer(source) or nil
        end

        if framework == 'qbox' and resourceStarted('qbx_core') then
            local ok, player = pcall(function()
                return exports.qbx_core:GetPlayer(source)
            end)

            if ok then return player end
        end

        return nil
    end

    function BG.HasAllowedJob(source)
        local framework = BG.GetFramework()
        local player = BG.GetPlayer(source)

        if framework == 'esx' then
            return player and isAllowedJob(player.job)
        end

        if framework == 'qbcore' or framework == 'qbox' then
            return player and player.PlayerData and isAllowedJob(player.PlayerData.job)
        end

        return IsPlayerAceAllowed(source, 'bg_interdetto.use')
    end

    function BG.Notify(source, title, description, notifyType)
        if not source then return end

        local settings = Config.Notifications or {}
        local provider = settings.Provider or 'ox_lib'

        if provider == 'none' then
            return
        end

        if provider == 'custom' then
            return Config.CustomNotify(source, title, description, notifyType or 'inform', settings.Duration or 5000, settings.Position)
        end

        if provider == 'qbox' and resourceStarted('qbx_core') then
            local ok = pcall(function()
                exports.qbx_core:Notify(source, description, mapNotifyType(provider, notifyType), settings.Duration or 5000, title, settings.Position)
            end)

            if ok then return end
        end

        TriggerClientEvent('bg_interdetto:notify', source, title, description, notifyType or 'inform')
    end

    function BG.Announce(title, message, notifyType)
        local settings = Config.Announcement or {}
        if settings.Enabled == false then return end

        local provider = settings.Provider or 'chat'

        if provider == 'none' then
            return
        end

        if provider == 'custom' then
            return Config.CustomAnnouncement(-1, title, message, notifyType or settings.Type or 'inform')
        end

        if provider == 'notify' then
            return TriggerClientEvent('bg_interdetto:notify', -1, title, message, notifyType or settings.Type or 'inform')
        end

        TriggerClientEvent('chat:addMessage', -1, {
            color = settings.Color or { 0, 150, 255 },
            multiline = true,
            args = { title or settings.Title or '[POLICE]', message }
        })
    end
else
    local function clientNotify(title, description, nType)
        local settings = Config.Notifications or {}
        local provider = settings.Provider or 'ox_lib'

        if provider == 'none' then
            return
        end

        if provider == 'custom' then
            return Config.CustomNotify(nil, title, description, nType or 'inform', settings.Duration or 5000, settings.Position)
        end

        if provider == 'ox_lib' and lib and lib.notify then
            return lib.notify({
                title = title,
                description = description,
                type = mapNotifyType(provider, nType),
                duration = settings.Duration or 5000,
                position = settings.Position
            })
        end

        if provider == 'esx' then
            local esx = getESX()
            if esx and esx.ShowNotification then
                return esx.ShowNotification(description, mapNotifyType(provider, nType))
            end
        end

        if provider == 'qbcore' then
            local qb = getQBCore()
            if qb and qb.Functions and qb.Functions.Notify then
                return qb.Functions.Notify(description, mapNotifyType(provider, nType), settings.Duration or 5000)
            end
        end

        if provider == 'qbox' and resourceStarted('qbx_core') then
            local ok = pcall(function()
                exports.qbx_core:Notify(description, mapNotifyType(provider, nType), settings.Duration or 5000, title, settings.Position)
            end)

            if ok then return end
        end

        TriggerEvent('chat:addMessage', {
            color = settings.ChatColor or { 0, 150, 255 },
            multiline = true,
            args = { settings.ChatPrefix or '[BG Interdetto]', description }
        })
    end

    function BG.Notify(title, description, notifyType)
        clientNotify(title, description, notifyType)
    end

    RegisterNetEvent('bg_interdetto:notify', function(title, description, notifyType)
        clientNotify(title, description, notifyType)
    end)
end
