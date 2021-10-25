aura_env.markers = {};
aura_env.lastScan = nil;

aura_env.durations = {};
aura_env.activeSpells = {};

local newInsertToDbTbl = function(enabled, key, cs, dr, gs, ids) 
    if (enabled) then
        local activeTbl = {};
        local infoTbl = {
            ["active"] = activeTbl,
            ["enabled"] = enabled,
            ["key"] = key,
            ["cs"] = cs,
            ["dr"] = dr,
            ["gs"] = gs,
        } 
        
        for id, duration in pairs(ids) do
            infoTbl[id] = duration; 
        end
        
        table.insert(aura_env.activeSpells, activeTbl);
        table.insert(aura_env.durations, infoTbl);
    end
end


newInsertToDbTbl(aura_env.config.spells.banish, "banish", false, aura_env.config.pvp, false, { 
        [710] = 20, 
        [18647] = 30 
});
newInsertToDbTbl(aura_env.config.spells.blind, "blind", false, aura_env.config.pvp, false, { [2094] = 10 })
newInsertToDbTbl(aura_env.config.spells.bof, "bof", false, false, true, { [1044] = 10, })
newInsertToDbTbl(aura_env.config.spells.bop, "bop", false, false, false, {     
        [1022] = 6,
        [5599] = 8, 
        [10278] = 10, 
})
newInsertToDbTbl(aura_env.config.spells.bos, "bos", false, false, false, {     
        [6940] = 30,
        [20729] = 30, 
        [27147] = 30,
        [27148] = 30,
})
newInsertToDbTbl(aura_env.config.spells.challroar, "challroar", true, false, false, { [5209] = 6, })
newInsertToDbTbl(aura_env.config.spells.challshout, "challshout", true, false, false, { [1161] = 6, })
newInsertToDbTbl(aura_env.config.spells.cheap, "cheap", false, true, false, { [1833] = 4, })
newInsertToDbTbl(aura_env.config.spells.coil, "coil", false, false, false, {     
        [6789] = 3,
        [17925] = 3,
        [17926] = 3,
        [27223] = 3, 
});
newInsertToDbTbl(aura_env.config.spells.cyclone, "cyclone", false, true, false, { [33786] = 6, })
newInsertToDbTbl(aura_env.config.spells.fear, "fear", false, aura_env.config.pvp, false, { 
        [5782] = 10, 
        [6213] = 15, 
        [6215] = 20 
});
newInsertToDbTbl(aura_env.config.spells.freezing, "freezing", false, aura_env.config.pvp, false, { 
        [1499] = 10,
        [14310] = 15,
        [14311] = 20,
});
newInsertToDbTbl(aura_env.config.spells.gouge, "gouge", false, true, false, { 
        [1776] = 4,
        [1777] = 4,
        [8629] = 4,
        [11285] = 4,
        [11286] = 4,
        [38764] = 4,
});
newInsertToDbTbl(aura_env.config.spells.hoj, "hoj", false, true, false, { 
        [853] = 3,
        [5588] = 4,
        [5589] = 5,
        [10308] = 6,
});
newInsertToDbTbl(aura_env.config.spells.kidney, "kidney", false, true, false, { 
        [408] = 5,
        [8643] = 6,
});
newInsertToDbTbl(aura_env.config.spells.last, "last", true, false, false, { 
        [12975] = 20,
});
newInsertToDbTbl(aura_env.config.spells.magic, "magic", false, false, false, { 
        [1090] = 30,
});
newInsertToDbTbl(aura_env.config.spells.mind, "mind", false, false, false, { 
        [453] = 15,
        [8192] = 15,
        [10953] = 15,
        [25596] = 15,
});
newInsertToDbTbl(aura_env.config.spells.misdirection, "misdirection", false, false, false, { 
        [35079] = 30,
});
newInsertToDbTbl(aura_env.config.spells.pain, "pain", false, false, false, { 
        [33206] = 8,
});
newInsertToDbTbl(aura_env.config.spells.poly, "poly", false, aura_env.config.pvp, false, { 
        [118] = 20,
        [12824] = 30,
        [12825] = 40,
        [12826] = 50,
        [28271] = 50,
        [28272] = 50,
});
newInsertToDbTbl(aura_env.config.spells.repentance, "repentance", false, aura_env.config.pvp, false, { 
        [20066] = 6,
});
newInsertToDbTbl(aura_env.config.spells.sap, "sap", false, aura_env.config.pvp, false, { 
        [6770] = 25,
        [2070] = 35,
        [11297] = 45,
});
newInsertToDbTbl(aura_env.config.spells.shackle, "shackle", false, false, false, { 
        [9484] = 30,
        [9485] = 40,
        [10955] = 50,
});
newInsertToDbTbl(aura_env.config.spells.tide, "tide", true, false, false, { 
        [16190] = 12,
});
newInsertToDbTbl(aura_env.config.spells.wall, "wall", true, false, true, { 
        [871] = 10,
});

aura_env.allDurations = {};
aura_env.allKeys = {};
aura_env.idToTable = {};
aura_env.idToInfoTable = {};

local buildTables = function()
    local bannedKeys = { ["active"] = true, ["key"] = true, ["id"] = true, ["cs"] = true, ["dr"] = true }
    for k, tbl in ipairs(aura_env.durations) do
        if (tbl["enabled"]) then
            for id, duration in pairs(tbl) do
                if (bannedKeys[id] == nil) then
                    aura_env.allDurations[id] = duration;
                    aura_env.idToInfoTable[id] = tbl;
                    aura_env.allKeys[id] = tbl["key"];
                    aura_env.idToTable[id] = tbl["active"];
                end
                
            end 
        end 
    end
end

buildTables();

aura_env.buildKey = function(guid, key)
    return string.format("%s-%s", guid, key);
end

aura_env.parseMarker = function(marker)
    if (marker == nil or marker == 0) then
        marker = "None";
    else
        marker = string.format("{rt%d}", marker);
    end 
    
    return marker;
end

aura_env.updateDurationByUnit = function(unit, stateUnit, guid)
    if (stateUnit["guid"] == guid) then
        local spellId = stateUnit["spellId"];
        local _, _, _, _, debuffDuration, debuffExpirationTime = WA_GetUnitDebuff(unit, spellId)
        if (debuffDuration ~= nil and debuffExpirationTime ~= nil) then
            local tbl = aura_env.idToTable[spellId];
            tbl[guid]["duration"] = debuffDuration;
            tbl[guid]["expirationTime"] = debuffExpirationTime;
            return true;
        else
            local _, _, _, _, buffDuration, buffExpirationTime = WA_GetUnitBuff(unit, spellId) 
            if (buffDuration ~= nil and buffExpirationTime ~= nil) then
                local tbl = aura_env.idToTable[spellId];
                tbl[guid]["duration"] = buffDuration;
                tbl[guid]["expirationTime"] = buffExpirationTime;
                return true;
            end
        end
    end
    
    return false;
end

