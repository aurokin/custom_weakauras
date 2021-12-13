-- Trigger [Every Frame]

function(s, e, ...)
    local now = GetTime();
    if (aura_env.enabled and (aura_env.lastScan == nil or aura_env.lastScan + aura_env.config.scan < now)) then
        local names = {};
        local namesSort = {};
        local badCount = 0;
        
        
        for unit in WA_IterateGroupMembers() do  
            local name = UnitName(unit);
            local minRange = WeakAuras.GetRange(unit);
            
            if (minRange ~= nil and minRange <= 5) then
                local name = UnitName(unit);
                if (name ~= UnitName("player")) then
                    local colorName = WA_ClassColorName(unit)
                    local bad = minRange < 5;
                    local maybe = minRange == 5;
                    
                    table.insert(namesSort, name);
                    names[name] = {
                        name = name,
                        colorName = colorName,
                        unit = unit,
                        bad = bad,
                        maybe = maybe,
                    }
                    
                    if (bad) then
                        badCount = badCount + 1;
                    end
                end 
            end
        end
        
        local updated = false;
        
        for name, _ in pairs(s) do
            if (names[name] == nil) then
                updated = true;
                s[name] = {
                    show = false,
                    changed = true,
                }
            end 
        end
        
        table.sort(namesSort);
        for k, name in pairs(namesSort) do
            local info = names[name];
            if (s[name] == nil or (s[name]["bad"] ~= info["bad"] or s[name]["maybe"] ~= info["maybe"] or s[name]["index"] ~= k)) then
                updated = true;
                s[name] = {
                    show = true,
                    changed = true,
                    index = k,
                    name = info.name,
                    colorName = info.colorName,
                    unit = info.unit,
                    bad = info.bad,
                    maybe = info.maybe
                }
            end 
        end
        
        if (badCount > 0) then
            aura_env.alertRaid(badCount, now); 
        end
        
        aura_env.lastScan = now;
        
        return updated;
    end
    
    if (aura_env.wipe) then
        for name, info in pairs(s) do
            s[name] = { show = false, updated = true }; 
        end
        aura_env.wipe = false; 
        return true;
    end
end