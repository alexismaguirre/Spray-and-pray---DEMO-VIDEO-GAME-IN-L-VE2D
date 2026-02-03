-- menu.lua
local M = {}
local C = require("constants")
local SD = require("save_data")
local SM = require("seed_manager")
local GS = require("game_state")

M.menuOptionsBase = { "EASY", "NORMAL", "HARD" }
M.menuOptions = {}
M.selectedOption = 1

M.titleFont = nil
M.optionFont = nil
M.playerSprite = nil
M.seedInfoFont = nil -- Add a new variable for the seed info font

function M.load()
    M.titleFont = love.graphics.newFont(C.TITLE_FONT_PATH, 100)
    M.optionFont = love.graphics.newFont(C.OPTION_FONT_PATH, 32)
    M.playerSprite = love.graphics.newImage(C.PLAYER_SPRITE_PATH)
    M.seedInfoFont = love.graphics.newFont(C.OPTION_FONT_PATH, 14) -- Load this font once
    M.updateMenuOptions()
end

function M.updateMenuOptions()
    M.menuOptions = {unpack(M.menuOptionsBase)}
    if SD.saveData.noHitUnlocked then
        table.insert(M.menuOptions, "NO-HIT")
    end
end

function M.draw()
    local width = love.graphics.getWidth()
    local height = love.graphics.getHeight()

    love.graphics.clear(0, 0, 0)

    local titleHeight = M.titleFont:getHeight()
    local optionHeight = M.optionFont:getHeight()
    local spacing = 20

    local totalMenuHeight = titleHeight + spacing + (#M.menuOptions * (optionHeight + spacing))
    local startY = (height - totalMenuHeight) / 2

    love.graphics.setFont(M.titleFont)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Spray and Pray", 0, startY - 50, width, "center")

    love.graphics.setFont(M.optionFont)
    for i, option in ipairs(M.menuOptions) do
        local y = startY + titleHeight + spacing + (i - 1) * (optionHeight + spacing)

        if i == M.selectedOption then
            if GS.blinking then
                local blinkSpeed = 0.1
                local phase = (GS.blinkTimer % (blinkSpeed * 2)) / blinkSpeed
                if phase < 1 then
                    love.graphics.setColor(1, 0, 0)
                else
                    love.graphics.setColor(1, 1, 1)
                end
            else
                love.graphics.setColor(1, 0, 0)
            end
        else
            love.graphics.setColor(1, 1, 1)
        end

        local textWidth = M.optionFont:getWidth(option)
        local centerX = width / 2
        local textX = centerX - textWidth / 2
        local spritePadding = 10
        local playerSpriteWidth, playerSpriteHeight = 64, 64

        love.graphics.printf(option, 0, y, width, "center")

        if i == M.selectedOption then
            local scaleX = -playerSpriteWidth / M.playerSprite:getWidth()
            local scaleY = playerSpriteHeight / M.playerSprite:getHeight()
            local originX = M.playerSprite:getWidth()
            local originY = 0
            local drawX = textX - spritePadding - playerSpriteWidth
            local drawY = y + optionHeight / 2 - playerSpriteHeight / 2

            love.graphics.draw(M.playerSprite, drawX, drawY, 0, scaleX, scaleY, originX, originY)

            love.graphics.draw(M.playerSprite, textX + textWidth + spritePadding,
                y + optionHeight / 2 - playerSpriteHeight / 2,
                0, playerSpriteWidth / M.playerSprite:getWidth(), playerSpriteHeight / M.playerSprite:getHeight())
        end
    end

    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.setFont(M.seedInfoFont) -- Use the pre-loaded font here
    local seedText = "Current Seed: " .. SM.getSeedPreview(SM.currentSeedPattern)
    love.graphics.printf(seedText, 0, height - 40, width, "center")

    if not SM.seedInputActive then
        love.graphics.setColor(1, 1, 1)
        love.graphics.printf("Press 'S' to enter custom seed", 0, height - 80, width, "center")
    end
end

function M.drawUnlockPopup()
    if GS.unlockMessageTimer <= 0 then return end

    local width = love.graphics.getWidth()
    love.graphics.setFont(M.optionFont)
    love.graphics.setColor(1, 1, 0)
    local message = "NO-HIT MODE UNLOCKED!"
    love.graphics.printf(message, 0, GS.unlockMessageY, width, "center")
end

return M