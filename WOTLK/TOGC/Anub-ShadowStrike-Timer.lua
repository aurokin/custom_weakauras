function(s, e, ...)
    -- ENCOUNTER_START, RAID_BOSS_EMOTE, SHADOW_STRIKE_NEXT, CLEU:SPELL_CAST_START
    if (e == "ENCOUNTER_START") then
        aura_env.reset();
        
        local duration = 30.5;
        
        s.timer = {
            show = true,
            changed = true,
            progressType = "timed",
            expirationTime = GetTime() + duration,
            duration = duration,
            
        }
        
        aura_env.sendTimer(duration);
        
        return true;
    elseif (e == "SHADOW_STRIKE_NEXT") then
        local now = GetTime();
        
        if (aura_env.lastStrike == nil or aura_env.lastStrike + 2 < now) then
            aura_env.lastStrike = now;
            aura_env.count = aura_env.count + 1;
            
            local duration = 30.5;
            
            s.timer = {
                show = true,
                changed = true,
                progressType = "timed",
                expirationTime = GetTime() + duration,
                duration = duration,
                
            }
            
            aura_env.cancelTimer();
            aura_env.sendTimer(duration);
            
            
            return true;
        end
    elseif (e == "RAID_BOSS_EMOTE") then
        local text = select(1, ...);
        if (type(text) == "string") then
            if (strfind(text, aura_env.burrowMsg)) then
                aura_env.cancelTimer();
                
                s.timer = {
                    show = false,
                    changed = true,
                }
                
                return true;
            elseif (strfind(text, aura_env.unburrowMsg)) then
                local duration = 35;
                
                s.timer = {
                    show = true,
                    changed = true,
                    progressType = "timed",
                    expirationTime = GetTime() + duration,
                    duration = duration,
                };
                
                aura_env.sendTimer(duration);
                
                return true;
            end
        end
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local spellId = select(12, ...);
        if (spellId == 66134) then
            local duration = 30.5;
            
            s.timer = {
                show = true,
                changed = true,
                progressType = "timed",
                expirationTime = GetTime() + duration,
                duration = duration,
            }
            
            local now = GetTime();
            
            if (aura_env.lastStrike == nil or aura_env.lastStrike + 2 < now) then
                aura_env.count = aura_env.count + 1; 
            end
            
            aura_env.lastStrike = now;
            
            aura_env.cancelTimer();
            aura_env.sendTimer(duration);
            
            return true;
        end
    end
end

