local M = {}
local boss = nil
local player = nil
local Assets = nil
local GS = nil
local Menu = nil
local SeedManager = nil
local SD = nil
local C = require("constants")

function M.init(_boss, _player, _Assets, _GS, _Menu, _SeedManager, _SD)
    boss = _boss
    player = _player
    Assets = _Assets
    GS = _GS
    Menu = _Menu
    SeedManager = _SeedManager
    SD = _SD
end

function M.update(dt)
    if GS.blinking and GS.blinkTimer <= 0 then
        GS.blinking = false

        if not SeedManager.currentSeedPattern then
            SeedManager.currentSeedPattern = SeedManager.generateRandomSeed()
        end
        boss.patternSeed = SeedManager.currentSeedPattern

        GS.difficulty = Menu.menuOptions[Menu.selectedOption]
        player.load(GS.difficulty, boss)
        boss.load()
        GS.set("playing")
        Assets.music:setVolume(C.INITIAL_MUSIC_VOLUME)
        Assets.music:play()
    end

    if GS.current == "playing" then
        player.update(dt, boss)
        boss.update(dt)

        if boss.deathAnimationFinished then
            GS.set("victory")
            GS.musicFadeOut = true
            SeedManager.lastPlayedSeed = SeedManager.currentSeedPattern

            if GS.difficulty == "HARD" and not SD.saveData.noHitUnlocked then
                SD.saveData.noHitUnlocked = true
                SD.saveGame()
                Menu.updateMenuOptions()
                Assets.unlockSound:play()
                GS.unlockMessageTimer = C.UNLOCK_MESSAGE_DURATION
                GS.unlockMessageY = love.graphics.getHeight() + 200
                GS.unlockMessageTargetY = love.graphics.getHeight() - C.UNLOCK_MESSAGE_OFFSET_Y
            end
        end

        if player.hp <= 0 then
            GS.set("gameover")
            GS.musicFadeOut = true
            SeedManager.lastPlayedSeed = SeedManager.currentSeedPattern
        end
    end

    if GS.musicFadeOut then
        local currentVolume = Assets.music:getVolume()
        currentVolume = currentVolume - (C.MUSIC_FADE_OUT_SPEED * dt)

        if currentVolume <= 0 then
            currentVolume = 0
            Assets.music:stop()
            GS.musicFadeOut = false
        end

        Assets.music:setVolume(currentVolume)
    end
end

return M
