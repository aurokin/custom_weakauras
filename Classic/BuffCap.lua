function(e)
    local buffs = 0;
    if (aura_env.isWarrior()) then
        buffs = buffs + 1;
    end
    
    -- if (aura_env.itemHasEnchant(1)) then -- Helm
    --     buffs = buffs + 1;
    -- end
    
    -- if (aura_env.itemHasEnchant(7)) then -- Legs
    --     buffs = buffs + 1;
    -- end
    
    for i = 1, 32 do
        local foundBuff = UnitAura("player", i, "HELPFUL") ~= nil; 
        if (foundBuff) then
            buffs = buffs + 1;
        else
            break;
        end
    end
    
    aura_env.buffs = buffs;
    
    return true; 
end

-- Custom Text [Every Frame]
function()
    if (aura_env.buffs) then
        local buffs = string.format("%d", aura_env.buffs);
        if (aura_env.buffs >= aura_env.config.threshold) then
            local eColor = aura_env.config.color;
            local hexColor = aura_env.rgbaToHex(eColor[1], eColor[2], eColor[3], eColor[4]);
            buffs = WrapTextInColorCode(buffs, hexColor)
            
        end
        return buffs;
    end 
    return "";
end

-- Actions [Init]
aura_env.buffs = 0;

aura_env.isWarrior = function ()
    local _, class = UnitClass("player");
    return class == "WARRIOR";
end

aura_env.itemHasEnchant = function(invId)
    local link = GetInventoryItemLink("player", invId);
    if (link) then
        local itemId, enchantId = link:match("item:(%d+):(%d+)");
        return enchantId ~= nil;
    end
    return false;
end

function aura_env.getItemEnchantId(invId)
    itemLink = GetInventoryItemLink("player", invId)
    if itemLink ~= nil then
        local _, _, _, _, _, Enchant = string.find(itemLink,
        "|?c?f?f?(%x*)|?H?([^:]*):?(%d+):?(%d*):?(%d*):?(%d*):?(%d*):?(%d*):?(%-?%d*):?(%-?%d*):?(%d*):?(%d*):?(%-?%d*)|?h?%[?([^%[%]]*)%]?|?h?|?r?")
        return Enchant
    end
    return nil;
end

aura_env.getWeaponEnchantId = function(invId)
    itemLink = GetInventoryItemLink("player", invId)
    if itemLink ~= nil then
        local hasMainHandEnchant, mainHandExpiration, mainHandCharges, mainHandEnchantID, hasOffHandEnchant, offHandExpiration, offHandCharges, offHandEnchantId = GetWeaponEnchantInfo()
        if invId == INVSLOT_MAINHAND then
            return mainHandEnchantID
        else
            return offHandEnchantId
        end
        
    end
    return nil;
end

aura_env.rgbaToHex = function (r, g, b, a)
    r = math.ceil(255 * r)
    g = math.ceil(255 * g)
    b = math.ceil(255 * b)
    if a == nil then
        return string.format("ff%02x%02x%02x", r, g, b)
    else
        a = math.ceil(255 * a)
        return string.format("%02x%02x%02x%02x", a, r, g, b)
    end
end