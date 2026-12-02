fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'vanta-doorlock'
author 'Vanta Core (based on qb-doorlock by Kakarot)'
description 'Door locks for Vanta Core: every door state lives on the server, every request is checked there'
version '3.0.0'
repository 'https://github.com/Vanta-Core-FiveM/vanta-doorlock'

-- Resources that use qb-doorlock's events and exports keep working.
provide 'qb-doorlock'

shared_scripts {
    '@vanta-core/shared/locale.lua',
    'locales/en.lua',
    'locales/*.lua',
    'config.lua',
    'configs/*.lua',
    'shared/doors.lua',
}

server_script 'server/main.lua'

client_scripts {
    'lib/client.lua',
    'client/main.lua',
    'client/creator.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/vanta.css',
    'html/doorlock.css',
    'html/app.js',
    'html/sounds/*.ogg',
}

dependency 'vanta-core'
