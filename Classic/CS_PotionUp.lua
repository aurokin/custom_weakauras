-- Trigger [PLAYER_ENTERING_WORLD, GROUP_ROSTER_UPDATE, CLEU:SPELL_CAST_SUCCESS]
function(s, e, ...)
    if (e == "PLAYER_ENTERING_WORLD") then
        s = aura_env.buildGroup(s);
        return true;
    elseif (e == "GROUP_ROSTER_UPDATE") then
        s = aura_env.buildGroup(s);
        return true;
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "SPELL_CAST_SUCCESS") then
            local name = select(5, ...);
            local spell = select(13, ...);
            s = aura_env.updateBasedOnCast(s, name, spell)
        else
            s = aura_env.updateState(s, false);
        end
        
        if (aura_env.changed) then
            aura_env.changed = false;
            return true;
        end
    end
end

-- Actions Init
aura_env.aoeTauntUp = {};
aura_env.potionUp = {};
aura_env.warriors = {};
aura_env.unitsInLastRun = {};
aura_env.nextUpdate = nil;
aura_env.changed = false;
aura_env.potionCast = {
    ["Mighty Rage"] = true,
    ["Invulnerability"] = true,
    ["Greater Stoneshield"] = true,
    ["Free Action"] = true,
    ["Living Action"] = true,
    ["Healing Potion"] = true,
    ["Restore Mana"] = true,
    ["Shadow Protection"] = true, -- Shares name with Shadow Protection From Priests
    ["Frost Protection"] = true,
    ["Nature Protection"] = true,
    ["Fire Protection"] = true,
    ["Arcane Protection"] = true,
    ["Restoration"] = true,
    ["Greater Dreamless Sleep"] = true,
    ["Rejuvenation Potion"] = true,
    ["Invisibility"] = true,
    ["Resistance"] = true,
    ["Cure Ailments"] = true,
    -- Swiftness Potion is Speed but shares the same name as Nifty
}
aura_env.aoeTauntCast = {
    ["Challenging Shout"] = true,
}

aura_env.buildGroup = function(s)
    if (IsInGroup()) then
        aura_env.unitsInLastRun = {};
        for unit in WA_IterateGroupMembers() do
            aura_env.unitsInLastRun[unit] = true;
            aura_env.addUnitToState(s, unit);
        end
        
        for unit in pairs(s) do
            if (aura_env.unitsInLastRun[unit] == nil) then
                s[unit] = { show = false, changed = true };
            end    
        end
        
        return s;
    else
        return aura_env.resetState(s); 
    end
end

aura_env.resetState = function(s)
    for unit in pairs(s) do
        s[unit] = { show = false, changed = true };
    end
    return s;
end

aura_env.updateState = function(s, forced)
    local now = GetTime();
    if (aura_env.nextUpdate == nil or aura_env.nextUpdate <= now or forced) then
        for unit in pairs(s) do
            local name = s[unit].name;
            if (name ~= nil) then
                local aoeTauntUp = aura_env.isAoeTauntUp(name);
                local potionUp = aura_env.isPotionUp(name);

                if (s[unit].aoeTauntUp ~= aoeTauntUp) then
                    s[unit].aoeTauntUp = aoeTauntUp;
                    s[unit].changed = true;
                    aura_env.changed = true;
                end

                if (s[unit].potionUp ~= potionUp) then
                    s[unit].potionUp = potionUp;
                    s[unit].changed = true;
                    aura_env.changed = true;
                end
            end
        end
        aura_env.nextUpdate = now + 1; 
    end
    return s;
end

aura_env.addUnitToState = function(s, unit)
    local name = UnitName(unit);
    if (s[unit] ~= nil) then
        if (s[unit].name == name) then
            return s; 
        end
    end
    
    local aoeTauntUp = aura_env.isAoeTauntUp(name);
    local potionUp = aura_env.isPotionUp(name);
    local warrior = aura_env.isWarrior(name, unit);
    -- Add Unit To State
    if ((aura_env.config.warriorOnly and warrior) or not aura_env.config.warriorOnly) then
        s[unit] = {
            show = true,
            changed = true,
            aoeTauntUp = aoeTauntUp,
            potionUp = potionUp,
            warrior = warrior,
            name = name,
            unit = unit,
        }
    else
        if (s[unit] ~= nil) then
            s[unit] = { show = false, changed = true }
        end
    end
end

aura_env.isAoeTauntUp = function(name)
    return aura_env.aoeTauntUp[name] == nil or aura_env.aoeTauntUp[name] <= GetTime();
end

aura_env.isPotionUp = function(name)
    return aura_env.potionUp[name] == nil or aura_env.potionUp[name] <= GetTime();
end

aura_env.isWarrior = function(name, unit)
    if (aura_env.warriors[name] ~= nil) then
        return aura_env.warriors[name];
    end

    local _, unitClass = UnitClass(unit);
    local isWarrior = unitClass == "WARRIOR";
    aura_env.warriors[name] = isWarrior;

    return isWarrior;
end

aura_env.updateBasedOnCast = function(s, name, spell)
    if (aura_env.potionCast[spell] ~= nil) then
        aura_env.potionUp[name] = GetTime() + 120;
        return aura_env.updateState(s, true);
    elseif (aura_env.aoeTauntCast[spell] ~= nil) then
        aura_env.aoeTauntUp[name] = GetTime() + 600;
        return aura_env.updateState(s, true);
    end

    return aura_env.updateState(s, false);
end