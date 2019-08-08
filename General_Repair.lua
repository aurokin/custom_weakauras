-- Trigger [PLAYER_DEAD, UPDATE_INVENTORY_DURABILITY]
function() local i,cur,max; 
    for i=1,18 do
        cur,max=GetInventoryItemDurability(i);
        if cur and max then
            if (cur/max) <= 0.2 then
                return true;
            end
        end
    end
    return false;
end

-- Untrigger
function() local i,cur,max; 
    for i=1,18 do
        cur,max=GetInventoryItemDurability(i);
        if cur and max then
            if (cur/max) <= 0.2 then
                return false;
            end
        end
    end
    return true;
end

-- Text
=== <(^_^<) REPAIR (>^_^)> ===

-- Load [Not In Combat]