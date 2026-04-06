local frame = CreateFrame("Frame")
frame:RegisterEvent("READY_CHECK")
frame:RegisterEvent("CHAT_MSG_ADDON")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("START_PLAYER_COUNTDOWN")

-- Register for addon message prefixes
local prefixes = {"BigWigs", "D5"}

-- Countdown state
local countdownTimer = nil

local function isBreakTimer(prefix, message)
    if (prefix == "BigWigs" and string.find(message, "Break")) or (prefix == "D5" and string.find(message, "BT")) then
        return true
    end
    return false
end

local function isPullTimer(prefix, message)
    if (prefix == "BigWigs" and string.find(message, "Pull")) or (prefix == "D5" and string.find(message, "PT")) then
        return true
    end
    return false
end

local function playCountdown(remainingTime)
    if remainingTime <= 0 then
        -- Countdown finished
        countdownTimer = nil
        return
    end

    -- Play countdown sound
    if remainingTime <= 10 then
        PlaySound(25477, "Master")
    end

    -- Schedule next countdown
    countdownTimer = C_Timer.After(1, function()
        playCountdown(remainingTime - 1)
    end)
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "START_PLAYER_COUNTDOWN" then
        local player, timer = ...
        -- Cancel any existing countdown
        if countdownTimer then
            countdownTimer:Cancel()
        end
        -- Start new countdown
        playCountdown(timer)
    elseif event == "PLAYER_LOGIN" then
        -- Register for addon message prefixes
        for _, prefix in ipairs(prefixes) do
            C_ChatInfo.RegisterAddonMessagePrefix(prefix)
        end
    elseif event == "CHAT_MSG_ADDON" then
        local prefix, message = ...
        -- Check if this is a pull timer (not a break timer) from BigWigs or DBM
        if isPullTimer(prefix, message) and not isBreakTimer(prefix, message) then
            PlaySoundFile(567478, "Master")
        end
    end
end)
