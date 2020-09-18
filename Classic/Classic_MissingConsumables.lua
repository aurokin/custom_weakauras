-- Trigger [CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_AURA_REMOVED, CLEU:UNIT_DIED, PLAYER_ENTERING_WORLD, BAG_UPDATE]
function(s, e, ...)
    local bagScan = false;
    if (e == "BAG_UPDATE" or e == "PLAYER_ENTERING_WORLD") then
        aura_env.clearBag();
        aura_env.scanBags();
        bagScan = true;
    end
    
    local playerDied = false;
    local validSpell = false;
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local destGUID = select(8, ...);
        
        if ((subEvent == "SPELL_AURA_APPLIED" or subEvent == "SPELL_AURA_REMOVED") and destGUID == UnitGUID("player")) then
            local spellName = select(13, ...);
            if (aura_env.buffNames[spellName] ~= nil) then
                validSpell = true;
            end
        elseif (subEvent == "UNIT_DIED" and destGUID == UnitGUID("player")) then
            playerDied = true;
        end
    end
    
    if (bagScan or validSpell or playerDied) then
        -- Clear State
        for _, state in pairs(s) do
            state.show = false;
            state.changed = true;
        end
        
        local active = false;
        
        for itemId, stacks in pairs(aura_env.itemsInBag) do
            active = true;
            local apiItemInfo = {GetItemInfo(itemId)};
            local itemName = select(1, unpack(apiItemInfo));
            local itemIcon = select(10, unpack(apiItemInfo));
            local buffIsActive = aura_env.isBuffActive(itemId)
            s[itemId] = {
                show = not buffIsActive,
                changed = true,
                name = itemName,
                icon = itemIcon,
                stacks = stacks,
            }
        end
        return active;
    end
end

