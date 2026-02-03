-- save_data.lua
local json = require("json")

local M = {}

M.saveData = {
    noHitUnlocked = false
}
local saveFileName = "savegame.json"

function M.saveGame()
    local dataString = json.encode(M.saveData)
    local file, err = io.open(saveFileName, "w")
    if file then
        file:write(dataString)
        file:close()
    else
        -- Optionally handle error, e.g., print(err)
    end
end

function M.loadGame()
    local file = io.open(saveFileName, "r")
    if file then
        local dataString = file:read("*a")
        file:close()
        local data = json.decode(dataString)
        if data and data.noHitUnlocked ~= nil then
            M.saveData.noHitUnlocked = data.noHitUnlocked
        end
    end
end

return M