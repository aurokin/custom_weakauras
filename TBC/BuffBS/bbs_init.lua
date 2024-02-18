-- Aura Init
aura_env.runSoon = false;
aura_env.lastCast = "";

local configColor = aura_env.config.range.color;
aura_env.outOfRangeColor = CreateColor(configColor[1], configColor[2], configColor[3], configColor[4]);

aura_env.shoutRange = 20;
aura_env.getShoutRange = function()
    local _, _, _, _, bVoicePoints = GetTalentInfo(2, 1);
    return 20 * (1 + (bVoicePoints * 0.1));
end
aura_env.shoutRange = aura_env.getShoutRange();

local mergeTablesIfEnabled = function(source, dest)
    for k, v in pairs(source) do
        if (v) then
            dest[k] = v;
        end
    end
    
    return dest;
end

aura_env.classes = {
    ["ROGUE"] = true,
    ["WARRIOR"] = true,
}
aura_env.classes = mergeTablesIfEnabled(aura_env.config.classes, aura_env.classes);

aura_env.bshoutIds = {
    [6673] = true, -- Rank 1
    [5242] = true, -- Rank 2
    [6192] = true, -- Rank 3
    [11549] = true, -- Rank 4
    [11550] = true, -- Rank 5
    [11551] = true, -- Rank 6
    [25289] = true, -- Rank 7
    [2048] = true, -- Rank 8
}

aura_env.cshoutIds = {
    [469] = true -- Rank 1
}

aura_env.spells = {
    ["Battle Shout"] = true, 
    ["Commanding Shout"] = true
}
aura_env.spellIds = {};
aura_env.spellIds = mergeTablesIfEnabled(aura_env.bshoutIds, aura_env.spellIds);
aura_env.spellIds = mergeTablesIfEnabled(aura_env.cshoutIds, aura_env.spellIds);

aura_env.spellIdToName = function(spellId)
    if (aura_env.cshoutIds[spellId]) then
        return "Commanding Shout";
    else
        return "Battle Shout";
    end
end

aura_env.spellToCheck = function()
    if (aura_env.lastCast ~= "") then
        return aura_env.lastCast; 
    end
    
    return "Battle Shout";
end

aura_env.icon = function()
    local spell = aura_env.spellToCheck();
    if (spell == "Commanding Shout") then
        return 132351;
    else
        return 132333;
    end
end
aura_env.lastIcon = aura_env.icon();

aura_env.isMeleeClass = function(className)
    return aura_env.classes[className] ~= nil;
end

aura_env.numInParty = function()
    local numInParty = GetNumGroupMembers();
    if (numInParty == 0) then
        numInParty = 1;
    end
    return numInParty;
end

aura_env.setupRun = function()
    if (not aura_env.runSoon) then
        aura_env.runSoon = true; 
        C_Timer.After(0.2, function() 
                WeakAuras.ScanEvents("SCAN_BSHOUT");
        end)
    end
end

aura_env.unitInRange = function(unit)
    local _, range = WeakAuras.GetRange(unit);
    return range and range <= aura_env.shoutRange;
end

local disableTickerIfActive = function()
    if (aura_env.rangeTicker ~= nil and not aura_env.rangeTicker:IsCancelled()) then
        aura_env.rangeTicker:Cancel();
    end
end
if (aura_env.config.range.enabled) then
    -- Disable Ticker If Active
    disableTickerIfActive();
    -- Re-Enable Ticker
    aura_env.rangeTicker = C_Timer.NewTicker(aura_env.config.range.rate, function()
            WeakAuras.ScanEvents("SCAN_BSHOUT_RANGE_CHECK");
    end)
else
    -- Disable Ticker If Active
    disableTickerIfActive();
end