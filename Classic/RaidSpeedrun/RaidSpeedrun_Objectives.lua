-- Trigger [PLAYER_ENTERING_WORLD, RAID_SPEEDRUN_OBJECTIVE_COMPLETE, ZONE_CHANGED_NEW_AREA]
function(e, ...)
    if (e == "RAID_SPEEDRUN_OBJECTIVE_COMPLETE" and next(aura_env.currentRun) ~= nil and next(aura_env.zoneTable) ~= nil) then
        local name, time = select(1, ...);
        if (name ~= nil and time ~= nil and aura_env.currentRun[name] == "?") then
            aura_env.currentRun[name] = time;
            -- Update Text
            aura_env.text = aura_env.generateText(aura_env.currentRun, aura_env.zoneTable);
        end
        
    elseif (e == "PLAYER_ENTERING_WORLD" or e == "ZONE_CHANGED_NEW_AREA") then
        -- Return True If In Supported Raid
        local zone = aura_env.getZone();
        aura_env.zoneTable = aura_env.supportedZones[zone];
        local supportedZone = aura_env.zoneTable ~= nil;
        
        if (supportedZone) then
            -- Fill Run
            aura_env.currentRun = aura_env.fillRun(aura_env.zoneTable);
            -- Update Text
            aura_env.text = aura_env.generateText(aura_env.currentRun, aura_env.zoneTable);
        else
            -- Not In Zone, Reset State
            aura_env.currentRun = {};
            aura_env.zoneTable = {};
            aura_env.text = "";
        end
        
        return aura_env.isSupportedZone();
    end
end

-- Untrigger
function(e)
    return not aura_env.isSupportedZone();
end

-- Custom Text [Every Frame]
function()
    if (WeakAuras.IsOptionsOpen()) then
        local currentRun = aura_env.fillRun(aura_env.moltenCore);
        return aura_env.generateText(currentRun, aura_env.moltenCore);    
    end
    
    return aura_env.text or ""; 
end

-- Actions [Init]
aura_env.text = "";
aura_env.zoneTable = {};

aura_env.moltenCore = {
    "Lucifron",
    "Magmadar",
    "Gehennas",
    "Garr",
    "Baron Geddon",
    "Shazzrah",
    "Sulfuron Harbinger",
    "Golemagg the Incinerator",
    "Majordomo Executus", -- Spooky For Setting Kill Time
    "Ragnaros"
};

aura_env.supportedZones = {
    ["The Molten Core"] = aura_env.moltenCore
};

aura_env.currentRun = {};

-- Functions
aura_env.getZone = function()
    return GetZoneText();
    -- return "Molten Core"; 
end


aura_env.isSupportedZone = function()
    local zone = aura_env.getZone();
    return aura_env.supportedZones[zone] ~= nil;
end

aura_env.fillRun = function(zoneTable)
    local currentRun = {};
    for k, boss in ipairs(zoneTable) do
        currentRun[boss] = "?";
    end 
    
    return currentRun;
end

aura_env.generateText = function(currentRun, zoneTable)
    local text = "";
    
    for k, boss in ipairs(zoneTable) do
        text = text .. boss .. " - " .. currentRun[boss] .. "\n";    
    end
    
    return text;
end