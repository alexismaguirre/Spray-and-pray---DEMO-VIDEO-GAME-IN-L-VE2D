local boss = require("boss")
local level = {}
level.current = 1
level.gameState = "playing" -- "playing" o "victory"

function level.load(n)
    level.current = n or 1
    level.gameState = "playing"
    boss.load(level.current)
end

function level.update(dt)
    if level.gameState == "playing" then
        if boss.hp <= 0 then
            if level.current < 10 then
                level.current = level.current + 1
                boss.load(level.current)
            else
                level.gameState = "victory"
            end
        end
    end
end

function level.draw()
    if level.gameState == "victory" then
        -- Pantalla de felicitaciones
        love.graphics.setColor(0, 1, 0)
        love.graphics.printf("¡FELICITACIONES!", 0, 300, love.graphics.getWidth(), "center")
        love.graphics.printf("Has completado todos los niveles", 0, 350, love.graphics.getWidth(), "center")
        love.graphics.printf("Presiona ENTER para jugar de nuevo", 0, 400, love.graphics.getWidth(), "center")
        love.graphics.setColor(1, 1, 1)
    else
        -- Dibujo normal del nivel
        love.graphics.setColor(1, 1, 1)
        love.graphics.print("Nivel " .. level.current, 20, 60)
    end
end

function level.keypressed(key)
    if level.gameState == "victory" and key == "return" then
        level.load(1) -- Reinicia al nivel 1
    end
end

return level