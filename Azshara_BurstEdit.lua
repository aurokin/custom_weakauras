-- Trigger [ENCOUNTER_START, ENCOUNTER_END, CLEU:SPELL_AURA_APPLIED, CLEU:SPELL_AURA_REMOVED]
function(event, timestamp, subevent, hideCaster, sourceGUID, sourceName, sourceFlags, sourceRaidFlags, destGUID, destName, destFlags, destRaidFlags, spellID, spellName, spellSchool, extraSpellId)
    
    if subevent == "SPELL_AURA_APPLIED" and spellID == aura_env.spellID then
        -- If First Player, Glow Frame
        if (#aura_env.bursts == 0) then
            aura_env.glowStartByName(destName);
        end
        table.insert(aura_env.bursts, destName)
        if UnitIsUnit("player", destName) and aura_env.say[#aura_env.bursts] then
            SendChatMessage(string.format("%s - %s", aura_env.say[#aura_env.bursts], UnitName("player")), "SAY")
        end
        return true
    end
    
    
    if event == "ENCOUNTER_START" or event == "ENCOUNTER_END" then
        aura_env.bursts = {}
        aura_env.sound = false
        aura_env.debuffs = {}
        return true
    end
    
end

-- Untrigger
function(event, timestamp, subevent, hideCaster, sourceGUID, sourceName, sourceFlags, sourceRaidFlags, destGUID, destName, destFlags, destRaidFlags, spellID, spellName, spellSchool, extraSpellId)
    if subevent == "SPELL_AURA_REMOVED" and spellID == aura_env.spellID then
        -- Disable Current Players Glow
        aura_env.glowStopByName(destName);
        -- Enable Nexts Players Glow If Present
        -- aura_env.debuffs[i] = {UnitName(unit), duration, true}
        local foundPlayer = nil;
        for i=1, #aura_env.debuffs do
            local debuff = aura_env.debuffs[i];
            local name = debuff[1];
            local active = debuff[3];
            if (foundPlayer == nil and active and name ~= destName) then
                foundPlayer = name;
            end
        end
        if (foundPlayer) then
            aura_env.glowStartByName(foundPlayer);
        end

        aura_env.untrigger = true
        for unit in WA_IterateGroupMembers() do
            if WA_GetUnitDebuff(unit, aura_env.spellID) then
                aura_env.untrigger = false
            end
        end
        if aura_env.untrigger then
            aura_env.bursts = {}
            aura_env.sound = false
            aura_env.debuffs = {}
            return true
        end
    end
end

-- Custom Text Fn
function()
    if WeakAuras.IsOptionsOpen() then
        return "Burst Example:\n"..WA_ClassColorName("player").." - "..15
    else
        aura_env.last2 = aura_env.last2 or 0
        aura_env.result = aura_env.result or ""
        if GetTime() >= aura_env.last2+0.5 then
            aura_env.last2 = GetTime()
            aura_env.result = ""
            aura_env.debuffs = {}
            for i=1, #aura_env.bursts do
                local unit = aura_env.bursts[i]
                if WA_GetUnitDebuff(unit, aura_env.spellID) then
                    local expire = select(6, WA_GetUnitDebuff(unit, aura_env.spellID))
                    local duration = Round(expire-GetTime())
                    aura_env.debuffs[i] = {UnitName(unit), duration, true}
                else
                    aura_env.debuffs[i] = {UnitName(unit), 0, false}
                end
            end
            
            for i=1, #aura_env.debuffs do
                if WA_GetUnitDebuff(aura_env.debuffs[i][1], aura_env.spellID) then
                    if UnitIsUnit("player", aura_env.debuffs[i][1]) then
                        
                        aura_env.result = "|cFFFF0000GET DISPEL|cFFFFFFFF\n"
                        aura_env.last = aura_env.last or 0
                        if not aura_env.sound then
                            if IsAddOnLoaded("SharedMedia_Causese") then
                                PlaySoundFile("Interface\\AddOns\\SharedMedia_Causese\\sound\\Dispell.ogg", "MASTER")
                            else
                                PlaySoundFile("Interface\\AddOns\\WeakAuras\\PowerAurasMedia\\Sounds\\Phone.ogg", "MASTER")
                            end
                            aura_env.sound = true
                            
                        end
                        if GetTime() >= aura_env.last+1.5 then
                            SendChatMessage("NEXT DISPEL", "YELL")
                            aura_env.last = GetTime()
                        end
                    end
                    break
                end
            end
            
            for i=1,#aura_env.debuffs do
                if aura_env.debuffs[i][3] then
                    aura_env.result = aura_env.result..aura_env.text[i]..WA_ClassColorName(aura_env.debuffs[i][1]).." - "..aura_env.debuffs[i][2].."\n"
                else
                    aura_env.result = aura_env.result.."|cFF808080"..aura_env.debuffs[i][1].."|cFFFFFFFF\n"
                end
            end
            
        end
        
        return aura_env.result 
    end
end

-- Action Init
-- Someone Elses Shit

aura_env.spellID = 303657
aura_env.bursts = {}
aura_env.debuffs = {}
aura_env.sound = false

aura_env.say = {
    [2] = "2nd Dispel",
    [3] = "3rd Dispel",
    [4] = "4th Dispel",
    [5] = "5th Dispel",
}

aura_env.text = {
    [1] = "1st: ",
    [2] = "2nd: ",
    [3] = "3rd: ",
    [4] = "4th: ",
    [5] = "5th: ",
}

-- Glow Frame Copy Paste https://wago.io/GlowOnDemand
-------------------------------------------------

local glow_type = aura_env.config.glowType

local LCG = LibStub("LibCustomGlow-1.0")
aura_env.glowStart = function(frame)
    if glow_type == 3 then
        LCG.AutoCastGlow_Start(frame, aura_env.config.glowCol, aura_env.config.numGroups, aura_env.config.shineSpeed, aura_env.config.scale, aura_env.config.shineXOff, aura_env.config.shineYOff)
    elseif glow_type == 2 then
        LCG.PixelGlow_Start(frame, aura_env.config.glowCol, aura_env.config.numLines, aura_env.config.pixelSpeed, nil, aura_env.config.thickness, aura_env.config.pixelXOff, aura_env.config.pixelYOff, aura_env.config.border)
    else
        WeakAuras.ShowOverlayGlow(frame, aura_env.config.glowCol)
    end
end

if glow_type == 3 then
    aura_env.glowStop = LCG.AutoCastGlow_Stop
elseif glow_type == 2 then
    aura_env.glowStop = LCG.PixelGlow_Stop
else
    aura_env.glowStop = WeakAuras.HideOverlayGlow
end

aura_env.glowStartByName = function(name)
    if aura_env.config.enableGlow then
        local frame = aura_env.GetFrame(name)
        if frame then
            aura_env.glowStart(frame)
        end
    end
end

aura_env.glowStopByName = function(name)
    if aura_env.config.enableGlow then
        local frame = aura_env.GetFrame(name)
        aura_env.glowStop(frame)
    end
end

------------------------------------------------------------------
-------------- Generic GetFrame with caching ---------------------
------------------------------------------------------------------
-- GetFrames(target)
--  return table of all frames for unit=target or {}
--
-- GetFrame(target)
--  return one frame for unit=target or nil
--  unitframe addon priority is defined with `frame_priority`
--  if it can't find a priority patterns, it select a random matching frame
-- 

local frame_priority = {
    -- raid frames
    [1] = "^Vd1", -- vuhdo
    [2] = "^Healbot", -- healbot
    [3] = "^GridLayout", -- grid
    [4] = "^Grid2Layout", -- grid2
    [5] = "^ElvUF_RaidGroup", -- elv
    [6] = "^oUF_bdGrid", -- bdgrid
    [7] = "^oUF.*raid", -- generic oUF
    [8] = "^LimeGroup", -- lime
    [9] = "^SUFHeaderraid", -- suf
    [10] = "^CompactRaid", -- blizz
    -- party frames
    [11] = "^SUFHeaderparty", --suf
    [12] = "^ElvUF_PartyGroup", -- elv
    [13] = "^oUF.*party", -- generic oUF
    [14] = "^PitBull4_Groups_Party", -- pitbull4
    [15] = "^CompactParty", -- blizz
    -- player frame
    [16] = "^SUFUnitplayer",
    [17] = "^PitBull4_Frames_Player",
    [18] = "^ElvUF_Player",
    [19] = "^oUF.*player",
    [20] = "^PlayerFrame",
}

WA_GetFramesCache = WA_GetFramesCache or {}
if not WA_GetFramesCacheListener then
    WA_GetFramesCacheListener = CreateFrame("Frame")
    local f = WA_GetFramesCacheListener
    f:RegisterEvent("PLAYER_REGEN_DISABLED")
    f:RegisterEvent("PLAYER_REGEN_ENABLED")
    f:RegisterEvent("GROUP_ROSTER_UPDATE")
    f:SetScript("OnEvent", function(self, event, ...)
            WA_GetFramesCache = {}
    end)
end

local function GetFrames(target)
    local function FindButtonsForUnit(frame, target)
        local results = {}
        if type(frame) == "table" and not frame:IsForbidden() then
            local type = frame:GetObjectType()
            if type == "Frame" or type == "Button" then
                for _,child in ipairs({frame:GetChildren()}) do
                    for _,v in pairs(FindButtonsForUnit(child, target)) do
                        tinsert(results, v)
                    end
                end
            end
            if type == "Button" then
                local unit = frame:GetAttribute('unit')
                if unit and frame:IsVisible() and frame:GetName() then
                    WA_GetFramesCache[frame] = unit
                    if UnitIsUnit(unit, target) then
                        -- print("F:", frame:GetName())
                        tinsert(results, frame)
                    end
                end
            end
        end
        return results
    end
    
    if not UnitExists(target) then
        if type(target) == "string" and target:find("Player") then
            target = select(6,GetPlayerInfoByGUID(target))
        else
            return {}
        end
    end 
    
    local results = {}
    for frame, unit in pairs(WA_GetFramesCache) do
        --print("from cache:", frame:GetName())
        if UnitIsUnit(unit, target) then
            if frame:GetAttribute('unit') == unit then
                tinsert(results, frame)
            else
                results = {}
                break
            end
        end
    end
    
    return #results > 0 and results or FindButtonsForUnit(UIParent, target)
end

local isElvUI = IsAddOnLoaded("ElvUI")
local function WhyElvWhy(frame)
    if isElvUI and frame and frame:GetName():find("^ElvUF_") and frame.Health then
        return frame.Health
    else
        return frame
    end
end


function aura_env.GetFrame(target)
    local frames = GetFrames(target)
    if not frames then return nil end
    for i=1,#frame_priority do
        for _,frame in pairs(frames) do
            if (frame:GetName()):find(frame_priority[i]) then
                return WhyElvWhy(frame)
            end
        end
    end
    return WhyElvWhy(frames[1])
end




