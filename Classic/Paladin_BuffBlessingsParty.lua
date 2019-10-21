-- Long Term Should Include Notifications For Power Of Buff

-- Trigger
function(event)
    local unitsWithoutAura = {};
    -- Once Per Second Scan Group
    -- For Each Player
    for unit in WA_IterateGroupMembers() do
        -- Check If Unit Qualifies (Player Is In Range, Player Is Alive, Player Does Not Have Buff, Player Is Melee [Warrior, Rogue, Paladin, Druid, Hunter])
        local missingAura = WA_GetUnitBuff(unit, "Blessing of Might") == nil and WA_GetUnitBuff(unit, "Blessing of Wisdom") == nil
        local unitIsVisble = UnitIsVisible(unit); -- Takes Care Of Online (Same Zone?)
        if (missingAura) then
            -- If So Unit To Array
            table.insert(unitsWithoutAura, unit)
        end
    end
    aura_env.unitsMissingAura = unitsWithoutAura;
    -- Return Array Length > 0
    return #aura_env.unitsMissingAura > 0;
   
end

-- Untrigger
function(event)
    -- Once Per Second
    -- Return Array Length <= 0
    return #aura_env.unitsMissingAura <= 0;
end

-- Custom Text
function()
    -- Print Header Via Config
    -- Print Each Players Name Class Colored
    local report = ""
    for k, unit in pairs(aura_env.unitsMissingAura) do
        report = report .. WA_ClassColorName(unit) .. "\n";
    end
    return report;
end