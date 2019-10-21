-- The goal is to track Overpower Available across multiple targets (although we may start with just one)
-- Notify the user if they are selecting the wrong target, or they are in the wrong stance
-- Show how long overpower will be usable (Based Upon Current Target If Match, Or Most Recent Target If Not Match)

-- Trigger [COMBAT_LOG_EVENT_UNFILTERED, AURO_OVERPOWER_EXPIRED]
function(e, ...)
    local subEvent = select(2, ...);
    local guid = select(4, ...);
    if (subEvent == "SWING_MISSED" or subEvent == "SPELL_MISSED") then
        local typeId = 12;
        if (subEvent == "SPELL_MISSED") then
            print(select(12, ...));
            typeId = 15; 
        end
        local missType = select(typeId, ...);
        
        local isPlayer = UnitGUID("player") == guid;
        local isDodge = missType == "DODGE";
        
        if (isPlayer and isDodge) then
            aura_env.targetId = select(8, ...);
            aura_env.startTime = GetTime();
            return true; 
        end
    elseif(subEvent == "SPELL_CAST_SUCCESS") then
        local spellName = select(13, ...);
        if (guid == UnitGUID("player") and spellName == "Overpower") then
            WeakAuras.ScanEvents("AURO_OVERPOWER_EXPIRED");
        end
    end
end

-- Untrigger
function(e, ...)
    local subEvent = select(2, ...);
    if (e == "AURO_OVERPOWER_EXPIRED") then
        return true;
    elseif (subEvent == "UNIT_DIED") then
        -- Should Also Cover You Dieing
        local id = select(8, ...);
        return aura_env.targetId == id;
    end
end

-- Duration Info
function()
    return 5, aura_env.startTime + 5; 
end

-- Custom Text Fn
function()
    if (aura_env.shouldRun(aura_env.lastRun, aura_env.config.throttle)) then
        -- If Expired, DeTrigger WA
        if (aura_env.shouldRun(aura_env.startTime, 5)) then
            WeakAuras.ScanEvents("AURO_OVERPOWER_EXPIRED");
        end

        -- Check If Battle Stance
        if (aura_env.playerInBattle()) then
            -- If So Set Normal Color
            aura_env.region:Color(1, 1, 1, 1);
        else
            -- Otherwise Set Bad Color (Config Option?)
            aura_env.region:Color(aura_env.config.badColor[1], aura_env.config.badColor[2], aura_env.config.badColor[3], aura_env.config.badColor[4])
        end

        -- Check If Target Is Target That Dodged
        if (UnitGUID("target") == aura_env.targetId) then
            -- If So Set Empty Text
            aura_env.report = aura_env.config.goodText;
        else
            -- Otherwise Set Text = !
            aura_env.report = aura_env.config.badText;
        end
        aura_env.lastRun = GetTime();
    end
    return aura_env.report;
end

-- Config
aura_env.config.throttle = 0.1;
aura_env.config.goodText = "";
aura_env.config.badText = "!";
aura_env.config.badColor = "86643f";

-- Actions Init
aura_env.startTime = nil;
aura_env.targetId = nil;
aura_env.lastRun = nil;
aura_env.report = "";

aura_env.shouldRun = function(lastRun, throttle)
    return lastRun == nil or lastRun + throttle <= GetTime()
end

aura_env.playerInBattle = function()
    return GetShapeshiftForm() == 1;
end
aura_env.playerInDefensive = function()
    return GetShapeshiftForm() == 2;
end
aura_env.playerInBerserker = function()
    return GetShapeshiftForm() == 3;
end

-- Actions: On Hide
aura_env.startTime = nil;
aura_env.targetId = nil;
aura_env.lastRun = nil;
aura_env.report = "";