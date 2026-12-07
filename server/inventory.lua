Ryxlo = Ryxlo or {}

---Add an item to a player's inventory
---@param src number
---@param item string
---@param count? number
---@param metadata? table
---@param slot? number
---@return boolean
function Ryxlo.AddItem(src, item, count, metadata, slot)
    count = count or 1
    if count <= 0 then return false end

    if Ryxlo.Inventory == 'ox_inventory' then
        local success = exports.ox_inventory:AddItem(src, item, count, metadata, slot)
        return success == true
    elseif Ryxlo.Inventory == 'qb-inventory' or Ryxlo.Inventory == 'qs-inventory' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.Functions and player.Functions.AddItem then
            return player.Functions.AddItem(item, count, slot, metadata)
        end
        if Ryxlo.Inventory == 'qb-inventory' then
            return exports['qb-inventory']:AddItem(src, item, count, slot, metadata)
        end
    elseif Ryxlo.Inventory == 'esx' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.addInventoryItem then
            player.addInventoryItem(item, count)
            return true
        end
    end
    return false
end

---Remove an item from a player's inventory
---@param src number
---@param item string
---@param count? number
---@param metadata? table
---@param slot? number
---@return boolean
function Ryxlo.RemoveItem(src, item, count, metadata, slot)
    count = count or 1
    if count <= 0 then return false end

    if Ryxlo.Inventory == 'ox_inventory' then
        local success = exports.ox_inventory:RemoveItem(src, item, count, metadata, slot)
        return success == true
    elseif Ryxlo.Inventory == 'qb-inventory' or Ryxlo.Inventory == 'qs-inventory' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.Functions and player.Functions.RemoveItem then
            return player.Functions.RemoveItem(item, count, slot)
        end
        if Ryxlo.Inventory == 'qb-inventory' then
            return exports['qb-inventory']:RemoveItem(src, item, count, slot)
        end
    elseif Ryxlo.Inventory == 'esx' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.removeInventoryItem then
            player.removeInventoryItem(item, count)
            return true
        end
    end
    return false
end

---Get total count of an item in player's inventory
---@param src number
---@param item string
---@return number
function Ryxlo.GetItemCount(src, item)
    if Ryxlo.Inventory == 'ox_inventory' then
        return exports.ox_inventory:GetItemCount(src, item) or 0
    elseif Ryxlo.Inventory == 'qb-inventory' or Ryxlo.Inventory == 'qs-inventory' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.Functions and player.Functions.GetItemByName then
            local itemData = player.Functions.GetItemByName(item)
            return itemData and (itemData.amount or itemData.count or 0) or 0
        end
        if Ryxlo.Inventory == 'qb-inventory' then
            local itemData = exports['qb-inventory']:GetItemByName(src, item)
            return itemData and itemData.amount or 0
        end
    elseif Ryxlo.Inventory == 'esx' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.getInventoryItem then
            local invItem = player.getInventoryItem(item)
            return invItem and invItem.count or 0
        end
    end
    return 0
end

---Check if player has at least `count` of an item
---@param src number
---@param item string
---@param count? number
---@return boolean
function Ryxlo.HasItem(src, item, count)
    return Ryxlo.GetItemCount(src, item) >= (count or 1)
end

---Get a lowercased list of item names currently in player's inventory
---@param src number
---@return string[]
function Ryxlo.GetPlayerInventoryList(src)
    local list = {}
    if Ryxlo.Inventory == 'ox_inventory' then
        local items = exports.ox_inventory:GetInventoryItems(src)
        if type(items) == 'table' then
            for _, it in pairs(items) do
                if it and it.name and (it.count or 1) > 0 then
                    list[#list + 1] = string.lower(it.name)
                end
            end
        end
    elseif Ryxlo.Inventory == 'qb-inventory' or Ryxlo.Inventory == 'qs-inventory' then
        local player = Ryxlo.GetPlayer(src)
        if player and player.PlayerData and type(player.PlayerData.items) == 'table' then
            for _, it in pairs(player.PlayerData.items) do
                if it and it.name and (it.amount or it.count or 0) > 0 then
                    list[#list + 1] = string.lower(it.name)
                end
            end
        end
    elseif Ryxlo.Inventory == 'esx' then
        local player = Ryxlo.GetPlayer(src)
        if player and type(player.inventory) == 'table' then
            for _, it in pairs(player.inventory) do
                if it and it.name and (it.count or 0) > 0 then
                    list[#list + 1] = string.lower(it.name)
                end
            end
        end
    end
    return list
end

---Register a stash (ox_inventory)
---@param id string
---@param label string
---@param slots? number
---@param weight? number
function Ryxlo.RegisterStash(id, label, slots, weight)
    if Ryxlo.Inventory == 'ox_inventory' then
        exports.ox_inventory:RegisterStash(id, label, slots or 20, weight or 50000, false)
    end
end

---Register a usable item across frameworks
---@param item string
---@param cb fun(source: number, itemData: table)
function Ryxlo.RegisterUsableItem(item, cb)
    if Ryxlo.Framework == 'qbx' then
        pcall(function()
            exports.qbx_core:CreateUseableItem(item, function(source, itemData)
                cb(source, itemData)
            end)
        end)
    elseif Ryxlo.Framework == 'qb' and Ryxlo.Core then
        Ryxlo.Core.Functions.CreateUseableItem(item, function(source, itemData)
            cb(source, itemData)
        end)
    elseif Ryxlo.Framework == 'esx' and Ryxlo.Core then
        Ryxlo.Core.RegisterUsableItem(item, function(source)
            cb(source, { name = item })
        end)
    else
        Ryxlo.Debug(('RegisterUsableItem: not supported in framework %s'):format(Ryxlo.Framework))
    end
end
