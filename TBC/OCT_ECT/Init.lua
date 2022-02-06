aura_env.octPresent = OverclockTools ~= nil and OverclockTools.Constants ~= nil and OverclockTools.Constants.Version >= 25;
aura_env.interruptEvents = {
    ["SPELL_INTERRUPT"] = true, 
    ["SWING_INTERRUPT"] = true, 
    ["RANGE_INTERRUPT"] = true,
};
aura_env.iconOverrides = {};
aura_env.spells = {};

for id, info in pairs(aura_env.config.spells) do
    if (info.enabled) then
        local t = {};
        local spellId = tonumber(id);
        local name, _, icon = GetSpellInfo(spellId);
        
        if (name ~= nil and icon ~= nil) then
            local duration = info.duration;
            local castStart = info.castStart == 1;
            local castSuccess = info.castSuccess == 1;
            local interruptible = info.interruptible == 1;
            local trackTarget = info.trackTarget == 1;
            local sound = info.sound;
            local soundOnYou = info.soundOnYou;
            
            local iconOverride = aura_env.iconOverrides[spellId];
            if (iconOverride ~= nil) then
                icon = iconOverride;
            end
            
            aura_env.spells[spellId] = {
                name = name,
                icon = icon,
                duration = duration,
                castStart = castStart,
                castSuccess = castSuccess,
                interruptible = interruptible,
                trackTarget = trackTarget,
                sound = sound,
                soundOnYou = soundOnYou,
            }    
        end 
    end
end

aura_env.buildKey = function(guid, id)
    return string.format("%s-%d", guid, id);
end

aura_env.getCastInfo = function(guid, cached)
    local isPlayer = false;
    local enemy = aura_env.findEnemy(guid, cached);
    if (enemy ~= nil) then
        local targetName, targetUnit = aura_env.findTarget(enemy);
        if (targetUnit ~= nil) then
            isPlayer = UnitGUID(targetUnit) == UnitGUID("player");
        end
        
        return enemy, targetName, targetUnit, isPlayer;
    end
    
    return nil, "Unknown", nil, isPlayer;
end

aura_env.findEnemy = function(guid, cached)
    return OverclockTools.Utility.FindEnemyByGUID(guid, cached);
end

aura_env.findTarget = function(unit)
    if (unit ~= nil) then
        local tUnit = string.format("%starget", unit);
        local name = UnitName(tUnit);
        local cName = WA_ClassColorName(tUnit);
        
        if (cName ~= "") then
            name = cName; 
        end
        
        return name, tUnit;
    end
    
    return "Unknown", nil;
end

local actuallyPlaySound = function(sound)
    local numSound = tonumber(sound);
    if (numSound ~= nil) then
        sound = numSound; 
    end

    if (sound ~= 0 and sound ~= "" and sound ~= "None") then
        local path = LibStub("LibSharedMedia-3.0"):Fetch("sound", sound);
        PlaySoundFile(path, "Master");
        return true; 
    end

    return false;
end

aura_env.playSound = function(isPlayer, playedSound, playedOnYouSound, sound, soundOnYou)
    -- Needs To Be Redone
    if (not playedSound and not isPlayer) then
        playedSound = actuallyPlaySound(sound);
    end

    if (not playedOnYouSound and isPlayer) then
        playedOnYouSound = actuallyPlaySound(soundOnYou);
    end 
    
    return playedSound, playedOnYouSound;
end


aura_env.sendScan = function(id, isInstantCast, rate)
    if (rate == nil) then
        rate = aura_env.config.rate; 
    end
    
    C_Timer.After(rate, function() WeakAuras.ScanEvents("OCT_ECT_SCAN", id, isInstantCast) end);
end

