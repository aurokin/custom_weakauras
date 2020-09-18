-- Custom Text
function()
    if (aura_env.text ~= nil) then
        return aura_env.text; 
    end
    return ""; 
end

-- Trigger
function()
    local now = GetTime();
    -- Once Per Throttle (Default 1 Second)
    if (aura_env.lastRun == nil or aura_env.lastRun + (aura_env.config.throttle / 1000) < now) then
        local percentTable = aura_env.createPercentTable()
        local sortedTable = aura_env.createSortedTable(percentTable)
        
        aura_env.text = aura_env.createDisplayText(sortedTable, percentTable)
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

-- Aura Init
-- Name Blacklist
local blacklist = {
    ["Coinflip"] = true,
}

-- Don't Edit Below
aura_env.lastRun = nil;
aura_env.text = "";

aura_env.unitQualifies = function(unit)
    local _, powerType = UnitPowerType(unit);
    local isMana = "MANA" == powerType;
    
    local _, unitClass = UnitClass(unit);
    local isHealerClass = unitClass == "PALADIN" or unitClass == "DRUID" or unitClass == "PRIEST" or unitClass == "SHAMAN";
    
    local isNotBlacklisted = blacklist[UnitName(unit)] ~= true;
    
    return isMana and isHealerClass and isNotBlacklisted;
end

aura_env.getUnitManaPercent = function(unit)
    return (UnitPower(unit) / UnitPowerMax(unit)) * 100;
end

aura_env.getAverageManaPercent = function(percentTable)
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

aura_env.createPercentTable = function()
    local percentTable = {};
    for unit in WA_IterateGroupMembers() do
        if (aura_env.unitQualifies(unit)) then
            percentTable[unit] = aura_env.getUnitManaPercent(unit);
        end
    end
    
    return percentTable;
end

aura_env.createSortedTable = function(percentTable)
    local sortTable = {};
    
    -- Ascending Order Sort
    local sortFunction = function(durationA, durationB)
        return durationA < durationB;
    end
    
    -- Iterate Though Table, Build New Table
    for unit in pairs(percentTable) do
        table.insert(sortTable, unit);
    end
    
    -- Sort New Table, Order For Key, GUID For Value
    table.sort(sortTable, function(a, b)
            return sortFunction(percentTable[a], percentTable[b]);
    end)
    
    return sortTable;
end

aura_env.getManaColor = function(manaPercent)
    local color = nil;
    if (manaPercent >= aura_env.config.highManaThreshold) then
        color = aura_env.config.highManaColor;
    elseif (manaPercent < aura_env.config.highManaThreshold and manaPercent >= aura_env.config.mediumManaThreshold) then
        color = aura_env.config.mediumManaColor;
    else
        color = aura_env.config.lowManaColor;
    end
    
    return CreateColor(color[1], color[2], color[3], color[4]);
end

aura_env.createDisplayText = function(sortedTable, percentTable)
    local str = "";
    local averageManaPercent = aura_env.getAverageManaPercent(percentTable);
    
    if (averageManaPercent ~= nil and aura_env.config.average) then
        local averageManaPercentStr = string.format("%.1f%%", averageManaPercent);
        if (aura_env.config.colorAverageMana) then
            local color = aura_env.getManaColor(averageManaPercent);
            averageManaPercentStr = color:WrapTextInColorCode(averageManaPercentStr);
        end
        
        str = string.format("Average Mana: %s\n", averageManaPercentStr);
    end
    
    if (aura_env.config.individual) then
        for _, unit in ipairs(sortedTable) do
            local rawManaPercent = percentTable[unit];
            local manaPercent = string.format("%.1f%%", rawManaPercent);
            if (aura_env.config.colorIndividualMana) then
                local color = aura_env.getManaColor(rawManaPercent);
                manaPercent = color:WrapTextInColorCode(manaPercent);
            end
            
            str = str .. string.format("%s: %s", WA_ClassColorName(unit), manaPercent) .. "\n";
        end
    end
    
    return str;
end

