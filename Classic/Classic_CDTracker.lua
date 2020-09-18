aura_env.spellCds = {
    [GetSpellInfo(1022)] = 5 * 60, -- Blessing of Protection
    [GetSpellInfo(6346)] = 1 * 30, -- Fear Ward
    [GetSpellInfo(29166)] = 6 * 60, -- Innervate
    [GetSpellInfo(10060)] = 3 * 60, -- Power Infusion
}

local isNonSpellConfig = function(key)
    return key ~= "throttle" and key ~= "names"
end

local getSpellCd = function(name)
    return aura_env.spellCds[name]; 
end

aura_env.getExpirationTime = function(name)
    local time = GetTime();
    
    return getSpellCd(name) + time;
end

aura_env.activeSpells = {};
local buildActiveSpellTable = function()
    for spellId, active in pairs(aura_env.config) do
        if (isNonSpellConfig(spellId) and active) then
            local name, _, icon = GetSpellInfo(spellId);
            aura_env.activeSpells[name] = icon;
        end 
    end    
end
buildActiveSpellTable();

aura_env.spells = {};
aura_env.buildSpellsTable = function()
    for spellId, active in pairs(aura_env.config) do
        if (isNonSpellConfig(spellId) and active) then
            local name = GetSpellInfo(spellId);
            aura_env.spells[name] = {};
        end 
    end    
end
aura_env.buildSpellsTable();

local spellIsExpired = function(expirationTime)
    local time = GetTime();
    
    return expirationTime <= time;
end

aura_env.checkingActiveSpells = function()
    local update = false;
    for spellName, spellTable in pairs(aura_env.spells) do
        for name, expirationTime in pairs(spellTable) do
            if (expirationTime ~= true and spellIsExpired(expirationTime)) then
                aura_env.spells[spellName][name] = true; 
                update = true;
            end
        end 
    end
    
    return update;
end

aura_env.getIcon = function(name)
    return aura_env.activeSpells[name];
end

aura_env.nextRun = nil;
aura_env.shouldRun = function()
    return aura_env.nextRun == nil or aura_env.nextRun <= GetTime();
end

