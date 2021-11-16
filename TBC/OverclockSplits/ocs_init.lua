aura_env.zones = {
    -- SSC
    [332] = {
        ["zoneId"] = 332,
        ["zoneName"] = "SSC",
        ["zoneIcon"] = 17751,
        ["bosses"] = {
            ["lurker"] = {
                ["id"] = 21217,
                ["displayId"] = 20216,
                ["name"] = "The Lurker Below",
                ["order"] = 1,
            },
            ["hydross"] = {
                ["id"] = 21216,
                ["displayId"] = 20162,                
                ["name"] = "Hydross the Unstable",
                ["order"] = 2,
            },
            ["leo"] = {
                ["id"] = 21215,
                ["displayId"] = 20514,                
                ["name"] = "Leotheras the Blind",
                ["order"] = 3,
            },
            ["flk"] = {
                ["id"] = 21214,
                ["displayId"] = 20662,
                ["name"] = "Fathom-Lord Karathress",
                ["order"] = 4,
            },
            ["tide"] = {
                ["id"] = 21213,
                ["displayId"] = 20739,
                ["name"] = "Morogrim Tidewalker",
                ["order"] = 5,
            },
            ["vashj"] = {
                ["id"] = 21212,
                ["displayId"] = 20748,
                ["name"] = "Lady Vashj",
                ["order"] = 6,
            }
        },
        ["trash"] = {
            ["colossus"] = {
                ["ids"] = {
                    [21251] = true,
                },
                ["name"] = "Underbog Colossus",
                ["amount"] = 6,
                ["order"] = 1,
                ["displayId"] = 20812,
            },
            ["shatterer"] = {
                ["ids"] = {
                    [21301] = true,
                },
                ["name"] = "Coilfang Shatterers",
                ["amount"] = 14,
                ["order"] = 2,
                ["displayId"] = 20205,
            },
            ["tidecaller"] = {
                ["ids"] = {
                    [21229] = true,
                },
                ["name"] = "Greyheart Tidecallers",
                ["amount"] = 16,
                ["order"] = 3,
                ["displayId"] = 20640,
            },
            ["witch"] = {
                ["ids"] = {
                    [21299] = true,
                },
                ["name"] = "Coilfang Fathom-Witches",
                ["amount"] = 6,
                ["order"] = 4,
                ["displayId"] = 20641,
            },
            ["murloc"] = {
                ["ids"] = {
                    [21224] = true,
                    [21225] = true,
                    [21226] = true,
                    [21227] = true,
                    [21228] = true,
                },
                ["name"] = "Murlocs",
                ["amount"] = 20,
                ["order"] = 5,
                ["displayId"] = 5293,
            },
            ["honor"] = {
                ["ids"] = {
                    [21218] = true,
                },
                ["name"] = "Vashj'ir Honor Guards",
                ["amount"] = 6,
                ["order"] = 6,  
                ["displayId"] = 20200,              
            }
        },
        ["starters"] = {
            -- Hydross
            [21216] = true,
            -- Lurker
            [21217] = true,
            -- Tidecaller Packs
            [21229] = true, -- Need other mobs that are in tidecaller Packs
            -- Shatter Packs
            [21301] = true,
            
        },
        ["ender"] = {
            -- Lady Vashj
            [21212] = true,
        },
        ["version"] = 1,
    }   
}

aura_env.resetState = function()
    aura_env.runStarted = false;    
    aura_env.runLoaded = false;
    aura_env.currentRun = {};
    aura_env.zoneTbl = {};
    aura_env.splits = {};
end
aura_env.resetState();

aura_env.timeToString = function(t)
    local floor = math.floor(t/60);
    return string.format("%2d/%2d", floor, t - floor); 
end

aura_env.loadZone = function(zoneId)
    return aura_env.zones[zoneId];    
end

aura_env.setupRunState = function(zoneId)
    local zoneTbl = aura_env.loadZone(zoneId);
    if (zoneTbl ~= nil) then
        local t = {
            ["startTime"] = nil,
            ["endTime"] = nil,
            ["bosses"] = {},
            ["trash"] = {},
            ["bossIds"] = {},
            ["trashIds"] = {},
            ["totalBosses"] = 0,            
        };
        
        for key, info in pairs(zoneTbl["bosses"]) do
            local id = info["id"];
            t["bossIds"][id] = true;
            t["bosses"][key] = {
                ["name"] = info["name"],
                ["order"] = info["order"],
                ["current"] = 0,
                ["total"] = 1,
                ["completeTime"] = nil,
            }
            t["totalBosses"] = t["totalBosses"] + 1;
        end
        
        for key, info in pairs(zoneTbl["trash"]) do
            t["trash"][key] = {
                ["name"] = info["name"],
                ["order"] = info["order"],
                ["current"] = 0,
                ["total"] = info["amount"],                
            }
            
            for id, enabled in pairs(info["ids"]) do
                if (enabled) then
                    t["trashIds"][id] = key;
                end 
            end
        end
        
        aura_env.currentRun = t;
        aura_env.zoneTbl = zoneTbl;
        aura_env.splits = {};
        aura_env.runLoaded = true;
    end
end

aura_env.endRun = function()
    if (aura_env.runLoaded) then
        local curRun = aura_env.currentRun
        curRun["endTime"] = GetTime();
        
        local complete = true;
        
        local splits = {
            ["zoneId"] = aura_env.zoneTbl["zoneId"],
            ["bosses"] = {},
            ["runTime"] = curRun["endTime"] - curRun["startTime"],
            ["version"] = aura_env.zoneTbl["version"],
        };
        
        for key, info in pairs(curRun["bosses"]) do
            if (info["completeTime"] == nil) then
                complete = false;
                break;
            end
            
            splits["bosses"][key] = info["completeTime"]  - curRun["startTime"];
        end
        
        for key, info in pairs(curRun["trash"]) do
            if (info["current"] < info["total"]) then
                complete = false;
                break;
            end
        end
        
        if (complete and (aura_env.splits["runTime"] == nil or aura_env.splits["runTime"] > splits["runTime"])) then
            -- Save Backup
        end 
    end
    
end 

