-- Trigger [TRADE_SHOW, TRADE_MONEY_CHANGED, TRADE_ACCEPT_UPDATE, TRADE_REQUEST_CANCEL, UI_INFO_MESSAGE, UI_ERROR_MESSAGE, PRINT_LAST_TRADE]
function(e, ...)
    if (e == "TRADE_SHOW") then
        aura_env.resetState();
		aura_env.setTradeTarget();
	elseif (e == "TRADE_MONEY_CHANGED") then
		aura_env.updateMoney();
	elseif (e == "TRADE_ACCEPT_UPDATE") then
		aura_env.updateMoney();
	elseif (e == "TRADE_REQUEST_CANCEL") then
		aura_env.resetState();
	elseif (e == "UI_INFO_MESSAGE" or e == "UI_ERROR_MESSAGE") then
		local type, msg = ...;
		if (msg == ERR_TRADE_BAG_FULL or msg == ERR_TRADE_TARGET_BAG_FULL or msg == ERR_TRADE_CANCELLED
				or msg == ERR_TRADE_TARGET_MAX_LIMIT_CATEGORY_COUNT_EXCEEDED_IS) then
            aura_env.resetState();
		elseif (msg == ERR_TRADE_COMPLETE) then
			aura_env.printResult(false);
        end
    elseif (e == "PRINT_LAST_TRADE") then
        aura_env.printResult(true);
	end
end

-- Actions Init
aura_env.player = nil;
aura_env.target = nil;
aura_env.targetName = nil;

aura_env.printResult = function(fromManualEvent)
    if (aura_env.player ~= nil and aura_env.target ~= nil and aura_env.targetName ~= nil) then
        if (aura_env.player == 0 and aura_env.target ~= 0) then
            -- Received Gold
            local msg = aura_env.buildMessage(aura_env.target, aura_env.targetName, true);
            aura_env.sendMessage(msg, fromManualEvent);
        elseif (aura_env.target == 0 and aura_env.player ~= 0) then
            -- Gave Gold
            local msg = aura_env.buildMessage(aura_env.player, aura_env.targetName, false);
            aura_env.sendMessage(msg, fromManualEvent);
        end
    end
end

aura_env.buildMessage = function(gold, target, received)
    local action = "Gave";
    local where = "to";

    if (received) then
        action = "Received";
        where = "from";
    end

    gold = gold / 10000;

    return string.format("%s %d gold %s %s", action, gold, where, target);
end

aura_env.resetState = function()
    aura_env.player = nil;
    aura_env.target = nil;
    aura_env.targetName = nil;
end

aura_env.setTradeTarget = function()
    aura_env.targetName = UnitName("npc");
end

aura_env.updateMoney = function()
    aura_env.player = GetPlayerTradeMoney();
    aura_env.target = GetTargetTradeMoney();
end

aura_env.sendMessage = function(msg, fromManualEvent)
    if (fromManualEvent) then
        if (aura_env.config.chat.say) then
            SendChatMessage(msg ,"SAY");
        end

        if (aura_env.config.chat.yell) then
            SendChatMessage(msg ,"YELL");
        end
    else
        if (aura_env.config.chat.smart) then
            if (UnitInRaid("player") == 1) then
                SendChatMessage(msg ,"RAID");
            elseif (UnitInParty("player")) then
                SendChatMessage(msg ,"PARTY");
            end
        else
            if (aura_env.config.chat.party and UnitInParty("player")) then
                SendChatMessage(msg ,"PARTY");
            end
        
            if (aura_env.config.chat.raid and UnitInRaid("player") == 1) then
                SendChatMessage(msg ,"RAID");
            end
        end
    end 
end