local States = {}
local working = false

local function InHours()
    local h = GetClockHours()
    local from, to = Config.Hours.from, Config.Hours.to
    if from == to or (from == 0 and to >= 24) then return true end
    if from < to then return h >= from and h < to end
    return h >= from or h < to
end

local function LoadDict(dict)
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 5000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do Wait(10) end
end

local function Fingerprint()
    if not Config.Fingerprints.Enabled then return end
    if ClientBridge.WearingGloves() then return end
    if math.random(1, 100) > Config.Fingerprints.Chance then return end
    TriggerServerEvent('evidence:server:CreateFingerDrop', GetEntityCoords(PlayerPedId()))
end

local function ShowError(err, arg)
    if err then ClientBridge.Notify(L(err, arg), 'error') end
end

local function BreakIn(id)
    if working then return end
    if not InHours() then return ClientBridge.Notify(L('wrong_hours'), 'error') end

    local ok, err, arg = lib.callback.await('PixelContainerRobbery:server:startBreakIn', false, id)
    if not ok then return ShowError(err, arg) end
    working = true

    local ped = PlayerPedId()
    TaskTurnPedToFaceCoord(ped, Config.Containers[id].coords.x, Config.Containers[id].coords.y, Config.Containers[id].coords.z, 800)
    Wait(800)
    LoadDict('mp_missheist_countrybank@nervous')
    TaskPlayAnim(ped, 'mp_missheist_countrybank@nervous', 'nervous_idle', 8.0, 8.0, -1, 49, 0.0, false, false, false)
    Fingerprint()

    local success = lib.skillCheck(Config.SkillCheck, Config.SkillCheckKeys)
    local cancelled = false

    if success then
        cancelled = not lib.progressBar({
            duration = Config.LockpickTime,
            label = L('lockpicking'),
            useWhileDead = false,
            canCancel = true,
            disable = { move = true, car = true, combat = true },
            anim = { dict = 'mp_missheist_countrybank@nervous', clip = 'nervous_idle', flag = 49 },
        })
    end

    ClearPedTasks(ped)
    working = false

    if cancelled then
        ClientBridge.Notify(L('cancelled'), 'error')
        TriggerServerEvent('PixelContainerRobbery:server:finishBreakIn', id, nil)
        return
    end

    TriggerServerEvent('PixelContainerRobbery:server:finishBreakIn', id, success)

    if success and Config.Dispatch.Enabled and Config.CustomDispatch then
        pcall(Config.CustomDispatch, GetEntityCoords(ped))
    end
end

local function Search(id)
    if working then return end

    local ok, err, arg = lib.callback.await('PixelContainerRobbery:server:startSearch', false, id)
    if not ok then return ShowError(err, arg) end
    working = true

    Fingerprint()
    local done = lib.progressBar({
        duration = Config.SearchTime,
        label = L('searching'),
        useWhileDead = false,
        canCancel = true,
        disable = { move = true, car = true, combat = true },
        anim = { dict = 'amb@prop_human_bum_bin@idle_b', clip = 'idle_d', flag = 1 },
    })

    ClearPedTasks(PlayerPedId())
    working = false

    if not done then ClientBridge.Notify(L('cancelled'), 'error') end
    TriggerServerEvent('PixelContainerRobbery:server:finishSearch', id, done == true)
end

local function Setup()
    ClientBridge.RemoveAll()
    States = lib.callback.await('PixelContainerRobbery:server:getStates', false) or {}

    for id, c in ipairs(Config.Containers) do
        ClientBridge.AddZone('pixel_container_' .. id, c.coords, 1.3, {
            {
                icon = 'fas fa-unlock',
                label = L('break_in'),
                canInteract = function()
                    local s = States[id]
                    return not working and s and not s.opened and not s.busy
                end,
                action = function() BreakIn(id) end,
            },
            {
                icon = 'fas fa-box-open',
                label = L('search'),
                canInteract = function()
                    local s = States[id]
                    return not working and s and s.opened and s.left > 0 and not s.busy
                end,
                action = function() Search(id) end,
            },
        })
    end
end

RegisterNetEvent('PixelContainerRobbery:client:sync', function(id, state)
    States[id] = state
end)

RegisterNetEvent('PixelContainerRobbery:client:alert', function(coords, label)
    ClientBridge.Notify(L('alert_text', label or ''), 'warning')
    PlaySoundFrontend(-1, 'Lose_1st', 'GTAO_FM_Events_Soundset', false)

    local cfg = Config.Dispatch.Blip
    local blip = AddBlipForCoord(coords.x, coords.y, coords.z)
    SetBlipSprite(blip, cfg.sprite)
    SetBlipColour(blip, cfg.colour)
    SetBlipScale(blip, cfg.scale)
    SetBlipFlashes(blip, true)
    SetBlipAsShortRange(blip, false)
    BeginTextCommandSetBlipName('STRING')
    AddTextComponentSubstringPlayerName(L('alert_title'))
    EndTextCommandSetBlipName(blip)

    SetTimeout(Config.Dispatch.BlipTime * 1000, function()
        if DoesBlipExist(blip) then RemoveBlip(blip) end
    end)
end)

AddEventHandler('onClientResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    Setup()
end)

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    ClientBridge.RemoveAll()
    if working then ClearPedTasks(PlayerPedId()) end
end)
