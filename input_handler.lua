-- input_handler.lua
local M = {} 

-- These are now fields of M, initialized to nil
M.GS = nil
M.Menu = nil
M.SeedManager = nil
M.Player = nil
M.Assets = nil
M.GameManager = nil
M.mouseHoverStates = nil
local C = require("constants") 

function M.init(_GS, _Menu, _SeedManager, _Player, _Assets, _GameManager, _mouseHoverStates)
    -- Correctly assign to the fields of M
    M.GS = _GS
    M.Menu = _Menu
    M.SeedManager = _SeedManager
    M.Player = _Player
    M.Assets = _Assets
    M.GameManager = _GameManager
    M.mouseHoverStates = _mouseHoverStates
end

function M.update(dt)
    -- ... your update logic ...
    if M.SeedManager.seedInputActive and M.SeedManager.backspaceHeld then
        M.SeedManager.backspaceHoldTimer = M.SeedManager.backspaceHoldTimer + dt
        if M.SeedManager.backspaceHoldTimer >= C.BACKSPACE_INITIAL_DELAY then
            if M.SeedManager.backspaceHoldTimer % C.BACKSPACE_REPEAT_RATE <= dt then
                if #M.SeedManager.seedInputText > 0 then
                    M.SeedManager.seedInputText = M.SeedManager.seedInputText:sub(1, -2)
                end
            end
        end
    end
end

function M.keypressed(key)
    if key == "escape" then
        if M.SeedManager.seedInputActive then
            M.SeedManager.seedInputActive = false
            M.SeedManager.seedInputText = ""
            if M.SeedManager.currentSeedPattern ~= nil and #M.SeedManager.currentSeedPattern == 0 then
                M.SeedManager.currentSeedPattern = nil
            end
            M.SeedManager.backspaceHeld = false
            M.SeedManager.backspaceHoldTimer = 0
        elseif M.GS.current == "menu" then
            love.event.quit()
        elseif M.GS.current == "playing" then
            M.GS.set("menu")
            M.Assets.music:stop()
            M.Menu.updateMenuOptions()
            M.Menu.selectedOption = 1
        end
    end

    if M.GS.current == "menu" then
        if M.SeedManager.seedInputActive then
            if key == "return" then
                if M.SeedManager.seedInputText == "" then
                    M.SeedManager.currentSeedPattern = nil
                else
                    M.SeedManager.currentSeedPattern = M.SeedManager.parseSeedInput(M.SeedManager.seedInputText)
                end
                M.SeedManager.seedInputActive = false
                M.SeedManager.seedInputText = ""
                M.SeedManager.backspaceHeld = false
                M.SeedManager.backspaceHoldTimer = 0
            elseif key == "backspace" then
                M.SeedManager.backspaceHeld = true
                M.SeedManager.backspaceHoldTimer = 0
                if #M.SeedManager.seedInputText > 0 then
                    M.SeedManager.seedInputText = M.SeedManager.seedInputText:sub(1, -2)
                end
            elseif key == "tab" then
                M.SeedManager.showFullSeed = not M.SeedManager.showFullSeed
            elseif key == "c" and (love.keyboard.isDown("lctrl") or love.keyboard.isDown("rctrl")) then
                if #M.SeedManager.seedInputText > 0 then
                    love.system.setClipboardText(M.SeedManager.seedInputText)
                    M.SeedManager.copyFeedbackTimer = 1
                end
            elseif key == "v" and (love.keyboard.isDown("lctrl") or love.keyboard.isDown("rctrl")) then
                local pastedText = love.system.getClipboardText()
                if pastedText then
                    M.SeedManager.seedInputText = pastedText
                    M.SeedManager.pasteFeedbackTimer = 1
                end
            end
        else -- Menu navigation logic
            if key == "up" then
                M.Menu.selectedOption = M.Menu.selectedOption - 1
                if M.Menu.selectedOption < 1 then M.Menu.selectedOption = #M.Menu.menuOptions end
            elseif key == "down" then
                M.Menu.selectedOption = M.Menu.selectedOption + 1
                if M.Menu.selectedOption > #M.Menu.menuOptions then M.Menu.selectedOption = 1 end
            elseif key == "return" then
                if not M.GS.blinking then
                    M.GS.startBlink(C.BLINK_DURATION)
                    M.Assets.selectSound:play()
                end
            elseif key == "s" then
                M.SeedManager.seedInputActive = true
                M.SeedManager.seedInputText = ""
                M.SeedManager.showFullSeed = false
                M.SeedManager.currentSeedPattern = nil
            end
        end
    elseif M.GS.current == "victory" or M.GS.current == "gameover" then
        if key == "return" then
            M.GS.set("menu")
            M.Assets.music:stop()
            M.Menu.updateMenuOptions()
            M.Menu.selectedOption = 1
            M.SeedManager.currentSeedPattern = nil
            M.SeedManager.lastPlayedSeed = nil
            M.SeedManager.endScreenCopyFeedbackTimer = 0
        elseif key == "c" and (love.keyboard.isDown("lctrl") or love.keyboard.isDown("rctrl")) then
            if M.SeedManager.lastPlayedSeed then
                love.system.setClipboardText(table.concat(M.SeedManager.lastPlayedSeed, ","))
                M.SeedManager.endScreenCopyFeedbackTimer = 1.5
            end
        end
    elseif M.GS.current == "playing" then
        M.Player.keypressed(key)
    end
