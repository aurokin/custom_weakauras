function(s, e, ...)
    local shouldUpdate = false;
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "SPELL_AURA_APPLIED" or subEvent == "SPELL_AURA_REFRESH" or subEvent == "SPELL_CAST_SUCCESS") then
            local spellId = select(12, ...);
            local tbl = aura_env.idToTable[spellId];
            if (tbl ~= nil) then
                local infoTbl = aura_env.idToInfoTable[spellId];
                local cs = infoTbl["cs"];
                if ((cs and subEvent == "SPELL_CAST_SUCCESS") or (not cs and subEvent ~= "SPELL_CAST_SUCCESS")) then
                    shouldUpdate = true;
                    local duration = aura_env.allDurations[spellId];
                    local dr = infoTbl["dr"];
                    local gs = infoTbl["gs"];
                    local guid = nil;
                    local name = nil;
                    local raidFlags = nil;
                    local sourceName = select(5, ...);
                    local expirationTime = GetTime() + duration;
                    local spellName, _, spellIcon = GetSpellInfo(spellId);
                    
                    if (cs) then
                        guid = select(4, ...);
                        name = select(5, ...);
                        raidFlags = select(7, ...);
                    else
                        guid = select(8, ...);
                        name = select(9, ...);
                        raidFlags = select(11, ...);
                    end
                    if (raidFlags ~= 0) then
                        marker = string.format("{rt%d}", math.log(raidFlags) / math.log(2) + 1 );
                        aura_env.markers[guid] = marker;
                    else
                        aura_env.markers[guid] = "None";
                    end
                    
                    for unit in WA_IterateGroupMembers() do
                        local uName = UnitName(unit);
                        if (uName == sourceName) then
                            sourceName = WA_ClassColorName(unit);
                        end
                        if (uName == name) then
                            name = WA_ClassColorName(unit); 
                        end
                    end
                    
                    local key = aura_env.buildKey(guid, aura_env.allKeys[spellId]);
                    
                    
                    local data = {
                        cs = cs,
                        dr = dr,
                        gs = gs,
                        key = key,
                        spellName = spellName,     
                        spellIcon = spellIcon, 
                        sourceName = sourceName,
                        guid = guid, 
                        name = name, 
                        spellId = spellId, 
                        duration = duration, 
                        expirationTime = expirationTime,
                    }
                    tbl[guid] = data;
                end
            end
        elseif (subEvent == "SPELL_AURA_REMOVED") then
            local spellId = select(12, ...);
            local duration = aura_env.allDurations[spellId];
            if (duration ~= nil) then
                local tbl = aura_env.idToTable[spellId];
                if (tbl ~= nil) then
                    shouldUpdate = true;
                    local guid = select(8, ...); 
                    tbl[guid] = nil;
                end
            end
        elseif (subEvent == "UNIT_DIED") then
            local guid = select(8, ...); 
            for k, tbl in ipairs(aura_env.activeSpells) do
                if (tbl[guid] ~= nil) then
                    shouldUpdate = true;
                    tbl[guid] = nil;
                    aura_env.markers[guid] = nil;
                end 
            end
        end
    elseif (e == "MT_SCAN_NAMEPLATE_FOR_MARKERS") then
        local shouldScan = false;
        for k, v in pairs(s) do
            shouldScan = true;
            break;
        end
        
        if (shouldScan) then
            if (aura_env.config.scan) then
                for i = 1, 20 do
                    local unit = string.format("nameplate%d", i);
                    local guid = UnitGUID(unit);
                    if (guid ~= nil) then
                        if (aura_env.markers[guid] ~= nil) then
                            local marker = GetRaidTargetIndex(unit)
                            marker = aura_env.parseMarker(marker);
                            
                            if (aura_env.markers[guid] ~= marker) then
                                shouldUpdate = true;
                                aura_env.markers[guid] = marker;
                            end
                        end
                    else
                        break;
                    end
                end
            end
            
            if (aura_env.config.scang) then
                for unit in WA_IterateGroupMembers() do
                    local guid = UnitGUID(unit);
                    if (aura_env.markers[guid] ~= nil) then
                        local marker = GetRaidTargetIndex(unit);
                        marker = aura_env.parseMarker(marker);
                        
                        if (aura_env.markers[guid] ~= marker) then
                            shouldUpdate = true;
                            aura_env.markers[guid] = marker;
                        end
                    end
                end
            end
        end
    elseif (e == "MT_SCAN_NAMEPLATE_FOR_DR") then
        local key = select(1, ...);
        local stateUnit = s[key];
        if (stateUnit ~= nil) then
            for i = 1, 20 do
                local unit = string.format("nameplate%d", i);
                local guid = UnitGUID(unit);
                if (guid ~= nil) then
                    if (aura_env.updateDurationByUnit(unit, stateUnit, guid)) then
                        shouldUpdate = true;
                        break;
                    end
                else
                    break;
                end
            end
        end
    elseif (e == "MT_SCAN_GROUP_FOR_DR") then
        local key = select(1, ...);
        local stateUnit = s[key];
        if (stateUnit ~= nil) then
            for unit in WA_IterateGroupMembers() do
                local guid = UnitGUID(unit);
                if (guid ~= nil) then
                    if (aura_env.updateDurationByUnit(unit, stateUnit, guid)) then
                        shouldUpdate = true;
                        break;
                    end
                else
                    break;
                end
            end
        end
    end
    
    if (shouldUpdate) then
        -- Update TSU 
        local now = GetTime();
        local validKeys = {};
        for index, tbl in ipairs(aura_env.activeSpells) do
            for k, v in pairs(tbl) do
                if (v["expirationTime"] < now) then
                    tbl[k] = nil;
                else
                    local key = v["key"];
                    validKeys[key] = true;
                    local shouldRefresh = true;
                    if (s[key] ~= nil and s[key]["expirationTime"] == v["expirationTime"] and s[key]["marker"] == aura_env.markers[k]) then
                        shouldRefresh = false;
                    end
                    if (shouldRefresh) then
                        if (v["dr"]) then
                            C_Timer.After(0.1, function()
                                    WeakAuras.ScanEvents("MT_SCAN_NAMEPLATE_FOR_DR", key)
                            end) 
                        end
                        
                        if (v["gs"]) then
                            C_Timer.After(0.1, function()
                                    WeakAuras.ScanEvents("MT_SCAN_GROUP_FOR_DR", key)
                            end) 
                        end
                        
                        s[key] = {
                            changed = true,
                            show = true,
                            autoHide = true,
                            cs = v["cs"],
                            progressType = "timed",
                            icon = v["spellIcon"],
                            duration = v["duration"],
                            expirationTime = v["expirationTime"],
                            spellId = v["spellId"],
                            spellName = v["spellName"],
                            sourceName = v["sourceName"],
                            name = v["name"],
                            guid = v["guid"],
                            marker = aura_env.markers[k],
                        }
                    end
                end
            end    
        end
        
        for k, v in pairs(s) do
            if (validKeys[k] == nil) then
                local guid = s[k]["guid"]
                s[k] = { changed = true, show = false }
                
                if (guid ~= nil and aura_env.markers[guid] ~= nil) then
                    aura_env.markers[guid] = nil;
                end
            end
        end
        
        return true;
    end
end

