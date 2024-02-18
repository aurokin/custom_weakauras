-- PLAYER_ENTERING_WORLD, UNIT_AURA:player, PLAYER_EQUIPMENT_CHANGED, CHARACTER_POINTS_CHANGED
function(s, e, ...)
    if (e == "CHARACTER_POINTS_CHANGED") then
        aura_env.setCritMod();
    elseif (e == "PLAYER_EQUIPMENT_CHANGED") then
        aura_env.setMOTC();
    end
    
    local hitUpdated = aura_env.calculateHit(s);
    local hasteUpdated = aura_env.calculateHaste(s);
    local critUpdated = aura_env.calculateCrit(s);
    local fireUpdated = aura_env.calculateFireDmg(s);
    local shadowUpdated = aura_env.calculateShadowDmg(s);
    
    return hitUpdated or hasteUpdated or critUpdated or fireUpdated or shadowUpdated;
end