end

function M.keyreleased(key)
    if M.SeedManager.seedInputActive and key == "backspace" then
        M.SeedManager.backspaceHeld = false
        M.SeedManager.backspaceHoldTimer = 0
    end
end

function M.textinput(t)
    if M.SeedManager.seedInputActive then
        if not (love.keyboard.isDown("lctrl") or love.keyboard.isDown("rctrl")) then
            local panelWidth, panelHeight = 600, 400
            local inputBoxW = panelWidth - 60
            local clearButtonSize = 25
            local clearButtonPadding = 5
            local effectiveInputWidth = inputBoxW - clearButtonSize - clearButtonPadding - 10

            local currentTextWidth = love.graphics.getFont():getWidth(M.SeedManager.seedInputText .. t)

            if currentTextWidth < effectiveInputWidth then
                if t:match("[%d,]+") then
                    M.SeedManager.seedInputText = M.SeedManager.seedInputText .. t
                end
            end
        end
    end
end

function M.mousemoved(x, y, dx, dy)
    local width, height = love.graphics.getWidth(), love.graphics.getHeight()
    local panelWidth, panelHeight = 600, 400
    local panelX, panelY = (width - panelWidth)/2, (height - panelHeight)/2
    local buttonY = panelY + panelHeight - 120
    local buttonSpacing = 20

    -- Common button calculations (moved outside if/else for reuse)
    local randomButtonX = panelX + 30
    local randomButtonWidth = (panelWidth - 60 - buttonSpacing) / 2
    local copyButtonX = randomButtonX + randomButtonWidth + buttonSpacing
    local copyButtonWidth = (panelWidth - 60 - buttonSpacing) / 2
    local inputBoxY = panelY + 100
    local inputBoxX = panelX + 30
    local inputBoxW = panelWidth - 60
    local inputBoxH = 40
    local clearButtonSize = 25
    local clearButtonPadding = 5
    local clearButtonX = inputBoxX + inputBoxW - clearButtonSize - clearButtonPadding
    local clearButtonY = inputBoxY + (inputBoxH - clearButtonSize) / 2

    if M.SeedManager.seedInputActive then
        M.mouseHoverStates.randomButtonHovered = x >= randomButtonX and x <= randomButtonX + randomButtonWidth and
                                                 y >= buttonY and y <= buttonY + 40
        M.mouseHoverStates.copyButtonHovered = x >= copyButtonX and x <= copyButtonX + copyButtonWidth and
                                                 y >= buttonY and y <= buttonY + 40
        M.mouseHoverStates.clearButtonHovered = x >= clearButtonX and x <= clearButtonX + clearButtonSize and
                                                 y >= clearButtonY and y <= clearButtonY + clearButtonSize
    elseif M.GS.current == "victory" or M.GS.current == "gameover" then
        local boxWidth = 500
        local boxHeight = 60
        local boxX = (width - boxWidth) / 2
        local boxY = height - boxHeight - 20
        local endButtonWidth = 80
        local endButtonHeight = 30
        local endButtonX = boxX + boxWidth - endButtonWidth - 10
        local endButtonY = boxY + (boxHeight - endButtonHeight) / 2

        M.mouseHoverStates.endScreenCopyButtonHovered = x >= endButtonX and x <= endButtonX + endButtonWidth and
                                                         y >= endButtonY and y <= endButtonY + endButtonHeight
    end
