-- Trigger
function(s, e, ...)
    -- CLEU:SPELL_CAST_SUCCESS, CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_AURA_REMOVED, CLEU:UNIT_DIED, PLAYER_ENTERING_WORLD, GROUP_ROSTER_UPDATE, SCAN_BSHOUT
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        
        if (subEvent == "SPELL_CAST_SUCCESS" or subEvent == "SPELL_AURA_APPLIED" or subEvent == "SPELL_AURA_REMOVED") then
            -- Scan 0.2 SPELL ID Matched
            local spellName = select(13, ...);
            
            if (subEvent == "SPELL_CAST_SUCCESS") then
                local guid = select(4,...)
                
                if (UnitGUID("player") == guid and (spellName == "Battle Shout" or spellName == "Commanding Shout")) then
                    aura_env.lastCast = spellName;
                    aura_env.lastIcon = aura_env.icon();
                    aura_env.lastTriggerRun = nil;
                end 
            end
            
            if (aura_env.spells[spellName] ~= nil) then
                local guid = select(4,...)
                if (UnitGUID("player") == guid) then
                    aura_env.lastCast = spellName;
                    aura_env.lastIcon = aura_env.icon();
                end
                aura_env.setupRun();
            end
        elseif (subEvent == "UNIT_DIED") then
            -- Scan 0.2
            aura_env.setupRun();
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        -- Scan 0.2        
        aura_env.setupRun();
    elseif (e == "GROUP_ROSTER_UPDATE") then
        -- Scan 0.2
        aura_env.setupRun();
    elseif (e == "SCAN_BSHOUT") then
        local unitsViable = 0;
        local unitsMissingAuraCount = 0;
        local unitsMissingAura = {};
        -- For Each Player
        for unit in WA_IterateGroupMembers(false, true) do
            -- Check If Unit Qualifies (Player Is In Range, Player Is Alive, Player Does Not Have Buff, Player Is Melee [Warrior, Rogue, Paladin, Druid, Hunter])
            local missingAura = WA_GetUnitBuff(unit, aura_env.spellToCheck()) == nil;
            local unitIsVisible = UnitIsVisible(unit); -- Takes Care Of Online (Apparently "In Range" too [50yds or so])
            
            local _, className = UnitClass(unit);
            local isMelee = aura_env.isMeleeClass(className);
            
            local isAlive = not UnitIsDeadOrGhost(unit);
            
            local isViable = unitIsVisible and isMelee and isAlive;
            if (isViable) then
                unitsViable = unitsViable + 1;
                if (missingAura) then
                    -- If So Unit To Array
                    unitsMissingAuraCount = unitsMissingAuraCount + 1;
                    table.insert(unitsMissingAura, unit);
                end
            end
        end
        aura_env.lastTriggerRun = GetTime();
        
        -- Build Text
        local unitsWithAura = unitsViable - unitsMissingAuraCount;
        local report = unitsWithAura .. "/" .. unitsViable  .. "\n";
        for k, unit in pairs(unitsMissingAura) do
            -- print(WA_ClassColorName(unit));
            report = string.format("%s%s\n", report, WA_ClassColorName(unit));
        end
        local sBuff = s["buff"];
        local initState = unitsMissingAuraCount ~= 0 and sBuff == nil;
        local hideThis = unitsMissingAuraCount == 0 and sBuff ~= nil and sBuff["show"];
        local updateThis = unitsMissingAuraCount ~= 0 and sBuff ~= nil and (aura_env.lastIcon ~= sBuff.icon or report ~= sBuff.name);
        aura_env.runSoon = false;
        if (hideThis) then
            s["buff"] = {
                ["show"] = false,
                ["changed"] = true,
            }
            return true;
        elseif (initState or updateThis) then
            s["buff"] = {
                ["show"] = true,
                ["changed"] = true,
                ["name"] = report,
                ["icon"] = aura_env.lastIcon,
                ["missing"] = unitsMissingAuraCount,
            }
            return true;
        end
    end
end