-- Name Is Used For Editing Init
aura_env.items = {
    [13452] = {
        ["name"] = "Elixir of the Mongoose",
        ["track"] = aura_env.config.agility.mongoose,
        ["buffId"] = 17538,
        ["buffGroup"] = "agility",
    },
    [9187] = {
        ["name"] = "Elixir of Greater Agility",
        ["track"] = aura_env.config.agility.greaterAgility,
        ["buffId"] = 11334,
        ["buffGroup"] = "agility",
    },
    [13445] = {
        ["name"] = "Elixir of Superior Defense",
        ["track"] = aura_env.config.defense.superiorDefense,
        ["buffId"] = 11348,
        ["buffGroup"] = "defense",
    },
    [13510] = {
        ["name"] = "Flask of the Titans",
        ["track"] = aura_env.config.flask.titan,
        ["buffId"] = 17626,
        ["buffGroup"] = "flask",
    },
    [13511] = {
        ["name"] = "Flask of Distilled Wisdom",
        ["track"] = aura_env.config.flask.wisdom,
        ["buffId"] = 17627,
        ["buffGroup"] = "flask",
    },
    [13512] = {
        ["name"] = "Flask of Supreme Power",
        ["track"] = aura_env.config.flask.power,
        ["buffId"] = 17628,
        ["buffGroup"] = "flask",
    },
    [13513] = {
        ["name"] = "Flask of Chromatic Resistance",
        ["track"] = aura_env.config.flask.resistance,
        ["buffId"] = 17629,
        ["buffGroup"] = "flask",
    },
    [13506] = {
        ["name"] = "Flask of Petrification",
        ["track"] = aura_env.config.flask.petrification,
        ["buffId"] = 17624,
        ["buffGroup"] = "flask",
    },
    [20079] = {
        ["name"] = "Spirit of Zanza",
        ["track"] = aura_env.config.zanza.spirit,
        ["buffId"] = 24382,
        ["buffGroup"] = "zanza",
    },
    [20080] = {
        ["name"] = "Sheen of Zanza",
        ["track"] = aura_env.config.zanza.sheen,
        ["buffId"] = 24417,
        ["buffGroup"] = "zanza",
    },
    [20081] = {
        ["name"] = "Swiftness of Zanza",
        ["track"] = aura_env.config.zanza.swiftness,
        ["buffId"] = 24383,
        ["buffGroup"] = "zanza",
    },
    [8412] = {
        ["name"] = "Ground Scorpok Assay",
        ["track"] = aura_env.config.zanza.scorpok,
        ["buffId"] = 10669,
        ["buffGroup"] = "zanza",
    },
    [8423] = {
        ["name"] = "Cerebral Cortex Compound",
        ["track"] = aura_env.config.zanza.cortex,
        ["buffId"] = 10692,
        ["buffGroup"] = "zanza",
    },
    [8424] = {
        ["name"] = "Gizzard Gum",
        ["track"] = aura_env.config.zanza.gizzard,
        ["buffId"] = 10693,
        ["buffGroup"] = "zanza",
    },
    [8411] = {
        ["name"] = "Lung Juice Cocktail",
        ["track"] = aura_env.config.zanza.cocktail,
        ["buffId"] = 10668,
        ["buffGroup"] = "zanza",
    },
    [8410] = {
        ["name"] = "R.O.I.D.S",
        ["track"] = aura_env.config.zanza.cocktail,
        ["buffId"] = 10667,
        ["buffGroup"] = "zanza",
    },
    [20007] = {
        ["name"] = "Mageblood Potion",
        ["track"] = aura_env.config.manaRegen.mageblood,
        ["buffId"] = 24363,
        ["buffGroup"] = "manaRegen",
    },
    [3925] = {
        ["name"] = "Elixir of Fortitude",
        ["track"] = aura_env.config.health.fortitude,
        ["buffId"] = 3593,
        ["buffGroup"] = "health",
    },
    [13445] = {
        ["name"] = "Elixir of Superior Defense",
        ["track"] = aura_env.config.armor.superiorDefense,
        ["buffId"] = 11348,
        ["buffGroup"] = "armor",
    },
    [20004] = {
        ["name"] = "Major Troll's Blood Potion",
        ["track"] = aura_env.config.healthRegen.majorTrollBlood,
        ["buffId"] = 24361,
        ["buffGroup"] = "healthRegen",
    },
    [9088] = {
        ["name"] = "Gift of Arthas",
        ["track"] = aura_env.config.arthas.giftOfArthas,
        ["buffId"] = 11371,
        ["buffGroup"] = "arthas",
    },
    [12451] = {
        ["name"] = "Juju Power",
        ["track"] = aura_env.config.strength.power,
        ["buffId"] = 16323,
        ["buffGroup"] = "strength",
    },
    [9206] = {
        ["name"] = "Elixir of Giants",
        ["track"] = aura_env.config.strength.giants,
        ["buffId"] = 11405,
        ["buffGroup"] = "strength",
    },
    [12460] = {
        ["name"] = "Juju Might",
        ["track"] = aura_env.config.attackPower.might,
        ["buffId"] = 16329,
        ["buffGroup"] = "attackPower",
    },
    [12820] = {
        ["name"] = "Winterfall Firewater",
        ["track"] = aura_env.config.attackPower.firewater,
        ["buffId"] = 17038,
        ["buffGroup"] = "attackPower",
    },
    [13454] = {
        ["name"] = "Greater Arcane Elixir",
        ["track"] = aura_env.config.spellPower.arcane,
        ["buffId"] = 17539,
        ["buffGroup"] = "spellPower",
    },
    [9264] = {
        ["name"] = "Elixir of Shadow Power",
        ["track"] = aura_env.config.spellPower.shadow,
        ["buffId"] = 11474,
        ["buffGroup"] = "spellPower",
    },
    [21546] = {
        ["name"] = "Elixir of Greater Firepower",
        ["track"] = aura_env.config.spellPower.fire,
        ["buffId"] = 26276,
        ["buffGroup"] = "spellPower",
    },
    [17708] = {
        ["name"] = "Elixir of Frost Power",
        ["track"] = aura_env.config.spellPower.frost,
        ["buffId"] = 21920,
        ["buffGroup"] = "spellPower",
    },
    [12455] = {
        ["name"] = "Juju Ember",
        ["track"] = aura_env.config.resistanceJuju.ember,
        ["buffId"] = 16326,
        ["buffGroup"] = "resistanceJuju",
    },
    [12457] = {
        ["name"] = "Juju Chill",
        ["track"] = aura_env.config.resistanceJuju.chill,
        ["buffId"] = 16325,
        ["buffGroup"] = "resistanceJuju",
    },
    [11564] = {
        ["name"] = "Crystal Ward",
        ["track"] = aura_env.config.ungoroCrystal.ward,
        ["buffId"] = 15233,
        ["buffGroup"] = "ungoroCrystal",
    },
    [11567] = {
        ["name"] = "Crystal Spire",
        ["track"] = aura_env.config.ungoroCrystal.spire,
        ["buffId"] = 15279,
        ["buffGroup"] = "ungoroCrystal",
    },
    [5206] = {
        ["name"] = "Bogling Root",
        ["track"] = aura_env.config.bogling.root,
        ["buffId"] = 5665,
        ["buffGroup"] = "bogling",
    },
    [13928] = {
        ["name"] = "Grilled Squid",
        ["track"] = aura_env.config.food.squid,
        ["buffId"] = 18192,
        ["buffGroup"] = "food",
    },
    [20452] = {
        ["name"] = "Smoked Desert Dumplings",
        ["track"] = aura_env.config.food.dumplings,
        ["buffId"] = 24799,
        ["buffGroup"] = "food",
    },
    [13931] = {
        ["name"] = "Nightfin Soup",
        ["track"] = aura_env.config.food.nightfin,
        ["buffId"] = 18194,
        ["buffGroup"] = "food",
    },
    [18254] = {
        ["name"] = "Runn Tum Tuber Surprise",
        ["track"] = aura_env.config.food.tuberSurprise,
        ["buffId"] = 22730,
        ["buffGroup"] = "food",
    },
    [21023] = {
        ["name"] = "Dirge's Kickin' Chimaerok Chops",
        ["track"] = aura_env.config.food.chimaerok,
        ["buffId"] = 25661,
        ["buffGroup"] = "food",
    },
    [13813] = {
        ["name"] = "Blessed Sunfruit Juice",
        ["track"] = aura_env.config.food.sunfruitJ,
        ["buffId"] = 18141,
        ["buffGroup"] = "food",
    },
    [13810] = {
        ["name"] = "Blessed Sunfruit",
        ["track"] = aura_env.config.food.sunfruit,
        ["buffId"] = 18125,
        ["buffGroup"] = "food",
    },
    [18284] = {
        ["name"] = "Kreeg's Stout Beatdown",
        ["track"] = aura_env.config.alcohol.kreeg,
        ["buffId"] = 22790,
        ["buffGroup"] = "alcohol",
    },
    [18269] = {
        ["name"] = "Gordok Green Grog",
        ["track"] = aura_env.config.alcohol.gordok,
        ["buffId"] = 22789,
        ["buffGroup"] = "alcohol",
    },
    [21151] = {
        ["name"] = "Rumsey Rum Black Label",
        ["track"] = aura_env.config.alcohol.rumsey,
        ["buffId"] = 25804,
        ["buffGroup"] = "alcohol",
    },
    [23327] = {
        ["name"] = "Fire-toasted Bun",
        ["track"] = aura_env.config.twoHit.fire,
        ["buffId"] = 29332,
        ["buffGroup"] = "twoHit",
    },    
    [22237] = {
        ["name"] = "Dark Desire",
        ["track"] = aura_env.config.twoHit.dark,
        ["buffId"] = 27723,
        ["buffGroup"] = "twoHit",
    },
    [12404] = {
        ["name"] = "Dense Sharpening Stone",
        ["track"] = aura_env.config.weapon.dense,
        ["buffId"] = 0, -- Weapons Don't Require Buff Id
        ["buffGroup"] = "weapon",
    },
    [18262] = {
        ["name"] = "Elemental Sharpening Stone",
        ["track"] = aura_env.config.weapon.elemental,
        ["buffId"] = 0, -- Weapons Don't Require Buff Id
        ["buffGroup"] = "weapon",
    },
}