end

function M.mousepressed(x, y, button)
    local width, height = love.graphics.getWidth(), love.graphics.getHeight()
    local panelWidth, panelHeight = 600, 400
    local panelX, panelY = (width - panelWidth)/2, (height - panelHeight)/2
    local buttonY = panelY + panelHeight - 120
    local buttonSpacing = 20

    -- Common button calculations (moved outside if/else for reuse)
    local randomButtonX = panelX + 30
    local randomButtonWidth = (panelWidth - 60 - buttonSpacing) / 2
    local copyButtonX = randomButtonX + randomButtonWidth + buttonSpacing
    local copyButtonWidth = (panelWidth - 60 - buttonSpacing) / 2
    local inputBoxY = panelY + 100
    local inputBoxX = panelX + 30
    local inputBoxW = panelWidth - 60
    local inputBoxH = 40
    local clearButtonSize = 25
    local clearButtonPadding = 5
    local clearButtonX = inputBoxX + inputBoxW - clearButtonSize - clearButtonPadding
    local clearButtonY = inputBoxY + (inputBoxH - clearButtonSize) / 2


    if M.SeedManager.seedInputActive and button == 1 then
        if x >= randomButtonX and x <= randomButtonX + randomButtonWidth and
           y >= buttonY and y <= buttonY + 40 then
            M.SeedManager.currentSeedPattern = M.SeedManager.generateRandomSeed()
            M.SeedManager.seedInputText = table.concat(M.SeedManager.currentSeedPattern, ",")
        end

        if x >= copyButtonX and x <= copyButtonX + copyButtonWidth and
           y >= buttonY and y <= buttonY + 40 then
            if M.SeedManager.currentSeedPattern then
                love.system.setClipboardText(table.concat(M.SeedManager.currentSeedPattern, ","))
                M.SeedManager.copyFeedbackTimer = 1
            end
        end

        if x >= clearButtonX and x <= clearButtonX + clearButtonSize and
           y >= clearButtonY and y <= clearButtonY + clearButtonSize then
            M.SeedManager.seedInputText = ""
            M.SeedManager.currentSeedPattern = nil
        end

        local actionButtonY = panelY + panelHeight - 60
        local cancelButtonX = panelX + 30
        local cancelButtonWidth = 120
        local acceptButtonX = panelX + panelWidth - 150
        local acceptButtonWidth = 120
        local buttonHeight = 40

        if x >= cancelButtonX and x <= cancelButtonX + cancelButtonWidth and
           y >= actionButtonY and y <= actionButtonY + buttonHeight then
            M.SeedManager.seedInputActive = false
            M.SeedManager.seedInputText = ""
            if M.SeedManager.currentSeedPattern ~= nil and #M.SeedManager.currentSeedPattern == 0 then
                M.SeedManager.currentSeedPattern = nil
            end
        end

        local acceptValid = M.SeedManager.seedInputText == "" or M.SeedManager.parseSeedInput(M.SeedManager.seedInputText) ~= nil
        if acceptValid and x >= acceptButtonX and x <= acceptButtonX + acceptButtonWidth and
           y >= actionButtonY and y <= actionButtonY + buttonHeight then
            if M.SeedManager.seedInputText == "" then
                M.SeedManager.currentSeedPattern = nil
            else
                M.SeedManager.currentSeedPattern = M.SeedManager.parseSeedInput(M.SeedManager.seedInputText)
            end
            M.SeedManager.seedInputActive = false
            M.SeedManager.seedInputText = ""
        end
    elseif (M.GS.current == "victory" or M.GS.current == "gameover") and button == 1 then
        local boxWidth = 500
        local boxHeight = 60
        local boxX = (width - boxWidth) / 2
        local boxY = height - boxHeight - 20
        local endButtonWidth = 80
        local endButtonHeight = 30
        local endButtonX = boxX + boxWidth - endButtonWidth - 10
        local endButtonY = boxY + (boxHeight - endButtonHeight) / 2

        if x >= endButtonX and x <= endButtonX + endButtonWidth and
           y >= endButtonY and y <= endButtonY + endButtonHeight then
            if M.SeedManager.lastPlayedSeed then
                love.system.setClipboardText(table.concat(M.SeedManager.lastPlayedSeed, ","))
                M.SeedManager.endScreenCopyFeedbackTimer = 1.5
            end
        end
    end
