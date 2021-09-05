-- Trigger [PLAYER_ENTERING_WORLD, GROUP_ROSTER_UPDATE, CLEU:SPELL_CAST_SUCCESS]
function(s, e, ...)
    if (e == "PLAYER_ENTERING_WORLD") then
        s = aura_env.buildGroup(s);
        return true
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
aura_env.targetDummiesUp = {};
aura_env.unitsInLastRun = {};
aura_env.nextUpdate = nil;
aura_env.changed = false;

aura_env.targetDummyCast = {
    ["Masterwork Target Dummy"] = true,
    ["Whipper Root Tuber"] = true,
    ["Dark Rune"] = true,
    ["Demonic Rune"] = true,
    ["Major Healthstone"] = true,
    ["Replenish Mana"] = true,
    ["Restore Energy"] = true,
    ["Aspect of the Monkey"] = true,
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
                local targetDummyUp = aura_env.isTargetDummyUp(name);
                if (s[unit].targetDummyUp ~= targetDummyUp) then
                    s[unit].targetDummyUp = targetDummyUp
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
    
    local targetDummyUp = aura_env.isTargetDummyUp(name);
    -- Add Unit To State
    s[unit] = {
        show = true,
        changed = true,
        targetDummyUp = targetDummyUp,
        name = name,
        unit = unit,
    }
end

aura_env.isTargetDummyUp = function(name)
    return aura_env.targetDummiesUp[name] == nil or aura_env.targetDummiesUp[name] <= GetTime();
end

aura_env.updateBasedOnCast = function(s, name, spell)
    if (aura_env.targetDummyCast[spell] ~= nil) then
        aura_env.targetDummiesUp[name] = GetTime() + 120;
        return aura_env.updateState(s, true);
    end
    
    return aura_env.updateState(s, false);
end

