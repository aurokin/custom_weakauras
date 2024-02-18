-- aura_env.config.mode ([1] = Single Bar, [2] = Duo Bar)
-- aura_env.config.single.behavior ([1] = 5s > 2s, [2] = 5s Only, [3] = 2s Only)
-- aura_env.config.single.twoOnly (2s Only Out Of Combat)
-- aura_env.config.duo.sort ([1] = 2s, [2] = 5s)

aura_env.status = {
    loaded = false,
}

aura_env.initStatus = function(e, s)
    local now = GetTime();
    local currentMana = UnitPower("player", Enum.PowerType.Mana, true);
    local maxMana = UnitPowerMax("player", Enum.PowerType.Mana, true);
    
    local isFull = currentMana == maxMana;
    
    aura_env.status = {
        loaded = true,
        isFull = isFull,
        prevMana = maxMana,
        lostMana = false,
        lastTick = now,
        lastCast = now - 5.1,
        gain = 0,
    }
    
    aura_env.setProgressInfo(e, s, aura_env.status, now);
    return true; 
end

aura_env.compareBars = function(a, b)
    return a == nil or b == nil or a.duration ~= b.duration or a.expirationTime ~= b.expirationTime or a.isFull ~= b.isFull;
end

aura_env.setProgressInfo = function(e, s, status, now)
    if (s == nil) then
        return false;
    end
    
    if (status == nil) then
        status = aura_env.status;
    end
    
    if (now == nil) then
        now = GetTime(); 
    end
    
    if (aura_env.config.mode == 1) then
        return aura_env.singleBar(e, s, status, now)
    else
        return aura_env.duoBar(e, s, status, now)
    end
end

aura_env.singleBar = function(e, s, status, now)
    local newBar = nil;
    if (status.isFull) then
        newBar = aura_env.emptyState();
    else
        local in5s = status.lastCast + 5 > now;
        if (aura_env.config.single.behavior == 1) then
            -- Make This a Fn
            if (in5s and (not aura_env.config.single.twoOnly or (e ~= "PLAYER_REGEN_ENABLED" and (InCombatLockdown() or e == "PLAYER_REGEN_DISABLED")))) then
                newBar = aura_env.build5sBar(status);
            else
                newBar = aura_env.build2sBar(status);
            end
        elseif (aura_env.config.single.behavior == 2) then
            if (in5s) then
                -- 5s
                newBar = aura_env.build5sBar(status);
            else
                newBar = aura_env.emptyState();
            end    
        elseif (aura_env.config.single.behavior == 3) then
            newBar = aura_env.build2sBar(status);
        end
    end
    
    if (aura_env.compareBars(s["bar"], newBar)) then
        s["bar"] = newBar;
        return true;
    end
    
    return false;
end

aura_env.duoBar = function(e, s, status, now)
    local updated = false;
    
    local twoBar = nil;
    local fiveBar = nil;
    
    if (status.isFull) then
        twoBar = aura_env.emptyState();
        fiveBar = aura_env.emptyState();
    else
        local in5s = status.lastCast + 5 > now;
        if (in5s) then
            fiveBar = aura_env.build5sBar(status);
        else
            fiveBar = aura_env.emptyState();
        end
        
        twoBar = aura_env.build2sBar(status);
    end
    
    if (aura_env.config.duo.sort == 1) then
        twoBar.index = 1;
        fiveBar.index = 2;
    else
        twoBar.index = 2;
        fiveBar.index = 1;
    end
    
    if (aura_env.compareBars(s["two"], twoBar)) then
        updated = true;
        s["two"] = twoBar;
    end
    
    if (aura_env.compareBars(s["five"], fiveBar)) then
        updated = true;
        s["five"] = fiveBar;
    end
    
    return updated;
end

aura_env.build2sBar = function(status)
    return {
        show = true,
        changed = true,
        isTwo = true,
        isEmpty = false,
        showEmpty = aura_env.config.showEmpty,
        progressType = "timed",
        duration = 2,
        expirationTime = status.lastTick + 2,
        index = 1,
    }
end

aura_env.build5sBar = function(status)
    return {
        show = true,
        changed = true,
        isTwo = false,
        isEmpty = false,
        showEmpty = aura_env.config.showEmpty,
        progressType = "timed",
        duration = 5,
        expirationTime = status.lastCast + 5,
        index = 1,
    }
end

aura_env.emptyState = function()
    return {
        show = true,
        changed = true,
        isTwo = false,
        isEmpty = true,
        showEmpty = aura_env.config.showEmpty,
        progressType = "static",
        value = 1,
        total = 1,
        index = 1,
    }
end

