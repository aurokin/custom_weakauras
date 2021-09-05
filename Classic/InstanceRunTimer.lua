-- Trigger [COMBAT_LOG_EVENT_UNFILTERED, CHAT_MSG_ADDON, PLAYER_REGEN_DISABLED, PLAYER_ENTERING_WORLD, ZONE_CHANGED_NEW_AREA]
function(e, ...)
    if (e == "COMBAT_LOG_EVENT_UNFILTERED") then
        local subEvent = select(2, ...);
        
        if (subEvent == "UNIT_DIED") then
            local destGUID = select(8, ...);
            local destName = select(9, ...);
            
            if (not aura_env.mobsDeadGUIDs[destGUID] and not aura_env.bannedMobs[destName]) then
                if (not aura_env.isNameInParty(destName)) then
                    aura_env.mobsDeadGUIDs[destGUID] = true;
                    aura_env.mobsDead = aura_env.mobsDead + 1;
                    
                    if (aura_env.importantMobs[destName]) then
                        table.insert(aura_env.importantMobsDead, destName)
                        aura_env.importantMobsDeadTimers[destName] = GetTime();
                        
                        aura_env.importantMobsText = aura_env.generateImportantMobText(aura_env.importantMobsDead, aura_env.importantMobsDeadTimers, aura_env.startTime)
                    end
                    
                    if (aura_env.endMobs[destName] and aura_env.endTime == nil) then
                        aura_env.endTime = GetTime();
                    end
                end
            end
        end
    elseif (e == "PLAYER_REGEN_DISABLED") then
        if (aura_env.startTime == nil and WA_GetUnitBuff("PLAYER", "Bloodrage") == nil) then
            aura_env.sendMsg("START_TIMER", "", "");
        end
    elseif (e == "CHAT_MSG_ADDON") then
        local prefix, msg = select(1, ...);
        if (prefix == aura_env.prefix) then
            local event, msg1, msg2 = strsplit("~", msg, 3);
            
            if (event == "START_TIMER" and aura_env.startTime == nil) then
                aura_env.startTime = GetTime();
            elseif (event == "FORCE_START") then
                aura_env.resetState();
                aura_env.startTime = GetTime();
            end
        end
    else
        aura_env.resetState();
    end 
    return true;    
end

-- Custom Text [Every Frame]
function()
    if (WeakAuras.IsOptionsOpen()) then
        local str = "Starting Soon";
        if (aura_env.config.mobsDead) then
            str = string.format("%s\nMobs Dead: 0", str);
        end

        return str;
    end
    
    local str = "";
    
    str = string.format("%s%s\n", str, aura_env.generateText(aura_env.startTime, aura_env.endTime));
    
    if (aura_env.config.mobsDead) then
        str = string.format("%sMobs Dead: %d\n", str, aura_env.mobsDead);
    end
    
    if (aura_env.importantMobsText ~= "") then
        str = string.format("%s%s", str, aura_env.importantMobsText);
    end
    
    return str; 
end

-- Actions Init
-- Register Sync
aura_env.prefix = "AuroIRT1";
C_ChatInfo.RegisterAddonMessagePrefix(aura_env.prefix)

-- Constant Data
aura_env.endMobs = {
    -- Molten Core
    ["Ragnaros"] = true,
    -- Blackwing Lair
    ["Nefarian"] = true,
    -- Ahn'Qiraj
    ["C'Thun"] = true,
    -- Naxxaramas
    ["Kel'Thuzad"] = true,
    -- Live Strath
    ["Balnazzar"] = true,
    -- Dead Strath
    ["Baron Rivendare"] = true,
    -- Scholomance
    ["Darkmaster Gandling"] = true,
    -- LBRS
    ["Overlord Wyrmthalak"] = true,
    -- UBRS
    ["General Drakkisath"] = true,
    -- DM: E
    ["Alzzin the Wildshaper"] = true,
    -- DM: N
    ["King Gordok"] = true,
    -- DM: W
    ["Prince Tortheldrin"] = true,
    -- ZG
    ["Hakkar"] = true,
    -- Test
    ["Mangy Wolf"] = true,
    
};

