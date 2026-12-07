local States = {}
local Picking = {}
local Searching = {}
local LastAction = {}

for id in ipairs(Config.Containers) do
    States[id] = { opened = false, left = 0, busy = nil }
end

local function ClearStale(id)
    local s = States[id]
    if s.busy and os.time() - (s.busySince or 0) > 90 then
        Picking[s.busy] = nil
        Searching[s.busy] = nil
        s.busy = nil
    end
end

local function PublicState(id)
    local s = States[id]
    return { opened = s.opened, left = s.left, busy = s.busy ~= nil }
end

local function Sync(id)
    TriggerClientEvent('PixelContainerRobbery:client:sync', -1, id, PublicState(id))
end

local function RateLimited(src)
    local now = GetGameTimer()
    if LastAction[src] and now - LastAction[src] < 750 then return true end
    LastAction[src] = now
    return false
end

local function NearContainer(src, id)
    local c = Config.Containers[id]
    if not c then return false end
    local ped = GetPlayerPed(src)
    if ped == 0 then return false end
    return #(GetEntityCoords(ped) - c.coords) <= 4.0
end

local function IsPolice(job)
    if not job or not job.name then return false end
    if Config.Police.RequireDuty and not job.onduty then return false end
    for _, name in ipairs(Config.Police.Jobs) do
        if job.name == name then return true end
    end
    return job.type == 'leo'
end

local function PoliceList()
    local list = {}
    for _, src in ipairs(Bridge.GetPlayers()) do
        if IsPolice(Bridge.GetJob(src)) then list[#list + 1] = src end
    end
    return list
end

local function Log(src, msg)
    if not Config.Webhook or Config.Webhook == '' then return end
    PerformHttpRequest(Config.Webhook, function() end, 'POST', json.encode({
        username = 'PixelContainerRobbery',
        embeds = { {
            color = 15158332,
            title = 'Container Robbery',
            description = ('**%s** (ID %s)\n%s'):format(GetPlayerName(src) or 'unknown', src, msg),
            timestamp = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        } },
    }), { ['Content-Type'] = 'application/json' })
end

local function ScheduleReset(id)
    local minutes = math.random(Config.Cooldown.min, Config.Cooldown.max)
    SetTimeout(minutes * 60000, function()
        States[id].opened = false
        States[id].left = 0
        States[id].busy = nil
        Sync(id)
    end)
end

local function SendDispatch(id)
    if not Config.Dispatch.Enabled or Config.CustomDispatch then return end
    local c = Config.Containers[id]
    for _, cop in ipairs(PoliceList()) do
        TriggerClientEvent('PixelContainerRobbery:client:alert', cop, c.coords, c.label)
    end
end

local function PickReward()
    local total = 0
    for _, r in ipairs(Config.Rewards) do total = total + r.chance end
    if total <= 0 then return nil end
    local roll = math.random() * total
    for _, r in ipairs(Config.Rewards) do
        roll = roll - r.chance
        if roll <= 0 then return r end
    end
    return Config.Rewards[#Config.Rewards]
end

local function GiveLoot(src)
    if math.random(1, 100) <= Config.EmptyChance then
        Bridge.Notify(src, L('found_nothing'), 'error')
        return {}
    end
    local given = {}
    local rolls = math.random(Config.Rolls.min, Config.Rolls.max)
    for _ = 1, rolls do
        local r = PickReward()
        if r then
            local amount = math.random(r.min, r.max)
            if not Bridge.AddItem(src, r.item, amount) then
                Bridge.Notify(src, L('full_inventory'), 'error')
                break
            end
            given[#given + 1] = ('%sx %s'):format(amount, r.item)
        end
    end
    return given
end

lib.callback.register('PixelContainerRobbery:server:getStates', function()
    local list = {}
    for id in ipairs(Config.Containers) do list[id] = PublicState(id) end
    return list
end)

lib.callback.register('PixelContainerRobbery:server:startBreakIn', function(src, id)
    id = tonumber(id)
    local s = id and States[id]
    if not s or RateLimited(src) or not Bridge.IsLoaded(src) then return false end
    ClearStale(id)
    if not NearContainer(src, id) then return false, 'too_far' end
    if s.opened then return false, s.left > 0 and 'already_open' or 'on_cooldown' end
    if s.busy then return false, 'busy' end
    if Picking[src] or Searching[src] then return false, 'busy' end
    if #PoliceList() < Config.Police.Minimum then return false, 'not_enough_police' end
    if Bridge.GetItemCount(src, Config.RequiredItem) < 1 then
        return false, 'no_item', Bridge.ItemLabel(Config.RequiredItem)
    end
    s.busy = src
    s.busySince = os.time()
    Picking[src] = { id = id, started = os.time() }
    Sync(id)
    return true
end)

RegisterNetEvent('PixelContainerRobbery:server:finishBreakIn', function(id, success)
    local src = source
    local p = Picking[src]
    id = tonumber(id)
    if not p or p.id ~= id then return end
    Picking[src] = nil
    local s = States[id]
    if s.busy == src then s.busy = nil end

    if success ~= true or os.time() - p.started < 2 or not NearContainer(src, id) or s.opened then
        if success == false and math.random(1, 100) <= Config.BreakChance then
            Bridge.RemoveItem(src, Config.RequiredItem, 1)
            Bridge.Notify(src, L('item_broke', Bridge.ItemLabel(Config.RequiredItem)), 'error')
        elseif success == false then
            Bridge.Notify(src, L('failed'), 'error')
        end
        Sync(id)
        return
    end

    s.opened = true
    s.left = Config.SearchesPerContainer
    Sync(id)
    ScheduleReset(id)
    SendDispatch(id)
    Bridge.Notify(src, L('opened'), 'success')
    Log(src, ('Broke into **%s**'):format(Config.Containers[id].label))
end)

lib.callback.register('PixelContainerRobbery:server:startSearch', function(src, id)
    id = tonumber(id)
    local s = id and States[id]
    if not s or RateLimited(src) or not Bridge.IsLoaded(src) then return false end
    ClearStale(id)
    if not NearContainer(src, id) then return false, 'too_far' end
    if not s.opened or s.left < 1 then return false, 'empty' end
    if s.busy then return false, 'busy' end
    if Picking[src] or Searching[src] then return false, 'busy' end
    s.busy = src
    s.busySince = os.time()
    Searching[src] = { id = id, started = os.time() }
    Sync(id)
    return true
end)

RegisterNetEvent('PixelContainerRobbery:server:finishSearch', function(id, completed)
    local src = source
    local p = Searching[src]
    id = tonumber(id)
    if not p or p.id ~= id then return end
    Searching[src] = nil
    local s = States[id]
    if s.busy == src then s.busy = nil end

    local minTime = math.max(1, math.floor(Config.SearchTime / 1000) - 1)
    if completed ~= true or os.time() - p.started < minTime or not NearContainer(src, id) or not s.opened or s.left < 1 then
        Sync(id)
        return
    end

    s.left = s.left - 1
    Sync(id)
    local loot = GiveLoot(src)
    if #loot > 0 then
        Log(src, ('Searched **%s**: %s'):format(Config.Containers[id].label, table.concat(loot, ', ')))
    end
end)

AddEventHandler('playerDropped', function()
    local src = source
    for _, tbl in ipairs({ Picking, Searching }) do
        local p = tbl[src]
        if p and States[p.id] and States[p.id].busy == src then
            States[p.id].busy = nil
            Sync(p.id)
        end
        tbl[src] = nil
    end
    LastAction[src] = nil
end)
