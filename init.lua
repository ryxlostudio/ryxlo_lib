-- Ryxlo Lib Initializer
-- Add '@ryxlo_lib/init.lua' to shared_scripts in your resource's fxmanifest.lua

if not _VERSION:find('5.4') then
    error('^1[ryxlo_lib] Lua 5.4 is required! Add `lua54 \'yes\'` to your fxmanifest.lua^7')
end

local resourceName = 'ryxlo_lib'
if GetResourceState(resourceName) ~= 'started' then
    error('^1[ryxlo_lib] ryxlo_lib must be started before ' .. GetCurrentResourceName() .. '!^7')
end

local exp = exports[resourceName]

Ryxlo = Ryxlo or {}
Ryxlo.Math = {}
Ryxlo.Table = {}
Ryxlo.String = {}

-- Local shared helpers (no export overhead)
function Ryxlo.Print(...)
    local args = { ... }
    for i = 1, #args do args[i] = tostring(args[i]) end
    print(('^5[%s]^7 %s'):format(GetCurrentResourceName(), table.concat(args, ' ')))
end

function Ryxlo.Math.Round(num, decimals)
    local mult = 10 ^ (decimals or 0)
    return math.floor(num * mult + 0.5) / mult
end

function Ryxlo.Table.DeepCopy(tbl)
    if type(tbl) ~= 'table' then return tbl end
    local copy = {}
    for k, v in pairs(tbl) do
        copy[Ryxlo.Table.DeepCopy(k)] = Ryxlo.Table.DeepCopy(v)
    end
    return copy
end

function Ryxlo.Table.Contains(tbl, val)
    if type(tbl) ~= 'table' then return false end
    for _, v in pairs(tbl) do
        if v == val then return true end
    end
    return false
end

function Ryxlo.Table.Count(tbl)
    if type(tbl) ~= 'table' then return 0 end
    local count = 0
    for _ in pairs(tbl) do count = count + 1 end
    return count
end

function Ryxlo.String.Trim(str)
    if type(str) ~= 'string' then return '' end
    return (str:gsub('^%s*(.-)%s*$', '%1'))
end