aura_env.importantMobs = {
    -- Molten Core
    ["Lucifron"] = true,
    ["Magmadar"] = true,
    ["Gehennas"] = true,
    ["Garr"] = true,
    ["Shazzrah"] = true,
    ["Baron Geddon"] = true,
    ["Golemagg the Incinerator"] = true,
    ["Sulfuron Harbinger"] = true,
    ["Majordomo Executus"] = true,
    ["Ragnaros"] = true,
    -- Blackwing Lair
    ["Razorgore the Untamed"] = true,
    ["Vaelastrasz the Corrupt"] = true,
    ["Broodlord Lashlayer"] = true,
    ["Firemaw"] = true,
    ["Ebonroc"] = true,
    ["Flamegor"] = true,
    ["Chromaggus"] = true,
    ["Nefarian"] = true,
    -- Ahn'Qiraj
    ["The Prophet Skeram"] = true,
    ["Vem"] = true,
    ["Battleguard Sartura"] = true,
    ["Fankriss the Unyielding"] = true,
    ["Viscidus"] = true,
    ["Princess Huhuran"] = true,
    ["Emperor Vek'nilash"] = true,
    ["Ouro"] = true,
    ["C'Thun"] = true,
    -- Naxxaramas
    ["Anub'Rekhan"] = true,
    ["Grand Widow Faerlina"] = true,
    ["Maexxna"] = true,
    ["Noth the Plaguebringer"] = true,
    ["Heigan the Unclean"] = true,
    ["Loatheb"] = true,
    ["Instructor Razuvious"] = true,
    ["Gothik the Harvester"] = true,
    ["The Four Horsemen"] = true,
    ["Patchwerk"] = true,
    ["Grobbulus"] = true,
    ["Gluth"] = true,
    ["Thaddius"] = true,
    ["Sapphiron"] = true,
    ["Kel'Thuzad"] = true,
    -- Live Strath
    ["Fras Siabi"] = true,
    ["Skul"] = true,
    ["Hearthsinger Forresten"] = true,
    ["The Unforgiven"] = true,
    ["Postmaster Malown"] = true,
    ["Timmy the Cruel"] = true,
    ["Malor the Zealous"] = true,
    ["Cannon Master Willey"] = true,
    ["Crimson Hammersmith"] = true,
    ["Archivist Galford"] = true,
    ["Balnazzar"] = true,
    -- UD Strath
    ["Magistrate Barthilas"] = true,
    ["Stonespine"] = true,
    ["Nerub'enkan"] = true,
    ["Black Guard Swordsmith"] = true,
    ["Maleki the Pallid"] = true,
    ["Baroness Anastari"] = true,
    ["Ramstein the Gorger"] = true,
    ["Baron Rivendare"] = true,
    -- Scholomance
    ["Kirtonos the Herald"] = true,
    ["Jandice Barov"] = true,
    ["Rattlegore"] = true,
    ["Marduk Blackpool"] = true,
    ["Vectus"] = true,
    ["Ras Frostwhisper"] = true,
    ["Instructor Malicia"] = true,
    ["Doctor Theolen Krastinov"] = true,
    ["Lorekeeper Polkelt"] = true,
    ["The Ravenian"] = true,
    ["Lord Alexei Barov"] = true,
    ["Lady Illucia Barov"] = true,
    ["Darkmaster Gandling"] = true,
    -- LBRS
    ["Highlord Omokk"] = true,
    ["Shadow Hunter Vosh'gajin"] = true,
    ["War Master Voone"] = true,
    ["Mother Smolderweb"] = true,
    ["Urok Doomhowl"] = true,
    ["Quartermaster Zigris"] = true,
    ["Gizrul the Slavener"] = true,
    ["Halycon"] = true,
    ["Overlord Wyrmthalak"] = true,
    -- UBRS
    ["Pyroguard Emberseer"] = true,
    ["Warchief Rend Blackhand"] = true,
    ["Gyth"] = true,
    ["The Beast"] = true,
    ["General Drakkisath"] = true,
    -- DM: E
    ["Pusillin"] = true,
    ["Lethtendris"] = true,
    ["Hydrospawn"] = true,
    ["Zevrim Thornhoof"] = true,
    ["Alzzin the Wildshaper"] = true,
    -- DM: N
    ["Guard Mol'dar"] = true,
    ["Stomper Kreeg"] = true,
    ["Guard Fengus"] = true,
    ["Guard Slip'kik"] = true,
    ["Captain Kromcrush"] = true,
    ["Cho'Rush the Observer"] = true,
    ["King Gordok"] = true,
    -- DM: W
    ["Tendris Warpwood"] = true,
    ["Magister Kalendris"] = true,
    ["Tsu'zee"] = true,
    ["Illyanna Ravenoak"] = true,
    ["Immol'thar"] = true,
    ["Prince Tortheldrin"] = true,
    ["Lord Hel'nurath"] = true,
}

