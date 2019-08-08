-- Trigger [Always Active Condition]
-- Untrigger [None]

-- Custom Text Function [Every Frame]
function()
    down, up, lagHome, lagWorld = GetNetStats();
    if (lagHome > lagWorld) then
        lag = lagHome;
    else
        lag = lagWorld;
    end 
    return string.format("%d%s", lag, "ms");
end




















