function Ryxlo.String.Split(str, sep)
    local result = {}
    local pattern = ('([^%s]+)'):format(sep or '%s')
    for match in string.gmatch(str, pattern) do
        result[#result + 1] = match
    end
    return result
end

function Ryxlo.GetInfo()
    return exp:GetInfo()
end

if not IsDuplicityVersion() then
    -- Client API proxies
    function Ryxlo.Notify(message, notifyType, duration, title)
        return exp:Notify(message, notifyType, duration, title)
    end

    function Ryxlo.ShowTextUI(text, options)
        return exp:ShowTextUI(text, options)
    end

    function Ryxlo.HideTextUI()
        return exp:HideTextUI()
    end

    function Ryxlo.ProgressBar(opts)
        return exp:ProgressBar(opts)
    end

    function Ryxlo.DrawText3D(coords, text)
        return exp:DrawText3D(coords, text)
    end

    function Ryxlo.GetPlayerData()
        return exp:GetPlayerData()
    end

    function Ryxlo.GetPlayerJob()
        return exp:GetPlayerJob()
    end

    function Ryxlo.HasJob(jobName, minGrade)
        return exp:HasJob(jobName, minGrade)
    end

    function Ryxlo.GetIdentifier()
        return exp:GetIdentifier()
    end

    function Ryxlo.OpenStash(stashId, label, slots, weight)
        return exp:OpenStash(stashId, label, slots, weight)
    end

    function Ryxlo.RequestModel(model, timeout)
        return exp:RequestModel(model, timeout)
    end

    function Ryxlo.RequestAnimDict(dict, timeout)
        return exp:RequestAnimDict(dict, timeout)
    end

    function Ryxlo.SpawnVehicle(model, coords, warp, giveKeys)
        return exp:SpawnVehicle(model, coords, warp, giveKeys)
    end

    function Ryxlo.GiveVehicleKeys(plate, vehicle)
        return exp:GiveVehicleKeys(plate, vehicle)
    end

    function Ryxlo.SetFuel(vehicle, level)
        return exp:SetFuel(vehicle, level)
    end

    function Ryxlo.TriggerCallback(name, ...)
        return exp:TriggerCallback(name, ...)
    end

    function Ryxlo.TriggerCallbackAsync(name, cb, ...)
        return exp:TriggerCallbackAsync(name, cb, ...)
    end

    local libInfo = exp:GetInfo()
    local targetSys = libInfo and libInfo.target or 'none'

    local function normalizeRyxloOptions(options)
        local formatted = {}
        for i = 1, #options do
            local opt = options[i]
            formatted[i] = {
                name = opt.name,
                label = opt.label,
                icon = opt.icon,
                distance = opt.distance or 2.5,
                groups = opt.groups or opt.job,
                items = opt.items,
                canInteract = opt.canInteract,
                onSelect = opt.onSelect,
                action = opt.action or function(entity)
                    if opt.onSelect then
                        opt.onSelect({ entity = entity })
                    end
                end,
            }
        end
        return formatted
    end

    local function normalizeQbOptions(options)
        local formatted = {}
        for i = 1, #options do
            local opt = options[i]
            formatted[i] = {
                label = opt.label,
                icon = opt.icon,
                job = opt.job or opt.groups,
                item = opt.items,
                canInteract = opt.canInteract,
                action = function(entity)
                    if opt.onSelect then
                        opt.onSelect({ entity = entity })
                    end
                end,
            }
        end
        return formatted
    end

    local function normalizeOxOptions(options, bones)
        local formatted = {}
        for i = 1, #options do
            local opt = options[i]
            formatted[i] = {
                name = opt.name,
                label = opt.label,
                icon = opt.icon,
                distance = opt.distance or 2.5,
                groups = opt.groups or opt.job,
                items = opt.items,
                bones = bones or opt.bones,
                canInteract = opt.canInteract,
                onSelect = opt.onSelect,
            }
        end
        return formatted
    end

    Ryxlo.Target = {
        AddBoxZone = function(name, coords, size, heading, options)
            if targetSys == 'ox_target' then
                return exports.ox_target:addBoxZone({
                    name = name,
                    coords = coords,
                    size = size or vec3(1.5, 1.5, 2.0),
                    rotation = heading or 0.0,
                    options = normalizeOxOptions(options),
                })
            elseif targetSys == 'ryxlo' then
                return exports.ryxlo_target:AddZone({
                    id = name,
                    type = 'box',
                    coords = coords,
                    size = size or vec3(1.5, 1.5, 2.0),
                    heading = heading or 0.0,
                    options = normalizeRyxloOptions(options),
                })
            elseif targetSys == 'qb-target' then
                exports['qb-target']:AddBoxZone(name, coords, size.x or 1.5, size.y or 1.5, {
                    name = name,
                    heading = heading or 0.0,
                    minZ = coords.z - ((size.z or 2.0) / 2),
                    maxZ = coords.z + ((size.z or 2.0) / 2),
                }, {
                    options = normalizeQbOptions(options),
                    distance = options[1] and options[1].distance or 2.5,
                })
                return name
            end
        end,
        AddModel = function(models, options)
            if targetSys == 'ox_target' then
                exports.ox_target:addModel(models, normalizeOxOptions(options))
            elseif targetSys == 'ryxlo' then
                local firstOpt = options and options[1]
                local baseId = type(models) == 'table' and tostring(models[1]) or tostring(models)
                local zoneId = (firstOpt and (firstOpt.name or firstOpt.label)) and (baseId .. '_' .. tostring(firstOpt.name or firstOpt.label)) or baseId
                exports.ryxlo_target:AddZone({
                    id = zoneId,
                    type = 'model',
                    models = type(models) == 'table' and models or { models },
                    offset = vec3(0.0, 0.0, 0.5),
                    options = normalizeRyxloOptions(options),
                })
            elseif targetSys == 'qb-target' then
                exports['qb-target']:AddTargetModel(models, {
                    options = normalizeQbOptions(options),
                    distance = options[1] and options[1].distance or 2.5,
                })
            end
        end,
        AddLocalEntity = function(entity, options)
            if targetSys == 'ox_target' then
                exports.ox_target:addLocalEntity(entity, normalizeOxOptions(options))
            elseif targetSys == 'ryxlo' then
                exports.ryxlo_target:AddZone({
                    id = 'entity_' .. tostring(entity),
                    type = 'entity',
                    _entity = entity,
                    offset = vec3(0.0, 0.0, 0.5),
                    options = normalizeRyxloOptions(options),
                })
            elseif targetSys == 'qb-target' then
                exports['qb-target']:AddTargetEntity(entity, {
                    options = normalizeQbOptions(options),
                    distance = options[1] and options[1].distance or 2.5,
                })
            end
        end,
        AddBone = function(bones, options)
            if targetSys == 'ox_target' then
                local boneList = type(bones) == 'table' and bones or { bones }
                exports.ox_target:addGlobalVehicle(normalizeOxOptions(options, boneList))
            elseif targetSys == 'ryxlo' then
                local boneList = type(bones) == 'table' and bones or { bones }
                local firstOpt = options and options[1]
                local zoneId = 'bone_' .. tostring((firstOpt and (firstOpt.name or firstOpt.label)) or boneList[1] or 'veh')
                exports.ryxlo_target:AddZone({
                    id = zoneId,
                    type = 'bone',
                    bones = boneList,
                    distance = (firstOpt and firstOpt.distance) or 2.0,
                    options = normalizeRyxloOptions(options),
                })
            elseif targetSys == 'qb-target' then
                exports['qb-target']:AddTargetBone(bones, {
                    options = normalizeQbOptions(options),
                    distance = options[1] and options[1].distance or 2.0,
                })
            end
        end,
        RemoveZone = function(id)
            if not id then return end
            if targetSys == 'ox_target' then
                exports.ox_target:removeZone(id)
            elseif targetSys == 'ryxlo' then
                exports.ryxlo_target:RemoveZone(tostring(id))
            elseif targetSys == 'qb-target' then
                exports['qb-target']:RemoveZone(id)
            end
        end,
        RemoveLocalEntity = function(entity, optionNames)
            if not entity or entity == 0 then return end
            if targetSys == 'ox_target' then
                exports.ox_target:removeLocalEntity(entity, optionNames)
            elseif targetSys == 'ryxlo' then
                exports.ryxlo_target:RemoveZone('entity_' .. tostring(entity))
            elseif targetSys == 'qb-target' then
                exports['qb-target']:RemoveTargetEntity(entity, optionNames)
            end
        end,
    }

    Ryxlo.Gizmo = {
        Place = function(opts, onComplete)
            return exp:GizmoPlace(opts, onComplete)
        end,
        PlaceAwait = function(opts)
            return exp:GizmoPlaceAwait(opts)
        end,
    }
else
    -- Server API proxies
    function Ryxlo.CreateCallback(name, cb)
        return exp:CreateCallback(name, cb)
    end

    function Ryxlo.GetPlayer(src)
        return exp:GetPlayer(src)
    end

    function Ryxlo.GetPlayerInfo(src)
        return exp:GetPlayerInfo(src)
    end

    function Ryxlo.GetIdentifier(src)
        return exp:GetIdentifier(src)
    end

    function Ryxlo.GetPlayerName(src)
        return exp:GetPlayerName(src)
    end

    function Ryxlo.GetJob(src)
        return exp:GetJob(src)
    end

    function Ryxlo.HasJob(src, jobName, minGrade)
        return exp:HasJob(src, jobName, minGrade)
    end

    function Ryxlo.IsAdmin(src, extraAces, extraIdentifiers, extraGroups)
        return exp:IsAdmin(src, extraAces, extraIdentifiers, extraGroups)
    end

    function Ryxlo.GetMoney(src, account)
        return exp:GetMoney(src, account)
    end

    function Ryxlo.AddMoney(src, account, amount, reason)
        return exp:AddMoney(src, account, amount, reason)
    end

    function Ryxlo.RemoveMoney(src, account, amount, reason)
        return exp:RemoveMoney(src, account, amount, reason)
    end

    function Ryxlo.Notify(src, message, notifyType, duration, title)
        return exp:Notify(src, message, notifyType, duration, title)
    end

    function Ryxlo.AddItem(src, item, count, metadata, slot)
        return exp:AddItem(src, item, count, metadata, slot)
    end

    function Ryxlo.RemoveItem(src, item, count, metadata, slot)
        return exp:RemoveItem(src, item, count, metadata, slot)
    end

    function Ryxlo.GetItemCount(src, item)
        return exp:GetItemCount(src, item)
    end

    function Ryxlo.HasItem(src, item, count)
        return exp:HasItem(src, item, count)
    end

    function Ryxlo.GetPlayerInventoryList(src)
        return exp:GetPlayerInventoryList(src)
    end

    function Ryxlo.RegisterStash(id, label, slots, weight)
        return exp:RegisterStash(id, label, slots, weight)
    end

    function Ryxlo.RegisterUsableItem(item, cb)
        return exp:RegisterUsableItem(item, cb)
    end
end
