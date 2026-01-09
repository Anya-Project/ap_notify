fx_version 'cerulean'
game 'gta5'
author 'Your Name'
description 'Aura UI - Modern Notification Center'
version '1.1.0'

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/sounds/*.ogg'
}

client_scripts {
    'config.lua',
    'client/main.lua'
}

server_script 'server/main.lua'

exports {
    'showNotify',
    'showProgressBar'
}