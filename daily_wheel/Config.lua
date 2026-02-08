Trillo = {}
Trillo.DailyWheel = { -- [Confused? Discord - Trillo#0001]
    Setup = {
        ESXCoreEvent = 'esx:getSharedObject',
        IsPlateTakenEvent = 'dailywheel:isPlateTaken',
        SetVehicleOwned = 'dailywheel:setVehicleOwned',
        ClearDailyWheelCommand = 'cleardw',
        DailyWheelSQL = 'dailywheel',
        WheelCost = 100000,
        InteractButton = 38,
        Marker = {
            Enabled = false,
            Type = 1,
            Size = {x = 0.5, y = 0.5, z = 0.5},
            Color = {r = 255, g = 0, b = 0, a = 0.8}
        },
        Coords = {
            WheelBase = vector4(-45.77644, -1847.388, 25.4, 226.32),
            WheelSpin = vector4(-45.77644, -1847.388, 25.4, 226.32),
            Marker = vector4(-46.41, -1846.85, 25.15, 235.54),
            PlayerAnimating = vector4(-47.23, -1847.42, 26.17, 213.77),
            WatchingWheel = vector4(-47.45, -1845.88, 26.21, 229.81),
            HeadingCheckers = {Left = 262.41, Right = 176.39}
        },
        Notifys = {
            SpentMoney = 'You spent $100,000 to Spin the Daily Wheel!',
            PressToSpin = 'Press [E] To Spin the Daily Wheel for $100,000'
        }
    },
    Admins = {
        ['Trillo'] = {Steamhex = '76561199076908703', NoWheelTimer = true, ClearDailyWheel = true}
    },
    Tiers = {
        [1] = {Name = 'Common', Chance = 50},
        [2] = {Name = 'Rare', Chance = 25},
        [3] = {Name = 'Epic', Chance = 10},
        [4] = {Name = 'Unique', Chance = 5},
        [5] = {Name = 'Legendary', Chance = 1},
        [6] = {Name = 'Mythical', Chance = 0.1},
    },
    WinningPrizes = {
        {Cash = 1500000, Tier = 1, Notify = 'You won $1,500,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $1,500,000 Cash'},
        {Cash = 2500000, Tier = 1, Notify = 'You won $2,500,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $2,500,000 Cash'},
        {Cash = 3500000, Tier = 2, Notify = 'You won $3,500,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $3,500,000 Cash'},
        {Cash = 5000000, Tier = 3, Notify = 'You won $5,000,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $5,000,000 Cash'},
        {Cash = 7500000, Tier = 3, Notify = 'You won $7,500,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $7,500,000 Cash'},
        {Cash = 10000000, Tier = 4, Notify = 'You won $10,000,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $10,000,000 Cash'},
        {Cash = 20000000, Tier = 5, Notify = 'You won $20,000,000 Cash', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $20,000,000 Cash'},
        {Dirty = 1500000, Tier = 1, Notify = 'You won $1,500,000 Dirty', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $1,500,000 Dirty'},
        {Dirty = 2500000, Tier = 1, Notify = 'You won $2,500,000 Dirty', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $2,500,000 Dirty'},
        {Dirty = 3500000, Tier = 2, Notify = 'You won $3,500,000 Dirty', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $3,500,000 Dirty'},
        {Dirty = 5000000, Tier = 3, Notify = 'You won $5,000,000 Dirty', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $5,000,000 Dirty'},
        {Dirty = 7000000, Tier = 4, Notify = 'You won $7,000,000 Dirty', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won $7,000,000 Dirty'},
        {Item = 'armour', Amount = 200, Tier = 1, Notify = 'You won x200 Armor', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x200 Armor'},
        {Item = 'clip', Amount = 200, Tier = 1, Notify = 'You won x200 Clip', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x200 Clip'},
        {Item = 'exotic_key', Amount = 3, Tier = 4, Notify = 'You won x3 Exotic Keys', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x3 Exoitc Keys'},
        {Item = 'legend_key', Amount = 3, Tier = 3, Notify = 'You won x3 Legendary Keys', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x3 Legendary Keys'},
        {Item = 'rare_key', Amount = 3, Tier = 2, Notify = 'You won x3 Rare Keys', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x3 Rare Keys'},
        {Item = 'common_key', Amount = 3, Tier = 1, Notify = 'You won x3 Common Keys', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x3 Common Keys'},
        {Item = 'clothingslot', Amount = 1, Tier = 5, Notify = 'You won x1 Clothing Slot', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x1 Clothing Slot'},
        {Item = '30_percent_off', Amount = 1, Tier = 5, Notify = 'You won x1 30% off Store Discount', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x1 30% off Store Discount'},
        {Item = '40_percent_off', Amount = 1, Tier = 5, Notify = 'You won x1 40% off Store Discount', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x1 40% off Store Discount'},
        {Item = 'donor_car', Amount = 1, Tier = 5, Notify = 'You won x1 Donor Car', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x1 Donor Car'},
        {Item = 'pedaccess', Amount = 1, Tier = 6, Notify = 'You won Ped Access', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won x1 Ped Access'},
        {Weapon = 'weapon_specialcarbine', Ammo = 250, Tier = 1, Notify = 'You won a Special Carbine', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won a Special Carbine'},
        {Weapon = 'weapon_assaultrifle', Ammo = 250, Tier = 1, Notify = 'You won a Assault Rifle', Message = '🕑 Daily Wheel🕑:<br>^2%s^7 won a Assault Rifle'}
    }
}

if IsDuplicityVersion() then
    function SpinnedTheWheelNotify(Player, Message)
        TriggerClientEvent('Zen.Functions.Notify', Player, Message)
    end

    function WonFromWheelNotify(Player, Message)
        TriggerClientEvent('Zen.Functions.Notify', Player, Message)
    end

    function DailyWheelChatMessage(Message) 
        TriggerClientEvent('chat:addMessage', -1, {
            template = '<div style="padding: 0.5vw; margin: 0.5vw; background-color: rgba(0, 0, 0, 0.6); border-radius: 15px; border-left: 2px solid rgba(255, 0, 0, 1.0); border-right: 2px solid rgba(255, 0, 0, 1.0);">'..Message..'</div>'
        })
    end   
else
    function ShowHelpNotification(Message)
        TriggerEvent('esx:showHelpNotification', Message)
    end
    function WheelTimerLeft(Message)
        TriggerEvent('Zen.Functions.Notify', Message)
    end
end