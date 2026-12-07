Bridge = {}

local function Exists(res)
    local s = GetResourceState(res)
    return s ~= 'missing' and s ~= 'unknown'
end

local fw = Config.Framework
if fw == 'auto' then
    if Exists('qbx_core') then fw = 'qbx'
    elseif Exists('qb-core') then fw = 'qb'
    elseif Exists('es_extended') then fw = 'esx'
    end
end
Bridge.Framework = fw

local inv = Config.Inventory
if inv == 'auto' then inv = Exists('ox_inventory') and 'ox_inventory' or 'framework' end
Bridge.Inventory = inv

local QB, ESX
if fw == 'qb' then
    QB = exports['qb-core']:GetCoreObject()
elseif fw == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
end

local function QBPlayer(src)
    if fw == 'qbx' then return exports.qbx_core:GetPlayer(src) end
    return QB and QB.Functions.GetPlayer(src)
end

local function ESXPlayer(src)
    return ESX and ESX.GetPlayerFromId(src)
end

function Bridge.IsLoaded(src)
    if fw == 'esx' then return ESXPlayer(src) ~= nil end
    return QBPlayer(src) ~= nil
end

function Bridge.GetJob(src)
    if fw == 'esx' then
        local x = ESXPlayer(src)
        if not x then return nil end
        return { name = x.job.name, onduty = true }
    end
    local p = QBPlayer(src)
    if not p then return nil end
    local j = p.PlayerData.job or {}
    return { name = j.name, type = j.type, onduty = j.onduty == true }
end

function Bridge.GetPlayers()
    local list = {}
    if fw == 'esx' then
        for _, x in pairs(ESX.GetExtendedPlayers()) do list[#list + 1] = x.source end
    elseif fw == 'qbx' then
        for src in pairs(exports.qbx_core:GetQBPlayers()) do list[#list + 1] = src end
    elseif QB then
        for src in pairs(QB.Functions.GetQBPlayers()) do list[#list + 1] = src end
    end
    return list
end

function Bridge.GetItemCount(src, item)
    if inv == 'ox_inventory' then
        return exports.ox_inventory:Search(src, 'count', item) or 0
    end
    if fw == 'esx' then
        local x = ESXPlayer(src)
        local it = x and x.getInventoryItem(item)
        return it and it.count or 0
    end
    local p = QBPlayer(src)
    if not p then return 0 end
    local total = 0
    for _, it in pairs(p.PlayerData.items or {}) do
        if it and it.name == item then total = total + (it.amount or it.count or 0) end
    end
    return total
end

function Bridge.RemoveItem(src, item, count)
    count = count or 1
    if inv == 'ox_inventory' then
        return exports.ox_inventory:RemoveItem(src, item, count) == true
    end
    if fw == 'esx' then
        local x = ESXPlayer(src)
        if not x then return false end
        x.removeInventoryItem(item, count)
        return true
    end
    local p = QBPlayer(src)
    if not p then return false end
    local ok = p.Functions.RemoveItem(item, count)
    if ok and QB and QB.Shared.Items[item] then
        TriggerClientEvent('inventory:client:ItemBox', src, QB.Shared.Items[item], 'remove', count)
    end
    return ok
end

function Bridge.AddItem(src, item, count)
    count = count or 1
    if inv == 'ox_inventory' then
        if not exports.ox_inventory:CanCarryItem(src, item, count) then return false end
        return exports.ox_inventory:AddItem(src, item, count) == true
    end
    if fw == 'esx' then
        local x = ESXPlayer(src)
        if not x then return false end
        if x.canCarryItem and not x.canCarryItem(item, count) then return false end
        x.addInventoryItem(item, count)
        return true
    end
    local p = QBPlayer(src)
    if not p then return false end
    local ok = p.Functions.AddItem(item, count)
    if ok and QB and QB.Shared.Items[item] then
        TriggerClientEvent('inventory:client:ItemBox', src, QB.Shared.Items[item], 'add', count)
    end
    return ok
end

function Bridge.ItemLabel(item)
    if inv == 'ox_inventory' then
        local data = exports.ox_inventory:Items(item)
        if data and data.label then return data.label end
    end
    if QB and QB.Shared.Items[item] then return QB.Shared.Items[item].label end
    if fw == 'qbx' then
        local ok, items = pcall(function() return exports.qbx_core:GetItems() end)
        if ok and items and items[item] then return items[item].label end
    end
    if ESX and ESX.GetItemLabel then
        local label = ESX.GetItemLabel(item)
        if label then return label end
    end
    return item
end

function Bridge.Notify(src, msg, nType)
    TriggerClientEvent('ox_lib:notify', src, {
        title = L('alert_title'),
        description = msg,
        type = nType or 'inform',
    })
end

AddEventHandler('onResourceStart', function(res)
    if res ~= GetCurrentResourceName() then return end
    print(('^2[PixelContainerRobbery] Framework: %s | Inventory: %s^0'):format(tostring(fw), tostring(inv)))
    if not fw then
        print('^1[PixelContainerRobbery] No supported framework found (qbx_core, qb-core, es_extended)^0')
    end
end)
