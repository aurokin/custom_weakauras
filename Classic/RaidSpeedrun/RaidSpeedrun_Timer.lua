function(e, ...)
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local sourceGUID, sourceName = select(4, ...);
        local destGUID, destName = select(8, ...);
        local spellName = select(13, ...);
        
        local nilCheck = sourceName ~= nil and sourceGUID ~= nil and destName ~= nil and destGUID ~= nil;
        local nilNameOnly = sourceName ~= nil and destName ~= nil;
        local isBannedSpell = aura_env.isBannedSpell(subEvent, spellName);
        
        if (nilCheck and not isBannedSpell) then
            if (not aura_env.inRun() and (aura_env.startingMobs[sourceName] ~= nil or aura_env.startingMobs[destName] ~= nil)) then
                C_ChatInfo.SendAddonMessage(aura_env.prefix, "START", "RAID")
            end
        end
        
        
        if (nilNameOnly and aura_env.inRun() and subEvent == "UNIT_DIED") then
            if (aura_env.endingMobs[sourceName] ~= nil or aura_env.endingMobs[destName] ~= nil) then
                C_ChatInfo.SendAddonMessage(aura_env.prefix, "END", "RAID")
            end
            if (aura_env.zoneTable[sourceName] ~= nil) then
                C_ChatInfo.SendAddonMessage(aura_env.prefix, sourceName, "RAID")
            elseif (aura_env.zoneTable[destName] ~= nil) then
                C_ChatInfo.SendAddonMessage(aura_env.prefix, destName, "RAID")
            end
        end     
    elseif (e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA") then
        -- Return True If In Supported Raid
        local zone = aura_env.getZone();
        local zoneTable = aura_env.supportedZones[zone];
        local supportedZone = zoneTable ~= nil;
        
        if (supportedZone) then
            aura_env.resetState();
            aura_env.zoneTable = zoneTable;
        else
            -- Not In Zone, Reset State
            aura_env.resetState();
        end
        
        return aura_env.isSupportedZone();
        
    elseif (e == "CHAT_MSG_ADDON") then
        local prefix, msg = select(1, ...);
        
        if (prefix == aura_env.prefix and next(aura_env.zoneTable) ~= nil) then
            if (msg == "START" and not aura_env.inRun()) then
                aura_env.startRun(); 
            elseif (aura_env.inRun()) then
                if (msg == "END") then
                    aura_env.endRun();
                else
                    local time = aura_env.secsToTimeMS(GetTime() - aura_env.startTime);
                    WeakAuras.ScanEvents("RAID_SPEEDRUN_OBJECTIVE_COMPLETE", msg, time);
                end 
            end
            
        end
    end 
end

-- Untrigger
function(e)
    if (e == "PLAYER_ENTERING_WORLD" and e == "ZONE_CHANGED_NEW_AREA") then
        return not aura_env.isSupportedZone(); 
    end
end

-- Custom Text [Every Frame]
function()
    local endTime = GetTime();
    if (aura_env.isRunComplete()) then
        endTime = aura_env.endTime; 
    end
    
    return aura_env.generateText(aura_env.startTime, endTime);
end

-- Actions [Init]
aura_env.prefix = "RaidSRT";
C_ChatInfo.RegisterAddonMessagePrefix(aura_env.prefix)

aura_env.zoneTable = {};

aura_env.moltenCore = {
    ["Lucifron"] = true,
    ["Magmadar"] = true,
    ["Gehennas"] = true,
    ["Garr"] = true,
    ["Baron Geddon"] = true,
    ["Shazzrah"] = true,
    ["Sulfuron Harbinger"] = true,
    ["Golemagg the Incinerator"] = true,
    ["Majordomo Executus"] = true, -- Spooky For Setting Kill Time
    ["Ragnaros"] = true,
};

aura_env.startingMobs = {
    ["Molten Giant"] = true
}

aura_env.endingMobs = {
    ["Ragnaros"] = true
}


aura_env.supportedZones = {
    ["The Molten Core"] = aura_env.moltenCore
};

aura_env.bannedSpells = {
    ["Detect Magic"] = true,
    ["Hunter's Mark"] = true
}

aura_env.startTime = nil;
aura_env.endTime = nil;

-- Functions
aura_env.getZone = function()
    return GetZoneText();
    --return "Molten Core"; 
end


aura_env.isSupportedZone = function()
    local zone = aura_env.getZone();
    return aura_env.supportedZones[zone] ~= nil;
end

aura_env.generateText = function(startTime, endTime)
    if (aura_env.inRun() or aura_env.isRunComplete()) then
        return aura_env.secsToTimeMS(endTime - startTime)
    else
        -- Run hasn't started
        return "Starting Soon";
    end
    
end

aura_env.startRun = function()
    aura_env.startTime = GetTime(); 
end

aura_env.endRun = function()
    aura_env.endTime = GetTime();
end

aura_env.inRun = function()
    return aura_env.startTime ~= nil and aura_env.endTime == nil; 
end

aura_env.isRunComplete = function()
    return aura_env.startTime ~= nil and aura_env.endTime ~= nil; 
end

aura_env.resetState = function()
    aura_env.startTime = nil;
    aura_env.endTime = nil;
    aura_env.zoneTable = {};
end

aura_env.isBannedSpell = function(event, spellName)
    local goodEvent = event == "SPELL_CAST_SUCCESS" or event == "SPELL_AURA_REFRESH" or event == "SPELL_AURA_APPLIED";
    return goodEvent and aura_env.bannedSpells[spellName] ~= nil;
end

-- Time Functinos
aura_env.secondsToTime = function(seconds)
    local min = math.floor(seconds/60);
    local sec = seconds - (min * 60);
    return min, sec;
end

aura_env.formatTimeNoMS = function(time)
    if (time < 10) then
        time = string.format("0%d", time);
    else
        time = string.format("%d", time);
    end
    return time;
end

aura_env.formatTimeMS = function(time)
    if (time < 10) then
        time = string.format("0%.3f", time);
    else
        time = string.format("%.3f", time);
    end
    return time;
end

aura_env.secsToTimeMS = function(secs)
    local startMin, startSec = aura_env.secondsToTime(secs);
    startMin = aura_env.formatTimeNoMS(startMin);
    startSec = aura_env.formatTimeMS(startSec);
    return startMin .. ":" .. startSec;
end

