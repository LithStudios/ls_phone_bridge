fx_version 'cerulean'
games { 'gta5' }

author 'Lith Studios | Swizz'
description 'Phone link'
version '1.0.0'
lua54 'yes'

ui_page 'html/dist/index.html'

files {
    'html/dist/index.html',
    'html/dist/assets/*',
    'html/embed-bridge.html',
}

shared_scripts {
    'config.lua',
    'shared/phones.lua',
    'shared/utils.lua',
}

client_scripts {
    'client/adapters.lua',
    'client/fallback.lua',
    'client/main.lua',
}

server_scripts {
    'server/adapters.lua',
    'server/main.lua',
}

exports {
    'RegisterApp',
    'RemoveApp',
}
