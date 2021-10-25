-- Trigger
function(e)
    if (e == "KARA_RESTORE_ONE") then
        aura_env.swapTwo(); 
    end 
end

-- Init
aura_env.groups = {
    [1] = {
        ["Beegauro"] = true,
        ["Neg"] = true,
        ["Syreth"] = true,
        ["Notyet"] = true,
        ["Ppbeam"] = true,
    },
    [2] = {
        ["Goofxd"] = true,
        ["Tyler"] = true,
        ["Aspectt"] = true,
        ["Pinkgendis"] = true,
        ["Lareve"] = true,
    },
}

aura_env.all = {};

aura_env.buildAll = function()
    for k, v in ipairs(aura_env.groups) do
        for name, enabled in pairs(v) do
            table.insert(aura_env.all, name);
        end 
    end 
end

aura_env.swapOne = function()
    local moved = 0;
    for k, name in ipairs(aura_env.all) do
        local i = UnitInRaid(name) 
        local target = 3;
        if (moved >= 5) then
            target = 4;
        end
        
        if (i ~= nil) then
            print("Moving " .. name .. " to " .. target);
            SetRaidSubgroup(i, target);
            
        end
        
        moved = moved + 1;
    end    
end

aura_env.swapTwo = function()
    for group, members in ipairs(aura_env.groups) do
        for name, enabled in pairs(members) do
            local i = UnitInRaid(name) 
            if (i ~= nil) then
                print("Moving " .. name .. " to " .. group);
                SetRaidSubgroup(i, group);
            end
        end 
    end    
end

aura_env.swap = function()
    
    
end

aura_env.buildAll();

-- On Show
aura_env.swapOne();

C_Timer.After(1, function() 
        WeakAuras.ScanEvents("KARA_RESTORE_ONE");        
end)