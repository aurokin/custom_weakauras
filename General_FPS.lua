-- Trigger [Always Active Condition]
-- Untrigger [None]

-- Custom Text Function [Every Frame]
function()
    fps = floor(GetFramerate());
    return string.format("%d%s", fps, "fps");
end