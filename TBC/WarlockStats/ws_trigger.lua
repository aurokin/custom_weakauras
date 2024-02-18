-- PLAYER_ENTERING_WORLD, UNIT_AURA:player, UNIT_SPELL_HASTE:player, PLAYER_EQUIPMENT_CHANGED, CHARACTER_POINTS_CHANGED, CALC_WARLOCK_STATS
function(s, e, ...)
    if (e == "CHARACTER_POINTS_CHANGED") then
        aura_env.setCritMod();
    end
    if (e == "PLAYER_EQUIPMENT_CHANGED") then
        aura_env.setMOTC(); 
    end
    
    if (not s.hit or e == "UNIT_SPELL_HASTE" or e == "CALC_WARLOCK_STATS") then
        aura_env.setSPMods();
        local hitUpdated = aura_env.calculateHit(s);
        local hasteUpdated = aura_env.calculateHaste(s);
        local critUpdated = aura_env.calculateCrit(s);
        local fireUpdated = aura_env.calculateFireDmg(s);
        local shadowUpdated = aura_env.calculateShadowDmg(s);
        local updated = hitUpdated or hasteUpdated or critUpdated or fireUpdated or shadowUpdated;
        
        aura_env.lastRun = GetTime();
        aura_env.runScheduled = false;
        
        return updated;
    else
        local now = GetTime();
        if (not aura_env.runScheduled) then
            aura_env.runScheduled = true;
            if ((aura_env.lastRun == nil or aura_env.lastRun + aura_env.config.throttle < now)) then
                -- Run Now
                WeakAuras.ScanEvents("CALC_WARLOCK_STATS");
            else
                C_Timer.After(aura_env.config.throttle, function()
                        WeakAuras.ScanEvents("CALC_WARLOCK_STATS");
                end)
            end
        end 
    end
end

