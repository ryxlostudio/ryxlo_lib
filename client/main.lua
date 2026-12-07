Ryxlo = Ryxlo or {}

local pendingCallbacks = {}
local callbackCounter = 0

RegisterNetEvent('ryxlo_lib:client:callbackResponse', function(reqId, ...)
    local p = pendingCallbacks[reqId]
    if not p then return end
    pendingCallbacks[reqId] = nil
    p:resolve({ ... })
end)

---Trigger a server callback synchronously (must be called inside a thread)
---@param name string
---@param ... any
---@return any ...
function Ryxlo.TriggerCallback(name, ...)
    callbackCounter = callbackCounter + 1
    local reqId = callbackCounter
    local p = promise.new()
    pendingCallbacks[reqId] = p

    TriggerServerEvent('ryxlo_lib:server:triggerCallback', name, reqId, ...)

    local results = Citizen.Await(p)
    return table.unpack(results)
end

---Trigger a server callback asynchronously
---@param name string
---@param cb function
---@param ... any
function Ryxlo.TriggerCallbackAsync(name, cb, ...)
    local args = { ... }
    CreateThread(function()
        local results = { Ryxlo.TriggerCallback(name, table.unpack(args)) }
        if cb then
            cb(table.unpack(results))
        end
    end)
end

-- Exports
exports('GetLib', function() return Ryxlo end)
exports('GetInfo', Ryxlo.GetInfo)
exports('Notify', Ryxlo.Notify)
exports('ShowTextUI', Ryxlo.ShowTextUI)
exports('HideTextUI', Ryxlo.HideTextUI)
exports('ProgressBar', Ryxlo.ProgressBar)
exports('DrawText3D', Ryxlo.DrawText3D)
exports('GetPlayerData', Ryxlo.GetPlayerData)
exports('GetPlayerJob', Ryxlo.GetPlayerJob)
exports('HasJob', Ryxlo.HasJob)
exports('GetIdentifier', Ryxlo.GetIdentifier)
exports('OpenStash', Ryxlo.OpenStash)
exports('RequestModel', Ryxlo.RequestModel)
exports('RequestAnimDict', Ryxlo.RequestAnimDict)
exports('SpawnVehicle', Ryxlo.SpawnVehicle)
exports('GiveVehicleKeys', Ryxlo.GiveVehicleKeys)
exports('SetFuel', Ryxlo.SetFuel)
exports('TriggerCallback', Ryxlo.TriggerCallback)
exports('TriggerCallbackAsync', Ryxlo.TriggerCallbackAsync)

exports('TargetAddBoxZone', Ryxlo.Target.AddBoxZone)
exports('TargetAddModel', Ryxlo.Target.AddModel)
exports('TargetAddLocalEntity', Ryxlo.Target.AddLocalEntity)
exports('TargetAddBone', Ryxlo.Target.AddBone)
exports('TargetRemoveZone', Ryxlo.Target.RemoveZone)

exports('GizmoPlace', Ryxlo.Gizmo.Place)
exports('GizmoPlaceAwait', Ryxlo.Gizmo.PlaceAwait)
