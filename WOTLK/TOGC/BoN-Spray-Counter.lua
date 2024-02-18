function(s, e, ...)
    -- CLEU:SPELL_CAST_START:SPELL_CAST_SUCCESS, ENCOUNTER_END, PLAYER_ENTERING_WORLD, OCT_T9_ASSIGNS_SYNC, CHAT_MSG_MONSTER_YELL, NB_SPEW_BUMP_COUNTER
    if (aura_env.octLoaded) then
        if (e == "OCT_T9_ASSIGNS_SYNC") then
            local eId, eData = select(1, ...);
            aura_env.reset();
            
            if (eId == aura_env.eId) then
                if (type(eData) == "table") then
                    local data = eData.abilities["66901"];
                    if (data) then
                        aura_env.data = data;
                        local total = 0;
                        for k, assign in ipairs(data) do
                            if (assign.number > total) then
                                total = assign.number; 
                            end 
                        end
                        aura_env.total = total;
                        
                        if ((WeakAuras.CurrentEncounter and WeakAuras.CurrentEncounter.id == aura_env.eId) or aura_env.config.debug) then
                            -- Load WA 
                            -- return aura_env.setup(s);
                        end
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
        elseif (e == "NB_SPEW_BUMP_COUNTER") then
            local valid = select(1, ...);
            
            if (valid and s.counter and s.counter.show) then
                return aura_env.bumpCounter(s);
            end
        elseif (e == "COMBAT_LOG_EVENT_UNFILTERED" and s.counter and s.counter.show) then
            local subEvent = select(2, ...);
            local spellId = select(12, ...);
            
            if (aura_env.spells[spellId]) then
                
                if (subEvent == "SPELL_CAST_START") then
                    aura_env.sendAlert();
                elseif (subEvent == "SPELL_CAST_SUCCESS") then
                    C_Timer.After(3, function() WeakAuras.ScanEvents("NB_SPEW_BUMP_COUNTER", true); end);
                end
            end
        elseif (e == "CHAT_MSG_MONSTER_YELL") then
            local text = select(1, ...);
            if (type(text) == "string") then
                if (strfind(text, aura_env.startMsg)) then
                    -- aura_env.reset();
                    return aura_env.setup(s);
                elseif (strfind(text, aura_env.endMsg)) then
                    s.counter = {
                        show = false,
                        changed = true,   
                    };
                    
                    return true;
                end
            end
        end
    end
    
end

