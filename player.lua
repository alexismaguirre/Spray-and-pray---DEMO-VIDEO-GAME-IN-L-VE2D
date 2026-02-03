local player = {}

player.x = 960
player.y = 900
player.speed = 500
player.hp = 10
player.bullets = {}
player.difficulty = "HARD"
player.shootCooldown = 0.2
player.shootTimer = 0
player.facingRight = true
player.isShootingAnim = false
player.shootAnimTimer = 0
player.shootAnimDuration = 0.05
player.shootAnimPhase = 0
player.wasMoving = false
player.width = 64
player.height = 64

player.joystick = nil
player.deadzone = 0.2
player.joystickShootButton = 1

local playerImage = nil
local heartImage = nil
local heartScale = 0.05

function player.load(diff, boss)
    player.x = 960
    player.y = 900
    player.hp = 10  -- valor por defecto

    if diff == "NO-HIT" then
        player.hp = 1
    end

    player.bullets = {}
    player.difficulty = diff or "HARD"
    player.shootTimer = 0
    bossRef = boss
    player.isShootingAnim = false
    player.shootAnimTimer = 0
    player.shootAnimPhase = 0
    player.wasMoving = false
    love.graphics.setColor(1, 1, 1)

    local joysticks = love.joystick.getJoysticks()
    player.joystick = joysticks[1]

    local img = love.graphics.newImage("assets/player.png")
    playerImage = love.graphics.newCanvas(player.width, player.height)
    love.graphics.setCanvas(playerImage)
    love.graphics.clear()
    love.graphics.draw(img, 0, 0, 0,
        player.width / img:getWidth(),
        player.height / img:getHeight())
    love.graphics.setCanvas()

    -- Cargar imagen del corazón
    heartImage = love.graphics.newImage("assets/heart.png")
end


function player.update(dt, boss)
    -- Verificar si el jefe está muerto (HP <= 0)
    if boss and boss.hp and boss.hp <= 0 then
        player.bullets = {}
        return
    end

    -- Movimiento con teclado o joystick
    local movingLeft = love.keyboard.isDown("left")
    local movingRight = love.keyboard.isDown("right")
    local movingUp = love.keyboard.isDown("up")
    local movingDown = love.keyboard.isDown("down")

    -- Movimiento con joystick
    if player.joystick then
        local axisX = player.joystick:getAxis(1)
        local axisY = player.joystick:getAxis(2)

        if math.abs(axisX) > player.deadzone then
            if axisX < 0 then
                movingLeft = true
                movingRight = false
            else
                movingRight = true
                movingLeft = false
            end
            player.x = player.x + axisX * player.speed * dt
        end

        if math.abs(axisY) > player.deadzone then
            if axisY < 0 then
                movingUp = true
                movingDown = false
            else
                movingDown = true
                movingUp = false
            end
            player.y = player.y + axisY * player.speed * dt
        end
    end

    -- Movimiento con teclado (si no hay joystick o está dentro de la zona muerta)
    if not player.joystick or (math.abs(player.joystick:getAxis(1)) <= player.deadzone and 
                              math.abs(player.joystick:getAxis(2)) <= player.deadzone) then
        if movingLeft then 
            player.x = player.x - player.speed * dt
            player.facingRight = false
        end
        if movingRight then 
            player.x = player.x + player.speed * dt
            player.facingRight = true
        end
        if movingUp then player.y = player.y - player.speed * dt end
        if movingDown then player.y = player.y + player.speed * dt end
    end

    -- Asegurar que el jugador no salga de los límites de la pantalla
    local screenWidth = 1920  -- Ancho de la pantalla
    local screenHeight = 1080 -- Alto de la pantalla
    
    -- Calcular los límites teniendo en cuenta el tamaño del jugador
    local minX = player.width / 2
    local maxX = screenWidth - player.width / 2
    local minY = player.height / 2
    local maxY = screenHeight - player.height / 2
    
    -- Aplicar los límites
    player.x = math.max(minX, math.min(player.x, maxX))
    player.y = math.max(minY, math.min(player.y, maxY))

    -- Resto de la lógica de actualización...
    player.wasMoving = movingLeft or movingRight

    if (player.difficulty == "NORMAL" or player.difficulty == "EASY") and not player.joystick then
        player.shootTimer = player.shootTimer - dt
        if love.keyboard.isDown("space") and player.shootTimer <= 0 then
            player.shoot()
            player.shootTimer = player.shootCooldown
        end
    end

    if player.isShootingAnim then
        player.shootAnimTimer = player.shootAnimTimer - dt
        if player.shootAnimTimer <= 0 then
            player.shootAnimPhase = player.shootAnimPhase + 1
            if player.shootAnimPhase >= 4 then
                player.isShootingAnim = false
            else
                player.shootAnimTimer = player.shootAnimDuration
            end
        end
    end

    for i = #player.bullets, 1, -1 do
        local b = player.bullets[i]
        if player.difficulty == "EASY" and b.dx and b.dy then
            b.x = b.x + b.dx * b.speed * dt
            b.y = b.y + b.dy * b.speed * dt
        else
            b.y = b.y - b.speed * dt
        end

        if b.y < -50 or b.x < -50 or b.x > 2000 then
            table.remove(player.bullets, i)
        end
    end

    player.x = math.max(player.width/2, math.min(player.x, 1920 - player.width/2))
    player.y = math.max(player.height/2, math.min(player.y, 1080 - player.height/2))
