aura_env.zones = {
    -- SSC
    [332] = {
        ["zoneName"] = "SSC",
        ["zoneIcon"] = 17751,
        ["special"] = {
            ["console"] = {
                ["displayId"] = 17751,
                ["name"] = "Consoles",
                ["amount"] = 5,
                ["order"] = 1,
                ["emote"] = "You hear the sound of giant gears churning to life below the depths..."
            }
        },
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
            [21217] = true, -- Lurker
            [21216] = true, -- Hydross
            -- Need Stuff from Shatter Pack
            -- Need Stuff from Tide Pack
        },
        ["version"] = 1,
    },
    -- TK
    [334] = {
        ["zoneName"] = "TK",
        ["zoneIcon"] = 135739,
        ["special"] = {},
        ["bosses"] = {
            ["solarian"] = {
                ["id"] = 18805,
                ["displayId"] = 18239,
                ["name"] = "High Astromancer Solarion",
                ["order"] = 1,
            },
            ["alar"] = {
                ["id"] = 19514,
                ["displayId"] = 18945,
                ["name"] = "Al'ar",
                ["order"] = 2,
            },
            ["void"] = {
                ["id"] = 19516,
                ["displayId"] = 18951,
                ["name"] = "Void Reaver",
                ["order"] = 3,
            },
            ["kael"] = {
                ["id"] = 19622,
                ["displayId"] = 20023,
                ["name"] = "Kael'thas Sunstrider",
                ["order"] = 4,
            },
        },
        ["trash"] = {
            ["legionnaire"] = {
                ["ids"] = {
                    [20031] = true,
                },
                ["name"] = "Bloodwarder Legionnaire",
                ["amount"] = 11,
                ["order"] = 1,
                ["displayId"] = 19386,
            },
            ["vindicator"] = {
                ["ids"] = {
                    [20032] = true,
                },
                ["name"] = "Bloodwarder Vindicator",
                ["amount"] = 3,
                ["order"] = 2,
                ["displayId"] = 19388,
            },
            ["squire"] = {
                ["ids"] = {
                    [20036] = true,
                },
                ["name"] = "Bloodwarder Squire",
                ["amount"] = 12,
                ["order"] = 3,
                ["displayId"] = 19394,
            },
            ["falconer"] = {
                ["ids"] = {
                    [20037] = true,
                },
                ["name"] = "Tempest Falconer",
                ["amount"] = 4,
                ["order"] = 4,
                ["displayId"] = 19398,
            },
            ["hawk"] = {
                ["ids"] = {
                    [20039] = true,
                },
                ["name"] = "Phoenix-Hawk",
                ["amount"] = 4,
                ["order"] = 5,
                ["displayId"] = 19299,
            },
            ["devastator"] = {
                ["ids"] = {
                    [20040] = true,
                },
                ["name"] = "Crystalcore Devastator",
                ["amount"] = 4,
                ["order"] = 6,
                ["displayId"] = 19410,
            },
            ["sentinel"] = {
                ["ids"] = {
                    [20041] = true,
                },
                ["name"] = "Crystalcore Sentinel",
                ["amount"] = 10,
                ["order"] = 7,
                ["displayId"] = 19300,
            },
            ["lord"] = {
                ["ids"] = {
                    [20046] = true,
                },
                ["name"] = "Astromancer Lord",
                ["amount"] = 1,
                ["order"] = 8,
                ["displayId"] = 19423,
            },
            ["scryer"] = {
                ["ids"] = {
                    [20045] = true,
                },
                ["name"] = "Nether Scryer",
                ["amount"] = 2,
                ["order"] = 9,
                ["displayId"] = 19474,
            },
            ["mage"] = {
                ["ids"] = {
                    [20047] = true,
                },
                ["name"] = "Crimson Hand Battle Mage",
                ["amount"] = 4,
                ["order"] = 10,
                ["displayId"] = 19499,
            },
        },
        ["starters"] = {
            [20034] = true, -- Star Scryer
            [20032] = true, -- Bloodwarder Vindicator
            [20031] = true, -- Bloodwarder Legionnaire
            [20033] = true, -- Astromancer
            [20036] = true, -- Bloodwarder Squire
            [20035] = true, -- Bloodwarder Marshal
        },
        ["version"] = 1,
    }
}

aura_env.bannedSpells = {
    [35915] = true, -- Molten Armor
    [14325] = true, -- Hunter's Mark
    [25596] = true, -- Mind Soothe
    [26995] = true, -- Soothe Animal
    [10909] = true, -- Mind Vision
    [37935] = true, -- Cleaning Field
}

local enhanceZones = function(zones)
    for zoneId, info in pairs(zones) do
        info["zoneId"] = zoneId;
        info["interactables"] = {};

        if (zoneId == 334 and aura_env.config.tk.bossesOnly) then
            info["trash"] = {};
        end
        
        for key, bossInfo in pairs(info["bosses"]) do
            info["interactables"][bossInfo["id"]] = key;
        end

        for key, trashInfo in pairs(info["trash"]) do
            for trashId, _ in pairs(trashInfo["ids"]) do
                info["interactables"][trashId] = key;
            end
        end

        if (zoneId == 332 and aura_env.config.ssc.bossStart) then
            local bossIds = {};
            for key, bossInfo in pairs(info["bosses"]) do
                bossIds[bossInfo["id"]] = true;
            end
            info["starters"] = bossIds;
        end
    end
