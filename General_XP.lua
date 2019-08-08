-- Trigger [Always Active Condition]
-- Untrigger [None]

-- Custom Text Function [Every Frame]
function()
    level = UnitLevel("player");
    XP = UnitXP("player");
    maxXP = UnitXPMax("player");
    xpPercent = floor((XP/maxXP) * 100);
    xpLeft = maxXP - XP;
    marker = "";
    if (xpLeft > 999 and xpLeft < 1000000) then
        marker = "k";
        xpLeft = xpLeft / 1000;
    elseif (xpLeft > 999999) then
        marker = "m";
        xpLeft = xpLeft / 1000000;
    end 
    return string.format("Level %d - %d", level, xpPercent) .. "%" .. string.format(" (%d%s)", xpLeft, marker);
end

-- Load [Level < Level Cap]