aura_env.bannedMobs = {
    ["Adder"] = true,
    ["Bettle"] = true,
    ["Biletoad"] = true,
    ["Black Rat"] = true,
    ["Cat"] = true,
    ["Core Rat"] = true,
    ["Cow"] = true,
    ["Deeprun Rat"] = true,
    ["Deer"] = true,
    ["Dig Rat"] = true,
    ["Dog"] = true,
    ["Fang"] = true,
    ["Fawn"] = true,
    ["Fire Beetle"] = true,
    ["Fluffy"] = true,
    ["Frog"] = true,
    ["Gazelle"] = true,
    ["Hare"] = true,
    ["Horse"] = true,
    ["Huge Toad"] = true,
    ["Plagued Insect"] = true,
    ["Plagued Maggot"] = true,
    ["Plagued Rat"] = true,
    ["Plagued Slime"] = true,
    ["Rabbit"] = true,
    ["Rat"] = true,
    
};

-- State
aura_env.startTime = nil;
aura_env.endTime = nil;
aura_env.mobsDead = 0;
aura_env.mobsDeadGUIDs = {};
aura_env.importantMobsDead = {};
aura_env.importantMobsDeadTimers = {};
aura_env.importantMobsText = "";

-- State Functions
aura_env.resetState = function()
    aura_env.startTime = nil;
    aura_env.endTime = nil;
    aura_env.mobsDead = 0;
    aura_env.mobsDeadGUIDs = {};
    aura_env.importantMobsDead = {};
    aura_env.importantMobsDeadTimers = {};
    aura_env.importantMobsText = "";
end

-- Mob Functions
aura_env.isNameInParty = function(name)
    for unit in WA_IterateGroupMembers() do
        if name == UnitName(unit) then
            return true;
        end
    end 
    
    return false;
end

-- Message Function
aura_env.sendMsg = function(event, msg1, msg2)
    local sendableMsg = string.format("%s~%s~%s", event, msg1, msg2);
    local channel = nil;
    
    if (UnitInRaid("player") ~= nil) then
        channel = "RAID";
    elseif (UnitInParty("player") ~= nil) then
        channel = "PARTY"; 
    end
    
    if (channel ~= nil) then
        C_ChatInfo.SendAddonMessage(aura_env.prefix, sendableMsg, channel)
    end
end

-- Text Functions
aura_env.generateTime = function(timeElapsed, showMS)
    if (showMS) then
        return aura_env.secsToTimeMS(timeElapsed)
    else
        return aura_env.secsToTime(timeElapsed)
    end
end

aura_env.generateText = function(startTime, endTime)
    if (startTime ~= nil) then
        if (endTime == nil) then
            endTime = GetTime(); 
        end
        
        return aura_env.generateTime(endTime - startTime, aura_env.config.ms);
    else
        -- Run hasn't started
        return "Starting Soon";
    end
end

aura_env.generateImportantMobText = function(importantMobsDead, importantMobsDeadTimers, startTime)
    local str = "";
    
    if (aura_env.config.importantMobs) then
        for _, name in ipairs(importantMobsDead) do
            local timeKilled = importantMobsDeadTimers[name];
            if (timeKilled ~= nil) then
                local timeStr = aura_env.generateTime(timeKilled - startTime, aura_env.config.ms);
                str = string.format("%s%s - %s\n", str, name, timeStr);
            end
        end
    end
    
    return str;
end

-- Time Functions
aura_env.secondsToTime = function(seconds)
    local min = math.floor(seconds/60);
    local sec = seconds - (min * 60);
    return min, sec;
end

aura_env.formatTimeNoMS = function(time)
    if (time < 10) then
        time = string.format("0%d", time);
    else
        time = string.format("%d", time);
    end
    return time;
end

aura_env.formatTimeMS = function(time)
    if (time < 10) then
        time = string.format("0%.3f", time);
    else
        time = string.format("%.3f", time);
    end
    return time;
end

aura_env.secsToTimeMS = function(secs)
    local startMin, startSec = aura_env.secondsToTime(secs);
    startMin = aura_env.formatTimeNoMS(startMin);
    startSec = aura_env.formatTimeMS(startSec);
    return startMin .. ":" .. startSec;
end

aura_env.secsToTime = function(secs)
    local startMin, startSec = aura_env.secondsToTime(secs);
    startMin = aura_env.formatTimeNoMS(startMin);
    startSec = aura_env.formatTimeNoMS(startSec);
    return startMin .. ":" .. startSec;
end

