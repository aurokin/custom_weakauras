-- Trigger [CLEU:SPELL_CAST_SUCCESS]

function(e, ...)
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local spellId = select(12, ...); 
        if (subEvent == "SPELL_CAST_SUCCESS") then
            local enabled = aura_env.spells[spellId];
            if (enabled ~= nil) then
                if (aura_env.enabled and not enabled) then
                    aura_env.wipe = true;
                end
                aura_env.enabled = enabled; 
            end
        end
    end
end