aura_env.buffGroups = {
    ["alcohol"] = {},
    ["agility"] = {},
    ["armor"] = {},
    ["arthas"] = {},
    ["attackPower"] = {},
    ["bogling"] = {},
    ["defense"] = {},
    ["flask"] = {},
    ["food"] = {},
    ["health"] = {},
    ["healthRegen"] = {},
    ["manaRegen"] = {},
    ["resistanceJuju"] = {},
    ["spellPower"] = {},
    ["strength"] = {},
    ["twoHit"] = {},
    ["ungoroCrystal"] = {},
    ["weapon"] = {},
    ["zanza"] = {},
}

local buildBuffGroups = function()
    for buffGroup, _ in pairs(aura_env.buffGroups) do
        for itemId, itemInfo in pairs(aura_env.items) do
            if (buffGroup == itemInfo["buffGroup"]) then
                local buffId = itemInfo["buffId"]
                aura_env.buffGroups[buffGroup][buffId] = buffId;
            end
        end
    end
end
buildBuffGroups();

aura_env.buffNames = {}
local buildBuffNames = function()
    for itemId, itemInfo in pairs(aura_env.items) do
        local buffId = itemInfo["buffId"];
        local name = GetSpellInfo(buffId);
        if (name ~= nil and buffId ~= nil) then
            aura_env.buffNames[name] = buffId;
        end
    end
