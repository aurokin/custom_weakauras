function(s, e, ...)
    print(e);
    local blueGemsFound = 0;

    for k, v in pairs(aura_env.slotsToCheck) do
        if (blueGemsFound >= 2) then
            break; 
        end
        
        if (v) then
            local link = GetInventoryItemLink("player", k);
            if (link) then
                for i=1,3 do
                    local name = GetItemGem(link, i);
                    if (name == nil) then
                        break; 
                    else
                        for gem, enabled in pairs(aura_env.gems) do
                            local m = strmatch(name, gem);
                            if (m) then
                                blueGemsFound = blueGemsFound + 1;
                                break;
                            end
                        end
                    end
                end
            end
        end
    end

    if (blueGemsFound < 2) then
        if (aura_env.delayedTicker == nil or aura_env.delayedTicker:IsCancelled()) then
            aura_env.delayedTicker = C_Timer.NewTicker(2.5, function()  
                WeakAuras.ScanEvents("DELAYED_ENTER_WORLD")
            end, 5);
        end

        s.meta = {
            show = true,
            changed = true,
            icon = 134100,
            name = "Meta Not Active"
        }
        
        return true;
    elseif (s.meta and s.meta.show) then
        if (aura_env.delayedTicker and not aura_env.delayedTicker:IsCancelled()) then
            aura_env.delayedTicker:Cancel();
        end

        s.meta.show = false;
        s.meta.changed = true;
        return true;
    end
end