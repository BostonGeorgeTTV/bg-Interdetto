Config = {}

-- Framework: 'auto', 'esx', 'qbcore', 'qbox'
-- In 'auto' lo script prova in questo ordine: qbx_core, qb-core, es_extended.
Config.Framework = 'auto'

-- Job autorizzati a usare i comandi.
-- true = qualsiasi grado; numero = grado minimo richiesto.
Config.AllowedJobs = {
    police = true,
    -- sheriff = true,
    -- police = 2,
}

Config.Commands = {
    create = 'interdetto',
    remove = 'remblip',
    menu = 'showblip'
}

Config.Blip = {
    Radius = 50.0,
    ExpiryTime = 300, -- secondi

    Zone = {
        Alpha = 128,
        ColorInterdetto = 1,
        ColorNormale = 3
    },

    Icon = {
        Sprite = 161,
        Scale = 1.0,
        ColorInterdetto = 3,
        ColorNormale = 2
    }
}

-- Notifiche centralizzate.
-- Provider disponibili: 'ox_lib', 'esx', 'qbcore', 'qbox', 'chat', 'custom', 'none'
Config.Notifications = {
    Provider = 'ox_lib',
    Duration = 5000,
    Position = 'top-right',
    ChatPrefix = '[Interdetto]',
    ChatColor = { 0, 150, 255 }
}

-- Annuncio pubblico quando viene creato un blip.
-- Provider disponibili: 'chat', 'notify', 'custom', 'none'
-- 'notify' usa Config.Notifications.Provider.
Config.Announcement = {
    Enabled = true,
    Provider = 'chat',
    Title = '[POLICE]',
    Type = 'inform',
    Color = { 0, 150, 255 },
    Message = 'È stato dichiarato interdetto il civico: %s e limitrofi !!!'
}

Config.Messages = {
    NoPermission = 'Non sei un agente di polizia.',
    RemoveNoPermission = 'Non hai i permessi per rimuovere il blip.',
    CivicoNotFound = 'Civico non trovato nella lista.',
    CivicoSet = 'Civico impostato!',
    BlipRemoved = 'Blip rimosso.',
    BlipNotFound = 'Nessun blip trovato per questo civico.',
    NoActiveBlips = 'Nessun blip attivo.'
}

-- Usato solo se Config.Notifications.Provider = 'custom'.
-- source è nil lato client; lato server è l'id player.
Config.CustomNotify = function(source, title, description, notifyType, duration, position)
    -- Esempio lato client:
    -- exports['mythic_notify']:SendAlert(notifyType, description, duration)

    -- Esempio lato server:
    -- TriggerClientEvent('my-notify:client:send', source, title, description, notifyType)
end

-- Usato solo se Config.Announcement.Provider = 'custom'.
Config.CustomAnnouncement = function(source, title, message, notifyType)
    -- source = -1 per broadcast globale.
    -- Esempio:
    -- TriggerClientEvent('my-announce:client:send', source, title, message, notifyType)
end
