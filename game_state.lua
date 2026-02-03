-- game_state.lua
local M = {}

M.current = "menu" -- "menu", "playing", "victory", "gameover"
M.blinking = false
M.blinkTimer = 0
M.difficulty = "MEDIUM"

-- Unlock message variables
M.unlockMessageTimer = 0
M.unlockMessageY = 0
M.unlockMessageTargetY = 0

-- Music fade out variables
M.musicFadeOut = false

function M.set(newState)
    M.current = newState
end

function M.get()
    return M.current
end

function M.startBlink(duration)
    M.blinking = true
    M.blinkTimer = duration
end

function M.update(dt)
    if M.blinking then
        M.blinkTimer = M.blinkTimer - dt
        print("game_state.lua: Blinking. M.blinkTimer = " .. M.blinkTimer)
        if M.blinkTimer <= 0 then
            print("game_state.lua: Blink timer reached 0.")
            -- M.blinking is set to false in main.lua's update after this check
            -- This function just updates the timer.
        end
    end
    
    if M.unlockMessageTimer > 0 then
        M.unlockMessageTimer = M.unlockMessageTimer - dt
        local speed = 300 -- This should come from constants if possible
        if M.unlockMessageY > M.unlockMessageTargetY then
            M.unlockMessageY = M.unlockMessageY - speed * dt
            if M.unlockMessageY < M.unlockMessageTargetY then
                M.unlockMessageY = M.unlockMessageTargetY
            end
        end
    end
end

return M