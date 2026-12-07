Ryxlo = Ryxlo or {}
Ryxlo.Target = {}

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

---Add a box target zone
---@param name string
---@param coords vector3
---@param size vector3
---@param heading number
---@param options table[]
---@return string|number|nil zoneId
function Ryxlo.Target.AddBoxZone(name, coords, size, heading, options)
    if Ryxlo.TargetSystem == 'ox_target' then
        return exports.ox_target:addBoxZone({
            name = name,
            coords = coords,
            size = size or vec3(1.5, 1.5, 2.0),
            rotation = heading or 0.0,
            debug = Config.Debug,
            options = normalizeOxOptions(options),
        })
    elseif Ryxlo.TargetSystem == 'ryxlo' then
        return exports.ryxlo_target:AddZone({
            id = name,
            type = 'box',
            coords = coords,
            size = size or vec3(1.5, 1.5, 2.0),
            heading = heading or 0.0,
            options = normalizeRyxloOptions(options),
        })
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:AddBoxZone(name, coords, size.x or 1.5, size.y or 1.5, {
            name = name,
            heading = heading or 0.0,
            debugPoly = Config.Debug,
            minZ = coords.z - ((size.z or 2.0) / 2),
            maxZ = coords.z + ((size.z or 2.0) / 2),
        }, {
            options = normalizeQbOptions(options),
            distance = options[1] and options[1].distance or 2.5,
        })
        return name
    end
    return nil
end

---Add target options to model(s)
---@param models string|number|table
---@param options table[]
function Ryxlo.Target.AddModel(models, options)
    if Ryxlo.TargetSystem == 'ox_target' then
        exports.ox_target:addModel(models, normalizeOxOptions(options))
    elseif Ryxlo.TargetSystem == 'ryxlo' then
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
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:AddTargetModel(models, {
            options = normalizeQbOptions(options),
            distance = options[1] and options[1].distance or 2.5,
        })
    end
end

---Add target options to a local entity
---@param entity number
---@param options table[]
function Ryxlo.Target.AddLocalEntity(entity, options)
    if Ryxlo.TargetSystem == 'ox_target' then
        exports.ox_target:addLocalEntity(entity, normalizeOxOptions(options))
    elseif Ryxlo.TargetSystem == 'ryxlo' then
        exports.ryxlo_target:AddZone({
            id = 'entity_' .. tostring(entity),
            type = 'entity',
            _entity = entity,
            offset = vec3(0.0, 0.0, 0.5),
            options = normalizeRyxloOptions(options),
        })
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:AddTargetEntity(entity, {
            options = normalizeQbOptions(options),
            distance = options[1] and options[1].distance or 2.5,
        })
    end
end

---Add target options to vehicle bones
---@param bones string|string[]
---@param options table[]
function Ryxlo.Target.AddBone(bones, options)
    if Ryxlo.TargetSystem == 'ox_target' then
        local boneList = type(bones) == 'table' and bones or { bones }
        exports.ox_target:addGlobalVehicle(normalizeOxOptions(options, boneList))
    elseif Ryxlo.TargetSystem == 'ryxlo' then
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
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:AddTargetBone(bones, {
            options = normalizeQbOptions(options),
            distance = options[1] and options[1].distance or 2.0,
        })
    end
end

---Remove a target zone by name/id
---@param id string|number
function Ryxlo.Target.RemoveZone(id)
    if not id then return end
    if Ryxlo.TargetSystem == 'ox_target' then
        exports.ox_target:removeZone(id)
    elseif Ryxlo.TargetSystem == 'ryxlo' then
        exports.ryxlo_target:RemoveZone(tostring(id))
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:RemoveZone(id)
    end
end

---Remove target options from a local entity
---@param entity number
---@param optionNames? string|string[]
function Ryxlo.Target.RemoveLocalEntity(entity, optionNames)
    if not entity or entity == 0 then return end
    if Ryxlo.TargetSystem == 'ox_target' then
        exports.ox_target:removeLocalEntity(entity, optionNames)
    elseif Ryxlo.TargetSystem == 'ryxlo' then
        exports.ryxlo_target:RemoveZone('entity_' .. tostring(entity))
    elseif Ryxlo.TargetSystem == 'qb-target' then
        exports['qb-target']:RemoveTargetEntity(entity, optionNames)
    end
end
