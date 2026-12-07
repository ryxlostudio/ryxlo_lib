Ryxlo = Ryxlo or {}

---Request and load a model hash
---@param model string|number
---@param timeout? number
---@return number|nil hash
function Ryxlo.RequestModel(model, timeout)
    local hash = type(model) == 'number' and model or joaat(model)
    if not IsModelInCdimage(hash) then
        Ryxlo.Debug(('RequestModel: invalid model %s'):format(tostring(model)))
        return nil
    end

    RequestModel(hash)
    local deadline = GetGameTimer() + (timeout or 5000)
    while not HasModelLoaded(hash) do
        if GetGameTimer() > deadline then
            Ryxlo.Debug(('RequestModel: timed out for %s'):format(tostring(model)))
            return nil
        end
        Wait(10)
    end
    return hash
end

---Request and load an animation dictionary
---@param dict string
---@param timeout? number
---@return boolean loaded
function Ryxlo.RequestAnimDict(dict, timeout)
    if HasAnimDictLoaded(dict) then return true end
    RequestAnimDict(dict)
    local deadline = GetGameTimer() + (timeout or 5000)
    while not HasAnimDictLoaded(dict) do
        if GetGameTimer() > deadline then
            return false
        end
        Wait(10)
    end
    return true
end

---Give vehicle keys to the local player
---@param plate string
---@param vehicle? number
function Ryxlo.GiveVehicleKeys(plate, vehicle)
    if not plate and vehicle and DoesEntityExist(vehicle) then
        plate = GetVehicleNumberPlateText(vehicle)
    end
    if not plate then return end

    if Ryxlo.VehicleKeysSystem == 'qbx_vehiclekeys' then
        TriggerEvent('qb-vehiclekeys:client:AddKeys', plate)
    elseif Ryxlo.VehicleKeysSystem == 'qb-vehiclekeys' then
        TriggerEvent('vehiclekeys:client:SetOwner', plate)
    end
end

---Set vehicle fuel level
---@param vehicle number
---@param level? number
function Ryxlo.SetFuel(vehicle, level)
    if not DoesEntityExist(vehicle) then return end
    level = level or 100.0

    if Ryxlo.FuelSystem == 'ryxlo_fuel' then
        exports['ryxlo_fuel']:SetFuel(vehicle, level)
    elseif Ryxlo.FuelSystem == 'ox_fuel' then
        Entity(vehicle).state.fuel = level
    elseif Ryxlo.FuelSystem == 'LegacyFuel' then
        exports['LegacyFuel']:SetFuel(vehicle, level)
    else
        SetVehicleFuelLevel(vehicle, level + 0.0)
    end
end

---Spawn a vehicle at coords
---@param model string|number
---@param coords vector4|vector3
---@param warp? boolean
---@param giveKeys? boolean
---@return number|nil vehicle
function Ryxlo.SpawnVehicle(model, coords, warp, giveKeys)
    local hash = Ryxlo.RequestModel(model)
    if not hash then return nil end

    local heading = coords.w or GetEntityHeading(PlayerPedId())
    local veh = CreateVehicle(hash, coords.x, coords.y, coords.z, heading, true, false)
    SetModelAsNoLongerNeeded(hash)

    if not DoesEntityExist(veh) then return nil end

    SetVehicleOnGroundProperly(veh)
    SetEntityAsMissionEntity(veh, true, true)
    Ryxlo.SetFuel(veh, 100.0)

    if warp then
        TaskWarpPedIntoVehicle(PlayerPedId(), veh, -1)
    end

    if giveKeys ~= false then
        Ryxlo.GiveVehicleKeys(GetVehicleNumberPlateText(veh), veh)
    end

    return veh
end
