Ryxlo = Ryxlo or {}
Ryxlo.Gizmo = {}

local function rotationToDirection(rot)
    local z = math.rad(rot.z)
    local x = math.rad(rot.x)
    local num = math.abs(math.cos(x))
    return vector3(-math.sin(z) * num, math.cos(z) * num, math.sin(x))
end

local function raycastFromCamera(distance, flags, ignoreEntity)
    local camCoord = GetGameplayCamCoord()
    local camRot = GetGameplayCamRot(2)
    local dir = rotationToDirection(camRot)
    local dest = camCoord + (dir * (distance or 20.0))
    local handle = StartShapeTestRay(camCoord.x, camCoord.y, camCoord.z, dest.x, dest.y, dest.z, flags or 17, ignoreEntity or PlayerPedId(), 0)
    local _, hit, endCoords, _, entityHit = GetShapeTestResult(handle)
    return hit == 1, endCoords, entityHit
end

local function disableCombatControls()
    DisableControlAction(0, 24, true)
    DisableControlAction(0, 25, true)
    DisableControlAction(0, 44, true)
    DisableControlAction(0, 47, true)
    DisableControlAction(0, 140, true)
    DisableControlAction(0, 141, true)
    DisableControlAction(0, 142, true)
    DisableControlAction(0, 143, true)
    DisableControlAction(0, 257, true)
    DisableControlAction(0, 263, true)
    DisableControlAction(0, 264, true)
    DisablePlayerFiring(PlayerId(), true)
end

