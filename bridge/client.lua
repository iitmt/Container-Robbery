ClientBridge = {}

local function Exists(res)
    local s = GetResourceState(res)
    return s ~= 'missing' and s ~= 'unknown'
end

local target = Config.Target
if target == 'auto' then
    if Exists('ox_target') then target = 'ox_target'
    elseif Exists('qb-target') then target = 'qb-target'
    end
end
ClientBridge.Target = target

local zones = {}

function ClientBridge.AddZone(name, coords, radius, options)
    if target == 'ox_target' then
        local list = {}
        for i, opt in ipairs(options) do
            list[i] = {
                name = name .. ':' .. i,
                icon = opt.icon,
                label = opt.label,
                distance = 2.0,
                canInteract = opt.canInteract,
                onSelect = opt.action,
            }
        end
        zones[name] = exports.ox_target:addSphereZone({
            coords = coords,
            radius = radius,
            debug = Config.Debug,
            options = list,
        })
    elseif target == 'qb-target' then
        local list = {}
        for i, opt in ipairs(options) do
            list[i] = {
                icon = opt.icon,
                label = opt.label,
                canInteract = opt.canInteract,
                action = opt.action,
            }
        end
        exports['qb-target']:AddCircleZone(name, coords, radius, {
            name = name,
            debugPoly = Config.Debug,
            useZ = true,
        }, {
            options = list,
            distance = 2.0,
        })
        zones[name] = name
    else
        print('^1[PixelContainerRobbery] No target resource found (ox_target or qb-target)^0')
    end
end

function ClientBridge.RemoveZone(name)
    if not zones[name] then return end
    if target == 'ox_target' then
        exports.ox_target:removeZone(zones[name])
    elseif target == 'qb-target' then
        exports['qb-target']:RemoveZone(name)
    end
    zones[name] = nil
end

function ClientBridge.RemoveAll()
    for name in pairs(zones) do
        ClientBridge.RemoveZone(name)
    end
end

function ClientBridge.Notify(msg, nType)
    lib.notify({ title = L('alert_title'), description = msg, type = nType or 'inform' })
end

function ClientBridge.WearingGloves()
    local ped = PlayerPedId()
    local arms = GetPedDrawableVariation(ped, 3)
    local list = GetEntityModel(ped) == `mp_f_freemode_01` and Config.NoGloves.female or Config.NoGloves.male
    return not list[arms]
end
