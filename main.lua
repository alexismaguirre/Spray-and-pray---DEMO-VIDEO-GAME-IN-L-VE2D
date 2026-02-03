local boss = require("boss")
local player = require("player")
local C = require("constants")
local SD = require("save_data")
local GS = require("game_state")
local M = require("menu")
local SM = require("seed_manager")
local Assets = require("game_assets")
local InputHandler = require("input_handler")
local GameManager = require("game_manager")

-- Estados del mouse hover para botones
local mouseHoverStates = {
    copyButtonHovered = false,
    randomButtonHovered = false,
    clearButtonHovered = false,
    endScreenCopyButtonHovered = false
}

function love.load()
    Assets.load()
    SD.loadGame()
    M.load()
    SM.load()
    boss.load()
    
    GameManager.init(boss, player, Assets, GS, M, SM, SD)
    InputHandler.init(GS, M, SM, player, Assets, GameManager, mouseHoverStates)
end

function love.update(dt)
    GS.update(dt)
    SM.update(dt)
    GameManager.update(dt)
    InputHandler.update(dt)
end

function love.draw()
    if GS.current == "menu" then
        M.draw()

    elseif GS.current == "playing" then
        player.draw()
        boss.draw()

    elseif GS.current == "victory" then
        love.graphics.clear(0.1, 0.4, 0.1)
        love.graphics.setColor(1, 1, 1)
        
        -- Mostrar dificultad en el texto de victoria
        local difficultyText = (GS.difficulty or "NORMAL") .. " VICTORY!"
        
        love.graphics.setFont(M.titleFont)
        love.graphics.printf(difficultyText, 0, love.graphics.getHeight()/2 - 100, love.graphics.getWidth(), "center")
        
        love.graphics.setFont(M.optionFont)
        love.graphics.printf("Press Enter to return to menu", 0, love.graphics.getHeight()/2 + 50, love.graphics.getWidth(), "center")

        SM.drawEndScreenSeedInfo(mouseHoverStates.endScreenCopyButtonHovered)

    elseif GS.current == "gameover" then
        love.graphics.clear(0.4, 0.1, 0.1)
        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(M.titleFont)
        love.graphics.printf("YOU DIED", 0, love.graphics.getHeight()/2 - 100, love.graphics.getWidth(), "center")
        love.graphics.setFont(M.optionFont)
        love.graphics.printf("Press Enter to return to menu", 0, love.graphics.getHeight()/2 + 50, love.graphics.getWidth(), "center")
        SM.drawEndScreenSeedInfo(mouseHoverStates.endScreenCopyButtonHovered)
    end

    M.drawUnlockPopup()

    if SM.seedInputActive then
        SM.drawSeedInput(
            mouseHoverStates.clearButtonHovered,
            mouseHoverStates.randomButtonHovered,
            mouseHoverStates.copyButtonHovered
        )
    end
end

-- Input Callbacks
function love.keypressed(key)
    InputHandler.keypressed(key)
end

function love.keyreleased(key)
    InputHandler.keyreleased(key)
end

function love.textinput(t)
    InputHandler.textinput(t)
end

function love.mousemoved(x, y, dx, dy)
    InputHandler.mousemoved(x, y, dx, dy)
end

function love.mousepressed(x, y, button)
    InputHandler.mousepressed(x, y, button)
end
