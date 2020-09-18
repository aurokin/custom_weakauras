-- The Goal Of This WeakAura Is To Track Player CDs & Spell Durations

-- Trigger [COMBAT_LOG_EVENT_UNFILTERED]
function(e, ...)

    -- Spells Are Added To Duration & CD Based On Aura Applied

    -- Spells Are Added To CD Based On Daamge (Ex, Pummel)

    -- Spells Are Removed From CD Based On Time

    -- Spells Are Removed From Durations, On Aura Removed & Death
    return false;
end

-- Untrigger
function(e, ...)
    return false;
end

-- Actions Init
aura_env.durations = {};
aura_env.cds = {};

aura_env.durationBySpell = {
    -- Warrior
    ["Berserker Rage"] = 10,
    ["Sweeping Strikes"] = 20,
};
aura_env.cdBySpell = {
    -- Warrior
    ["Berserker Rage"] = 30,
    ["Sweeping Strikes"] = 30
};