end

function player.draw()
    local drawFacingRight = player.facingRight
    if player.isShootingAnim then
        if player.shootAnimPhase % 2 == 1 then
            drawFacingRight = not drawFacingRight
        end
    end

    if playerImage then
        if drawFacingRight then
            love.graphics.draw(
                playerImage,
                player.x + player.width / 2,
                player.y - player.height / 2,
                0,
                -1, 1
            )
        else
            love.graphics.draw(playerImage, player.x - player.width / 2, player.y - player.height / 2)
        end
    else
        love.graphics.setColor(0, 1, 0)
        love.graphics.circle("fill", player.x, player.y, 15)
        love.graphics.setColor(1, 1, 1)
    end

    for _, b in ipairs(player.bullets) do
        love.graphics.setColor(0, 1, 0)
        love.graphics.rectangle("fill", b.x, b.y, 4, 20)
    end

    love.graphics.setColor(1, 1, 1)

    -- Dibujar corazones representando la vida
    if heartImage then
        local scale = heartScale
        local spacing = heartImage:getWidth() * scale + 4
        local totalWidth = spacing * player.hp - 4  -- restamos el último espacio
        local startX = (1920 - totalWidth) / 2
        local y = 1080 - heartImage:getHeight() * scale - 10

        for i = 0, player.hp - 1 do
            love.graphics.draw(
                heartImage,
                startX + i * spacing,
                y,
                0,
                scale,
                scale
            )
        end
    end

    -- Mostrar info adicional
    -- love.graphics.print("Player HP: " .. player.hp, 20, 20)
    if player.joystick then
        love.graphics.print("Joystick: " .. player.joystick:getName(), 20, 40)
    end
end

function player.keypressed(key)
    if key == "space" and player.difficulty ~= "MEDIUM" and not player.joystick then
        player.shoot()
    end
end

function player.joystickpressed(joystick, button)
    if joystick == player.joystick and button == player.joystickShootButton and player.difficulty ~= "MEDIUM" then
        player.shoot()
    end
end

function player.shoot()
    if boss and boss.hp and boss.hp <= 0 then
        return  -- No disparar si el jefe está muerto
    end
    
    local bullet = {x = player.x, y = player.y, speed = 800}
    love.graphics.setColor(0, 1, 0)

    if player.difficulty == "EASY" and bossRef then
        local dx = bossRef.x - player.x
        local dy = bossRef.y - player.y
        local len = math.sqrt(dx * dx + dy * dy)
        bullet.dx = dx / len
        bullet.dy = dy / len
    end

    table.insert(player.bullets, bullet)

    if not player.wasMoving then
        player.isShootingAnim = true
        player.shootAnimTimer = player.shootAnimDuration
        player.shootAnimPhase = 0
    end
end

function player.isCollidingWithPoint(px, py)
    local dx = math.abs(px - player.x)
    local dy = math.abs(py - player.y)
    local halfDiagonal = 32 / 2
    return (dx + dy) <= halfDiagonal
end

return player
