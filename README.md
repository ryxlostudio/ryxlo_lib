# ryxlo_lib

Unified Multi-Framework Library & Bridge for **Ryxlo** FiveM scripts.
Supports **Qbox (`qbx_core`)**, **QBCore (`qb-core`)**, **ESX (`es_extended`)**, and **Standalone**, with automatic detection for `ox_lib`, `ox_inventory`, `qb-inventory`, `qs-inventory`, `ox_target`, `qb-target`, `qbx_vehiclekeys`, `qb-vehiclekeys`, `ryxlo_fuel`, `ox_fuel`, and `LegacyFuel`.

---

## Installation

1. Download the latest release (`ryxlo_lib.zip`) from [Releases](https://github.com/ryxlostudio/ryxlo_lib/releases/latest) and place the `ryxlo_lib` folder inside your server's `resources` directory.
2. Ensure `ryxlo_lib` **before** any Ryxlo Studio resources in your `server.cfg`:

```cfg
ensure oxmysql
ensure ryxlo_lib

ensure ryxlo_doorlock
ensure ryxlo_fuel
```

3. In any custom resource's `fxmanifest.lua`, add:

```lua
lua54 'yes'

shared_scripts {
    '@ryxlo_lib/init.lua',
    'config.lua',
}

dependencies {
    'ryxlo_lib',
}
```

---

## Quick Usage Examples

### Client
```lua
-- Notifications & UI
Ryxlo.Notify('Door unlocked!', 'success', 3000, 'Security')
Ryxlo.ShowTextUI('[E] Open Locker')
Ryxlo.HideTextUI()

local done = Ryxlo.ProgressBar({
    label = 'Lockpicking...',
    duration = 4000,
    canCancel = true,
})

-- Player & Job
if Ryxlo.HasJob('police', 1) then
    print('Officer:', Ryxlo.GetIdentifier())
end

-- Target (works with ox_target & qb-target)
Ryxlo.Target.AddBoxZone('my_stash', vec3(100.0, 200.0, 30.0), vec3(1.5, 1.5, 2.0), 0.0, {
    {
        name = 'open_stash',
        label = 'Open Stash',
        icon = 'fa-solid fa-box',
        groups = 'police',
        onSelect = function()
            Ryxlo.Notify('Opening stash...', 'info')
        end,
    }
})

-- Vehicle Spawn (auto keys + fuel)
local veh = Ryxlo.SpawnVehicle('sultan', vec4(100.0, 200.0, 30.0, 90.0), true, true)

-- Callbacks
local hasMoney = Ryxlo.TriggerCallback('myscript:checkBalance', 500)
```

### Server
```lua
-- Player & Money
local name = Ryxlo.GetPlayerName(source)
if Ryxlo.RemoveMoney(source, 'cash', 500, 'shop-purchase') then
    Ryxlo.AddItem(source, 'lockpick', 1)
    Ryxlo.Notify(source, 'Purchased 1x Lockpick!', 'success')
end

-- Job & Admin Checks
if Ryxlo.IsAdmin(source) or Ryxlo.HasJob(source, { 'police', 'ambulance' }) then
    -- authorized
end

-- Usable Item
Ryxlo.RegisterUsableItem('lockpick', function(src, item)
    Ryxlo.Notify(src, 'Used lockpick!', 'info')
end)

-- Callbacks
Ryxlo.CreateCallback('myscript:checkBalance', function(src, amount)
    return Ryxlo.GetMoney(src, 'cash') >= amount
end)
```
