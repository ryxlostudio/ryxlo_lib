Ryxlo = Ryxlo or {}

---Show a notification to the local player
---@param message string
---@param notifyType? 'info'|'success'|'error'|'warning'
---@param duration? number
---@param title? string
function Ryxlo.Notify(message, notifyType, duration, title)
    notifyType = notifyType or 'info'
    duration = duration or 5000

    if Ryxlo.NotifySystem == 'qb' then
        local qbType = notifyType == 'info' and 'primary' or notifyType
        if Ryxlo.Framework == 'qbx' then
            exports.qbx_core:Notify(message, qbType, duration)
        elseif Ryxlo.Core then
            Ryxlo.Core.Functions.Notify(message, qbType, duration)
        end
    elseif Ryxlo.NotifySystem == 'esx' and Ryxlo.Core then
        Ryxlo.Core.ShowNotification(message)
    else
        BeginTextCommandThefeedPost('STRING')
        AddTextComponentSubstringPlayerName(message)
        EndTextCommandThefeedPostTicker(false, true)
    end
end

RegisterNetEvent('ryxlo_lib:client:notify', function(message, notifyType, duration, title)
    Ryxlo.Notify(message, notifyType, duration, title)
end)

---Show persistent TextUI
---@param text string
---@param options? table
function Ryxlo.ShowTextUI(text, options)
    if Ryxlo.TextUISystem == 'qb' then
        exports['qb-core']:DrawText(text, options and options.position or 'left')
    end
end

---Hide persistent TextUI
function Ryxlo.HideTextUI()
    if Ryxlo.TextUISystem == 'qb' then
        exports['qb-core']:HideText()
    end
end

---Run a progress bar (yielding)
---@param opts table { label, duration, useWhileDead?, canCancel?, disable?, anim?, prop? }
---@return boolean completed
function Ryxlo.ProgressBar(opts)
    opts = opts or {}
    local label = opts.label or 'Working...'
    local duration = opts.duration or 3000

    if Ryxlo.ProgressSystem == 'qb' then
        local p = promise.new()
        exports['progressbar']:Progress({
            name = opts.name or 'ryxlo_progress',
            duration = duration,
            label = label,
            useWhileDead = opts.useWhileDead or false,
            canCancel = opts.canCancel ~= false,
            controlDisables = {
                disableMovement = opts.disable and opts.disable.move or true,
                disableCarMovement = opts.disable and opts.disable.car or true,
                disableMouse = false,
                disableCombat = opts.disable and opts.disable.combat or true,
            },
            animation = opts.anim,
            prop = opts.prop,
        }, function(cancelled)
            p:resolve(not cancelled)
        end)
        return Citizen.Await(p)
    end

    Wait(duration)
    return true
end

---Draw 3D text in world space
---@param coords vector3
---@param text string
function Ryxlo.DrawText3D(coords, text)
    SetTextScale(0.32, 0.32)
    SetTextFont(4)
    SetTextProportional(true)
    SetTextColour(255, 255, 255, 215)
    SetTextEntry('STRING')
    SetTextCentre(true)
    AddTextComponentString(text)
    SetDrawOrigin(coords.x, coords.y, coords.z, 0)
    DrawText(0.0, 0.0)
    ClearDrawOrigin()
end
