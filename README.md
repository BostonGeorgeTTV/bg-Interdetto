# bg_interdetto


<img width="1672" height="941" alt="bginterdetto" src="https://github.com/user-attachments/assets/e60e4ee3-4796-4512-9ee2-5e00e6da48ab" />

https://www.youtube.com/watch?v=QlSoPLGMmVM

Versione aggiornata con compatibilità ESX, QBCore e Qbox.

## Configurazione rapida

Apri `config.lua` e scegli il framework:

```lua
Config.Framework = 'auto' -- 'auto', 'esx', 'qbcore', 'qbox'
```

In `auto` viene rilevato automaticamente in questo ordine: `qbx_core`, `qb-core`, `es_extended`.

## Job autorizzati

```lua
Config.AllowedJobs = {
    police = true,
    -- sheriff = true,
    -- police = 2, -- grado minimo 2
}
```

## Notifiche

Tutte le notifiche passano da `Config.Notifications`:

```lua
Config.Notifications = {
    Provider = 'ox_lib', -- 'ox_lib', 'esx', 'qbcore', 'qbox', 'chat', 'custom', 'none'
    Duration = 5000,
    Position = 'top-right'
}
```

Per usare notifiche personalizzate imposta:

```lua
Config.Notifications.Provider = 'custom'
```

poi inserisci il tuo export/evento dentro `Config.CustomNotify`.

## Annuncio pubblico

L'annuncio globale alla creazione del blip è configurabile da `Config.Announcement`:

```lua
Config.Announcement.Provider = 'chat' -- 'chat', 'notify', 'custom', 'none'
```

`notify` usa lo stesso provider scelto in `Config.Notifications`.

## Dipendenze

- `ox_lib` è ancora richiesta per input dialog, menu e callback.
- `es_extended`, `qb-core` e `qbx_core` sono opzionali: usa solo quello del tuo server.
