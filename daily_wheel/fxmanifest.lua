shared_script '@WaveShield/resource/include.lua'

resource_manifest_version '44febabe-d386-4d18-afbe-5e627f4af937'
fx_version 'adamant'
games { 'gta5' }

author 'Trillo#0001'
description 'FiveM Daily Wheel Spin'
lua54 'yes'

server_scripts {
    '@oxmysql/lib/MySQL.lua',
	'Config.lua',
	'Server/*.lua'
}

shared_script '@ox_lib/init.lua'

client_scripts {
	'Config.lua',
	'Client/*.lua'
}
