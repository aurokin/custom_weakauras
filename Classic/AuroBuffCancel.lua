-- Trigger [PRINT_AURO_BUFF_CANCEL]
function(e)
    if (e == "PRINT_AURO_BUFF_CANCEL") then
        aura_env.printMacros();
    end
end

-- Actions Init
local buttonPrefix = "ABCButton";
local buffs = {};
local lines = {};
local macros = {};
table.insert(buffs, "Prayer of Spirit");
table.insert(buffs, "Divine Spirit");
table.insert(buffs, "Static Barrier");
table.insert(buffs, "Unending Breath");
table.insert(buffs, "Argent Dawn Commission");
table.insert(buffs, "Detect Lesser Invisibility");
table.insert(buffs, "Slip'kik's Savvy");
table.insert(buffs, "Greater Blessing of Wisdom");
table.insert(buffs, "Arcane Brilliance");
table.insert(buffs, "Armor of Faith");
table.insert(buffs, "Thorns");
table.insert(buffs, "Blessing of Sanctuary");
table.insert(buffs, "Agility");
table.insert(buffs, "Detect Greater Invisibility");
table.insert(buffs, "Blessing of Wisdom");
table.insert(buffs, "Renew");
table.insert(buffs, "Bloodthirst");
table.insert(buffs, "Arcane Intellect");
table.insert(buffs, "Bloodrage");
table.insert(buffs, "Armor");
table.insert(buffs, "Strength");
table.insert(buffs, "Greater Blessing of Sanctuary");
table.insert(buffs, "Detect Invisibility");
table.insert(buffs, "Holy Power");
table.insert(buffs, "Honorless Target");
table.insert(buffs, "Healing Way");
table.insert(buffs, "Innervate");
table.insert(buffs, "Amplify Magic");

local buildLines = function()
    for k, buff in ipairs(buffs) do
       table.insert(lines, "/cancelaura " .. buff .. "\n");
    end
end

local buildMacrosText = function()
    buildLines();
    local str = "";
    local numOfMacros = 1;
    local nextLen = string.len("/click " .. buttonPrefix) + 1;

    for k, line in ipairs(lines) do
        if (string.len(str .. line) + nextLen >= 255) then
            macros[numOfMacros] = str .. "/click " .. buttonPrefix .. tostring(numOfMacros + 1);
            str = line;
            numOfMacros = numOfMacros + 1;
        else
            str = str .. line;
        end
    end

    macros[numOfMacros] = str;
end

local buildMacros = function()
    buildMacrosText();

    for k, text in ipairs(macros) do
        local strKey = tostring(k);
        local curButton = buttonPrefix .. strKey;
        local b = _G[curButton] or CreateFrame('Button', curButton, nil, 'SecureActionButtonTemplate,SecureHandlerBaseTemplate');
        
        b:SetAttribute("type", "macro")
        b:SetAttribute("macrotext", text);
    end
end

buildMacros();

aura_env.printMacros = function()
    for k, macro in ipairs(macros) do
        print(string.format("Macro #%d [%d]", k, string.len(macro)));
        print(macro);
    end
end
