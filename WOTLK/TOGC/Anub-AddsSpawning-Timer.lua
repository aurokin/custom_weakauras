function(s, e, ...)
    -- ENCOUNTER_START, RAID_BOSS_EMOTE, ANUB_NEXT_ADD_SPAWN
    if (e == "ENCOUNTER_START") then
        aura_env.count = 1;
        
        s.timer = {
            show = true,
            changed = true,
            progressType = "timed",
            expirationTime = GetTime() + 10,
            duration = 10,
            
        }
        
        C_Timer.After(10, function() WeakAuras.ScanEvents("ANUB_NEXT_ADD_SPAWN", true); end);
        
        return true;
    elseif (e == "ANUB_NEXT_ADD_SPAWN") then
        aura_env.count = aura_env.count + 1;
        
        s.timer = {
            show = true,
            changed = true,
            progressType = "timed",
            expirationTime = GetTime() + 45,
            duration = 45,
            
        }
        
        if (aura_env.count ~= 2) then
            C_Timer.After(45, function() WeakAuras.ScanEvents("ANUB_NEXT_ADD_SPAWN", true); end);
        end
        
        return true;
    elseif (e == "RAID_BOSS_EMOTE") then
        local text = select(1, ...);
        if (type(text) == "string") then
            if (strfind(text, aura_env.burrowMsg)) then
                s.timer = {
                    show = false,
                    changed = true,
                }
                
                return true;
            elseif (strfind(text, aura_env.unburrowMsg)) then
                s.timer = {
                    show = true,
                    changed = true,
                    progressType = "timed",
                    expirationTime = GetTime() + 5,
                    duration = 5,
                };
                
                C_Timer.After(5, function() WeakAuras.ScanEvents("ANUB_NEXT_ADD_SPAWN", true); end);
                
                return true;
            end
        end
    end
end