end

-- *** NEW TOUCH CALLBACKS ***
function M.touchpressed(id, x, y, pressure)
    -- Ensure Player is loaded and available via M.Player
    if M.Player then
        local joyDist = math.sqrt((x - M.Player.virtualJoystick.x)^2 + (y - M.Player.virtualJoystick.y)^2)
        if joyDist < M.Player.virtualJoystick.radius then
            M.Player.virtualJoystick.isDragging = true
            M.Player.virtualJoystick.touchId = id
            local angle = math.atan2(y - M.Player.virtualJoystick.y, x - M.Player.virtualJoystick.x)
            local clampedX = M.Player.virtualJoystick.x + math.cos(angle) * math.min(joyDist, M.Player.virtualJoystick.radius - M.Player.virtualJoystick.stickRadius)
            local clampedY = M.Player.virtualJoystick.y + math.sin(angle) * math.min(joyDist, M.Player.virtualJoystick.radius - M.Player.virtualJoystick.stickRadius)
            M.Player.virtualJoystick.stickX = clampedX
            M.Player.virtualJoystick.stickY = clampedY
        end

        local shootDist = math.sqrt((x - M.Player.virtualShootButton.x)^2 + (y - M.Player.virtualShootButton.y)^2)
        if shootDist < M.Player.virtualShootButton.radius then
            M.Player.virtualShootButton.isPressed = true
            M.Player.virtualShootButton.touchId = id
        end
    end

    -- Call Menu and SeedManager mousepressed for UI interaction if needed
    -- Note: You might need to adjust the parameters for these calls if Menu.mousepressed and SeedManager.mousepressed
    -- don't expect the same arguments as love.mousepressed (x, y, button, is_touch_event_flag).
    -- I'm assuming they take x, y, button (where 1 is left click/tap) and potentially mouseHoverStates.
    M.Menu.mousepressed(x, y, 1, M.mouseHoverStates)
    M.SeedManager.mousepressed(x, y, 1, M.mouseHoverStates)
end

function M.touchmoved(id, x, y, dx, dy, pressure)
    if M.Player and M.Player.virtualJoystick.isDragging and M.Player.virtualJoystick.touchId == id then
        local newStickX = x
        local newStickY = y

        local distFromCenter = math.sqrt((newStickX - M.Player.virtualJoystick.x)^2 + (newStickY - M.Player.virtualJoystick.y)^2)
        if distFromCenter > M.Player.virtualJoystick.radius - M.Player.virtualJoystick.stickRadius then
            local angle = math.atan2(newStickY - M.Player.virtualJoystick.y, newStickX - M.Player.virtualJoystick.x)
            newStickX = M.Player.virtualJoystick.x + math.cos(angle) * (M.Player.virtualJoystick.radius - M.Player.virtualJoystick.stickRadius)
            newStickY = M.Player.virtualJoystick.y + math.sin(angle) * (M.Player.virtualJoystick.radius - M.Player.virtualJoystick.stickRadius)
        end
        M.Player.virtualJoystick.stickX = newStickX
        M.Player.virtualJoystick.stickY = newStickY
    end
end

function M.touchreleased(id, x, y, pressure)
    if M.Player and M.Player.virtualJoystick.isDragging and M.Player.virtualJoystick.touchId == id then
        M.Player.virtualJoystick.isDragging = false
        M.Player.virtualJoystick.touchId = nil
        M.Player.virtualJoystick.stickX = M.Player.virtualJoystick.x
        M.Player.virtualJoystick.stickY = M.Player.virtualJoystick.y
    end

    if M.Player and M.Player.virtualShootButton.isPressed and M.Player.virtualShootButton.touchId == id then
        M.Player.virtualShootButton.isPressed = false
        M.Player.virtualShootButton.touchId = nil
    end
end

return M