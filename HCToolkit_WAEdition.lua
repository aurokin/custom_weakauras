-- Init

--[[
  The theory behind this weakaura is to reduce shared code, in a non-breaking fashion
  Performance updates, and bug fixes are always welcome in a function
  However if there is a breaking change it needs to go into a new function

  Updates should always be accompanied with a version update
--]]

-- Static Variables
aura_env.mainFrameName = "HCToolkit_WAEdition"; -- Do NOT CHANGE
aura_env.version = 1;

aura_env.createMainFrame = function()
  -- aura_env.mainFrameName must match the frame name in this nil check
  if (HCToolkit_WAEdition == nil) then
    -- Create Frame
    HCToolkit_WAEdition = CreateFrame("Frame", nil, UIParent);

    -- Hide Frame [Background, Non Interactable, Non Visable]
    HCToolkit_WAEdition:SetFrameStrata("BACKGROUND");
    HCToolkit_WAEdition:SetWidth(0);
    HCToolkit_WAEdition:SetHeight(0);
    HCToolkit_WAEdition:SetMovable(false);
    HCToolkit_WAEdition:EnableMouse(false);
  end

  local f = HCToolkit_WAEdition;

  -- Hook Local Functions Here, Basically Init & An Update
  f.getVersion = aura_env.getVersion();
end

aura_env.getVersion = function()
  return aura_env.version;
end