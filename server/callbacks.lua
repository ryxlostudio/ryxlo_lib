Ryxlo = Ryxlo or {}

local registeredCallbacks = {}

---Register a server callback
---@param name string
---@param cb fun(source: number, ...: any): ...any
function Ryxlo.CreateCallback(name, cb)
    registeredCallbacks[name] = cb
    Ryxlo.Debug(('Registered callback: %s'):format(name))
end

RegisterNetEvent('ryxlo_lib:server:triggerCallback', function(name, reqId, ...)
    local src = source
    local cb = registeredCallbacks[name]
    if not cb then
        Ryxlo.Debug(('Callback not found: %s (requested by %d)'):format(tostring(name), src))
        TriggerClientEvent('ryxlo_lib:client:callbackResponse', src, reqId, nil)
        return
    end

    TriggerClientEvent('ryxlo_lib:client:callbackResponse', src, reqId, cb(src, ...))
end)
