-- Trigger
function(s, e, ...)
    -- UNIT_SPELLCAST_SUCCEEDED, CLEU:SPELL_AURA_APPLIED:SPELL_AURA_REMOVED:UNIT_DIED, PLAYER_ENTERING_WORLD, GROUP_ROSTER_UPDATE, CHARACTER_POINTS_CHANGED, SCAN_BSHOUT, SCAN_BSHOUT_RANGE_CHECK
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        
        if (subEvent == "SPELL_AURA_APPLIED" or subEvent == "SPELL_AURA_REMOVED") then
            -- Scan 0.2 SPELL ID Matched
            local spellName = select(13, ...);
            
            if (aura_env.spells[spellName] ~= nil) then
                aura_env.setupRun();
            end
        elseif (subEvent == "UNIT_DIED") then
            -- Scan 0.2
            aura_env.setupRun();
        end
    elseif (e == "UNIT_SPELLCAST_SUCCEEDED") then
        local spellId = select(3, ...);
        if (spellId and aura_env.spellIds[spellId]) then
            local spellName = aura_env.spellIdToName(spellId);
            local unit = select(1, ...);
            if (unit == "player") then
                aura_env.lastCast = spellName;
                aura_env.lastIcon = aura_env.icon();
            end
            aura_env.setupRun();
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        -- Scan 0.2        
        aura_env.setupRun();
    elseif (e == "GROUP_ROSTER_UPDATE") then
        -- Scan 0.2
        aura_env.setupRun();
    elseif (e == "CHARACTER_POINTS_CHANGED") then
        local run = select(1, ...);
        if (run ~= nil) then
            aura_env.shoutRange = aura_env.getShoutRange();
        end
    elseif (e == "SCAN_BSHOUT_RANGE_CHECK" and aura_env.numInParty() > 1) then
        WeakAuras.ScanEvents("SCAN_BSHOUT", true);
    elseif (e == "SCAN_BSHOUT") then
        local isRangeCheck = select(1, ...);
        local unitsViable = 0;
        local unitsMissingAuraCount = 0;
        local unitsMissingAura = {};
        local unitsInRange = {};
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
                    
                    if (aura_env.config.range.enabled) then
                        if (aura_env.unitInRange(unit)) then
                            unitsInRange[unit] = true;
                        end
                    else
                        unitsInRange[unit] = true;
                    end
                end
            end
        end
        aura_env.lastTriggerRun = GetTime();
        
        -- Build Text
        local unitsWithAura = unitsViable - unitsMissingAuraCount;
        local report = unitsWithAura .. "/" .. unitsViable  .. "\n";
        for k, unit in pairs(unitsMissingAura) do
            -- print(WA_ClassColorName(unit));
            if (unitsInRange[unit]) then
                report = string.format("%s%s\n", report, WA_ClassColorName(unit));
            else
                local name = UnitName(unit);
                local colorName = aura_env.outOfRangeColor:WrapTextInColorCode(name);
                report = string.format("%s%s\n", report, colorName);
            end
        end
        
        local sBuff = s["buff"];
        local initState = unitsMissingAuraCount ~= 0 and sBuff == nil;
        local hideThis = unitsMissingAuraCount == 0 and sBuff ~= nil and sBuff.show;
        local updateThis = unitsMissingAuraCount ~= 0 and sBuff ~= nil and (aura_env.lastIcon ~= sBuff.icon or report ~= sBuff.name);
        
        if (not isRangeCheck) then
            aura_env.runSoon = false;
        end
        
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

