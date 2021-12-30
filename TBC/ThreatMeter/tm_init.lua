local octPresent = OverclockTools ~= nil and OverclockTools.State ~= nil and OverclockTools.State.SpecSync ~= nil;

aura_env.lastAlert = nil;
aura_env.lastClean = nil;
aura_env.recentDead = {};
aura_env.aboveThresh = false;

aura_env.bannedMobs = {
    ["Vekniss Borer"] = true,
    ["Vekniss Drone"] = true,
    ["Embalming Slime"] = true,
    ["Coilfang Frenzy"] = true,
};

aura_env.smallMobs = {
    ["Shadowmoon Slayer"] = true,
};

aura_env.checkThreshold = function(s)
    if (aura_env.config.alert) then
        aura_env.aboveThresh = false;
        for guid, info in pairs(s) do
            if (info.value ~= nil and info.value >= aura_env.config.alertThresh) then
                aura_env.aboveThresh = true;
                break;
            end
        end     
    end
end

aura_env.findThreatTarget = function(unit)
    local ttUnit = string.format("%starget", unit);
    local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation(ttUnit, unit); 
    if (isTanking) then
        -- Return Target
        return {
            ["name"] = WA_ClassColorName(ttUnit),
            ["rawThreat"] = aura_env.rawThreatMinify(rawThreat),
            ["rawThreatNum"] = rawThreat,
            ["marker"] = aura_env.parseMarker(ttUnit),
            ["unit"] = ttUnit,            
        };
    else
        for gUnit in WA_IterateGroupMembers() do
            local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation(gUnit, unit); 
            if (isTanking) then
                -- Return Target 
                return {
                    ["name"] = WA_ClassColorName(gUnit),
                    ["rawThreat"] = aura_env.rawThreatMinify(rawThreat),
                    ["rawThreatNum"] = rawThreat,
                    ["marker"] = aura_env.parseMarker(gUnit),
                    ["unit"] = gUnit,
                };
            end
        end
        
        -- Return Unknown
        return {
            ["name"] = "?",
            ["rawThreat"] = "?",
            ["rawThreatNum"] = 0,
            ["marker"] = "None",
            ["unit"] = nil,
        };
    end
end

aura_env.hideSmallMob = function(mName, scaledPerc, tUnit)
    return aura_env.smallMobs[mName] and scaledPerc < aura_env.config.minPercent and aura_env.isTank(nil, tUnit);
end

aura_env.isTank = function(name, unit)
    if (octPresent) then
        if (name == nil and unit ~= nil) then
            name = UnitName(unit);
        end
        
        return OverclockTools.State.SpecSync.TANK[name] ~= nil;
    end
    
    return false;
end

aura_env.parseMarker = function(unit)
    local marker = GetRaidTargetIndex(unit);
    if (marker ~= nil) then
        return string.format("{rt%d}", marker);
    end 
    return "None";
end

aura_env.rawThreatMinify = function(rawThreat)
    if (rawThreat < 99999) then
        return string.format("%d", rawThreat / 100);
    end
    return string.format("%.1fk", rawThreat / 100000);
end

aura_env.sendAlert = function()
    local cColor = aura_env.config.alertColor;
    local color = { r = cColor[1], g = cColor[2], b = cColor[3], a = cColor[4] };
    local options = { color = color };
    
    WeakAuras.ScanEvents("OCT_ALERT_SHOW","High Threat", aura_env.config.alertIcon, aura_env.config.alertLength, aura_env.config.alertSound, options);
end

aura_env.shouldSendAlert = function(scaledPerc)
    local shouldSendAlert = not aura_env.aboveThresh and aura_env.config.alert;
    if (shouldSendAlert) then
        local now = GetTime();
        local isTimeViable = aura_env.lastAlert == nil or aura_env.lastAlert + aura_env.config.alertLength < now;
        if (isTimeViable and scaledPerc >= aura_env.config.alertThresh) then
            aura_env.lastAlert = now;
            return true;
        end
    end
    return false;
end

aura_env.shouldShow = function(scaledPerc, rawThreat, unit)
    if (aura_env.config.alwaysDps) then
        local isTank = aura_env.isTank(nil, unit);
        if (not isTank) then
            return true; 
        end
    end
    
    local overByPerc = scaledPerc >= aura_env.config.minPercent;
    local underThreatFloor = rawThreat < (aura_env.config.minThreat * 100);
    local aboveThreshold = overByPerc or underThreatFloor;
    
    return aboveThreshold;
end

