function(s, e, ...)
    -- CLEU:UNIT_DIED, CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_DAMAGE, CLEU:SWING_DAMAGE
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "UNIT_DIED" and aura_env.runLoaded and aura_env.runStarted) then
            -- Update State
            -- Possibly End Run
        elseif (aura_env.runLoaded and not aura_env.runStarted) then
            -- Get SourceGUID and DestGUID, Check if it Qualifies, If it is -> Start Timerw
        end
    elseif (e == "PLAYER_ENTERING_WORLD") then
        local isInitialLogin = select(1, ...);
        local isReloadingUi = select(2, ...);
        local genuine = isInitialLogin ~= nil;
        local zoneId = C_Map.GetBestMapForUnit("player");
        if (genuine) then
            local freshZone = not isInitialLogin and not isReloadingUi;
            if (freshZone) then
                -- Setup Fresh State
                -- Ask For Current Run From Others
            else
                -- Login / Reload
                -- Check Saved Cache for CurrentRun If Valid Zone
                -- Wipe Saved Cache for CurrentRun If Invalid Zone
                -- Ask For Current Run From Others
            end
        else
            -- Closing WA's
            -- Load from Saved Cache
            if (aura_env.loadZone(zoneId) ~= nil) then
                aura_env.setupRunState(zoneId);
                WeakAuras.ScanEvents("OC_SPLITS_UPDATE", true);
            end
        end
    elseif (e == "OC_SPLITS_UPDATE") then
        local run = select(1, ...);
        if (run and aura_env.runLoaded) then
            -- Make sure this isn't from WA's Closing
            local curRun = aura_env.currentRun;
            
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
                
            }
            
            if (curRun["startTime"] == nil or curRun["endTime"] ~= nil) then
                s["timer"]["progressType"] = "static";
                if (curRun["startTime"] == nil) then
                    s["timer"]["value"] = 0;
                    s["timer"]["total"] = 60*60;
                    s["timer"]["startFormatted"] = "00:00";
                    s["timer"]["endFormatted"] = "60:00";
                else
                    local runTime = curRun["endTime"] - curRun["startTime"];
                    local runTimeFormatted = aura_env.timeToString(runTime);
                    s["timer"]["value"] = runTime;
                    s["timer"]["total"] = runTime;
                    s["timer"]["startFormatted"] = runTimeFormatted;
                    s["timer"]["endFormatted"] = runTimeFormatted;
                    
                end
            else
                -- progressType = timed, autoHide = false
                -- additionalProgress when it goes over?
            end
            
            for key, info in pairs(curRun["bosses"]) do
                local bossTbl = aura_env.zoneTbl["bosses"][key];
                local time = "?"
                s[key] = {
                    ["show"] = true,
                    ["changed"] = true,
                    ["progressType"] = "static",
                    ["name"] = info["name"],
                    ["index"] = info["order"] + 1,
                    ["value"] = info["current"],
                    ["total"] = info["total"],
                    ["displayId"] = bossTbl["displayId"],
                    ["displayTime"] = time,
                    ["isPositive"] = false,
                    ["isNegative"] = false,
                    ["isTimer"] = false,
                    ["isBoss"] = true,
                    ["isTrash"] = false,
                } 
                
                if (info["current"] == 1) then
                    local duration = info["completeTime"] - curRun["startTime"];
                    time = string.format("%s", aura_env.timeToString(duration));
                    s[key]["isPositive"] = true;
                    
                    if (aura_env.splits["bosses"] ~= nil) then
                        local completeTime = aura_env.splits["bosses"][key]
                        if (duration > completeTime) then
                            s[key]["isPositive"] = false;
                            s[key]["isNegative"] = true;
                            time = string.format("%s (-%s)", time, aura_env.timeToString(duration - completeTime));
                        else
                            time = string.format("%s (+%s)", time, aura_env.timeToString(completeTime - duration));
                        end
                    end
                    
                    s[key]["displayTime"] = time;
                end
            end
            
            for key, info in pairs(curRun["trash"]) do
                local trashTbl = aura_env.zoneTbl["trash"][key];
                -- aura_env.config.hideCompleteTrash
                -- if (info["current"] >= info["total"]) then
                -- Will need to handle any problems with order (does it matter if we skip, ex) 1 -> 2 -> 4
                if (aura_env.config.hideCompleteTrash and info["current"] >= info["total"]) then
                    s[key] = {
                        ["show"] = true,
                        ["changed"] = true,
                    } 
                else
                    s[key] = {
                        ["show"] = true,
                        ["changed"] = true,
                        ["progressType"] = "static",
                        ["name"] = info["name"],
                        ["index"] = info["order"] + 1 + curRun["totalBosses"],
                        ["value"] = info["current"],
                        ["total"] = info["total"],
                        ["displayId"] = trashTbl["displayId"],
                        ["isTimer"] = false,
                        ["isBoss"] = false,
                        ["isTrash"] = true,
                    } 
                end
            end
            
            return true;
        end
    end
end

