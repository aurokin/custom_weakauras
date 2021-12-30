function(s, e, ...)
    if (e == "UNIT_THREAT_LIST_UPDATE") then
        local unit = select(1, ...);
        if (unit ~= nil) then
            local guid = UnitGUID(unit);
            local name = UnitName(unit);
            if (guid ~= nil and aura_env.recentDead[guid] == nil and not aura_env.bannedMobs[name]) then
                local isTanking, threatStatus, scaledPerc, rawPerc, rawThreat = UnitDetailedThreatSituation("player", unit);
                if (rawThreat ~= nil) then
                    local now = GetTime();
                    local miniRawThreat = aura_env.rawThreatMinify(rawThreat);
                    local maxThreatInfo = aura_env.findThreatTarget(unit);
                    local marker = aura_env.parseMarker(unit);
                    
                    local show = true;
                    
                    if (aura_env.config.ignoreThreatThreshold) then
                        show = not aura_env.hideSmallMob(name, scaledPerc, maxThreatInfo["unit"]);
                    end
                    
                    if (aura_env.config.threatThreshold and show) then
                        show = aura_env.shouldShow(scaledPerc, maxThreatInfo["rawThreatNum"], maxThreatInfo["unit"]);
                    end
                    
                    if ((aura_env.config.showFilter == 2 and not show) or aura_env.config.showFilter == 3) then
                        show = not aura_env.isTank(nil, maxThreatInfo["unit"]);
                    end
                    
                    if (show) then
                        s[guid] = {
                            show = show,
                            changed = true,
                            progressType = "static",
                            name = name,
                            mName = maxThreatInfo["name"],
                            value = scaledPerc,
                            total = 100,
                            rawPerc = rawPerc,
                            rawThreat = rawThreat,
                            marker = marker,
                            hasMarker = marker ~= "None",
                            mMarker = maxThreatInfo["marker"],
                            hasMMarker = maxThreatInfo["marker"] ~= "None",
                            miniRawThreat = miniRawThreat,
                            mMiniRawThreat = maxThreatInfo["rawThreat"],
                            unit = unit,
                            lastUpdate = now;
                        };
                        
                        if (aura_env.shouldSendAlert(scaledPerc)) then
                            aura_env.sendAlert();
                        end
                        
                    elseif (s[guid] ~= nil) then
                        s[guid] = { show = false, changed = true }
                    end
                    
                    aura_env.checkThreshold(s);
                    
                    return true;
                end
            end
            
        end
    elseif (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        if (subEvent == "UNIT_DIED") then
            local guid = select(8, ...);
            if (guid ~= nil and s[guid] ~= nil) then
                aura_env.recentDead[guid] = GetTime();
                s[guid] = { show = false, changed = true };
                return true;
            end
        end
    elseif (e == "CLEANUP_AOE_THREAT") then
        local now = GetTime();
        local updated = false;
        for guid, v in pairs(s) do
            if (s[guid]["lastUpdate"] ~= nil and s[guid]["lastUpdate"] + aura_env.config.activity < now) then
                s[guid] = { show = false, changed = true };
                updated = true;
            end
        end
        
        for guid, time in pairs(aura_env.recentDead) do
            if (time + aura_env.config.activity < now) then
                aura_env.recentDead[guid] = nil;
            end 
        end
        
        return updated;
    elseif (e == "PLAYER_REGEN_DISABLED") then
        local alertDelay = aura_env.config.alertDelay;
        local alertLength = aura_env.config.alertLength;
        
        if (alertDelay ~= 0 and alertLength > alertDelay) then
            aura_env.lastAlert = GetTime() + (alertDelay - alertLength);
        end
    end
end

