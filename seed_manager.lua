local M = {}
local C = require("constants")

M.seedInputActive = false
M.seedInputText = ""
M.currentSeedPattern = nil -- The actual seed pattern being used for the game
M.lastPlayedSeed = nil      -- Stores the seed of the last game played
M.showFullSeed = false

-- UI feedback timers
M.copyFeedbackTimer = 0
M.pasteFeedbackTimer = 0
M.endScreenCopyFeedbackTimer = 0

-- Backspace auto-delete variables
M.backspaceHeld = false
M.backspaceHoldTimer = 0

-- Add font variables to the module table
M.fontSeedInputTitle = nil
M.fontSeedInputText = nil
M.fontSeedInputPreview = nil -- For the 18pt font used in seed input
M.fontEndScreenSeed = nil
M.fontEndScreenFeedback = nil

-- New load function for seed_manager to load fonts once
function M.load()
    M.fontSeedInputTitle = love.graphics.newFont(C.OPTION_FONT_PATH, 28) -- Or a new font path if needed
    M.fontSeedInputText = love.graphics.newFont(C.OPTION_FONT_PATH, 18) -- Use the same path as your option font
    M.fontSeedInputPreview = love.graphics.newFont(C.OPTION_FONT_PATH, 18) -- For "X" button and preview text
    M.fontEndScreenSeed = love.graphics.newFont(C.OPTION_FONT_PATH, 16)
    M.fontEndScreenFeedback = love.graphics.newFont(C.OPTION_FONT_PATH, 20)
end


function M.generateRandomSeed()
    local seed = {}
    for i = 1, C.SEED_MAX_NUMBER do
        seed[i] = i
    end

    math.randomseed(os.time())
    for i = #seed, 2, -1 do
        local j = math.random(i)
        seed[i], seed[j] = seed[j], seed[i]
    end

    return seed
end

function M.parseSeedInput(input)
    local pattern = {}
    local seen = {}
    local valid = true

    local cleanedInput = input:gsub("[^%d,]+", "")
    for num in cleanedInput:gmatch("%d+") do
        local n = tonumber(num)
        if n == nil or n < 1 or n > C.SEED_MAX_NUMBER or seen[n] then
            valid = false
            break
        end
        table.insert(pattern, n)
        seen[n] = true
    end

    return valid and #pattern == C.SEED_LENGTH and pattern or nil
end

