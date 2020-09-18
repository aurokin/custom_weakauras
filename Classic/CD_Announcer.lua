-- Trigger [CLEU:SPELL_AURA_APPLIED, BAG_UPDATE, PLAYER_ENTERING_WORLD]
function(e, ...)
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local sourceGUID = select(4, ...);
        local spellName = select(13, ...);
        local msg = aura_env.cdReporting[spellName];
        
        if (UnitGUID("player") == sourceGUID and msg ~= nil and subEvent == "SPELL_AURA_APPLIED") then
            SendChatMessage(msg, "SAY");
        end
    end 
    
    if (e == "BAG_UPDATE" or e == "PLAYER_ENTERING_WORLD") then
        aura_env.clearBag();
        aura_env.scanBags();
        aura_env.compareBags();
    end
end

-- Init
aura_env.oldBag = {};
aura_env.itemsInBag = {};

local printBag = function(bag)
    for id, stacks in pairs(bag) do
        print(id, stacks); 
    end
end

aura_env.addItemToBag = function(itemId, stacks)
    local msg = aura_env.config.items[tostring(itemId)];
    
    if (msg ~= nil and msg ~= "") then
        if (aura_env.itemsInBag[itemId]) then
            stacks = aura_env.itemsInBag[itemId] + stacks; 
        end
        
        aura_env.itemsInBag[itemId] = stacks;
    end    
end

aura_env.clearBag = function()
    aura_env.oldBag = {};
    for id, stacks in pairs(aura_env.itemsInBag) do 
        aura_env.oldBag[id] = stacks;    
    end
    
    aura_env.itemsInBag = {}; 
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

aura_env.compareBags = function()
    for id, stacks in pairs(aura_env.oldBag) do
        if (aura_env.oldBag[id] ~= aura_env.itemsInBag[id] and stacks ~= nil and aura_env.itemsInBag[id] ~= nil and aura_env.itemsInBag[id] < stacks) then
            local msg = aura_env.config.items[tostring(id)];
            
            if (msg ~= nil and msg ~= "") then
                SendChatMessage(msg, "SAY");
            end
        end 
    end
end

aura_env.cdReporting = {};
local buildCdReporting = function()
    for spellId, announcer in pairs(aura_env.config.cds) do
        if (announcer ~= "") then
            local name = GetSpellInfo(spellId);
            if (name ~= nil) then
                aura_env.cdReporting[name] = announcer;
            end
        end
    end
end
buildCdReporting();



