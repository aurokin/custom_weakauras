-- Used by using an in game macro with the below command
-- /script WeakAuras.ScanEvents("MARKER_BUDDY", 8);
-- The 8 is the ID of the marker, https://wowpedia.fandom.com/wiki/API_SetRaidTarget
-- ID of 0 clears the marker

function(e, marker)
    if (e == "MARKER_BUDDY" and marker ~= nil) then
        local unit = "mouseover";
        local name = UnitName(unit);
        if (name == nil) then
            unit = "target";
            name = UnitName(unit);
        end
        
        if (name ~= nil) then
            local index = GetRaidTargetIndex(unit);
            if (index == marker) then
                marker = 0;
            end
            SetRaidTarget(unit, marker);
        end
    end 
end