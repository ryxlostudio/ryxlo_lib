Ryxlo = Ryxlo or {}

---Get local player data from active framework
---@return table
function Ryxlo.GetPlayerData()
    if Ryxlo.Framework == 'qbx' then
        return QBX and QBX.PlayerData or exports.qbx_core:GetPlayerData() or {}
    elseif Ryxlo.Framework == 'qb' and Ryxlo.Core then
        return Ryxlo.Core.Functions.GetPlayerData() or {}
    elseif Ryxlo.Framework == 'esx' and Ryxlo.Core then
        return Ryxlo.Core.GetPlayerData() or {}
    end
    return {}
end

---Get local player's job info normalized
---@return table { name, label, grade, gradeName, onDuty }
function Ryxlo.GetPlayerJob()
    local data = Ryxlo.GetPlayerData()
    if not data or not data.job then
        return { name = 'unemployed', label = 'Unemployed', grade = 0, gradeName = 'None', onDuty = false }
    end

    local job = data.job
    if Ryxlo.Framework == 'esx' then
        return {
            name = job.name or 'unemployed',
            label = job.label or 'Unemployed',
            grade = job.grade or 0,
            gradeName = job.grade_label or '',
            onDuty = true,
        }
    end

    return {
        name = job.name or 'unemployed',
        label = job.label or 'Unemployed',
        grade = (type(job.grade) == 'table' and job.grade.level) or job.grade or 0,
        gradeName = (type(job.grade) == 'table' and job.grade.name) or '',
        onDuty = job.onduty ~= false,
    }
end

---Check if local player has a job (and optional minimum grade)
---@param jobName string|string[]
---@param minGrade? number
---@return boolean
function Ryxlo.HasJob(jobName, minGrade)
    if Ryxlo.Framework == 'standalone' then return true end
    local job = Ryxlo.GetPlayerJob()
    minGrade = minGrade or 0

    if type(jobName) == 'table' then
        for _, name in ipairs(jobName) do
            if job.name == name and job.grade >= minGrade then
                return true
            end
        end
        return false
    end

    return job.name == jobName and job.grade >= minGrade
end

---Get local player's unique identifier (citizenid / identifier)
---@return string|nil
function Ryxlo.GetIdentifier()
    local data = Ryxlo.GetPlayerData()
    return data.citizenid or data.identifier
end

---Open a stash inventory
---@param stashId string
---@param label? string
---@param slots? number
---@param weight? number
function Ryxlo.OpenStash(stashId, label, slots, weight)
    if Ryxlo.Inventory == 'ox_inventory' then
        exports.ox_inventory:openInventory('stash', { id = stashId })
    elseif Ryxlo.Inventory == 'qb-inventory' or Ryxlo.Inventory == 'qs-inventory' then
        TriggerServerEvent('inventory:server:OpenInventory', 'stash', stashId, {
            maxweight = weight or 50000,
            slots = slots or 20,
        })
        TriggerEvent('inventory:client:SetCurrentStash', stashId)
    else
        Ryxlo.Notify('No supported inventory resource found for stash: ' .. tostring(stashId), 'error')
    end
end
