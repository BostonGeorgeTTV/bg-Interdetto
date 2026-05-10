fx_version 'cerulean'
game 'gta5'

description 'Blip Interdetto per Polizia'
author 'BostonGeorgeTTV'
version '1.1.0'

lua54 'yes'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'shared.lua',
    'bridge.lua'
}

client_scripts {
    'client.lua'
}

server_scripts {
    'server.lua'
}

dependencies {
    'ox_lib'
}
