-- Trigger [PLAYER_REGEN_DISABLED, PLAYER_REGEN_ENABLED, ENCOUNTER_START, ENCOUNTER_END]
function(event, ...)
    if (event == "ENCOUNTER_START") then
        aura_env.bossFight = true;
        aura_env.startTime = GetTime();
        return true
    elseif (event == "PLAYER_REGEN_DISABLED" and aura_env.bossFight == false) then
        aura_env.startTime = GetTime();
        return aura_env.getCombat("player");
    end
    return false;
end

-- Untrigger
function(event, ...)
    if (event == "ENCOUNTER_END") then
        aura_env.startTime = nil;
        aura_env.bossFight = false;
        return true;
    elseif (event == "PLAYER_REGEN_ENABLED" and aura_env.bossFight == false) then
        aura_env.startTime = nil;
        return not aura_env.getCombat("player");
    end
    return false;
end

-- Custom Text [Every Frame]
function()
    if (aura_env.startTime ~= nil) then
        local currentTime = GetTime();
        local howLong = currentTime - aura_env.startTime;
        local minutes = floor(howLong / 60);
        local seconds = howLong - (minutes * 60);
        return string.format("%2.2d:%2.2d", minutes, seconds);
    end
    return "?"
end

-- On Init
aura_env.startTime = nil;
aura_env.bossFight = false;

aura_env.getCombat = function(unit)
    return UnitAffectingCombat(unit)
end

-- On Hide
aura_env.startTime = nil;
aura_env.bossFight = false;