end
enhanceZones(aura_env.zones);

local octPresent = OverclockTools ~= nil and OverclockTools.Constants ~= nil and OverclockTools.Constants.Version >= 5;
local baseKey = "ocSplits";
local currentRunKey = string.format("%s-curRun", baseKey);
local currentZoneKey = string.format("%s-curZone", baseKey);
local splitsKey = string.format("%s-splits", baseKey);

aura_env.resetState = function(octReset)
    aura_env.runStarted = false;    
    aura_env.runLoaded = false;
    aura_env.currentRun = {};
    aura_env.zoneTbl = {};
    aura_env.splits = {};

    if (octReset and octPresent) then
        OverclockTools.WeakAuras.SaveData(currentRunKey, nil);
        OverclockTools.WeakAuras.SaveData(currentZoneKey, nil);
    end
end
aura_env.resetState(false);

aura_env.timeToString = function(t)
    local tFloor = math.floor(t/60);
    local mins = string.format("%d", tFloor);
    if (tFloor < 10) then
        mins = string.format("0%d", tFloor);
    end
    local seconds = t - (tFloor * 60);
    if (seconds < 10) then
        seconds = string.format("0%d", seconds);
    else
        seconds = string.format("%d", seconds);
    end
    return string.format("%s:%s", mins, seconds); 
end

aura_env.loadZone = function(zoneId)
    return aura_env.zones[zoneId];    
end

aura_env.setupRunState = function(zoneId, forced)
    local zoneTbl = aura_env.loadZone(zoneId);
    if (zoneTbl ~= nil) then
        local backupLoaded = false;
        aura_env.resetState(false);

        if (octPresent and not forced) then
            local run = OverclockTools.WeakAuras.GetData(currentRunKey);
            local zone = OverclockTools.WeakAuras.GetData(currentZoneKey);

            if (run ~= nil and zone ~= nil and zone["zoneId"] == zoneId) then
                backupLoaded = true;
                aura_env.currentRun = run;
                aura_env.zoneTbl = zone;
                aura_env.loadSplits(zoneId);
                aura_env.runLoaded = true;
            end
        end

        if (not backupLoaded) then
            local t = {
                ["startTime"] = nil,
                ["endTime"] = nil,
                ["bosses"] = {},
                ["trash"] = {},
                ["special"] = {},
                ["bossIds"] = {},
                ["trashIds"] = {},
                ["totalBosses"] = 0,
                ["totalSpecials"] = 0,
            };

            for key, info in pairs(zoneTbl["special"]) do
                t["special"][key] = {
                    ["name"] = info["name"],
                    ["order"] = info["order"],
                    ["current"] = 0,
                    ["total"] = info["amount"],
                }

                t["totalSpecials"] = t["totalSpecials"] + 1;
            end
            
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

            if (octPresent) then
                OverclockTools.WeakAuras.SaveData(currentRunKey, t);
                OverclockTools.WeakAuras.SaveData(currentZoneKey, zoneTbl);
                aura_env.loadSplits(zoneId);
            end
        end
        return true;
    else
        -- Probably should force reset if your in a valid zone, and the instance id is different
        -- Maybe reset local state here, force reset if your in valid zone and id doesn't match (and setup new state)
        aura_env.resetState(true);
        return false;
    end
end

aura_env.loadSplits = function(zoneId)
    if (octPresent) then
        local splits = OverclockTools.WeakAuras.GetData(splitsKey);
        if (splits ~= nil and splits[zoneId] ~= nil) then
            aura_env.splits = splits[zoneId];
        end
    end
end

aura_env.backupCurrentRun = function(run)
    if (octPresent) then
        OverclockTools.WeakAuras.SaveData(currentRunKey, run);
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
            
            splits["bosses"][key] = info["completeTime"] - curRun["startTime"];
        end
        
        for key, info in pairs(curRun["trash"]) do
            if (info["current"] < info["total"]) then
                complete = false;
                break;
            end
        end
        
        if (complete and octPresent and (aura_env.splits["runTime"] == nil or aura_env.splits["runTime"] > splits["runTime"])) then
            -- Save Backup
            local splitsDb = OverclockTools.WeakAuras.GetData(splitsKey);
            if (splitsDb == nil) then
                splitsDb = {};
            end
            splitsDb[aura_env.zoneTbl["zoneId"]] = splits;
            OverclockTools.WeakAuras.SaveData(splitsKey, splitsDb);
        end 
    end
    
end 

aura_env.getNpcIdFromGUID = function(guid)
    if (type(guid) == "string") then
        local guidTbl = { strsplit("-", guid) }
        if (guidTbl[6] ~= nil) then
            local npcId = tonumber(guidTbl[6]);
            if (npcId ~= nil) then
                return npcId;
            end
        end
    end

    return 0;
end