-- Trigger [COMBAT_LOG_EVENT_UNFILTERED, ENCOUNTER_END]
function(event, ...)
  local subEvent = select(2, ...);
  local spellId = select(12, ...);
  -- Check If Event == Combat Log Event Unfiltered
  -- Check If ((Spell Aura Applied Related Event and Chilling Frost) or Unit Died
  if (aura_env.isCombatEvent(event) and (aura_env.isDebuffEvent(subEvent, spellId) or aura_env.isDeathEvent(subEvent))) then
    -- Build Name Table If Needed
    if (aura_env.shouldWeBuildNameTable(aura_env.nameTable)) then
      aura_env.nameTable = aura_env.buildNameTable();
    end
    -- Iterate Through Raid, Table GUID For Key, Stack Count For Value
    aura_env.stackTable = aura_env.buildStackTable();
    -- Iterate Through Table, Sort Into New Table, Order For Key, GUID For Value
    aura_env.sortTable = aura_env.buildSortTable(aura_env.stackTable);
    -- Return True
    aura_env.changed = true;
    return not aura_env.tableIsEmpty(aura_env.stackTable);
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
    aura_env.report = aura_env.buildReport(aura_env.nameTable, aura_env.sortTable, aura_env.stackTable);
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
aura_env.nameTable = {};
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

aura_env.clearTables = function()
  -- Do we need to free tables?
  aura_env.nameTable = {};
  aura_env.sortTable = {};
  aura_env.stackTable = {};
end

aura_env.tableIsReady = function(tbl)
  -- Check if var is not nil and var is a table
  return tbl ~= nil and type(tbl) == "table";
end

aura_env.tablesAreReady = function()
  -- Check if each table is ready
  return aura_env.tableIsReady(aura_env.nameTable) and aura_env.tableIsReady(aura_env.stackTable) and aura_env.tableIsReady(aura_env.sortTable);
end

aura_env.tableIsEmpty = function(tbl)
  -- Assumes Tbl Is A Table
  return next(tbl, nil) == nil;
end

aura_env.buildReport = function(nameTable, sortTable, stackTable)
  local report = aura_env.buildHeader();

  -- Build String with Names in order, and stack count up to custom option limit
  for k, v in pairs(sortTable) do
    if (tonumber(k) <= aura_env.config.lines and nameTable[v] ~= nil and stackTable[v] ~= nil) then
      local name = nameTable[v];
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

aura_env.buildDemoReport = function()
  local sortTable = aura_env.buildSortTable(aura_env.demoStackTable);
  return aura_env.buildReport(aura_env.demoNameTable, sortTable, aura_env.demoStackTable);
end