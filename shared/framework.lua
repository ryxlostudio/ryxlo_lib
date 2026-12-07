Ryxlo = Ryxlo or {}

local function isStarted(res)
    return GetResourceState(res) == 'started'
end

local function detectFramework()
    if Config.Framework ~= 'auto' then return Config.Framework end
    if isStarted('qbx_core') then return 'qbx' end
    if isStarted('qb-core') then return 'qb' end
    if isStarted('es_extended') then return 'esx' end
    return 'standalone'
end

local function detectInventory()
    if Config.Inventory ~= 'auto' then return Config.Inventory end
    if isStarted('ox_inventory') then return 'ox_inventory' end
    if isStarted('qb-inventory') then return 'qb-inventory' end
    if isStarted('qs-inventory') then return 'qs-inventory' end
    if isStarted('es_extended') then return 'esx' end
    return 'standalone'
end

local function detectTarget()
    if Config.Target ~= 'auto' then return Config.Target end
    if isStarted('ox_target') then return 'ox_target' end
    if isStarted('qb-target') then return 'qb-target' end
    if isStarted('ryxlo_target') then return 'ryxlo' end
    return 'ryxlo'
end

local function detectNotify()
    if Config.Notify ~= 'auto' then return Config.Notify end
    if isStarted('qb-core') or isStarted('qbx_core') then return 'qb' end
    if isStarted('es_extended') then return 'esx' end
    return 'chat'
end

local function detectProgress()
    if Config.Progress ~= 'auto' then return Config.Progress end
    if isStarted('progressbar') then return 'qb' end
    return 'none'
end

local function detectTextUI()
    if Config.TextUI ~= 'auto' then return Config.TextUI end
    if isStarted('qb-core') or isStarted('qbx_core') then return 'qb' end
    return 'none'
end

local function detectVehicleKeys()
    if Config.VehicleKeys ~= 'auto' then return Config.VehicleKeys end
    if isStarted('qbx_vehiclekeys') then return 'qbx_vehiclekeys' end
    if isStarted('qb-vehiclekeys') then return 'qb-vehiclekeys' end
    return 'none'
end

local function detectFuel()
    if Config.Fuel ~= 'auto' then return Config.Fuel end
    if isStarted('ryxlo_fuel') then return 'ryxlo_fuel' end
    if isStarted('ox_fuel') then return 'ox_fuel' end
    if isStarted('LegacyFuel') then return 'LegacyFuel' end
    return 'none'
end

Ryxlo.Framework = detectFramework()
Ryxlo.Inventory = detectInventory()
Ryxlo.TargetSystem = detectTarget()
Ryxlo.NotifySystem = detectNotify()
Ryxlo.ProgressSystem = detectProgress()
Ryxlo.TextUISystem = detectTextUI()
Ryxlo.VehicleKeysSystem = detectVehicleKeys()
Ryxlo.FuelSystem = detectFuel()

-- Cache core objects when applicable
if Ryxlo.Framework == 'qb' then
    Ryxlo.Core = exports['qb-core']:GetCoreObject()
elseif Ryxlo.Framework == 'esx' then
    Ryxlo.Core = exports['es_extended']:getSharedObject()
end

if not IsDuplicityVersion() then
    -- Client-side detection log
    Ryxlo.Debug(('Client detected | Framework: %s | Inventory: %s | Target: %s | Notify: %s'):format(
        Ryxlo.Framework, Ryxlo.Inventory, Ryxlo.TargetSystem, Ryxlo.NotifySystem
    ))
else
    Ryxlo.Print(('Initialized | Framework: %s | Inventory: %s | Target: %s'):format(
        Ryxlo.Framework, Ryxlo.Inventory, Ryxlo.TargetSystem
    ))
end

---Return detected systems summary
---@return table
function Ryxlo.GetInfo()
    return {
        framework = Ryxlo.Framework,
        inventory = Ryxlo.Inventory,
        target = Ryxlo.TargetSystem,
        notify = Ryxlo.NotifySystem,
        progress = Ryxlo.ProgressSystem,
        textUI = Ryxlo.TextUISystem,
        vehicleKeys = Ryxlo.VehicleKeysSystem,
        fuel = Ryxlo.FuelSystem,
        version = GetResourceMetadata(GetCurrentResourceName(), 'version', 0) or '1.0.0',
    }
end