function M.getSeedPreview(seed)
    if not seed then return "Random (generated at start)" end
    if M.showFullSeed or #seed <= 10 then
        return table.concat(seed, ",")
    else
        return string.format("%d,%d,%d...%d,%d,%d (%d numbers)",
                seed[1], seed[2], seed[3],
                seed[#seed-2], seed[#seed-1], seed[#seed],
                #seed)
    end
end

function M.update(dt)
    if M.copyFeedbackTimer > 0 then
        M.copyFeedbackTimer = M.copyFeedbackTimer - dt
    end

    if M.pasteFeedbackTimer > 0 then
        M.pasteFeedbackTimer = M.pasteFeedbackTimer - dt
    end

    if M.endScreenCopyFeedbackTimer > 0 then
        M.endScreenCopyFeedbackTimer = M.endScreenCopyFeedbackTimer - dt
    end

    if M.seedInputActive and M.backspaceHeld then
        M.backspaceHoldTimer = M.backspaceHoldTimer + dt
        if M.backspaceHoldTimer >= C.BACKSPACE_INITIAL_DELAY then
            if M.backspaceHoldTimer % C.BACKSPACE_REPEAT_RATE <= dt then
                if #M.seedInputText > 0 then
                    M.seedInputText = M.seedInputText:sub(1, -2)
                end
            end
        end
    end
end

function M.drawSeedInput(clearButtonHovered, randomButtonHovered, copyButtonHovered)
    local width = love.graphics.getWidth()
    local height = love.graphics.getHeight()

    love.graphics.setColor(0, 0, 0, 0.85)
    love.graphics.rectangle("fill", 0, 0, width, height)

    local panelWidth, panelHeight = 600, 400
    local panelX, panelY = (width - panelWidth)/2, (height - panelHeight)/2

    love.graphics.setColor(0.1, 0.1, 0.1)
    love.graphics.rectangle("fill", panelX, panelY, panelWidth, panelHeight)

    love.graphics.setColor(1, 0, 0)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", panelX, panelY, panelWidth, panelHeight)
    love.graphics.setLineWidth(1)

    love.graphics.setColor(1, 0, 0)
    love.graphics.setFont(M.fontSeedInputTitle) -- Use pre-loaded font
    love.graphics.printf("CUSTOM SEED INPUT", panelX, panelY + 20, panelWidth, "center")

    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
    love.graphics.printf("Enter " .. C.SEED_LENGTH .. " unique numbers between 1-" .. C.SEED_MAX_NUMBER .. ":",
        panelX + 30, panelY + 60, panelWidth - 60, "left")

    local inputBoxY = panelY + 100
    local inputBoxX = panelX + 30
    local inputBoxW = panelWidth - 60
    local inputBoxH = 40

    love.graphics.setColor(0.15, 0.15, 0.15)
    love.graphics.rectangle("fill", inputBoxX, inputBoxY, inputBoxW, inputBoxH)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", inputBoxX, inputBoxY, inputBoxW, inputBoxH)

    local clearButtonSize = 25
    local clearButtonPadding = 5
    local clearButtonX = inputBoxX + inputBoxW - clearButtonSize - clearButtonPadding
    local clearButtonY = inputBoxY + (inputBoxH - clearButtonSize) / 2

    local effectiveInputWidth = inputBoxW - clearButtonSize - clearButtonPadding - 10

    love.graphics.setScissor(inputBoxX + 5, inputBoxY + 5, effectiveInputWidth, inputBoxH - 10)
    love.graphics.setColor(1, 1, 1)
    -- IMPORTANT: Set the font here to the one that matches the input text
    love.graphics.setFont(M.fontSeedInputText)
    local font = love.graphics.getFont() -- get currently set font for calculations
    local textWidth = font:getWidth(M.seedInputText)
    local visibleTextWidth = effectiveInputWidth

    local offsetX = 0
    if textWidth > visibleTextWidth then
        offsetX = textWidth - visibleTextWidth
    end

    love.graphics.print(M.seedInputText, inputBoxX + 5 - offsetX, inputBoxY + 10)

    if love.timer.getTime() % 1 < 0.5 then
        local cursorX = inputBoxX + 5 + font:getWidth(M.seedInputText) - offsetX
        if cursorX > (inputBoxX + effectiveInputWidth - 5) then
            cursorX = (inputBoxX + effectiveInputWidth - 5)
        end
        love.graphics.rectangle("fill", cursorX, inputBoxY + 10, 2, 20)
    end
    love.graphics.setScissor()

    if clearButtonHovered then
        love.graphics.setColor(0.8, 0.2, 0.2)
    else
        love.graphics.setColor(0.6, 0.1, 0.1)
    end
    love.graphics.rectangle("fill", clearButtonX, clearButtonY, clearButtonSize, clearButtonSize)
    love.graphics.setColor(1, 0, 0)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", clearButtonX, clearButtonY, clearButtonSize, clearButtonSize)
    love.graphics.setLineWidth(1)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputPreview) -- Use pre-loaded font for 'X'
    love.graphics.printf("X", clearButtonX, clearButtonY + 3, clearButtonSize, "center")
    -- The next line was redundant, love.graphics.setFont(love.graphics.newFont(18)) was called again.
    -- It's better to keep the font set, or explicitly set it for the next text if it changes.

    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font for preview
    local previewText = "Preview: " .. M.getSeedPreview(M.parseSeedInput(M.seedInputText))
    love.graphics.printf(previewText, panelX + 30, inputBoxY + 60, panelWidth - 60, "left")

    if M.seedInputText ~= "" then
        local isValid = M.parseSeedInput(M.seedInputText) ~= nil
        love.graphics.setColor(isValid and 0.2 or 1, isValid and 1 or 0.2, 0.2)
        love.graphics.printf(isValid and "Valid seed pattern" or "Invalid seed pattern",
            panelX + 30, inputBoxY + 90, panelWidth - 60, "left")
    end

    local buttonY = panelY + panelHeight - 120
    local buttonSpacing = 20

    local randomButtonX = panelX + 30
    local randomButtonWidth = (panelWidth - 60 - buttonSpacing) / 2
    if randomButtonHovered then
        love.graphics.setColor(0.5, 0.1, 0.1)
    else
        love.graphics.setColor(0.4, 0.05, 0.05)
    end
    love.graphics.rectangle("fill", randomButtonX, buttonY, randomButtonWidth, 40)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", randomButtonX, buttonY, randomButtonWidth, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
    love.graphics.printf("Random", randomButtonX, buttonY + 10, randomButtonWidth, "center")

    local copyButtonX = randomButtonX + randomButtonWidth + buttonSpacing
    local copyButtonWidth = (panelWidth - 60 - buttonSpacing) / 2

    if copyButtonHovered then
        love.graphics.setColor(0.5, 0.1, 0.1)
    else
        love.graphics.setColor(0.4, 0.05, 0.05)
    end
    love.graphics.rectangle("fill", copyButtonX, buttonY, copyButtonWidth, 40)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", copyButtonX, buttonY, copyButtonWidth, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
    love.graphics.printf("Copy", copyButtonX, buttonY + 10, copyButtonWidth, "center")

    if M.copyFeedbackTimer > 0 then
        love.graphics.setColor(0, 1, 0, math.min(1, M.copyFeedbackTimer * 2))
        love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
        love.graphics.printf("Copied!", panelX, buttonY - 30, panelWidth, "center")
    end

    if M.pasteFeedbackTimer > 0 then
        love.graphics.setColor(0, 1, 0, math.min(1, M.pasteFeedbackTimer * 2))
        love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
        love.graphics.printf("Pasted!", panelX, buttonY - 30, panelWidth, "center")
    end

    local actionButtonY = panelY + panelHeight - 60

    love.graphics.setColor(0.4, 0.2, 0.2)
    love.graphics.rectangle("fill", panelX + 30, actionButtonY, 120, 40)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", panelX + 30, actionButtonY, 120, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
    love.graphics.printf("CANCEL", panelX + 30, actionButtonY + 10, 120, "center")

    local acceptValid = M.seedInputText == "" or M.parseSeedInput(M.seedInputText) ~= nil
    love.graphics.setColor(acceptValid and 0.2 or 0.4, 0.4, 0.2)
    love.graphics.rectangle("fill", panelX + panelWidth - 150, actionButtonY, 120, 40)
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", panelX + panelWidth - 150, actionButtonY, 120, 40)
    love.graphics.setColor(1, 1, 1)
    love.graphics.setFont(M.fontSeedInputText) -- Use pre-loaded font
    love.graphics.printf("ACCEPT", panelX + panelWidth - 150, actionButtonY + 10, 120, "center")
end

function M.drawEndScreenSeedInfo(endScreenCopyButtonHovered)
    if not M.lastPlayedSeed then return end

    local width = love.graphics.getWidth()
    local height = love.graphics.getHeight()
    local font = M.fontEndScreenSeed -- Use pre-loaded font

    local boxWidth = 500
    local boxHeight = 60
    local boxX = (width - boxWidth) / 2
    local boxY = height - boxHeight - 20

    love.graphics.setColor(0.2, 0.2, 0.2, 0.8)
    love.graphics.rectangle("fill", boxX, boxY, boxWidth, boxHeight)
    love.graphics.setColor(0.5, 0.5, 0.5, 1)
    love.graphics.setLineWidth(2)
    love.graphics.rectangle("line", boxX, boxY, boxWidth, boxHeight)
    love.graphics.setLineWidth(1)

    love.graphics.setFont(font)
    love.graphics.setColor(1, 1, 1)

    local seedPrefix = "Seed: "
    local fullSeedText = seedPrefix .. table.concat(M.lastPlayedSeed, ",")
    local buttonWidth = 80
    local padding = 10
    local availableTextWidth = boxWidth - (10 + buttonWidth + padding)

    local displaySeedText = fullSeedText
    local currentTextWidth = font:getWidth(fullSeedText)

    if currentTextWidth > availableTextWidth then
        local ellipsis = "..."
        local ellipsisWidth = font:getWidth(ellipsis)
        local charsToRemove = 1
        repeat
            local tempText = string.sub(fullSeedText, 1, #fullSeedText - charsToRemove) .. ellipsis
            if font:getWidth(tempText) <= availableTextWidth then
                displaySeedText = tempText
                break
            end
            charsToRemove = charsToRemove + 1
        until #fullSeedText - charsToRemove < #seedPrefix
        if #fullSeedText - charsToRemove < #seedPrefix then
            displaySeedText = seedPrefix .. ellipsis
        end
    end

    local textX = boxX + 10
    local textY = boxY + (boxHeight - font:getHeight()) / 2

    love.graphics.print(displaySeedText, textX, textY)

    local buttonHeight = 30
    local buttonX = boxX + boxWidth - buttonWidth - 10
    local buttonY = boxY + (boxHeight - buttonHeight) / 2

    if endScreenCopyButtonHovered then
        love.graphics.setColor(0.3, 0.3, 0.3)
    else
        love.graphics.setColor(0.1, 0.1, 0.1)
    end
    love.graphics.rectangle("fill", buttonX, buttonY, buttonWidth, buttonHeight)
    love.graphics.setColor(0.7, 0.7, 0.7)
    love.graphics.rectangle("line", buttonX, buttonY, buttonWidth, buttonHeight)
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf("Copy", buttonX, buttonY + (buttonHeight - font:getHeight()) / 2, buttonWidth, "center")

    if M.endScreenCopyFeedbackTimer > 0 then
        love.graphics.setColor(1, 1, 1, math.min(1, M.endScreenCopyFeedbackTimer * 2))
        love.graphics.setFont(M.fontEndScreenFeedback) -- Use pre-loaded font
        love.graphics.printf("Seed Copied!", 0, boxY - 40, width, "center")
    end
end

return M