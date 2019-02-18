-- Trigger [COMBAT_LOG_EVENT_UNFILTERED, ENCOUNTER_END]
function(event, ...)
  local subEvent = select(2, ...);
  local spellId = select(12, ...);
  -- Check If Event == Combat Log Event Unfiltered
  -- Check If ((Spell Aura Applied Related Event and Chilling Frost) or Unit Died
  if (aura_env.isCombatEvent(event) and (aura_env.isDebuffEvent(subEvent, spellId) or aura_env.isDeathEvent(subEvent))) then
    -- Iterate Through Raid, Table GUID For Key, Stack Count For Value
    aura_env.stackTable = wipe(aura_env.stackTable);
    aura_env.stackTable = aura_env.buildStackTable();
    -- Iterate Through Table, Sort Into New Table, Order For Key, GUID For Value
    aura_env.sortTable = wipe(aura_env.sortTable);
    aura_env.sortTable = aura_env.buildSortTable(aura_env.stackTable);

     -- If the user wants frames to glow
     if (aura_env.shouldWeMakeFramesGlow()) then
      -- Unglow Previous Frames
      aura_env.stopFramesGlow(aura_env.glowTable);
      -- Build Glow Table with GUID For Key, Unit For Value
      aura_env.glowTable = wipe(aura_env.glowTable);
      aura_env.glowTable = aura_env.buildGlowTable(aura_env.stackTable);
      -- Glow New Frames
      aura_env.makeFramesGlow(aura_env.glowTable);
    end

    -- Return True
    aura_env.changed = true;
    return not aura_env.tableIsEmpty(aura_env.stackTable);
  end
end

-- Untrigger
function(event)
  -- If Encounter End
  if (aura_env.isEncounterEndEvent(event)) then
    -- Stop Frame Glow
    aura_env.stopFramesGlow(aura_env.glowTable);
    -- Clear Tables
    aura_env.clearTables();
    -- Reset Dynamic Variables
    aura_env.resetDynamicVariables();
    return true;
  else
    return aura_env.tableIsEmpty(aura_env.stackTable);
  end
end

-- Text [Every Frame]
function()
  -- If In Demo Mode, Return Demo For Positioning / Custom Var Purposes
  if (aura_env.shouldDemo()) then
    return aura_env.buildDemoReport();
  end
  
  -- Check If There Is Changes and Stack Table, Order Table, Name Table are not null
  if (aura_env.changed and aura_env.tablesAreReady()) then
    -- Build String with Names in order, and stack count up to custom option limit
    aura_env.report = aura_env.buildReport(aura_env.sortTable, aura_env.stackTable);
    -- Prevent Further Rebuilding Till Change
    aura_env.changed = false;
  end
  -- Return Report
  return aura_env.report;
end

-- Init

-- Static Variables
aura_env.spellId = 284664; -- Incandescence
aura_env.iconId = select(3, GetSpellInfo(aura_env.spellId));
aura_env.spellName = select(1, GetSpellInfo(aura_env.spellId));
-- aura_env.config.lines is how many players we will print

-- Dynamic Variables
aura_env.changed = false;
aura_env.report = "";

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
aura_env.sortTable = {};
aura_env.stackTable = {};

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

aura_env.buildStackTable = function()
  local stackTable = {};

  -- Iterate Through Raid, Table GUID For Key, Stack Count For Value
  for unit in WA_IterateGroupMembers() do
    local guid = UnitGUID(unit);
    local stackCount = select(3, WA_GetUnitDebuff(unit, aura_env.spellId));
    if (guid ~= nil and stackCount ~= nil) then
      stackTable[guid] = stackCount;
    end
  end

  return stackTable;
end

aura_env.buildSortTable = function(stackTable)
  local sortTable = {};

  -- Descending Order Sort
  local sortFunction = function(stacksA, stacksB)
    return stacksA > stacksB;
  end

  if (aura_env.tableIsReady(stackTable)) then
    -- Iterate Though Table, Build New Table
    for guid in pairs(stackTable) do
      table.insert(sortTable, guid);
    end

    -- Sort New Table, Order For Key, GUID For Value
    table.sort(sortTable, function(a, b)
      return sortFunction(stackTable[a], stackTable[b]);
    end)
  end

  return sortTable;
end

aura_env.clearTables = function()
  aura_env.sortTable = wipe(aura_env.sortTable);
  aura_env.stackTable = wipe(aura_env.stackTable);
end

aura_env.tableIsReady = function(tbl)
  -- Check if var is not nil and var is a table
  return tbl ~= nil and type(tbl) == "table";
end

aura_env.tablesAreReady = function()
  -- Check if each table is ready
  return aura_env.tableIsReady(aura_env.stackTable) and aura_env.tableIsReady(aura_env.sortTable);
end

aura_env.tableIsEmpty = function(tbl)
  -- Assumes Tbl Is A Table
  return next(tbl, nil) == nil;
end

aura_env.buildReport = function(sortTable, stackTable)
  local report = aura_env.buildHeader();

  -- Build String with Names in order, and stack count up to custom option limit
  for k, v in pairs(sortTable) do
    if (tonumber(k) <= aura_env.config.lines and stackTable[v] ~= nil) then
      local name = aura_env.getColoredPlayerNameByGUID(v);
      local stacks = stackTable[v];
      local time = aura_env.buildTime(stackTable[v]);
      report = string.format("%s%s - %s (%s)\n", report, name, stacks, time);
    end
  end

  return report;
end

aura_env.buildHeader = function()
  local iconSettings = ":30:30:0:-10:48:48:4:44:4:44"
  return string.format("|T%d%s|t %s\n\n", aura_env.iconId, iconSettings, aura_env.spellName)
end

aura_env.buildTime = function(stacks)
  local stacksNum = tonumber(stacks);
  local secondsRemaining = 100 - stacks;

  local minutesFormatted = floor(secondsRemaining / 60);
  local secondsFormatted = secondsRemaining - (minutesFormatted * 60);

  return string.format("%2.2d:%2.2d", minutesFormatted, secondsFormatted);
end

aura_env.resetDynamicVariables = function()
  aura_env.changed = false;
  aura_env.report = "";
end

aura_env.getPlayerNameByGUID = function(guid)
  local _, _, _, _, _, name = aura_env.getPlayerInfoByGUID(guid);
  return name or "?";
end

aura_env.getColoredPlayerNameByGUID = function(guid)
  local _, class, _, _, _, name = aura_env.getPlayerInfoByGUID(guid);
  if (class ~= nil and name ~= nil) then
      return WrapTextInColorCode(name, select(4, GetClassColor(class)))
  end
  return "?";
end

aura_env.getPlayerInfoByGUID = function(guid)
  if (WeakAuras.IsOptionsOpen()) then
      return "", aura_env.demoClassTable[guid], "", "", "", aura_env.demoNameTable[guid];
  end

  return GetPlayerInfoByGUID(guid);
end

-- Glow Functions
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

-- Demo WIP
aura_env.demoStackTable = {
  ["A"] = 1,
  ["B"] = 2,
  ["C"] = 3,
  ["D"] = 4,
  ["E"] = 5,
  ["F"] = 6,
  ["G"] = 7,
  ["H"] = 8,
  ["I"] = 9,
  ["J"] = 10,
  ["K"] = 11,
  ["L"] = 12,
  ["M"] = 13,
  ["N"] = 13,
  ["O"] = 13,
}

aura_env.demoClassTable = {
  ["A"] = "DRUID",
  ["B"] = "MAGE",
  ["C"] = "SHAMAN",
  ["D"] = "PALADIN",
  ["E"] = "DRUID",
  ["F"] = "DEATHKNIGHT",
  ["G"] = "DEATHKNIGHT",
  ["H"] = "DRUID",
  ["I"] = "DRUID",
  ["J"] = "MAGE",
  ["K"] = "ROGUE",
  ["L"] = "WARRIOR",
  ["M"] = "PALADIN",
  ["N"] = "WARLOCK",
  ["O"] = "PRIEST",
}

aura_env.demoNameTable = {
  ["A"] = "Auro",
  ["B"] = "Baifer",
  ["C"] = "Sensations",
  ["D"] = "Ugly",
  ["E"] = "Rev",
  ["F"] = "Rav",
  ["G"] = "Tath",
  ["H"] = "Mythix",
  ["I"] = "Nighte",
  ["J"] = "Skyline",
  ["K"] = "Bacon",
  ["L"] = "Fish",
  ["M"] = "Kind",
  ["N"] = "Gahhda",
  ["O"] = "Luna",
}

aura_env.shouldDemo = function()
  return WeakAuras.IsOptionsOpen();
end

aura_env.buildDemoReport = function()
  local sortTable = aura_env.buildSortTable(aura_env.demoStackTable);
  return aura_env.buildReport(sortTable, aura_env.demoStackTable);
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