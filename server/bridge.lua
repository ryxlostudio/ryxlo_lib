Ryxlo = Ryxlo or {}

---Get framework player object
---@param src number
---@return table|nil
function Ryxlo.GetPlayer(src)
    if not src or src <= 0 then return nil end

    if Ryxlo.Framework == 'qbx' then
        return exports.qbx_core:GetPlayer(src)
    elseif Ryxlo.Framework == 'qb' and Ryxlo.Core then
        return Ryxlo.Core.Functions.GetPlayer(src)
    elseif Ryxlo.Framework == 'esx' and Ryxlo.Core then
        return Ryxlo.Core.GetPlayerFromId(src)
    end
    return nil
end

---Get player's unique identifier (citizenid / ESX identifier / license fallback)
---@param src number
---@return string|nil
function Ryxlo.GetIdentifier(src)
    local player = Ryxlo.GetPlayer(src)
    if player then
        if Ryxlo.Framework == 'esx' then
            return player.identifier
        elseif player.PlayerData then
            return player.PlayerData.citizenid
        end
    end
    return GetPlayerIdentifierByType(src, 'license')
end

---Get player's character name or Steam/FiveM name
---@param src number
---@return string
function Ryxlo.GetPlayerName(src)
    local player = Ryxlo.GetPlayer(src)
    if player then
        if Ryxlo.Framework == 'esx' and player.getName then
            return player.getName()
        elseif player.PlayerData and player.PlayerData.charinfo then
            local c = player.PlayerData.charinfo
            return ('%s %s'):format(c.firstname or '', c.lastname or '')
        end
    end
    return GetPlayerName(src) or ('Player %d'):format(src)
end

---Get player's job info normalized
---@param src number
---@return table { name, label, grade, gradeName, onDuty }
function Ryxlo.GetJob(src)
    local fallback = { name = 'unemployed', label = 'Unemployed', grade = 0, gradeName = 'None', onDuty = false }
    local player = Ryxlo.GetPlayer(src)
    if not player then return fallback end

    if Ryxlo.Framework == 'esx' then
        local job = player.job or {}
        return {
            name = job.name or 'unemployed',
            label = job.label or 'Unemployed',
            grade = job.grade or 0,
            gradeName = job.grade_label or '',
            onDuty = true,
        }
    end

    local job = player.PlayerData and player.PlayerData.job
    if not job then return fallback end

    return {
        name = job.name or 'unemployed',
        label = job.label or 'Unemployed',
        grade = (type(job.grade) == 'table' and job.grade.level) or job.grade or 0,
        gradeName = (type(job.grade) == 'table' and job.grade.name) or '',
        onDuty = job.onduty ~= false,
    }
end

---Check if player has a job (and optional minimum grade)
---@param src number
---@param jobName string|string[]
---@param minGrade? number
---@return boolean
function Ryxlo.HasJob(src, jobName, minGrade)
    if Ryxlo.Framework == 'standalone' then return true end
    local job = Ryxlo.GetJob(src)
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

---Get normalized player info (source, name, identifier, job, jobGrade, gang, gangGrade)
---@param src number
---@return table
function Ryxlo.GetPlayerInfo(src)
    local info = {
        source = src,
        name = GetPlayerName(src) or ('Player ' .. tostring(src)),
        job = 'unemployed',
        jobGrade = 0,
        gang = 'none',
        gangGrade = 0,
        identifier = GetPlayerIdentifierByType(src, 'license'),
    }

    local player = Ryxlo.GetPlayer(src)
    if not player then return info end

    if Ryxlo.Framework == 'esx' then
        info.identifier = (player.getIdentifier and player.getIdentifier()) or info.identifier
        info.name = (player.getName and player.getName()) or info.name
        local job = player.getJob and player.getJob()
        if job then
            info.job = job.name or 'unemployed'
            info.jobGrade = job.grade or 0
        end
    elseif player.PlayerData then
        local pd = player.PlayerData
        info.identifier = pd.citizenid or info.identifier
        if pd.charinfo then
            info.name = ('%s %s'):format(pd.charinfo.firstname or '', pd.charinfo.lastname or '')
        end
        if pd.job then
            info.job = pd.job.name or 'unemployed'
            info.jobGrade = (type(pd.job.grade) == 'table' and pd.job.grade.level) or pd.job.grade or 0
        end
        if pd.gang then
            info.gang = pd.gang.name or 'none'
            info.gangGrade = (type(pd.gang.grade) == 'table' and pd.gang.grade.level) or pd.gang.grade or 0
        end
    end

    return info
