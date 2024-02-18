function(s, e, ...)
    -- ENCOUNTER_START, ENCOUNTER_END, PLAYER_ENTERING_WORLD, OCT_T9_ASSIGNS_SYNC, RAID_BOSS_EMOTE, ANUB_ADD_SPAWN_SEND_ALERT, ANUB_ADD_SPAWN_BUMP_COUNTER
    
    if (aura_env.octLoaded) then
        if (e == "OCT_T9_ASSIGNS_SYNC") then
            local eId, eData = select(1, ...);
            aura_env.reset();
            
            if (eId == aura_env.eId) then
                if (type(eData) == "table") then
                    local data = eData.abilities["34607"];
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
                        return aura_env.setup(s);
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
        elseif (e == "ENCOUNTER_START") then
            aura_env.reset();
            aura_env.sendTimers(10);
            return aura_env.setup(s);
        elseif (e == "ANUB_ADD_SPAWN_SEND_ALERT") then
            aura_env.sendAlert();
            aura_env.sendTimers(45);
        elseif (e == "ANUB_ADD_SPAWN_BUMP_COUNTER") then
            local valid = select(1, ...);
            
            if (valid and s.counter and s.counter.show) then
                return aura_env.bumpCounter(s);
            end
        elseif (e == "RAID_BOSS_EMOTE") then
            local text = select(1, ...);
            if (type(text) == "string") then
                if (text == aura_env.burrowMsg) then
                    aura_env.cancelTimers();
                elseif (text == aura_env.unburrowMsg) then
                    aura_env.sendTimers(5);
                end
            end
        end     
    end
end

