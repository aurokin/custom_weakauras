-- Trigger [Always Active Condition]
-- Untrigger [None]

-- Custom Text Function [Every Frame]
function()
    hours,minutes = GetGameTime();
    hours = hours + aura_env.offset;
    x = "am";
    if (hours > 24) then
        hours = hours - 24;
    end
    if (hours == 0) then
        hours = 12;
    elseif (hours > 12) then
        hours = hours -12;
        x = "pm";
    elseif (hours == 12) then
        x = "pm";
    end
    if (minutes < 10) then
        y = "0"
        return string.format("%d:%s%d%s", hours, y, minutes, x);    
    end
    return string.format("%d:%d%s", hours, minutes, x);
    
end



















































