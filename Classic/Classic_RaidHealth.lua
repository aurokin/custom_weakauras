-- Trigger [Every Frame]
function()
    local now = GetTime();
    -- Once Per Throttle (Default 1 Second)
    if (aura_env.lastRun == nil or aura_env.lastRun + (aura_env.config.throttle / 1000) < now) then
        local casterTable = aura_env.createPercentTable(true)
        local meleeTable = aura_env.createPercentTable(false)
        
        aura_env.text = aura_env.createDisplayText(casterTable, meleeTable)
        aura_env.lastRun = now;
    end
    -- Loop Through Each Member Of Raid
    -- If They Qualify (Class, PowerType, Not On NameBlackList)
    -- Add To Table, With UnitID + Mana Percent
    -- Create Sort Mana Percent By Highest To Lowest (Key: Sort #, Value: Unit ID)
    -- Loop Through Mana Percent Table Print Name + Class Color : Mana Percent
    -- Always True, Load Only In Instances?
    return true;
end

-- Actions Init

-- Don't Edit Below
aura_env.lastRun = nil;
aura_env.text = "";

aura_env.isCaster = function(unit)
    local _, powerType = UnitPowerType(unit);
    local isMana = "MANA" == powerType;
    
    return isMana;
end

aura_env.getUnitHealthPercent = function(unit)
    return (UnitHealth(unit) / UnitHealthMax(unit)) * 100;
end

aura_env.getAverageHealthPercent = function(percentTable)
    local amountOfPlayers = 0;
    local totalPercent = 0;
    for _, percent in pairs(percentTable) do
        amountOfPlayers = amountOfPlayers + 1;
        totalPercent = totalPercent + percent;
    end
    
    if (amountOfPlayers == 0) then
        return nil; 
    end
    
    return totalPercent / amountOfPlayers;
end

aura_env.createPercentTable = function(isCaster)
    local percentTable = {};
    for unit in WA_IterateGroupMembers() do
        if (aura_env.isCaster(unit) == isCaster) then
            percentTable[unit] = aura_env.getUnitHealthPercent(unit);
        end
    end
    
    return percentTable;
end

aura_env.getHealthColor = function(healthPercent)
    local color = nil;
    if (healthPercent >= aura_env.config.highHealthThreshold) then
        color = aura_env.config.highHealthColor;
    elseif (healthPercent < aura_env.config.highHealthThreshold and healthPercent >= aura_env.config.mediumHealthThreshold) then
        color = aura_env.config.mediumHealthColor;
    else
        color = aura_env.config.lowHealthColor;
    end
    
    return CreateColor(color[1], color[2], color[3], color[4]);
end

aura_env.createAveragePercentString = function(percentTable)
    local averagePercent = aura_env.getAverageHealthPercent(percentTable);
    
    if (averagePercent ~= nil) then
        local averagePercentStr = string.format("%.1f%%", averagePercent);
        if (aura_env.config.color) then
            local color = aura_env.getHealthColor(averagePercent);
            averagePercentStr = color:WrapTextInColorCode(averagePercentStr);
        end
        
        return averagePercentStr;
    end
end

aura_env.createDisplayText = function(casterTable, meleeTable)
    local str = "";
    -- Average Total Too
    local averageCasterPercent = aura_env.createAveragePercentString(casterTable);
    local averageMeleePercent = aura_env.createAveragePercentString(meleeTable);
    
    if (averageMeleePercent ~= nil and averageCasterPercent ~= nil and aura_env.config.averageTotal) then
        local totalTable = aura_env.mergeTables(casterTable, meleeTable);
        local averageTotalPercent = aura_env.createAveragePercentString(totalTable);
        
        str = string.format("Average Health: %s\n", averageTotalPercent)
    end
    
    if (averageMeleePercent ~= nil and aura_env.config.averageMelee) then
        str = str .. string.format("Average Melee Health: %s\n", averageMeleePercent);
    end
    
    if (averageCasterPercent ~= nil and aura_env.config.averageCaster) then
        str = str .. string.format("Average Caster Health: %s", averageCasterPercent);
    end
    
    return str;
end

aura_env.mergeTables = function(a, b)
    local tbl = {};
    for k, v in pairs (a) do
        tbl[k] = v;
    end
    
    for k, v in pairs (b) do
        tbl[k] = v;
    end
    
    return tbl;
end