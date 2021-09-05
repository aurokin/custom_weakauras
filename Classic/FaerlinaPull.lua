-- Trigger [CHAT_MSG_ADDON, START_FAERLINA_PULL, RESET_FAERLINA_MACRO, SETUP_FAERLINA_MACRO, PRINT_FAERLINA_MACRO, PLAYER_REGEN_ENABLED]
function(e, ...)
    if (e == "START_FAERLINA_PULL") then
        local timer = select(1, ...);
        aura_env.sendMsg(timer);
    elseif (e == "RESET_FAERLINA_MACRO") then
        if not InCombatLockdown() then
            aura_env.resetMacro = false
            AFButton:SetAttribute("type", "macro")
            AFButton:SetAttribute("macrotext", "")
        else
            aura_env.resetMacro = true;
        end
    elseif (e == "SETUP_FAERLINA_MACRO") then
        if not InCombatLockdown() then
            aura_env.setupMacros();    
        else
            aura_env.setup = true
        end
    elseif (e == "PRINT_FAERLINA_MACRO") then
        aura_env.printMacros();
    elseif e == "PLAYER_REGEN_ENABLED" then
        if aura_env.resetMacro then
            WeakAuras.ScanEvents("RESET_FAERLINA_MACRO");
        end
        
        if aura_env.setup then
            WeakAuras.ScanEvents("SETUP_FAERLINA_MACRO");
        end
    elseif (e == "CHAT_MSG_ADDON") then
        local prefix, msg = select(1, ...);
        if (prefix == aura_env.prefix) then
            local timer = msg;
            timer = tonumber(timer);
            
            if (timer ~= nil) then
                if (timer == 0) then
                    aura_env.resetMacro = true;
                    return false;
                else
                    local duration = timer;
                    aura_env.duration = duration;
                    aura_env.expirationTime = GetTime() + duration;
                    C_Timer.After(timer - 3, function()
                            if not InCombatLockdown() then
                                AFButton:SetAttribute("macrotext", "/click AFButtonC1")
                            end
                    end)
                    C_Timer.After(timer, function()
                            if not InCombatLockdown() then
                                AFButton:SetAttribute("macrotext", "/click AFButtonR1")
                            end
                    end)
                    C_Timer.After(timer + 5, function()
                            WeakAuras.ScanEvents("RESET_FAERLINA_MACRO");
                    end)
                    return true;
                end
            end
        end
    end
end

-- Duration Info
function()
    return aura_env.duration, aura_env.expirationTime;
end

-- Actions Init
aura_env.prefix = "AuroFPull";
aura_env.duration = nil;
aura_env.expirationTime  = nil;
aura_env.resetMacro = false;
aura_env.setup = false;
C_ChatInfo.RegisterAddonMessagePrefix(aura_env.prefix);

aura_env.casts = {
    [1] = "Zandalarian Hero Charm",
    [2] = "Blast Wave",
    [3] = "Holy Nova",
    [4] = "Goblin Sapper Charge",
    [5] = "Arena Grand Master",
    [6] = "The Burrower's Shell",
    [7] = "Lifegiving Gem",
    [8] = "Scarab Brooch",
}

aura_env.combatCastLines = {};
aura_env.regularCastLines = {};
aura_env.combatMacros = {};
aura_env.regularMacros = {};

aura_env.buildCombatCastLines = function()
    local i = 1;
    aura_env.combatCastLines[i] = "/stopattack\n"
    for k, name in ipairs(aura_env.casts) do
        i = i + 1;
        aura_env.combatCastLines[i] = "/cast [combat] " .. name .. "\n";
    end
end

aura_env.buildRegularCastLines = function()
    local i = 1;
    aura_env.regularCastLines[i] = "/stopattack\n"
    for k, name in ipairs(aura_env.casts) do
        i = i + 1;
        aura_env.regularCastLines[i] = "/cast " .. name .. "\n";
    end
end

aura_env.buildMacro = function(lines, combat)
    local nextLen = 17;
    local str = "";
    local macros = 1;
    
    local tbl = aura_env.regularMacros;
    local buttonName = "AFButtonR";
    if (combat) then
        tbl = aura_env.combatMacros;
        buttonName = "AFButtonC";
    end
    
    for k, line in ipairs(lines) do
        if (string.len(str .. line) + nextLen >= 255) then
            tbl[macros] = str .. "/click " .. buttonName .. tostring(macros + 1);
            str = line;
            macros = macros + 1;
        else
            str = str .. line;
        end
    end
    
    tbl[macros] = str;
end

aura_env.buildMacros = function()
    aura_env.buildCombatCastLines();
    aura_env.buildRegularCastLines();
    aura_env.buildMacro(aura_env.combatCastLines, true);
    aura_env.buildMacro(aura_env.regularCastLines, false);
end

aura_env.setupMacro = function(macros, combat)
    local buttonName = "AFButtonR";
    if (combat) then
        buttonName = "AFButtonC"; 
    end
    
    for k, text in ipairs(macros) do
        local strKey = tostring(k);
        local curButton = buttonName .. strKey;
        local b = _G[curButton] or CreateFrame('Button', curButton, nil, 'SecureActionButtonTemplate,SecureHandlerBaseTemplate');
        
        b:SetAttribute("type", "macro")
        b:SetAttribute("macrotext", text);
    end
end

aura_env.setupMacros = function()
    if not AFButton then
        AFButton = CreateFrame("Button", "AFButton", nil, "SecureActionButtonTemplate,SecureHandlerBaseTemplate")
    end
    
    AFButton:SetAttribute("type", "macro")
    AFButton:SetAttribute("macrotext", "")
    
    aura_env.setupMacro(aura_env.combatMacros, true);
    aura_env.setupMacro(aura_env.regularMacros, false);
end

aura_env.printMacros = function()
    for k, macro in ipairs(aura_env.combatMacros) do
        print(string.format("Combat Macro #%d [%d]", k, string.len(macro)));
        print(macro);
    end
    
    for k, macro in ipairs(aura_env.regularMacros) do
        print(string.format("Regular Macro #%d [%d]", k, string.len(macro)));
        print(macro);
    end
end

-- Message Function
aura_env.sendMsg = function(timer)
    local sendableMsg = string.format("%d", timer);
    local channel = nil;
    
    if (UnitInRaid("player") ~= nil) then
        channel = "RAID";
    elseif (UnitInParty("player") ~= nil) then
        channel = "PARTY"; 
    end
    
    if (channel ~= nil) then
        C_ChatInfo.SendAddonMessage(aura_env.prefix, sendableMsg, channel)
    end
end


aura_env.buildMacros();
if InCombatLockdown() then
    aura_env.setup = true;
else
    aura_env.setupMacros();
end

