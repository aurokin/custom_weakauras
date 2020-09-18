-- Long Term Should Include Notifications For Power Of Buff

-- Trigger
function(event)
    -- Once Per Second Scan Group
    if (aura_env.shouldRun(aura_env.lastTriggerRun, aura_env.config.throttle)) then
        local unitsViable = {};
        local unitsMissingAura = {};
        -- For Each Player
        for unit in WA_IterateGroupMembers(false, true) do
            -- Check If Unit Qualifies (Player Is In Range, Player Is Alive, Player Does Not Have Buff, Player Is Melee [Warrior, Rogue, Paladin, Druid, Hunter])
            local missingAura = WA_GetUnitBuff(unit, "Battle Shout") == nil;
            local unitIsVisible = UnitIsVisible(unit); -- Takes Care Of Online (Apparently "In Range" too [50yds or so])
            
            local _, className = UnitClass(unit);
            local isMelee = aura_env.isMeleeClass(className);
            
            local isPaladin = className == "PALADIN"
            local isViable = unitIsVisible and isMelee;
            local blockPaladin = not (aura_env.config.ignorePaladin and isPaladin);
            if (isViable and blockPaladin) then
                table.insert(unitsViable, unit);
                if (missingAura) then
                    -- If So Unit To Array
                    table.insert(unitsMissingAura, unit);
                end
            end
        end
        aura_env.lastTriggerRun = GetTime();
        aura_env.unitsViable = unitsViable;
        aura_env.unitsMissingAura = unitsMissingAura;
    end
    -- Return Array Length > 0
    return #aura_env.unitsMissingAura > 0;
end

-- Untrigger
function(event)
    -- Once Per Second
    -- Return Array Length <= 0
    return #aura_env.unitsMissingAura <= 0;
end

-- Custom Text [Every Frame]
function()
    if (WeakAuras.IsOptionsOpen()) then
        return "0/0";
    end
    -- Print Header Via Config
    -- Print Each Players Name Class Colored
    if (aura_env.shouldRun(aura_env.lastTextRun, aura_env.config.throttle)) then
        local unitsWithAura = #aura_env.unitsViable - #aura_env.unitsMissingAura;
        local report = unitsWithAura .. "/" .. #aura_env.unitsViable  .. "\n";
        for k, unit in pairs(aura_env.unitsMissingAura) do
            report = report .. WA_ClassColorName(unit) .. "\n";
        end
        aura_env.lastReport = report;
        aura_env.lastTextRun = GetTime();
    end
    return aura_env.lastReport;
end

-- Config
aura_env.config.throttle = 0.1;

-- Aura Init
aura_env.unitsMissingAura = {};
aura_env.unitsViable = {};
aura_env.lastTriggerRun = nil;
aura_env.lastTextRun = nil;
aura_env.lastReport = "";

aura_env.isMeleeClass = function(className)
    return className == "WARRIOR" or className == "ROGUE" or className == "PALADIN" or className == "SHAMAN" or className == "DRUID"
end

aura_env.isManaClass = function(className)
    return not (className == "WARRIOR" or className == "ROGUE");
end

aura_env.numInParty = function()
    local numInParty = GetNumGroupMembers();
    if (numInParty == 0) then
        numInParty = 1;
    end
    return numInParty;
end

aura_env.shouldRun = function(lastRun, throttle)
    return lastRun == nil or lastRun + throttle <= GetTime()
end

-- Aura On Hide
aura_env.unitsMissingAura = {};
aura_env.unitsViable = {};
aura_env.lastTriggerRun = nil;
aura_env.lastTextRun = nil;
aura_env.lastReport = "";