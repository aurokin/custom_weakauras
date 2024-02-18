-- PLAYER_ENTERING_WORLD, UNIT_POWER_UPDATE, CLEU:SPELL_ENERGIZE, CLEU:SPELL_PERIODIC_ENERGIZE, UNIT_SPELLCAST_SUCCEEDED, 2_SEC_SHIFT, PLAYER_REGEN_ENABLED, PLAYER_REGEN_DISABLED
function(s, e, ...)
    if (not aura_env.status.loaded or e == "PLAYER_ENTERING_WORLD") then
        aura_env.initStatus(e, s);
        return true;
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local destGUID = select(8, ...);
        local amount = select(15, ...);
        if (destGUID == UnitGUID("player") and amount ~= nil) then
            aura_env.status.gain = aura_env.status.gain + amount;
        end
    elseif (e == "PLAYER_REGEN_DISABLED" or e == "PLAYER_REGEN_ENABLED") then
        return aura_env.setProgressInfo(e, s, aura_env.status);
    elseif (e == "2_SEC_SHIFT") then
        local run = select(1, ...);
        if (run ~= nil) then
            return aura_env.setProgressInfo(e, s, aura_env.status, now);
        end
    elseif (e == "UNIT_SPELLCAST_SUCCEEDED") then
        local unit = select(1, ...);
        if (unit == "player" and aura_env.status.lostMana) then
            local now = GetTime();
            if (aura_env.status.lostMana == now) then
                -- 5 Second Mode 
                aura_env.status.lastCast = now;
                return aura_env.setProgressInfo(e, s, aura_env.status, now);
            end
        end
    elseif (e == "UNIT_POWER_UPDATE") then
        local unit = select(1, ...);
        local power = select(2, ...);
        if (unit == "player" and power == "MANA") then
            local currentMana = UnitPower("player", Enum.PowerType.Mana, true);
            local maxMana = UnitPowerMax("player", Enum.PowerType.Mana, true);
            
            local prevMana = aura_env.status.prevMana;
            aura_env.status.prevMana = currentMana;
            
            if currentMana >= maxMana then
                -- Full Mana
                aura_env.status.lostMana = false;
                aura_env.status.isFull = true;

                return aura_env.setProgressInfo(e, s, aura_env.status, now);
            elseif (currentMana > prevMana) then
                aura_env.status.lostMana = false;
                aura_env.status.isFull = false;

                local manaGain = currentMana - prevMana;
                if (manaGain ~= aura_env.status.gain) then
                    local now = GetTime();
                    aura_env.status.lastTick = now;
                    aura_env.status.gain = 0;

                    return aura_env.setProgressInfo(e, s, aura_env.status, now);
                end
            else
                -- Spent Mana
                aura_env.status.lostMana = GetTime();
                if (aura_env.status.isFull and currentMana ~= maxMana) then
                    aura_env.status.isFull = false;

                    return aura_env.setProgressInfo(e, s, aura_env.status, now);
                end
            end
        end
    end
end

