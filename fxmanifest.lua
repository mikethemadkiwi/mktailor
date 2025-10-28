--[[ FX Information ]]--
fx_version   'cerulean'
use_fxv2_oal 'yes'
lua54        'yes'
game         'gta5'
--[[ Resource Information ]]--
name 'mkjobs - Tailor'
author 'mikethemadkiwi'
description 'ESX OG Tailor Job TWISTED - props to tgiann-skillbar'
version '0.0.1'
--[[ Dependancies ]]--
dependencies {
    -- 'qb-core',    
    'oxmysql',    
    'PolyZone',    
    'menuv',
    '/onesync',
}
--[[ Shared Scripts ]]--
shared_scripts {    
    '@menuv/menuv.lua',
    '@PolyZone/client.lua',
    '@PolyZone/ComboZone.lua',
    '@PolyZone/CircleZone.lua',
    'configtailor.lua'
}
--[[ Client Scripts ]]--
client_scripts {
    'client/edit_tailor_client.lua',
    'client/tailor_client.lua'
}
--[[ Server Scripts ]]--
server_scripts {
    '@oxmysql/lib/MySQL.lua',
    'server/edit_tailor_server.lua',
    'server/tailor_server.lua'
}
--[[ Define HTML Files ]]--
ui_page 'html/index.html'
files {
  "html/index.html",
  "html/*.js",
  "html/*.css"
}
--[[ Define Editable Files ]]--
escrow_ignore {
    'client/edit_tailor_client.lua',
    'server/edit_tailor_server.lua',
    'configtailor.lua'
}