---Place a prop, vehicle, ped, or coordinate point using the 3D raycast + camera-relative gizmo
---@param opts table { model?: string|number, isVehicle?: boolean, isPed?: boolean, label?: string, useExternalGizmo?: boolean, markerColor?: table }
---@param onComplete? fun(result: table|nil)
function Ryxlo.Gizmo.Place(opts, onComplete)
    opts = opts or {}
    CreateThread(function()
        local ped = PlayerPedId()
        local forward = GetEntityForwardVector(ped)
        local spawnPos = GetEntityCoords(ped) + forward * 2.5
        local ent = 0
        local hash = nil

        if opts.model then
            hash = Ryxlo.RequestModel(opts.model)
            if hash then
                if opts.isVehicle then
                    ent = CreateVehicle(hash, spawnPos.x, spawnPos.y, spawnPos.z, GetEntityHeading(ped), false, false)
                    if DoesEntityExist(ent) then
                        SetEntityCollision(ent, false, false)
                        SetEntityAlpha(ent, 185, false)
                        SetEntityDrawOutline(ent, true)
                        FreezeEntityPosition(ent, true)
                        SetVehicleOnGroundProperly(ent)
                    end
                elseif opts.isPed then
                    ent = CreatePed(4, hash, spawnPos.x, spawnPos.y, spawnPos.z, GetEntityHeading(ped), false, false)
                    if DoesEntityExist(ent) then
                        SetEntityAsMissionEntity(ent, true, true)
                        SetEntityCollision(ent, false, false)
                        SetEntityAlpha(ent, 200, false)
                        SetBlockingOfNonTemporaryEvents(ent, true)
                        SetEntityInvincible(ent, true)
                        SetPedCanRagdoll(ent, false)
                        FreezeEntityPosition(ent, true)
                    end
                else
                    ent = CreateObjectNoOffset(hash, spawnPos.x, spawnPos.y, spawnPos.z, false, false, false)
                    if DoesEntityExist(ent) then
                        SetEntityCollision(ent, false, false)
                        SetEntityAlpha(ent, 200, false)
                        SetEntityDrawOutline(ent, true)
                        FreezeEntityPosition(ent, true)
                        PlaceObjectOnGroundProperly(ent)
                    end
                end
            end
        end

        local finalResult = nil
        if ent ~= 0 and DoesEntityExist(ent) and opts.useExternalGizmo == true and GetResourceState('object_gizmo') == 'started' then
            local res = exports['object_gizmo']:useGizmo(ent)
            if res and res.position then
                finalResult = {
                    position = { x = res.position.x, y = res.position.y, z = res.position.z },
                    rotation = { x = res.rotation.x, y = res.rotation.y, z = res.rotation.z },
                    heading = res.rotation.z,
                }
            end
        else
            local pos = ent ~= 0 and DoesEntityExist(ent) and GetEntityCoords(ent) or spawnPos
            local heading = GetEntityHeading(ped)
            local zOffset = 0.0
            local aimMode = true
            local lastMode = nil
            local color = opts.markerColor or { r = 198, g = 239, b = 78 }

            while true do
                Wait(0)
                disableCombatControls()

                local modeName = aimMode and 'Aim Surface' or 'Free Move'
                if lastMode ~= modeName then
                    lastMode = modeName
                    Ryxlo.ShowTextUI(
                        ('%s (%s)  |  [LMB / ENTER] Confirm  |  [RMB / BACKSPACE] Cancel  |  [Scroll / Q-E] Rotate  |  [F] Mode  |  [G] Snap'):format(
                            opts.label or '3D Placement',
                            modeName
                        ),
                        { position = 'top-center' }
                    )
                end

                if IsControlJustPressed(0, 23) then -- F
                    aimMode = not aimMode
                end

                local rotSpeed = IsControlPressed(0, 21) and 1.2 or 4.5
                if IsControlJustPressed(0, 241) then heading = (heading + rotSpeed) % 360.0 end
                if IsControlJustPressed(0, 242) then heading = (heading - rotSpeed) % 360.0 end
                if IsDisabledControlPressed(0, 44) then heading = (heading + (rotSpeed * 0.45)) % 360.0 end
                if IsControlPressed(0, 38) then heading = (heading - (rotSpeed * 0.45)) % 360.0 end

                local zStep = IsControlPressed(0, 21) and 0.008 or 0.025
                if IsControlPressed(0, 10) then zOffset = zOffset + zStep end
                if IsControlPressed(0, 11) then zOffset = zOffset - zStep end

                if aimMode then
                    local hit, hitCoords = raycastFromCamera(22.0, 17, ent ~= 0 and ent or ped)
                    if hit then
                        pos = vector3(hitCoords.x, hitCoords.y, hitCoords.z + zOffset)
                    else
                        local camPos = GetGameplayCamCoord()
                        local camDir = rotationToDirection(GetGameplayCamRot(2))
                        pos = camPos + camDir * 4.5 + vector3(0.0, 0.0, zOffset)
                    end
                else
                    local camZ = math.rad(GetGameplayCamRot(2).z)
                    local camFwd = vector3(-math.sin(camZ), math.cos(camZ), 0.0)
                    local camRight = vector3(math.cos(camZ), math.sin(camZ), 0.0)
                    local moveStep = IsControlPressed(0, 21) and 0.015 or 0.05
                    if IsControlPressed(0, 172) then pos = pos + camFwd * moveStep end
                    if IsControlPressed(0, 173) then pos = pos - camFwd * moveStep end
                    if IsControlPressed(0, 175) then pos = pos + camRight * moveStep end
                    if IsControlPressed(0, 174) then pos = pos - camRight * moveStep end
                end

                if ent ~= 0 and DoesEntityExist(ent) then
                    if opts.isPed then
                        SetEntityCoords(ent, pos.x, pos.y, pos.z, false, false, false, false)
                    else
                        SetEntityCoordsNoOffset(ent, pos.x, pos.y, pos.z, false, false, false)
                    end
                    SetEntityHeading(ent, heading)
                    if IsDisabledControlJustPressed(0, 47) then
                        zOffset = 0.0
                        if opts.isVehicle then
                            SetVehicleOnGroundProperly(ent)
                            pos = GetEntityCoords(ent)
                        elseif opts.isPed then
                            local found, groundZ = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 2.0, false)
                            if found then
                                pos = vector3(pos.x, pos.y, groundZ)
                                SetEntityCoords(ent, pos.x, pos.y, pos.z, false, false, false, false)
                            end
                        else
                            PlaceObjectOnGroundProperly(ent)
                            pos = GetEntityCoords(ent)
                        end
                    end
                elseif IsDisabledControlJustPressed(0, 47) then
                    zOffset = 0.0
                    local found, groundZ = GetGroundZFor_3dCoord(pos.x, pos.y, pos.z + 2.0, false)
                    if found then
                        pos = vector3(pos.x, pos.y, groundZ)
                    end
                end

                -- Ground ring + directional heading indicator
                DrawMarker(25, pos.x, pos.y, pos.z + 0.04, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 1.1, 1.1, 1.1, color.r, color.g, color.b, 190, false, false, 2, false, nil, nil, false)
                local hRad = math.rad(heading)
                local fwdX, fwdY = -math.sin(hRad), math.cos(hRad)
                DrawLine(pos.x, pos.y, pos.z + 0.12, pos.x + fwdX * 1.15, pos.y + fwdY * 1.15, pos.z + 0.12, color.r, color.g, color.b, 255)
                DrawMarker(2, pos.x + fwdX * 0.9, pos.y + fwdY * 0.9, pos.z + 0.35, 0.0, 0.0, 0.0, 90.0, 0.0, heading, 0.25, 0.25, 0.25, color.r, color.g, color.b, 220, false, false, 2, false, nil, nil, false)

                if IsControlJustPressed(0, 191) or IsDisabledControlJustPressed(0, 24) then
                    local finalPos = (ent ~= 0 and DoesEntityExist(ent) and not opts.isPed) and GetEntityCoords(ent) or pos
                    local rot = ent ~= 0 and DoesEntityExist(ent) and GetEntityRotation(ent, 2) or vector3(0.0, 0.0, heading)
                    finalResult = {
                        position = { x = finalPos.x, y = finalPos.y, z = finalPos.z },
                        rotation = { x = rot.x, y = rot.y, z = rot.z },
                        heading = heading,
                    }
                    break
                elseif IsControlJustPressed(0, 177) or IsControlJustPressed(0, 202) or IsDisabledControlJustPressed(0, 25) then
                    break
                end
            end

            Ryxlo.HideTextUI()
        end

        if ent ~= 0 and DoesEntityExist(ent) then
            if not opts.isPed then
                SetEntityDrawOutline(ent, false)
            end
            if opts.isVehicle then
                DeleteVehicle(ent)
            elseif opts.isPed then
                DeletePed(ent)
            else
                DeleteEntity(ent)
            end
        end
        if hash then SetModelAsNoLongerNeeded(hash) end

        local trailUntil = GetGameTimer() + 250
        while GetGameTimer() < trailUntil do
            Wait(0)
            disableCombatControls()
        end

        if onComplete then onComplete(finalResult) end
    end)
end

---Awaitable version of Ryxlo.Gizmo.Place
---@param opts table
---@return table|nil
function Ryxlo.Gizmo.PlaceAwait(opts)
    local p = promise.new()
    Ryxlo.Gizmo.Place(opts, function(res)
        p:resolve(res)
    end)
    return Citizen.Await(p)
end
