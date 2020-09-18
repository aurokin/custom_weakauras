-- Trigger [AUTO_MARK]
function(e, ...)
    if (e == "AUTO_MARK" and aura_env.inGroupWithAssist()) then
        aura_env.markUnits(aura_env.marks);
    elseif ((e == "CHAT_MSG_BG_SYSTEM_NEUTRAL" or e == "CHAT_MSG_BG_SYSTEM_ALLIANCE" or e == "CHAT_MSG_BG_SYSTEM_HORDE") and aura_env.config.autoWsg and aura_env.leadOnly()) then
        local msg = select(1, ...);
        if (msg == "Let the battle for Warsong Gulch begin!") then
            WeakAuras.ScanEvents("AUTO_MARK")
        end
    end
end

-- Actions Init
aura_env.marks = {
    [1] = aura_env.config.star,
    [2] = aura_env.config.circle,
    [3] = aura_env.config.diamond,
    [4] = aura_env.config.triangle,
    [5] = aura_env.config.moon,
    [6] = aura_env.config.square,
    [7] = aura_env.config.cross,
    [8] = aura_env.config.skull
}

aura_env.markUnits = function(marks)
    for marker, name in ipairs(marks) do
        aura_env.markUnit(name, marker);
    end
end

aura_env.markUnit = function(name, marker)
    for unit in WA_IterateGroupMembers() do
        if (UnitName(unit) == name) then
            SetRaidTarget(unit, marker)
        end
    end
end

aura_env.inGroupWithAssist = function()
    return IsInGroup() and (UnitIsGroupAssistant("player") or UnitIsGroupLeader("player"));
end

aura_env.leadOnly = function()
    if (aura_env.config.leadOnly) then
        return UnitIsGroupLeader("player");
    end

    return true;
end