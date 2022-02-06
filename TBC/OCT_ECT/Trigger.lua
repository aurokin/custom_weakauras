-- CLEU:SPELL_CAST_START, CLEU:SPELL_CAST_SUCCESS, CLEU:SPELL_INTERRUPT, CLEU:SWING_INTERRUPT, CLEU:RANGE_INTERRUPT, OCT_ECT_SCAN
function(s, e, ...)
    if (not aura_env.octPresent) then
        return false; 
    end
    
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        local sourceGUID = select(4, ...);
        local destGUID = select(8, ...);
        local spellId = select(12, ...);
        local iSpellId = select(15, ...);
        local info = aura_env.spells[spellId];
        local isStart = subEvent == "SPELL_CAST_START";
        local isSuccess = subEvent == "SPELL_CAST_SUCCESS";
        if (info ~= nil and ((info.castStart and isStart) or (info.castSuccess and isSuccess)) and sourceGUID ~= nil) then
            local key = aura_env.buildKey(sourceGUID, spellId);

            s[key] = {
                show = true,
                changed = true,
                progressType = "timed",
                expirationTime = GetTime() + info.duration,
                autoHide = true,
                duration = info.duration,
                name = info.name,
                icon = info.icon,
                trackTarget = info.trackTarget,
                spellId = spellId,
                sourceGUID = sourceGUID,
                interrupted = false,
                playedSound = false,
                playedOnYouSound = false,
                isPlayer = false,
                enemy = "",
                targetName = "",
                targetUnit = "",
            }

            if (info.trackTarget) then
                local enemy, targetName, targetUnit, isPlayer = aura_env.getCastInfo(sourceGUID, nil);
                local playedSound, playedOnYouSound = aura_env.playSound(isPlayer, false, false, info.sound, info.soundOnYou);

                s[key].enemy = enemy;
                s[key].isPlayer = isPlayer;
                s[key].targetName = targetName;
                s[key].targetUnit = targetUnit;
                s[key].playedSound = playedSound;
                s[key].playedOnYouSound = playedOnYouSound;

                aura_env.sendScan(key, isSuccess, 0.1);
            else
                local playedSound, playedOnYouSound = aura_env.playSound(false, false, false, info.sound, info.soundOnYou);
                s[key].playedSound = playedSound;
                s[key].playedOnYouSound = playedOnYouSound;
            end
            
            return true;
        elseif (aura_env.interruptEvents[subEvent]) then
            local key = aura_env.buildKey(destGUID, iSpellId);
            local state = s[key];
            if (state ~= nil and state.show) then
                local info = aura_env.spells[state.spellId];
                if (info ~= nil and info.interruptible) then
                    state.interrupted = true;
                    return true;
                end
            end
        end
    elseif (e == "OCT_ECT_SCAN") then
        local key, isInstantCast = select(1, ...);
        local state = s[key];
        if (isInstantCast ~= nil and state ~= nil and state.show) then
            local info = aura_env.spells[state.spellId];
            if (info ~= nil) then
                local updated = false;
                local enemy, targetName, targetUnit, isPlayer = aura_env.getCastInfo(state.sourceGUID, state.enemy);
                
                if (state.enemy ~= enemy or state.targetName ~= targetName or state.targetUnit ~= targetUnit or state.isPlayer ~= isPlayer) then
                    updated = true; 
                    local playedSound, playedOnYouSound = aura_env.playSound(isPlayer, state.playedSound, state.playedOnYouSound, info.sound, info.soundOnYou);
                    
                    state.changed = true;
                    state.enemy = enemy;
                    state.targetName = targetName;
                    state.targetUnit = targetUnit;
                    state.isPlayer = isPlayer;
                    state.playedSound = playedSound;
                    state.playedOnYouSound = playedOnYouSound;
                end
                
                if (not isInstantCast) then
                    aura_env.sendScan(key, isInstantCast); 
                end
                
                return updated;
            end
        end
    end 
end

