function(s, e, ...)
    -- CLEU:UNIT_DIED, CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_DAMAGE, CLEU:SWING_DAMAGE, PLAYER_ENTERING_WORLD, OC_SPLITS_UPDATE, OC_SPLITS_FORCE_RESET, OC_SPLITS_FORCE_RESET_RAID, OC_SPLITS_NEW_AREA, CHAT_MSG_MONSTER_EMOTE
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "UNIT_DIED" and aura_env.runLoaded and aura_env.runStarted) then
            -- Update State
            local destGUID = select(8, ...);
            local destId = aura_env.getNpcIdFromGUID(destGUID)
            local key = aura_env.zoneTbl["interactables"][destId]
            
            if (key ~= nil) then
                if (aura_env.currentRun["bossIds"][destId]) then
                    aura_env.currentRun["bosses"][key]["current"] = 1;
                    aura_env.currentRun["bosses"][key]["completeTime"] = GetTime();
                elseif (aura_env.currentRun["trashIds"][destId]) then
                    aura_env.currentRun["trash"][key]["current"] = aura_env.currentRun["trash"][key]["current"] + 1;
                end
                aura_env.backupCurrentRun(aura_env.currentRun);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        elseif (aura_env.runLoaded and not aura_env.runStarted) then
            -- Get SourceGUID and DestGUID, Check if it Qualifies, If it is -> Start Timer
            local sourceGUID = select(4, ...);
            local sourceId = aura_env.getNpcIdFromGUID(sourceGUID)
            
            local destGUID = select(8, ...);
            local destId = aura_env.getNpcIdFromGUID(destGUID)
            
            if (aura_env.zoneTbl["starters"][sourceId] ~= nil or aura_env.zoneTbl["starters"][destId] ~= nil) then
                local validStart = true;
                if (subEvent == "SPELL_AURA_APPLIED") then
                    local spellId = select(12, ...);
                    if (aura_env.bannedSpells[spellId] ~= nil) then
                        validStart = false;
                    end
                end
                if (validStart) then
                    aura_env.runStarted = true;
                    aura_env.currentRun["startTime"] = GetTime();
                    WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
                end
            end
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        local isInitialLogin = select(1, ...);
        local isReloadingUi = select(2, ...);
        local genuine = isInitialLogin ~= nil;
        local zoneId = C_Map.GetBestMapForUnit("player");
        if (genuine) then
            local freshZone = not isInitialLogin and not isReloadingUi;
            if (freshZone and not UnitIsGhost("player")) then
                -- Setup Fresh State
                -- Ask For Current Run From Others
                aura_env.setupRunState(zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            else
                -- Login / Reload
                -- Check Saved Cache for CurrentRun If Valid Zone
                -- Wipe Saved Cache for CurrentRun If Invalid Zone
                -- Ask For Current Run From Others
                aura_env.setupRunState(zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        else
            -- Closing WA's
            -- Load from Saved Cache
            if (aura_env.loadZone(zoneId) ~= nil) then
                aura_env.setupRunState(zoneId, false);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "CHAT_MSG_MONSTER_EMOTE") then
        local text = select(1, ...);
        if (text ~= nil and aura_env.runLoaded and aura_env.runStarted) then
            if (aura_env.zoneTbl["zoneId"] == 332 and aura_env.currentRun["special"]["console"] ~= nil and text == aura_env.zoneTbl["special"]["console"]["emote"]) then -- Is SSC
                aura_env.currentRun["special"]["console"]["current"] = aura_env.currentRun["special"]["console"]["current"] + 1;
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
            end
        end
    elseif (e == "OC_SPLITS_NEW_AREA") then
        local run = select(1, ...);
        if (run ~= nil and not UnitIsGhost("player")) then
            local zoneId = C_Map.GetBestMapForUnit("player");
            aura_env.setupRunState(zoneId, false);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", false);
        end
    elseif (e == "OC_SPLITS_FORCE_RESET") then
        local run = select(1, ...);
        if (run ~= nil) then
            local zoneId = C_Map.GetBestMapForUnit("player");
            aura_env.setupRunState(zoneId, true);
            WeakAuras.ScanEvents("OC_SPLITS_UPDATE", true);
        end
    elseif (e == "OC_SPLITS_FORCE_RESET_RAID") then
        -- Send Data Event To Raid for OC_SPLITS_FORCE_RESET
    elseif (e == "OC_SPLITS_UPDATE") then
        local forced = select(1, ...);
        if (forced ~= nil) then
            if (forced) then
                for k, v in pairs(s) do
                    s[key] = { ["show"] = false, ["changed"] = true };
                end
            end
            if (aura_env.runLoaded) then
                -- Make sure this isn't from WA's Closing
                -- Error After Force Reset
                local curRun = aura_env.currentRun;
                local complete = true;

                for key, info in pairs(curRun["special"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local specialTbl = aura_env.zoneTbl["special"][key];
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1,
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = specialTbl["displayId"],
                            ["displayTime"] = bTime,
                            ["isPositive"] = false,
                            ["isNegative"] = false,
                            ["isTimer"] = false,
                            ["isBoss"] = false,
                            ["isTrash"] = false,
                            ["isSpecial"] = true,
                        } 
                    end
                end
                
                for key, info in pairs(curRun["bosses"]) do
                    if (s[key] == nil or info["current"] ~= s[key]["value"]) then
                        local bossTbl = aura_env.zoneTbl["bosses"][key];
                        local bTime = "?"
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1 + curRun["totalSpecials"],
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = bossTbl["displayId"],
                            ["isTimer"] = false,
                            ["isBoss"] = true,
                            ["isTrash"] = false,
                            ["isSpecial"] = false,
                        } 
                        
                        if (info["current"] == 1) then
                            local duration = info["completeTime"] - curRun["startTime"];
                            bTime = string.format("%s", aura_env.timeToString(duration));
                            s[key]["isPositive"] = true;
                            
                            if (aura_env.splits["bosses"] ~= nil) then
                                local completeTime = aura_env.splits["bosses"][key]
                                if (duration > completeTime) then
                                    s[key]["isPositive"] = false;
                                    s[key]["isNegative"] = true;
                                    bTime = string.format("%s (-%s)", bTime, aura_env.timeToString(duration - completeTime));
                                else
                                    bTime = string.format("%s (+%s)", bTime, aura_env.timeToString(completeTime - duration));
                                end
                            end
                            
                            s[key]["displayTime"] = bTime;
                        end
                    end

                    if (info["current"] < 1) then
                        complete = false;
                    end
                end
                
                for key, info in pairs(curRun["trash"]) do
                    local trashTbl = aura_env.zoneTbl["trash"][key];
                    -- aura_env.config.hideCompleteTrash
                    -- if (info["current"] >= info["total"]) then
                    -- Will need to handle any problems with order (does it matter if we skip, ex) 1 -> 2 -> 4
                    if (aura_env.config.hideCompleteTrash and info["current"] >= info["total"]) then
                        s[key] = {
                            ["show"] = false,
                            ["changed"] = true,
                        } 
                    else
                        complete = false;
                        s[key] = {
                            ["show"] = true,
                            ["changed"] = true,
                            ["progressType"] = "static",
                            ["name"] = info["name"],
                            ["index"] = info["order"] + 1 + curRun["totalBosses"] + curRun["totalSpecials"],
                            ["value"] = info["current"],
                            ["total"] = info["total"],
                            ["displayId"] = trashTbl["displayId"],
                            ["isTimer"] = false,
                            ["isBoss"] = false,
                            ["isTrash"] = true,
                            ["isSpecial"] = false,
                        } 
                    end
                end

                if (complete and curRun["endTime"] == nil) then
                    aura_env.endRun();
                end

                if (s["timer"] == nil or s["timer"]["progressType"] == nil
                        or (s["timer"]["value"] == 0 and curRun["startTime"] ~= nil) 
                        or (s["timer"]["progressType"] == "timed" and curRun["endTime"] ~= nil)
                    ) then
                    s["timer"] = {
                        ["show"] = true,
                        ["changed"] = true,
                        ["index"] = 1,
                        ["name"] = aura_env.zoneTbl["zoneName"],
                        ["displayId"] = aura_env.zoneTbl["zoneIcon"],
                        ["icon"] = "Interface\\AddOns\\OverclockTools\\Assets\\logo.tga",
                        ["isTimer"] = true,
                        ["isBoss"] = false,
                        ["isTrash"] = false,
                        ["isSpecial"] = false,
                    }
                    
                    if (curRun["startTime"] == nil or curRun["endTime"] ~= nil) then
                        s["timer"]["progressType"] = "static";
                        if (curRun["startTime"] == nil) then
                            s["timer"]["value"] = 0;
                            s["timer"]["total"] = 60*60;
                            -- Get End Time From Splits
                            s["timer"]["startFormatted"] = "00:00";
                            -- Calculate From End Time
                            s["timer"]["endFormatted"] = "60:00";
                        else
                            local runTime = curRun["endTime"] - curRun["startTime"];
                            local runTimeFormatted = aura_env.timeToString(runTime);
                            -- If Splits are available, total and endFormatted should be based on splits
                            s["timer"]["value"] = runTime;
                            s["timer"]["total"] = runTime;
                            s["timer"]["startFormatted"] = runTimeFormatted;
                            s["timer"]["endFormatted"] = runTimeFormatted;
                        end
                    else
                        local endTime = 60 * 60;
                        if (aura_env.splits["runTime"] ~= nil) then
                            endTime = aura_env.splits["runTime"];
                        end

                        s["timer"]["progressType"] = "timed";
                        s["timer"]["autoHide"] = false;
                        s["timer"]["startTime"] = curRun["startTime"];
                        s["timer"]["lastUpdate"] = nil;
                        s["timer"]["formatted"] = aura_env.timeToString(GetTime() - curRun["startTime"]);
                        s["timer"]["expirationTime"] = curRun["startTime"] + endTime;
                        s["timer"]["duration"] = endTime;
                        -- Render End Time in Formatted if Available from Splits
                        -- additionalProgress when it goes over?
                    end
                end
            else
                for k, info in pairs(s) do
                    s[k] = { ["show"] = false, ["updated"] = true };
                end
            end    

            return true;
        end
    end
end

