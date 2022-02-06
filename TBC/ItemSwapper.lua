function(s, e, ...)
    if (e == "PLAYER_EQUIPMENT_CHANGED") then
        local slot = select(1, ...);
        if (slot == aura_env.config.slot) then
            local empty = select(2, ...);
            if (not empty) then
                aura_env.lastItem = aura_env.currentItem;
                aura_env.currentItem = GetInventoryItemID("player", aura_env.config.slot);
            end
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        aura_env.currentItem = GetInventoryItemID("player", aura_env.config.slot);
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local spellId = select(12, ...);
        local sourceGUID = select(4, ...);
        
        if (spellId == aura_env.config.spellId and sourceGUID == UnitGUID("player")) then
            local autoSwap = false;
            if (aura_env.config.swap and aura_env.lastItem ~= nil and not UnitAffectingCombat("player")) then
                EquipItemByName(aura_env.lastItem, aura_env.config.slot);
                autoSwap = true;
            end
        end
    end
end