end

---Check if player has admin permissions
---@param src number
---@param extraAces? string[]
---@param extraIdentifiers? string[]
---@param extraGroups? string[]
---@return boolean
function Ryxlo.IsAdmin(src, extraAces, extraIdentifiers, extraGroups)
    if src == 0 then return true end
    if IsPlayerAceAllowed(src, Config.AdminAce or 'group.admin') then return true end

    if type(extraAces) == 'table' then
        for _, ace in ipairs(extraAces) do
            if IsPlayerAceAllowed(src, ace) then return true end
        end
    end

    if type(extraIdentifiers) == 'table' and #extraIdentifiers > 0 then
        for _, id in ipairs(GetPlayerIdentifiers(src)) do
            for _, allowed in ipairs(extraIdentifiers) do
                if id == allowed then return true end
            end
        end
    end

    local groups = type(extraGroups) == 'table' and extraGroups or { 'admin', 'god', 'superadmin' }

    if Ryxlo.Framework == 'qbx' then
        for _, grp in ipairs(groups) do
            local ok, res = pcall(function() return exports.qbx_core:HasPermission(src, grp) end)
            if ok and res then return true end
        end
    elseif Ryxlo.Framework == 'qb' and Ryxlo.Core then
        for _, grp in ipairs(groups) do
            if Ryxlo.Core.Functions.HasPermission(src, grp) then return true end
        end
    elseif Ryxlo.Framework == 'esx' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.getGroup then
            local grp = player.getGroup()
            for _, allowedGrp in ipairs(groups) do
                if grp == allowedGrp then return true end
            end
        end
    end

    return false
end

---Get player's money balance for an account
---@param src number
---@param account? 'cash'|'bank'|'black_money'
---@return number
function Ryxlo.GetMoney(src, account)
    account = account or 'cash'
    local player = Ryxlo.GetPlayer(src)
    if not player then return 0 end

    if Ryxlo.Framework == 'esx' then
        local esxAcc = account == 'cash' and 'money' or account
        local acc = player.getAccount(esxAcc)
        return acc and acc.money or 0
    end

    return (player.PlayerData and player.PlayerData.money and player.PlayerData.money[account]) or 0
end

---Add money to player's account
---@param src number
---@param account? 'cash'|'bank'|'black_money'
---@param amount number
---@param reason? string
---@return boolean
function Ryxlo.AddMoney(src, account, amount, reason)
    account = account or 'cash'
    if not amount or amount <= 0 then return false end
    local player = Ryxlo.GetPlayer(src)
    if not player then return false end

    if Ryxlo.Framework == 'esx' then
        local esxAcc = account == 'cash' and 'money' or account
        player.addAccountMoney(esxAcc, amount, reason or 'ryxlo_lib')
        return true
    elseif Ryxlo.Framework == 'qbx' then
        return exports.qbx_core:AddMoney(src, account, amount, reason or 'ryxlo_lib')
    elseif player.Functions and player.Functions.AddMoney then
        return player.Functions.AddMoney(account, amount, reason or 'ryxlo_lib')
    end

    return false
end

---Remove money from player's account
---@param src number
---@param account? 'cash'|'bank'|'black_money'
---@param amount number
---@param reason? string
---@return boolean
function Ryxlo.RemoveMoney(src, account, amount, reason)
    account = account or 'cash'
    if not amount or amount <= 0 then return false end
    if Ryxlo.GetMoney(src, account) < amount then return false end

    local player = Ryxlo.GetPlayer(src)
    if not player then return false end

    if Ryxlo.Framework == 'esx' then
        local esxAcc = account == 'cash' and 'money' or account
        player.removeAccountMoney(esxAcc, amount, reason or 'ryxlo_lib')
        return true
    elseif Ryxlo.Framework == 'qbx' then
        return exports.qbx_core:RemoveMoney(src, account, amount, reason or 'ryxlo_lib')
    elseif player.Functions and player.Functions.RemoveMoney then
        return player.Functions.RemoveMoney(account, amount, reason or 'ryxlo_lib')
    end

    return false
end

---Send a notification to a specific player
---@param src number
---@param message string
---@param notifyType? 'info'|'success'|'error'|'warning'
---@param duration? number
---@param title? string
function Ryxlo.Notify(src, message, notifyType, duration, title)
    if not src or src <= 0 then return end
    TriggerClientEvent('ryxlo_lib:client:notify', src, message, notifyType, duration, title)
end
