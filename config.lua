Config = {}

Config.Framework = 'auto'
Config.Inventory = 'auto'
Config.Target = 'auto'
Config.Locale = 'en'
Config.Debug = false

Config.RequiredItem = 'lockpick'
Config.BreakChance = 35

Config.Police = {
    Jobs = { 'police', 'sheriff' },
    Minimum = 0,
    RequireDuty = true,
}

Config.Hours = { from = 0, to = 24 }

Config.Cooldown = { min = 60, max = 180 }

Config.LockpickTime = 7000
Config.SkillCheck = { 'easy', 'easy', 'medium', 'medium' }
Config.SkillCheckKeys = { 'w', 'a', 's', 'd' }

Config.SearchTime = 8000
Config.SearchesPerContainer = 3
Config.EmptyChance = 25
Config.Rolls = { min = 1, max = 3 }

Config.Rewards = {
    { item = 'goldchain',  min = 1, max = 4, chance = 35 },
    { item = 'gold_ring',  min = 1, max = 2, chance = 30 },
    { item = 'plastic',    min = 10, max = 25, chance = 25 },
    { item = 'hack_usb',   min = 1, max = 1, chance = 7 },
    { item = 'mafia_coin', min = 1, max = 1, chance = 3 },
}

Config.Dispatch = {
    Enabled = true,
    BlipTime = 120,
    Blip = { sprite = 677, colour = 1, scale = 0.9 },
}

Config.CustomDispatch = nil
--[[ example (runs on the robber's client):
Config.CustomDispatch = function(coords)
    exports['ps-dispatch']:CustomAlert({
        coords = coords,
        message = 'Container Robbery',
        dispatchCode = '10-90',
        code = 'Container Robbery',
        icon = 'fas fa-box',
        priority = 2,
        jobs = { 'leo' },
    })
end
]]

Config.Fingerprints = {
    Enabled = true,
    Chance = 85,
}

Config.Webhook = ''

Config.Containers = {
    { label = 'Sandy Shores',      coords = vec3(872.63, 2352.94, 51.70) },
    { label = 'Grand Senora',      coords = vec3(2371.70, 3049.82, 48.15) },
    { label = 'Grapeseed',         coords = vec3(2439.86, 4651.36, 32.70) },
    { label = 'Grapeseed Farm',    coords = vec3(2509.26, 4987.61, 44.83) },
    { label = 'Route 68',          coords = vec3(211.59, 2796.49, 45.66) },
}

Config.NoGloves = {
    male = {
        [0]=true,[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true,
        [10]=true,[11]=true,[12]=true,[13]=true,[14]=true,[15]=true,[16]=true,[18]=true,[26]=true,
        [52]=true,[53]=true,[54]=true,[55]=true,[56]=true,[57]=true,[58]=true,[59]=true,[60]=true,
        [61]=true,[62]=true,[112]=true,[113]=true,[114]=true,[118]=true,[125]=true,[132]=true,
    },
    female = {
        [0]=true,[1]=true,[2]=true,[3]=true,[4]=true,[5]=true,[6]=true,[7]=true,[8]=true,[9]=true,
        [10]=true,[11]=true,[12]=true,[13]=true,[14]=true,[15]=true,[19]=true,[59]=true,[60]=true,
        [61]=true,[62]=true,[63]=true,[64]=true,[65]=true,[66]=true,[67]=true,[68]=true,[69]=true,
        [70]=true,[71]=true,[129]=true,[130]=true,[131]=true,[135]=true,[142]=true,[149]=true,
        [153]=true,[157]=true,[161]=true,[165]=true,
    },
}
