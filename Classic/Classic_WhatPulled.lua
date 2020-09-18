-- Trigger [COMBAT_LOG_EVENT_UNFILTERED]
function(s, e, ...)
    local checkTarget = aura_env.checkTarget;
    local getCasterColor = aura_env.getCasterColor;
    
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local sourceGUID, sourceName = select(4, ...);
        local destGUID, destName = select(8, ...);
        local spellName = select(13, ...);
        
        local nilCheck = sourceName ~= nil and sourceGUID ~= nil and destName ~= nil and destGUID ~= nil;
        local namesDifferent = sourceName ~= destName;
        local isSpellBanned = aura_env.isBannedSpell(subEvent, spellName);
        
        
        if (nilCheck and namesDifferent and not isSpellBanned) then
            local a = checkTarget(sourceGUID, sourceName, destName, destGUID, s);
            local b = checkTarget(destGUID, destName, sourceName, sourceGUID, s);
            return a or b;
        end
    end
end

-- Actions Init
aura_env.version = "2";
aura_env.nameBlacklist = {};
aura_env.mobsPulled = {};
aura_env.iconByName = {
    ["Strigid Screecher"] = 132150, 
    ["Baron Geddon"] = 135819, 
    ["Garr"] = 136025,
    ["Gehennas"] = 136040,
    ["Lucifron"] = 136206,
    ["Magmadar"] = 132266,
    ["Shazzrah"] = 136116,
    ["Ragnaros"] = 135826,
    ["Sulfuron Harbinger"] = 132312,
    ["Ancient Core Hound"] = 136217,
    ["Core Hound"] = 136217,
    ["Firelord"] = 135827,
    ["Firesworn"] = 135831,
    ["Firewalker"] = 135808,
    ["Flame Imp"] = 136218,
    ["Flameguard"] = 135818,
    ["Flamewaker"] = 135270,
    ["Flamewaker Elite"] = 135129,
    ["Flamewaker Healer"] = 136077,
    ["Flamewaker Priest"] = 136077,
    ["Flamewaker Protector"] = 135129,
    ["Lava Annihilator"] = 136021,
    ["Lava Elemental"] = 136026,
    ["Lava Reaver"] = 132338,
    ["Lava Spawn"] = 132482,
    ["Lava Surger"] = 132219,
    ["Molten Destroyer"] = 132326,
    ["Molten Giant"] = 132275,
};
aura_env.bannedSpells = {
    ["Detect Magic"] = true,
    ["Hunter's Mark"] = true
}

aura_env.checkTarget = function(guid, name, pullingName, pullingGUID, s)
    -- Check Group / Pets for sourceGUID/desTGUID
    local isInGroup = aura_env.isInGroup(guid);
    
    if (not isInGroup) then
        local isMobPulled = aura_env.isMobPulled(guid)
        local pullerIsInGroup = aura_env.isInGroup(pullingGUID)
        
        if (not isMobPulled and pullerIsInGroup) then
            return aura_env.processTarget(name, guid, pullingName, s);
        end
    end

    return false;
end

aura_env.processTarget = function(targetName, targetGUID, pullingName, s)
    local isMobPulled = aura_env.isMobPulled(targetGUID);
    if (not isMobPulled) then
        aura_env.addMobToPulled(targetGUID);
        
        local isNameBlacklisted = aura_env.isNameBlacklisted(targetName)
        
        -- Add To name blacklist
        if (not isNameBlacklisted) then
            aura_env.addNameToBlacklist(targetName)
        end
        
        local show = not isNameBlacklisted and aura_env.config.show;
        
        local pullerName = aura_env.getColorPullerName(pullingName)
        local duration = 4;
        local expirationTime = GetTime() + duration;
        local icon = aura_env.getIcon(targetName);
        -- Add To Pulled Mobs Table
        -- Add To State
        s[targetGUID] = {
            show = show,
            changed = true,
            progressType = "timed",
            duration = duration,
            expirationTime = expirationTime,
            name = targetName,
            icon = icon,
            caster = pullerName,
            autoHide = true,
        }
    end
    
    return true;
end

aura_env.getIcon = function(targetName)
    if (aura_env.iconByName[targetName] ~= nil) then
        return aura_env.iconByName[targetName];
    end
    
    -- Default Icon
    return 132311;
end

aura_env.isNameBlacklisted = function(name)
    if (aura_env.nameBlacklist[name] ~= nil) then
        return aura_env.nameBlacklist[name] + 1 > GetTime();
    end
    
    return false;
end

aura_env.addMobToPulled = function(guid)
    aura_env.mobsPulled[guid] = true;
end

aura_env.isMobPulled = function(guid)
    return aura_env.mobsPulled[guid] ~= nil;
end

aura_env.isInGroup = function(guid)
    local groupType = aura_env.getGroupType();
    -- Check Party / Raid
    for unit in WA_IterateGroupMembers() do
        if (guid == UnitGUID(unit)) then
            return true;
        end
        
        -- Check Pet
        local petUnit = string.gsub(unit, groupType, groupType .. "pet")
        if (guid == UnitGUID(petUnit)) then
            return true;
        end
    end
    
    return false;
end

aura_env.addNameToBlacklist = function(targetName)
    aura_env.nameBlacklist[targetName] = GetTime();
end

aura_env.getColorPullerName = function(pullerName)
    for unit in WA_IterateGroupMembers() do
        if (pullerName == UnitName(unit)) then
            return WA_ClassColorName(unit);
        end
    end
    
    return pullerName;
end

aura_env.getGroupType = function()
    if (UnitInParty("player")) then
        return "party";
    elseif (UnitInRaid("player")) then
        return "raid";
    end
    return "";
end

aura_env.isBannedSpell = function(event, spellName)
    local goodEvent = event == "SPELL_CAST_SUCCESS" or event == "SPELL_AURA_REFRESH" or event == "SPELL_AURA_APPLIED";
    return goodEvent and aura_env.bannedSpells[spellName] ~= nil;
end