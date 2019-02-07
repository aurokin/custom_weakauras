-- Trigger [COMBAT_LOG_EVENT_UNFILTERED, ENCOUNTER_END]
function(event, ...)
  local subEvent = select(2, ...);
  local spellId = select(12, ...);
  -- Check If Event == Combat Log Event Unfiltered
  -- Check If ((Spell Aura Applied Related Event and Debuff) or Unit Died
  if (aura_env.isCombatEvent(event) and (aura_env.isDebuffEvent(subEvent, spellId) or aura_env.isDeathEvent(subEvent))) then
    -- Build Name Table If Needed
    if (aura_env.shouldWeBuildNameTable(aura_env.nameTable)) then
      aura_env.nameTable = aura_env.buildNameTable();
    end
    -- Iterate Through Raid, Table GUID For Key, Duration End For Value
    aura_env.debuffTable = aura_env.buildDebuffTable();
    -- Iterate Through Table, Sort Into New Table, Order For Key, GUID For Value
    aura_env.sortTable = aura_env.buildSortTable(aura_env.debuffTable);

    -- If the user wants frames to glow
    if (aura_env.shouldWeMakeFramesGlow()) then
        -- Unglow Previous Frames
        aura_env.stopFramesGlow(aura_env.glowTable);
        -- Build Glow Table with GUID For Key, Unit For Value
        aura_env.glowTable = aura_env.buildGlowTable(aura_env.debuffTable);
        -- Glow New Frames
        aura_env.makeFramesGlow(aura_env.glowTable);
    end

    -- Return True
    return not aura_env.tableIsEmpty(aura_env.debuffTable);
  end
end

-- Untrigger
function(event)
  -- If Encounter End
  if (aura_env.isEncounterEndEvent(event)) then
    -- Clear Tables
    aura_env.clearTables();
    -- Reset Dynamic Variables
    aura_env.resetDynamicVariables();
    return true;
  else
    return aura_env.tableIsEmpty(aura_env.debuffTable);
  end
end

-- Text [Every Frame]
function()
  -- If In Demo Mode, Return Demo For Positioning / Custom Var Purposes
  if (aura_env.shouldDemo()) then
    return aura_env.buildDemoReport();
  end
  
  local currentTime = GetTime();
  -- Check If There Is Changes and Debuff Table, Order Table, Name Table are not null
  if (aura_env.shouldUpdate(currentTime, aura_env.lastUpdate) and aura_env.tablesAreReady()) then
    -- Build String with Names in order, up to custom option limit
    aura_env.report = aura_env.buildReport(aura_env.nameTable, aura_env.sortTable, aura_env.debuffTable);
    -- Prevent Further Rebuilding Till Next Update
    aura_env.lastUpdate = currentTime;
  end
  -- Return Report
  return aura_env.report;
end

-- Init

-- Static Variables
aura_env.spellId = 289383; -- Chaotic Displacement
-- aura_env.spellId = 287072; -- Liquid Gold
-- aura_env.spellId = 284168; -- Shrunk!
-- aura_env.spellId = 286105; -- Tampering
aura_env.iconId = select(3, GetSpellInfo(aura_env.spellId));
aura_env.spellName = select(1, GetSpellInfo(aura_env.spellId));
-- aura_env.config.lines is how many players we will print
-- aura_env.config.glow if we should make frames glow

-- Dynamic Variables
aura_env.report = "";
aura_env.lastUpdate = nil;

-- Events
aura_env.combatLogEvent = "COMBAT_LOG_EVENT_UNFILTERED";
aura_env.unitDiedEvent = "UNIT_DIED";
aura_env.encounterEndEvent = "ENCOUNTER_END";
aura_env.combatLogPrefixes = { 
    ["SPELL_AURA_APPLIED"] = true,
    ["SPELL_AURA_APPLIED_DOSE"] = true,
    ["SPELL_AURA_REMOVED"] = true,
    ["SPELL_AURA_REMOVED_DOSE"] = true
};

-- Tables
aura_env.nameTable = {};
aura_env.sortTable = {};
aura_env.debuffTable = {};
aura_env.glowTable = {};

-- Functions
aura_env.isCombatEvent = function(event)
    return event ~= nil and event == aura_env.combatLogEvent;
end

aura_env.isDebuffEvent = function(subEvent, spellId)
    return subEvent ~= nil 
    and spellId ~= nil 
    and aura_env.combatLogPrefixes[subEvent] ~= nil 
    and aura_env.spellId == spellId;
end

aura_env.isDeathEvent = function(subEvent)
    return subEvent ~= nil and subEvent == aura_env.unitDiedEvent;
end

aura_env.isEncounterEndEvent = function(event)
    return event ~= nil and event == aura_env.encounterEndEvent;
end

aura_env.buildDebuffTable = function()
    local debuffTable = {};
    
    -- Iterate Through Raid, Table GUID For Key, End Duration For Value
    for unit in WA_IterateGroupMembers() do
        local guid = UnitGUID(unit);
        local endDuration = select(6, WA_GetUnitDebuff(unit, aura_env.spellId));
        if (guid ~= nil and endDuration ~= nil) then
            debuffTable[guid] = endDuration;
        end
    end
    
    return debuffTable;
end

aura_env.buildSortTable = function(debuffTable)
    local sortTable = {};
    
    -- Ascending Order Sort
    local sortFunction = function(nameA, nameB)
        return nameA < nameB;
    end
    
    if (aura_env.tableIsReady(debuffTable)) then
        -- Iterate Though Table, Build New Table
        for guid in pairs(debuffTable) do
            table.insert(sortTable, guid);
        end
        
        -- Sort New Table, Order For Key, GUID For Value
        table.sort(sortTable, function(a, b)
                return sortFunction(debuffTable[a], debuffTable[b]);
        end)
    end
    
    return sortTable;
end

aura_env.buildNameTable = function()
    local nameTable = {};
    
    -- Build Name Table, GUID for Key, Name For Value
    for unit in WA_IterateGroupMembers() do
        local guid = UnitGUID(unit);
        local name = WA_ClassColorName(unit);
        if (guid ~= nil and name ~= nil) then
            nameTable[guid] = name;
        end
    end
    
    return nameTable;
end

aura_env.shouldWeBuildNameTable = function(nameTable)
    local tableIsReady = aura_env.tableIsReady(nameTable);
    if (tableIsReady) then
        return aura_env.tableIsEmpty(nameTable);
    end
    return true;
end

aura_env.buildGlowTable = function(debuffTable)
    local glowTable = {};

    for guid in pairs(debuffTable) do
        glowTable[guid] = guid;
    end

    return glowTable;
end

aura_env.shouldWeMakeFramesGlow = function()
    -- If the user has enabled the feature and the table is ready
    return aura_env.config.glow 
        and aura_env.tableIsReady(aura_env.debuffTable)
        and aura_env.tableIsReady(aura_env.glowTable);
end

aura_env.makeFramesGlow = function(glowTable)
    for guid in pairs(glowTable) do
        local frame = aura_env.GetFrame(guid);
        aura_env.makeFrameGlow(frame);
    end
end

aura_env.stopFramesGlow = function(glowTable)
    for guid in pairs(glowTable) do
        local frame = aura_env.GetFrame(guid);
        aura_env.stopFrameGlow(frame);
    end
end

aura_env.makeFrameGlow = function(frame)
    local LCG = LibStub("LibCustomGlow-1.0");
    LCG.PixelGlow_Start(frame);
end

aura_env.stopFrameGlow = function(frame)
    local LCG = LibStub("LibCustomGlow-1.0");
    LCG.PixelGlow_Stop(frame);
end

aura_env.clearTables = function()
    -- Do we need to free tables?
    aura_env.nameTable = {};
    aura_env.sortTable = {};
    aura_env.debuffTable = {};
    aura_env.glowTable = {};
end

aura_env.tableIsReady = function(tbl)
    -- Check if var is not nil and var is a table
    return tbl ~= nil and type(tbl) == "table";
end

aura_env.tablesAreReady = function()
    -- Check if each table is ready
    return aura_env.tableIsReady(aura_env.nameTable) 
        and aura_env.tableIsReady(aura_env.debuffTable) 
        and aura_env.tableIsReady(aura_env.sortTable);
end

aura_env.tableIsEmpty = function(tbl)
    -- Assumes Tbl Is A Table
    return next(tbl, nil) == nil;
end

aura_env.shouldUpdate = function(currentTime, lastUpdate)
  -- Update Every 100ms
  return lastUpdate == nil or currentTime >= lastUpdate + 0.1;
end

aura_env.buildReport = function(nameTable, sortTable, debuffTable)
    local report = aura_env.buildHeader();
    local currentTime = GetTime();
    
    -- Build String with Names in order, and debuff present up to custom option limit
    for k, v in pairs(sortTable) do
        if (tonumber(k) <= aura_env.config.lines and nameTable[v] ~= nil and debuffTable[v] ~= nil) then
            local name = nameTable[v];
            local endDuration = tonumber(debuffTable[v]);
            local durationLeft = endDuration -  currentTime;
            report = string.format("%s%s - %.1f\n", report, name, durationLeft);
        end
    end
    
    return report;
end

aura_env.buildHeader = function()
  local iconSettings = ":30:30:0:-10:48:48:4:44:4:44"
  return string.format("|T%d%s|t %s\n\n", aura_env.iconId, iconSettings, aura_env.spellName)
end

aura_env.resetDynamicVariables = function()
    aura_env.lastUpdate = nil;
    aura_env.report = "";
end

-- Demo WIP
aura_env.demoDebuffKeyTable = {
    ["A"] = 14,
    ["B"] = 13,
    ["C"] = 12,
    ["D"] = 11,
    ["E"] = 10,
    ["F"] = 9,
    ["G"] = 8,
    ["H"] = 7,
    ["I"] = 6,
    ["J"] = 5,
    ["K"] = 4,
    ["L"] = 3,
    ["M"] = 2,
    ["N"] = 1,
    ["O"] = 0.1,
}

aura_env.demoDebuffTable = {};

aura_env.demoNameTable = {
    ["A"] = WrapTextInColorCode("Auro", select(4, GetClassColor("DRUID"))),
    ["B"] = WrapTextInColorCode("Baifer", select(4, GetClassColor("MAGE"))),
    ["C"] = WrapTextInColorCode("Sensations", select(4, GetClassColor("SHAMAN"))),
    ["D"] = WrapTextInColorCode("Ugly", select(4, GetClassColor("PALADIN"))),
    ["E"] = WrapTextInColorCode("Rev", select(4, GetClassColor("DRUID"))),
    ["F"] = WrapTextInColorCode("Rav", select(4, GetClassColor("DEATHKNIGHT"))),
    ["G"] = WrapTextInColorCode("Tath", select(4, GetClassColor("DEATHKNIGHT"))),
    ["H"] = WrapTextInColorCode("Mythix", select(4, GetClassColor("DRUID"))),
    ["I"] = WrapTextInColorCode("Nighte", select(4, GetClassColor("DRUID"))),
    ["J"] = WrapTextInColorCode("Skyline", select(4, GetClassColor("MAGE"))),
    ["K"] = WrapTextInColorCode("Bacon", select(4, GetClassColor("ROGUE"))),
    ["L"] = WrapTextInColorCode("Fish", select(4, GetClassColor("WARRIOR"))),
    ["M"] = WrapTextInColorCode("Kind", select(4, GetClassColor("PALADIN"))),
    ["N"] = WrapTextInColorCode("Gahhda", select(4, GetClassColor("WARLOCK"))),
    ["O"] = WrapTextInColorCode("Luna", select(4, GetClassColor("PRIEST"))),
}

aura_env.shouldDemo = function()
    return WeakAuras.IsOptionsOpen();
end

aura_env.buildDemoDebuffTable = function()
  local demoDebuffTable = {};
  for guid, timeOffset in pairs(aura_env.demoDebuffKeyTable) do
    demoDebuffTable[guid] = GetTime() + timeOffset;
  end
  return demoDebuffTable;
end

aura_env.trimDemoDebuffTable = function(demoDebuffTable)
  local currentTime = GetTime();
  local newDemoDebuffTable = {};
  for guid, time in pairs(demoDebuffTable) do
    if (time > currentTime) then
      newDemoDebuffTable[guid] = time;
    end
  end
  return newDemoDebuffTable;
end

aura_env.buildDemoReport = function()
    if (not aura_env.tableIsReady(aura_env.demoDebuffTable) or aura_env.tableIsEmpty(aura_env.demoDebuffTable)) then
      aura_env.demoDebuffTable = aura_env.buildDemoDebuffTable();
    end
    aura_env.demoDebuffTable = aura_env.trimDemoDebuffTable(aura_env.demoDebuffTable);
    local sortTable = aura_env.buildSortTable(aura_env.demoDebuffTable);
    return aura_env.buildReport(aura_env.demoNameTable, sortTable, aura_env.demoDebuffTable);
end

-- Find Raid Frame https://wago.io/FindRaidFrame
function aura_env.GetFrame(target)
    if not UnitExists(target) then
        if type(target) == "string" and target:find("Player") then
            target = select(6,GetPlayerInfoByGUID(target))
        else
            return 
        end
    end    
    -- Healbot
    if IsAddOnLoaded("HealBot") then
        for _,frame in pairs(HealBot_Unit_Button) do
            if UnitIsUnit(frame.unit, target) then
                return frame
            end
        end
    end
    -- Vuhdo
    if IsAddOnLoaded("VuhDo") and VUHDO_CONFIG["SHOW_PANELS"] then
        for _, v in pairs(VUHDO_UNIT_BUTTONS) do
            if v[1].raidid and UnitIsUnit(v[1].raidid, target) then
                return v[1]
            end 
        end
    end
    --Grid (1)
    if IsAddOnLoaded("Grid") then
        for _, frame in pairs(Grid.modules.GridFrame.registeredFrames) do
            if frame:IsVisible() then
                if frame.unit and UnitIsUnit(frame.unit, target) then
                    return frame
                end
            end
        end
    end
    --Grid2
    if IsAddOnLoaded("Grid2") then
        for _, frame in pairs(Grid2Frame.registeredFrames) do
            if frame:IsVisible() then
                if frame.unit and UnitIsUnit(frame.unit, target) then
                    return frame
                end
            end
        end
    end
    -- ElvUI
    if ElvUF then
        for _,frame in pairs(ElvUF.objects) do
            if (frame.unitframeType == "raid" 
                or frame.unitframeType == "party" 
                or frame.unitframeType == "raid40"
            )
            and frame:IsVisible() and frame.unit and UnitIsUnit(frame.unit, target)
            then
                return frame
            end
        end
    end
    --Lastly, default frames
    if CompactRaidFrameContainer.groupMode == "flush" then
        for _,frame in pairs(CompactRaidFrameContainer.flowFrames) do
            if frame.unit and frame:IsVisible() and UnitIsUnit(frame.unit, target) then
                return frame
            end
        end
    else
        for i = 1,8 do
            for j = 1,5 do
                local frame = _G["CompactRaidGroup"..i.."Member"..j]
                if frame:IsVisible() and frame.unit and UnitIsUnit(frame.unit, target)
                then
                    return frame
                end
            end
        end
    end
    -- debug - uncomment below if you're seeing issues
    --print("Raid Frame Finder (WA) - No frame found. Target sent: ".. target)
end