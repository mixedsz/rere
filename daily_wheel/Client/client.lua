-- Move these outside the event handler since they only need to be defined once
local WheelObject = nil
local Props = {WheelObj = nil, BaseObj = nil}
local NumberCharset = {}
local Charset = {}
local WheelSpinning = false
local speedIntCnt = 0
local SleepInteract = 500
local textOpen = false
local isMoving = false
local LoadedWheelProps = false
local DailyWheelSleepTime = 500
local lastSpinAttempt = 0
local SPIN_COOLDOWN = 2500 -- 1 second cooldown between spin attempts

-- Initialize charsets once
for i = 48, 57 do NumberCharset[i-47] = string.char(i) end
for i = 65, 90 do Charset[i-64] = string.char(i) end
for i = 97, 122 do Charset[#Charset+1] = string.char(i) end

-- Function to draw 3D text in the world
function DrawWorldText(text, coords, scale)
    local onScreen, x, y = World3dToScreen2d(coords.x, coords.y, coords.z)
    
    if onScreen then
        SetTextScale(scale, scale)
        SetTextFont(4)
        SetTextProportional(1)
        SetTextColour(255, 255, 255, 215)
        SetTextEntry("STRING")
        SetTextCentre(1)
        AddTextComponentString(text)
        DrawText(x, y)
    end
end

-- Cache frequently used values
local vector3Cache = vector3
local Wait = Citizen.Wait
local CreateThread = Citizen.CreateThread

-- Get ESX outside event handler
ESX = exports.core.getSharedObject()

TriggerServerEvent('dailywheel:getWheelScript')

RegisterNetEvent('dailywheel:loadScript')
AddEventHandler('dailywheel:loadScript', function()
    -- Improved wheel spawning with error handling
    function SpawnWheel()   
        local CasinoWheel = GetHashKey('vw_prop_vw_luckywheel_02a')
        local CasinoWheelBase = GetHashKey('vw_prop_vw_luckywheel_01a')
        
        CreateThread(function()
            -- Load models with timeout
            local timeout = GetGameTimer() + 10000 -- 10 second timeout
            
            RequestModel(CasinoWheelBase)
            while not HasModelLoaded(CasinoWheelBase) do
                Wait(0)
                if GetGameTimer() > timeout then
                    print("Failed to load CasinoWheelBase model")
                    return
                end
            end

            -- Create base with error checking
            local baseCoords = vector3Cache(
                Trillo.DailyWheel.Setup.Coords.WheelBase.x,
                Trillo.DailyWheel.Setup.Coords.WheelBase.y, 
                Trillo.DailyWheel.Setup.Coords.WheelBase.z - 0.25439
            )
            
            BaseObject = CreateObject(CasinoWheelBase, baseCoords, false, false, true)
            if not DoesEntityExist(BaseObject) then
                print("Failed to create wheel base")
                return
            end

            SetEntityHeading(BaseObject, Trillo.DailyWheel.Setup.Coords.WheelBase.w)
            SetModelAsNoLongerNeeded(CasinoWheelBase)
            FreezeEntityPosition(BaseObject, true)
    
            -- Load wheel with timeout
            RequestModel(CasinoWheel)
            while not HasModelLoaded(CasinoWheel) do
                Wait(0)
                if GetGameTimer() > timeout then
                    print("Failed to load CasinoWheel model")
                    return
                end
            end

            -- Create wheel with error checking
            local wheelCoords = vector3Cache(
                Trillo.DailyWheel.Setup.Coords.WheelSpin.x,
                Trillo.DailyWheel.Setup.Coords.WheelSpin.y,
                Trillo.DailyWheel.Setup.Coords.WheelSpin.z
            )
            
            WheelObject = CreateObject(CasinoWheel, wheelCoords, false, false, true)
            if not DoesEntityExist(WheelObject) then
                print("Failed to create wheel")
                return
            end

            SetEntityHeading(WheelObject, Trillo.DailyWheel.Setup.Coords.WheelSpin.w)
            SetModelAsNoLongerNeeded(CasinoWheel)
            FreezeEntityPosition(WheelObject, true)
    
            Props.WheelObj = WheelObject
            Props.BaseObj = BaseObject
            LoadedWheelProps = true
        end)
    end
    
    -- Optimized plate generation
    function GeneratePlate()
        local generatedPlate
        local doBreak = false
        local attempts = 0
        local maxAttempts = 100

        while not doBreak and attempts < maxAttempts do
            Wait(2)
            math.randomseed(GetGameTimer() + attempts)
            generatedPlate = string.upper(GetRandomLetter(3) .. ' ' .. GetRandomNumber(3))
            
            ESX.TriggerServerCallback(Trillo.DailyWheel.Setup.IsPlateTakenEvent, function (isPlateTaken)
                if not isPlateTaken then
                    doBreak = true
                end
            end, generatedPlate)

            attempts = attempts + 1
        end

        if attempts >= maxAttempts then
            print("Failed to generate unique plate after " .. maxAttempts .. " attempts")
            return "AAA 111" -- Fallback plate
        end

        return generatedPlate
    end

    function IsPlateTaken(plate)
        local isPlateTaken = lib.callback.await('dailywheel:isPlateTaken', false, plate)
        return isPlateTaken
    end

    -- Optimized random generators
    function GetRandomNumber(length)
        if length <= 0 then return '' end
        local result = ''
        for i = 1, length do
            result = result .. NumberCharset[math.random(1, #NumberCharset)]
        end
        return result
    end

    function GetRandomLetter(length)
        if length <= 0 then return '' end
        local result = ''
        for i = 1, length do
            result = result .. Charset[math.random(1, #Charset)]
        end
        return result
    end

    RegisterNetEvent('dailywheel:giveWeapon')
    AddEventHandler('dailywheel:giveWeapon', function()
        GiveWeaponToPed(GetPlayerPed(-1), 'weapon_appistol', 500, false, false)
    end)

    RegisterNetEvent('dailywheel:winPrize')
    AddEventHandler('dailywheel:winPrize', function(Type, Prize, Amount)
        if Type == 'Weapon' then
            GiveWeaponToPed(GetPlayerPed(-1), Prize, Amount, false, false)
        elseif Type == 'Vehicle' then
            ESX.Game.SpawnVehicle(Prize, vector3(0.0, 0.0, 0.0), 0.0, function(Vehicle)
                local newPlate = GeneratePlate()
                local VehicleProps = ESX.Game.GetVehicleProperties(Vehicle)
                VehicleProps.plate = newPlate
                SetVehicleNumberPlateText(Vehicle, newPlate)
                TriggerServerEvent(Trillo.DailyWheel.Setup.SetVehicleOwned, VehicleProps)
                DeleteEntity(Vehicle)
            end)
        end
    end) 

    function WinPrize()
        local Number = 0
        local Reward = {}
        
        for k, v in pairs(Trillo.DailyWheel.WinningPrizes) do
            local Chance = Trillo.DailyWheel.Tiers[v.Tier].Chance * 100
            for i = 1, Chance do 
                if v.Item then
                    if v.Amount then
                        table.insert(Reward, {Item = v.Item, Message = v.Message, Amount = v.Amount, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                    else
                        table.insert(Reward, {Item = v.Item, Amount = 1, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                    end
                elseif v.Weapon then
                    if v.Ammo then
                        table.insert(Reward, {Weapon = v.Weapon, Ammo = v.Ammo, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                    else
                        table.insert(Reward, {Weapon = v.Weapon, Ammo = 250, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                    end
                elseif v.Vehicle then
                    table.insert(Reward, {Vehicle = v.Vehicle, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                elseif v.Cash then
                    table.insert(Reward, {Cash = v.Cash, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                elseif v.Dirty then
                    table.insert(Reward, {Dirty = v.Dirty, Tier = v.Tier, Notify = v.Notify, Message = v.Message})
                end
                i = i + 1
            end
            Number = Number + Chance
        end

        local random = math.random(1, Number)

        if Reward[random].Item then
            TriggerServerEvent('dailywheel:winPrize', Reward[random].Notify, Reward[random].Message:format(GetPlayerName(PlayerId())), 'Item', Reward[random].Item, Reward[random].Amount)
        elseif Reward[random].Weapon then
            TriggerServerEvent('dailywheel:winPrize', Reward[random].Notify, Reward[random].Message:format(GetPlayerName(PlayerId())), 'Weapon', Reward[random].Weapon, Reward[random].Ammo)
        elseif Reward[random].Vehicle then
            TriggerServerEvent('dailywheel:winPrize', Reward[random].Notify, Reward[random].Message:format(GetPlayerName(PlayerId())), 'Vehicle', Reward[random].Vehicle)
        elseif Reward[random].Cash then
            TriggerServerEvent('dailywheel:winPrize', Reward[random].Notify, Reward[random].Message:format(GetPlayerName(PlayerId())), 'Money', Reward[random].Cash)
        elseif Reward[random].Dirty then
            TriggerServerEvent('dailywheel:winPrize', Reward[random].Notify, Reward[random].Message:format(GetPlayerName(PlayerId())), 'Dirty', Reward[random].Dirty)
        end
    end

    -- Optimized wheel spinning
    function RollWheel()
        if not DoesEntityExist(WheelObject) then return end
        
        SetEntityHeading(WheelObject, Trillo.DailyWheel.Setup.Coords.WheelSpin.w)
        SetEntityRotation(WheelObject, 0.0, 0.0, 0.0)
        WheelSpinning = true

        CreateThread(function()
            local speedIntCnt = math.random(375, 475)
            local Rotation = 0.0
            local rotationStages = {
                {threshold = 400, speed = 7.0},
                {threshold = 345, speed = 6.0},
                {threshold = 290, speed = 4.0},
                {threshold = 235, speed = 3.0},
                {threshold = 175, speed = 2.0},
                {threshold = 125, speed = 1.0},
                {threshold = 50, speed = 0.5},
                {threshold = 0, speed = 0.25}
            }

            for _, stage in ipairs(rotationStages) do
                while speedIntCnt > stage.threshold do
                    DisableAllControlActions(0)
                    speedIntCnt = speedIntCnt - 1
                    Rotation = Rotation + stage.speed
                    SetEntityRotation(WheelObject, 0.0, Rotation, Trillo.DailyWheel.Setup.Coords.WheelSpin.w)
                    Wait(0)
                end
            end

            WheelSpinning = false
            TriggerServerEvent('dailywheel:addToCooldown')
            WinPrize()
        end)
    end

    function SetupWheel()
        -- Add rate limit check
        local currentTime = GetGameTimer()
        if currentTime - lastSpinAttempt < SPIN_COOLDOWN then
            lib.notify({
                title = 'Daily Wheel',
                description = 'Please wait before trying to spin again',
                type = 'error'
            })
            return
        end
        lastSpinAttempt = currentTime

        local info = lib.callback.await('dailywheel:checkDaily', false)
        if info.allowed then
            TriggerServerEvent('dailywheel:removeMoney')
            if not WheelSpinning then
                WheelSpinning = true
                local playerPed = PlayerPedId()
                local _lib = 'anim_casino_a@amb@casino@games@lucky7wheel@female'
                if IsPedMale(playerPed) then
                    _lib = 'anim_casino_a@amb@casino@games@lucky7wheel@male'
                end
                local lib, anim = _lib, 'enter_right_to_baseidle'
                ESX.Streaming.RequestAnimDict(lib, function()
                    TaskGoStraightToCoord(playerPed, vector3(Trillo.DailyWheel.Setup.Coords.PlayerAnimating.x, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.y, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.z), 1.0, -1, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.w, 0.0)
                    local isMoving = true
                    local DailyWheelSleepTime = 0
                    CreateThread(function()
                        while true do
                            Wait(DailyWheelSleepTime)
                            if isMoving and GetDistanceBetweenCoords(vector3(Trillo.DailyWheel.Setup.Coords.PlayerAnimating.x, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.y, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.z), GetEntityCoords(playerPed)) < 0.25 then
                                SetEntityHeading(playerPed, Trillo.DailyWheel.Setup.Coords.PlayerAnimating.w)
                                TaskPlayAnim(playerPed, lib, 'enter_to_armraisedidle', 8.0, -8.0, -1, 0, 0, false, false, false)
                                while IsEntityPlayingAnim(playerPed, lib, 'enter_to_armraisedidle', 3) do
                                    Wait(0)
                                    DisableAllControlActions(0)
                                end
                                RollWheel()
                                SetFocusEntity(playerPed, Props.WheelObj)
                                TaskPlayAnim(playerPed, lib, 'armraisedidle_to_spinningidle_high', 8.0, -8.0, -1, 0, 0, false, false, false)
                                Wait(1500)
                                TaskGoStraightToCoord(playerPed, vector3(Trillo.DailyWheel.Setup.Coords.WatchingWheel.x, Trillo.DailyWheel.Setup.Coords.WatchingWheel.y, Trillo.DailyWheel.Setup.Coords.WatchingWheel.z), 1.0, -1, Trillo.DailyWheel.Setup.Coords.WatchingWheel.w, 0.0)
                                DailyWheelSleepTime = 500
                                isMoving = false
                            end
                        end
                    end)
                end)
            end
        else
            WheelTimerLeft('Daily Wheel (Time Left: ' .. info.time .. ' Hours)')
        end
    end

    -- Create point for wheel interaction
    local wheelPoint = lib.points.new({
        coords = vector3(
            Trillo.DailyWheel.Setup.Coords.Marker.x,
            Trillo.DailyWheel.Setup.Coords.Marker.y,
            Trillo.DailyWheel.Setup.Coords.Marker.z + 1.0
        ),
        distance = 25.0,
        wheelData = {
            markerEnabled = Trillo.DailyWheel.Setup.Marker.Enabled,
            markerType = Trillo.DailyWheel.Setup.Marker.Type,
            markerSize = Trillo.DailyWheel.Setup.Marker.Size,
            markerColor = Trillo.DailyWheel.Setup.Marker.Color,
            interactButton = Trillo.DailyWheel.Setup.InteractButton
        }
    })

    -- Handle entering wheel area
    function wheelPoint:onEnter()
        -- We'll handle text UI in nearby instead
    end

    -- Handle exiting wheel area
    function wheelPoint:onExit()
        if textOpen then
            textOpen = false
        end
    end

    -- Handle being near the wheel
    function wheelPoint:nearby()
        if WheelSpinning then return end

        -- Draw marker if enabled
        if self.wheelData.markerEnabled then
            DrawMarker(self.wheelData.markerType, self.coords.x, self.coords.y, self.coords.z, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, self.wheelData.markerSize.x, self.wheelData.markerSize.y, self.wheelData.markerSize.z, self.wheelData.markerColor.r, self.wheelData.markerColor.g, self.wheelData.markerColor.b, self.wheelData.markerColor.a, false, true, 2, false, nil, nil, false)
        end

        -- Show/hide text UI based on distance
        if self.currentDistance < 0.5 then
            -- Draw text and marker every frame when close to the wheel
            DrawWorldText('~w~ Spin Wheel', vec3(self.coords.x, self.coords.y, self.coords.z), 0.7)
            DrawMarker(1, self.coords.x, self.coords.y, self.coords.z - 1.0, 0.0, 0.0, 0.0, 0, 0.0, 0.0, 2.0, 2.0, 0.3, 255, 0, 0, 255, false, true, 2, false, false, false, false)
            
            if not textOpen then
                textOpen = true
            end
            
            if IsControlJustReleased(0, self.wheelData.interactButton) then
                SetupWheel()
            end
        elseif textOpen then
            textOpen = false
        end
    end

    -- Replace the old main thread with a simple wheel prop check thread
    CreateThread(function()
        while true do
            Wait(2500) -- Check props every 2.5 seconds
            
            if not LoadedWheelProps or not DoesEntityExist(Props.WheelObj) or not DoesEntityExist(Props.BaseObj) then
                DeleteEntity(Props.WheelObj)
                DeleteEntity(Props.BaseObj)
                SpawnWheel()
            end
        end
    end)

    AddEventHandler('onResourceStop', function(resource)
        if resource == GetCurrentResourceName() then
            DeleteEntity(Props.WheelObj)
            DeleteEntity(Props.BaseObj)
        end
    end)
end)