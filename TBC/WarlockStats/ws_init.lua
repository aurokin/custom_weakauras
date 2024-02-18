aura_env.lastRun = nil;
aura_env.runScheduled = false;

local isAlliance = UnitFactionGroup("player") == "Alliance";
aura_env.lustId = isAlliance and 32182 or 2825;
aura_env.critMod = 0;

aura_env.setCritMod = function()
    local devastation = (select(5, GetTalentInfo(3, 7)));
    local dem_tactics = (select(5, GetTalentInfo(2, 21)));
    aura_env.critMod = 0;
    aura_env.critMod = devastation + aura_env.critMod;
    aura_env.critMod = dem_tactics + aura_env.critMod;
end
aura_env.setCritMod();

aura_env.hasMOTC = false;
aura_env.setMOTC = function()
    aura_env.hasMOTC = IsEquippedItem(23207);
end

aura_env.impMod = 1;
aura_env.fgMod = 1;
aura_env.succyMod = 1;
aura_env.slMod = 1;
aura_env.fgMdMod = 1;
aura_env.succyMdMod = 1;
aura_env.setSPMods = function()
    if (WA_GetUnitBuff("player", 18789) ~= nil) then
        aura_env.impMod = 1.15; 
    else
        aura_env.impMod = 1;
    end
    
    if (WA_GetUnitBuff("player", 35706) ~= nil) then
        aura_env.fgMdMod = 1.05; 
    else
        aura_env.fgMdMod = 1; 
    end
    
    if (WA_GetUnitBuff("player", 23836) ~= nil) then
        aura_env.succyMdMod = 1.1; 
    else
        aura_env.succyMdMod = 1;
    end
    
    if (WA_GetUnitBuff("player", 25228) ~= nil) then
        aura_env.slMod = 1.05; 
    else
        aura_env.slMod = 1;
    end
    
    if (WA_GetUnitBuff("player", 18791) ~= nil) then
        aura_env.succyMod = 1.15; 
    else
        aura_env.succyMod = 1;
    end
    
    if (WA_GetUnitBuff("player", 35701) ~= nil) then
        aura_env.fgMod = 1.10;
    else
        aura_env.fgMod = 1;
    end
end
aura_env.setSPMods();

aura_env.calculateHit = function(s)
    local hasInspiringPresence = WA_GetUnitBuff("player", 28878) ~= nil;
    local hasWrath = WA_GetUnitBuff("player", 30708) ~= nil;
    
    local mod = 0;
    if (hasInspiringPresence) then
        mod = mod + 1;
    end
    
    if (hasWrath) then
        mod = mod + 3; 
    end
    
    local hit = GetCombatRatingBonus(8) + mod;
    
    if (not s.hit or not s.hit.show or s.hit.hit ~= hit) then
        -- local name = string.format("Hit: %.2f%%", hit);
        local name = string.format("%.2f%%", hit);
        s.hit = {
            show = true,
            changed = true,
            isHit = true,
            hit = hit,
            name = name,
            icon = 135160,
            index = 1,
        } 
        
        return true;
    end 
    
    return false;
end

aura_env.calculateHaste = function(s)
    local hasLust = WA_GetUnitBuff("player", aura_env.lustId) ~= nil;
    local haste = GetCombatRatingBonus(20);
    
    local extHaste = 1;
    
    if (hasLust) then
        extHaste = extHaste * 1.3; 
    end
    local totalHaste = ((haste + 100) * extHaste) - 100;
    if (not s.haste or not s.haste.show or s.haste.haste ~= totalHaste) then
        -- local name = string.format("Haste: %.2f%%", totalHaste);
        local name = string.format("%.2f%%", totalHaste);
        s.haste = {
            show = true,
            changed = true,
            isHaste = true,
            haste = totalHaste,
            name = name,
            icon = 133729,
            index = 2,
        }
        
        return true;
    end
    
    return false;
end

aura_env.calculateCrit = function(s)
    local crit = GetSpellCritChance(6);
    local totalCrit = aura_env.critMod + crit;
    
    if (not s.crit or not s.crit.show or s.crit.crit ~= totalCrit) then
        -- local name = string.format("Crit: %.2f%%", totalCrit);
        local name = string.format("%.2f%%", totalCrit);
        s.crit = {
            show = true,
            changed = true,
            isCrit = true,
            crit = totalCrit,
            name = name,
            icon = 133003,
            index = 3,
        }
        
        return true;
    end
    
    return false;
end

aura_env.calculateFireDmg = function(s)
    local fireMod = 0;
    
    -- Mark of the Champion
    if aura_env.hasMOTC then
        fireMod = fireMod + 85;
    end
    
    local fireDmg = GetSpellBonusDamage(3) + fireMod;
    local totalFireDmg = fireDmg * aura_env.impMod * aura_env.fgMdMod * aura_env.succyMdMod * aura_env.slMod;
    
    if (not s.fire or not s.fire.show or s.fire.fire ~= totalFireDmg) then
        local name = string.format("%d", totalFireDmg);
        s.fire = {
            show = true,
            changed = true,
            isFire = true,
            fire = totalFireDmg,
            name = name,
            icon = 135789,
            index = 4,
        }
        
        return true;
    end
    
    return false;
end

aura_env.calculateShadowDmg = function(s)
    local shadowMod = 0;
    
    -- Mark of the Champion
    if aura_env.hasMOTC then
        shadowMod = shadowMod + 85;
    end
    
    local shadowDmg = GetSpellBonusDamage(6) + shadowMod;
    local totalShadowDmg = shadowDmg * aura_env.succyMod * aura_env.fgMod * aura_env.fgMdMod * aura_env.succyMdMod * aura_env.slMod;
    
    if (not s.shadow or not s.shadow.show or s.shadow.shadow ~= totalShadowDmg) then
        local name = string.format("%d", totalShadowDmg);
        s.shadow = {
            show = true,
            changed = true,
            isShadow = true,
            shadow = totalShadowDmg,
            name = name,
            icon = 136197,
            index = 5,
        }
        
        return true;
    end
    
    return false;
end

