local M = {}
local C = require("constants")

M.music = nil
M.unlockSound = nil
M.selectSound = nil

function M.load()
    M.music = love.audio.newSource(C.MUSIC_PATH, "stream")
    M.music:setLooping(true)
    M.music:setVolume(C.INITIAL_MUSIC_VOLUME)

    M.unlockSound = love.audio.newSource(C.UNLOCK_SOUND_PATH, "static")
    M.selectSound = love.audio.newSource(C.SELECT_SOUND_PATH, "static")
end

return M