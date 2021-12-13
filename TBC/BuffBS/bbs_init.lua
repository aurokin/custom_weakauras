-- Aura Init
aura_env.runSoon = false;
aura_env.lastCast = "";

aura_env.spells = {
    ["Battle Shout"] = true, 
    ["Commanding Shout"] = true
}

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

aura_env.setupRun = function()
    if (not aura_env.runSoon) then
        aura_env.runSoon = true; 
        C_Timer.After(0.2, function() 
                WeakAuras.ScanEvents("SCAN_BSHOUT");
        end)
    end
end


