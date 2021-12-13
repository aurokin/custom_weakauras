aura_env.lastScan = nil;
aura_env.lastMsg = nil;
aura_env.enabled = false;
aura_env.wipe = false;

local octPresent = OverclockTools ~= nil and OverclockTools.WeakAuras ~= nil and OverclockTools.WeakAuras.RegisterWA  ~= nil

local id = "HydrossRangeAlert";
local name = "Hydross Range Alert";
local version = 2;
local wagoVersion = nil;

if (octPresent) then
    OverclockTools.WeakAuras.RegisterWA(id, name, version, wagoVersion);
end



-- Water Tomb / Mark of Hydross = true
-- Vile Sludge / Mark of Corruption = false
-- Use this for aura_env.enabled

aura_env.spells = {
    [38235] = true, -- Water Tomb
    [38246] = false, -- Vile Sludge
    [38215] = true, -- Mark of Hydross
    [38216] = true, -- Mark of Hydross
    [38217] = true, -- Mark of Hydross
    [38218] = true, -- Mark of Hydross
    [38219] = false, -- Mark of Corruption
    [38220] = false, -- Mark of Corruption
    [38221] = false, -- Mark of Corruption
    [38222] = false, -- Mark of Corruption
    --    [27212] = false, -- Rain of Fire
    --    [27222] = true, -- Life Tap
}

if (aura_env.config.debug) then
    aura_env.spells[27212] = false; -- Rain of Fire 
    aura_env.spells[27222] = true; -- Life Tap
end

aura_env.alertRaid = function(badCount, now) 
    if (aura_env.lastMsg == nil or aura_env.lastMsg + aura_env.config.chat < now) then
        local msg = string.format("%d", badCount);
        SendChatMessage(msg ,"SAY");
        aura_env.lastMsg = now;
    end
end