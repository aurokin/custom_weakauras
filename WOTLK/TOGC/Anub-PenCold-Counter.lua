function(s, e, ...)
    -- CLEU:SPELL_AURA_APPLIED:SPELL_CAST_START, ENCOUNTER_END, PLAYER_ENTERING_WORLD, OCT_T9_ASSIGNS_SYNC, ANUB_PEN_COLD_BUMP_COUNTER
    
    if (aura_env.octLoaded) then
        if (e == "OCT_T9_ASSIGNS_SYNC") then
            local eId, eData = select(1, ...);
            aura_env.reset();
            
            if (eId == aura_env.eId) then
                if (type(eData) == "table") then
                    local data = eData.abilities["66013"];
                    if (data) then
                        aura_env.data = data;
                        local total = 0;
                        for k, assign in ipairs(data) do
                            if (assign.number > total) then
                                total = assign.number; 
                            end 
                        end
                        aura_env.total = total;
                    end
                    
                    if ((WeakAuras.CurrentEncounter and WeakAuras.CurrentEncounter.id == aura_env.eId) or aura_env.config.debug) then
                        -- Load WA 
                        aura_env.setup(s);
                        s.counter.show = false;
                        return true;
                    end
                end
            else
                s["counter"] = {
                    show = false,
                    changed = true;
                }
                
                return true;
            end
        elseif (e == "ENCOUNTER_END" or e == "PLAYER_ENTERING_WORLD") then
            s["counter"] = {
                show = false,
                changed = true;
            }
            
            aura_env.reset();
            
            return true;
        elseif (e == "ANUB_PEN_COLD_BUMP_COUNTER") then
            local valid = select(1, ...);
            
            if (valid and s.counter and s.counter.show) then
                return aura_env.bumpCounter(s);
            end
        elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
            local subEvent = select(2, ...);
            local spellId = select(12, ...);
            
            if (subEvent == "SPELL_CAST_START" and spellId == 66118) then
                local valid = aura_env.setup(s);

                -- If someone in the raid has Pen Cold > 8s then SendAlert / BumpCounter
                local hasValidPenCold = false;
                local validTime = GetTime() + 8;
                for unit in WA_IterateGroupMembers() do
                    print( UnitName(unit) )
                    local name, _, _, _, _, expirationTime = WA_GetUnitDebuff(unit, 66013);
                    if (name and expirationTime) then
                        if (expirationTime >= validTime) then
                            hasValidPenCold = true;
                        end
                        break;
                    end
                end

                if (hasValidPenCold) then
                    aura_env.lastPenCold = now;
                    aura_env.sendAlert();      
                    C_Timer.After(12, function() WeakAuras.ScanEvents("ANUB_PEN_COLD_BUMP_COUNTER", true); end);
                end

                return valid;
            elseif (s.counter and s.counter.show and subEvent == "SPELL_AURA_APPLIED" and spellId == 66013) then
                local now = GetTime();
                if (aura_env.lastPenCold == nil or aura_env.lastPenCold + 5 < now) then
                    aura_env.lastPenCold = now;
                    aura_env.sendAlert();      
                    C_Timer.After(12, function() WeakAuras.ScanEvents("ANUB_PEN_COLD_BUMP_COUNTER", true); end);
                end
            end
        end
    end
    
end

