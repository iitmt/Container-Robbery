fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'PixelContainerRobbery'
author 'TMT DEV'
description 'Shipping container robbery (QB / QBX / ESX)'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
    'locales/*.lua',
    'shared/locale.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

dependency 'ox_lib'

escrow_ignore {
    'config.lua',
    'locales/*.lua',
    'bridge/*.lua',
}
