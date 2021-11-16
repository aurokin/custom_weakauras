function()
    local now = GetTime();
    if (aura_env.state.isTimer and aura_env.state.startTime ~= nil) then
        if (aura_env.state.lastUpdate == nil or aura_env.state.lastUpdate + 0.2 < now) then
            aura_env.state.lastUpdate = now;
            aura_env.state.formatted = aura_env.timeToString(now - aura_env.state.startTime);
        end
        
        if (aura_env.state.formatted ~= nil) then
            return aura_env.state.formatted;
        end
    end
    
    return "";
end

