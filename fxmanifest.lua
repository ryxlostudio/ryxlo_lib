fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'ryxlo_lib'
author 'Ryxlo'
description 'Unified Multi-Framework Library & Bridge for Ryxlo Scripts (Qbox, QBCore, ESX, Standalone)'
version '1.0.0'

shared_scripts {
    'config.lua',
    'shared/utils.lua',
    'shared/framework.lua',
}

client_scripts {
    'client/notify.lua',
    'client/target.lua',
    'client/vehicle.lua',
    'client/gizmo.lua',
    'client/bridge.lua',
    'client/main.lua',
}

server_scripts {
    'server/callbacks.lua',
    'server/bridge.lua',
    'server/inventory.lua',
    'server/main.lua',
}

files {
    'init.lua',
}

escrow_ignore {
    'config.lua',
    'init.lua',
    'shared/*.lua',
    'client/*.lua',
    'server/*.lua',
}