end
buildBuffNames();

aura_env.itemsInBag = {};

aura_env.addItemToBag = function(itemId, stacks)
    if (aura_env.items[itemId] and aura_env.items[itemId]["track"]) then
        if (aura_env.itemsInBag[itemId]) then
            stacks = aura_env.itemsInBag[itemId] + stacks; 
        end
        
        aura_env.itemsInBag[itemId] = stacks;
    end    
end

aura_env.clearBag = function()
    aura_env.itemsInBag = {}; 
end

aura_env.isBuffActive = function(itemId)
    local buffGroup = aura_env.items[itemId]["buffGroup"];
    if (buffGroup == "weapon") then
        return aura_env.isWeaponBuffActive();
    else
        return aura_env.isRegularBuffActive(buffGroup);
    end
end

aura_env.isRegularBuffActive = function(buffGroup)
    for buffId, _ in pairs(aura_env.buffGroups[buffGroup]) do
        if (WA_GetUnitBuff("player", buffId) ~= nil) then
            return true;
        end
    end
    return false;
end

aura_env.isWeaponBuffActive = function()
    local mhActive = not aura_env.itemIsWeapon(16) or (aura_env.mhHasEnhancement());
    local ohActive = not aura_env.itemIsWeapon(17) or (aura_env.ohHasEnhancement());
    return mhActive and ohActive;
end

aura_env.scanBags = function()
    for bagId = 0, 4, 1 do
        for slotId = 1, 18, 1 do
            local itemInfo = {GetContainerItemInfo(bagId, slotId)} 
            if (#itemInfo ~= 0) then
                local stacks = select(2, unpack(itemInfo));
                local itemId = select(10, unpack(itemInfo));
                aura_env.addItemToBag(itemId, stacks);
            end
        end
    end 
end

aura_env.itemIsWeapon = function(slotId) 
    local itemId = GetInventoryItemID("player", slotId);
    if (itemId ~= nil) then
        local _, _, _, _, _, itemType = GetItemInfo(itemId);
        return itemType == "Weapon";
    end
    return false;
end

aura_env.weaponHasEnhancement = function(isMH)
    local mhEnhancement, _, _, _, ohEnhancement = GetWeaponEnchantInfo();
    if (isMH) then
        return mhEnhancement;
    else
        return ohEnhancement;
    end
end

aura_env.mhHasEnhancement = function()
    return aura_env.itemIsWeapon(16) and aura_env.weaponHasEnhancement(true); 
end

aura_env.ohHasEnhancement = function()
    return aura_env.itemIsWeapon(17) and aura_env.weaponHasEnhancement(false); 
end

