-- Trigger [ENCOUNTER_START, CLEU:SPELL_CAST_SUCCESS, MAG_KICK_ASSIGNS, MAG_KICK_UPDATE, ENCOUNTER_END]
function(s, e, ...)
    if (e == "ENCOUNTER_START") then
        local eId = select(1, ...)
        aura_env.resetState(s);
        
        if (aura_env.config.host and eId == 651) then
            aura_env.sendData(aura_env.assignmentsData);
        end
    elseif (e == "MAG_KICK_ASSIGNS") then
        local data = select(1, ...);
        print(e);
        if (data ~= nil and data["id"] == "MAG_KICK_ASSIGNS") then
            aura_env.resetState();
            aura_env.setAssignsFromData(data["data"]);
            
            for unit in WA_IterateGroupMembers() do
                -- Use UnitExists instead
                aura_env.nameToUnit[UnitName(unit)] = unit;
            end
            
            local playersMarker = nil;
            if (aura_env.config.ownOnly) then
                local pName = UnitName("player");
                for k, assignSet in ipairs(aura_env.assignments) do
                    for i, player in ipairs(assignSet["players"]) do
                        if (pName == player) then
                            playersMarker = assignSet["marker"];
                        end
                    end
                end
            end
            
            -- Set State Here
            local order = 1;
            for k, assignSet in ipairs(aura_env.assignments) do
                local marker = assignSet["marker"];
                if (not aura_env.config.ownOnly or playersMarker == marker) then
                    local glow = true;
                    s[marker] = {
                        show = true,
                        changed = true,
                        autoHide = false,
                        name = string.format("marker%d", marker),
                        icon = [[Interface\TARGETINGFRAME\UI-RaidTargetingIcon_]].. marker ..[[.blp]],
                        marker = marker,
                        isMarker = true,
                        index = order,
                        progressType = "static",
                        value = 1,
                        total = 1,
                        glow = false,
                    }
                    
                    order = order + 1;
                    for i, player in ipairs(assignSet["players"]) do
                        local unit = aura_env.nameToUnit[player];
                        
                        if (unit ~= nil) then
                            local name = UnitName(unit);
                            local colorName = WA_ClassColorName(unit);
                            local _, classF = UnitClass(unit);
                            
                            s[player] = {
                                show = true,
                                changed = true,
                                autoHide = false,
                                name = colorName,
                                icon = aura_env.classSpells[classF],
                                marker = marker,
                                isMarker = false,
                                index = order,
                                uClass = classF,
                                progressType = "static",
                                value = 1,
                                total = 1,
                                glow = glow,
                            }
                            order = order + 1;
                            glow = false;
                        end
                    end
                end
            end
            return true;
        end
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "SPELL_CAST_SUCCESS") then
            local unitName = select(5, ...);
            local spellName = select(13, ...);
            local spellCd = aura_env.spellCdsByName[spellName]
            if (spellCd ~= nil) then
                -- Add to Interrupt Table
                local now = GetTime();
                local expireTime = now + spellCd;
                aura_env.interrupts[unitName] = expireTime
                -- Update State for Marker
                
                if (s[unitName] ~= nil) then
                    local marker = s[unitName]["marker"];
                    
                    s[unitName]["progressType"] = "timed";
                    s[unitName]["expirationTime"] = expireTime;
                    s[unitName]["duration"] = spellCd;
                    s[unitName]["value"] = nil;
                    s[unitName]["total"] = nil;
                    s[unitName]["glow"] = false;
                    s[unitName]["changed"] = true;
                    
                    for k, assignSet in ipairs(aura_env.assignments) do
                        if (assignSet["marker"] == marker) then
                            local glow = true;
                            for i, player in ipairs(assignSet["players"]) do
                                if (aura_env.interrupts[player] == nil or aura_env.interrupts[player] < now) then
                                    s[player]["progressType"] = "static";
                                    s[player]["expirationTime"] = nil;
                                    s[player]["duration"] = nil;
                                    s[player]["value"] = 1;
                                    s[player]["total"] = 1;
                                    s[player]["glow"] = glow;
                                    s[player]["changed"] = true;
                                    glow = false;
                                end
                            end
                        end
                    end
                    
                    -- Update Table in CD + 0.1s
                    C_Timer.After(spellCd + 0.1, function() 
                            WeakAuras.ScanEvents("MAG_KICK_UPDATE", marker);
                    end)
                    
                    return true;
                end
            end
        end
    elseif (e == "MAG_KICK_UPDATE") then
        local marker = select(1, ...);
        
        if (marker ~= nil) then
            for k, assignSet in ipairs(aura_env.assignments) do
                if (assignSet["marker"] == marker) then
                    local glow = true;
                    local now = GetTime();
                    for i, player in ipairs(assignSet["players"]) do
                        if (aura_env.interrupts[player] == nil or aura_env.interrupts[player] < now) then
                            s[player]["progressType"] = "static";
                            s[player]["expirationTime"] = nil;
                            s[player]["duration"] = nil;
                            s[player]["value"] = 1;
                            s[player]["total"] = 1;
                            s[player]["glow"] = glow;
                            s[player]["changed"] = true;
                            glow = false;
                        end
                    end
                    
                    return true;
                end
            end
        end
    elseif (e == "ENCOUNTER_END") then
        aura_env.resetState(s);
    end
end

