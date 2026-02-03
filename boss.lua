local player = require("player")
local pattern = require("pattern")
local boss = {}

boss.x = 960
boss.y = 250
boss.hp = 10000
boss.maxHp = 10000
boss.pattern = nil
boss.bullets = {}
boss.timer = 0

-- Variables para animaciones y estado
boss.isAlive = true
boss.deathAnimationFinished = false
boss.deathAnimationTime = 0
boss.deathAnimationDuration = 4.0 -- Aumentado a 4 segundos
boss.explosionStartTime = 0.3
boss.explosionPeakTime = 0.7
boss.deathShader = nil
boss.explosionParticles = nil
boss.explosionRadius = 0
boss.tentacleGrowth = 1.0
boss.eyeOpacity = 1.0

-- Imágenes
boss.bossImage = love.graphics.newImage("assets/boss.png")
boss.tentacleImage = love.graphics.newImage("assets/boss_tentacle.png")
boss.explosionImage = love.graphics.newImage("assets/boss.png")

boss.scale = 0.75
boss.flashTimer = 0
boss.tentacleRotation = 0
boss.tentacleScale = 0.75
boss.tentacleTimer = 0
boss.rotationDirection = 1

-- Sistema de niveles
boss.level = 1
boss.knownPatterns = {}
boss.allPatterns = {
        pattern.radial, pattern.wave, pattern.randomSpray, pattern.spiral, 
        pattern.circleExpand, pattern.cross, pattern.grid, pattern.snake,
        pattern.sineCircle, pattern.doubleSpiral, pattern.hexagon, pattern.fan,
        pattern.clockwiseCircle, pattern.sineWave, pattern.scatter, pattern.vShape,

        pattern.flower, pattern.star, pattern.heart, pattern.diamond,
        pattern.zigzag, pattern.butterfly, pattern.chaos, pattern.rain,
        pattern.snow, pattern.meteor, pattern.blackHole, pattern.sunburst,
        pattern.mandelbrot, pattern.galaxy, pattern.tornado, pattern.atom,

        pattern.dna, pattern.pendulum, pattern.lissajous, pattern.boomerang,
        pattern.sawtooth, pattern.triangle, pattern.square, pattern.pentagram,
        pattern.octagon, pattern.concentric, pattern.arrow, pattern.crescent,
        pattern.infinity, pattern.parabola, pattern.hyperbola, pattern.ellipse,

        pattern.helix, pattern.vortex, pattern.rings, pattern.bigbang,
        pattern.fireworks, pattern.laser, pattern.radar, pattern.swirl,
        pattern.maze, pattern.fractal, pattern.quantum, pattern.magnetic,
        pattern.electric, pattern.gravity, pattern.blackhole2, pattern.wormhole,
        
        pattern.supernova, pattern.nebula, pattern.comet, pattern.asteroid,
        pattern.satellite, pattern.eclipse, pattern.moon, pattern.stars,
        pattern.milkyway, pattern.quasar, pattern.pulsar, pattern.cosmic,
        pattern.atomic, pattern.molecular, pattern.celestial, pattern.orbital,

        pattern.solar, pattern.lunar, pattern.planetary, pattern.stellar,
        pattern.interstellar, pattern.intergalactic, pattern.universal
}

-- Shaders y variables para animaciones
local levelUpShader = nil
local levelUpCanvas = nil
local levelUpText = "LEVEL UP!"
local levelUpFont = love.graphics.newFont(72)
local levelUpTime = 0
local levelUpDuration = 2.0
local levelUpActive = false

-- Shader eléctrico para la barra de vida
boss.electricShader = love.graphics.newShader([[
extern number time;
extern number health;

vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen_coords) {
    vec3 baseColor = vec3(0.4, 0.1, 0.6);
    
    float pulseSpeed = 3.0;
    float waveDensity = 25.0;
    float sparkFrequency = 50.0;
    
    float pos = uv.x * 1920.0;
    float pulse = sin(pos * 0.01 * waveDensity - time * pulseSpeed) * 0.5 + 0.5;
    float secondaryWave = cos(pos * 0.02 * (waveDensity * 1.5) - time * (pulseSpeed * 1.3)) * 0.3 + 0.3;
    float sparkRand = fract(sin(pos * 0.1) * 43758.5453 + time);
    float sparks = smoothstep(0.97, 1.0, sparkRand) * 2.0;
    float intensity = (pulse * 0.7 + secondaryWave * 0.3) * 0.8 + sparks;
    
    vec3 electricColor = mix(
        vec3(0.7, 0.3, 0.9),
        vec3(0.9, 0.6, 1.0),
        intensity * 1.2
    );
    
    vec3 finalColor = mix(baseColor, electricColor, intensity);
    float drainEffect = smoothstep(0.3, 0.1, health);
    finalColor = mix(finalColor, vec3(0.9, 0.2, 0.3), drainEffect * 0.7);
    
    if (health < 0.2) {
        float panicPulse = sin(time * 10.0) * 0.5 + 0.5;
        finalColor = mix(finalColor, vec3(1.0, 0.8, 0.9), panicPulse * (0.2 - health) * 5.0);
    }
    
    return vec4(finalColor, 1.0);
}
]])

-- Shader de muerte/explosión
boss.deathShader = love.graphics.newShader([[
    extern float progress;
    extern float time;
    extern vec2 fragCoord;
    
    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
        vec4 texColor = Texel(texture, texture_coords);
        
        // Efecto de disolución
        float dissolve = progress * 1.2;
        if (texture_coords.y < dissolve) {
            discard;
        }
        
        // Efecto de distorsión
        vec2 distortedCoords = texture_coords;
        distortedCoords.x += sin(time * 5.0 + texture_coords.y * 20.0) * 0.05 * progress;
        distortedCoords.y += cos(time * 3.0 + texture_coords.x * 15.0) * 0.05 * progress;
        
        // Obtener color con distorsión
        texColor = Texel(texture, distortedCoords);
        
        // Efecto de quemado
        float burn = smoothstep(0.7, 1.0, progress);
        texColor.rgb = mix(texColor.rgb, vec3(1.0, 0.3, 0.1), burn * 0.8);
        
        // Brillo final antes de desaparecer
        if (progress > 0.9) {
            float flash = (progress - 0.9) * 10.0;
            texColor.rgb += vec3(1.0, 0.8, 0.3) * flash;
        }
        
        return texColor * color;
    }
]])

-- Cargar shaders
function boss.loadShaders()
    local vs = [[
    vec4 position(mat4 transform_proj, vec4 vertex_position)
    {
        return transform_proj * vertex_position;
    }
    ]]

    local fs = [[
    extern float time;
    extern float progress;
    extern vec2 fragCoord;
    
    vec4 effect(vec4 color, Image texture, vec2 texture_coords, vec2 screen_coords) {
        float wave = sin(texture_coords.x * 20.0 + time * 10.0) * 0.05 * progress;
        vec2 distortedCoords = texture_coords;
        distortedCoords.y += wave;
        vec4 texColor = Texel(texture, distortedCoords);
        
        float rainbow = sin(time * 2.0 + texture_coords.x * 5.0) * 0.5 + 0.5;
        vec3 rainbowColor = vec3(
            sin(rainbow * 3.14159),
            sin(rainbow * 3.14159 + 2.094),
            sin(rainbow * 3.14159 + 4.188)
        );
        
        float pulse = sin(time * 5.0) * 0.2 + 0.8;
        texColor.rgb = mix(texColor.rgb, rainbowColor, progress * 0.7) * pulse;
        
        float edge = smoothstep(0.0, 0.1, progress) * (1.0 - smoothstep(0.9, 1.0, progress));
        texColor.rgb += edge * vec3(1.0, 0.7, 1.0) * progress;
        
        return texColor * color;
    }
    ]]

    levelUpShader = love.graphics.newShader(vs, fs)
    levelUpCanvas = love.graphics.newCanvas(800, 100)
end

function boss.load()
    boss.x = 960
    boss.y = 250
    boss.hp = 10000
    boss.maxHp = 10000
    boss.pattern = nil
    boss.bullets = {}
    boss.timer = 0
    boss.scale = 0.75
    boss.flashTimer = 0
    boss.tentacleRotation = 0
    boss.tentacleScale = 0.75
    boss.tentacleTimer = 0
    boss.rotationDirection = 1
    boss.level = 1
    boss.knownPatterns = {}
    boss.isAlive = true
    boss.deathAnimationState = false
    boss.deathAnimationTime = 0
    boss.tentacleGrowth = 1.0
    boss.eyeOpacity = 1.0
    boss.explosionRadius = 0
    boss.deathAnimationFinished = false
    
    if not levelUpShader then
        boss.loadShaders()
    end
    
    levelUpTime = 0
    levelUpActive = false


end

-- Al inicio del archivo, después de boss.allPatterns, agrega:






function boss.selectRandomPattern()
    local totalPatterns = #boss.patternSeed
    local percent = math.min(boss.level * 0.10, 1) -- 10% por nivel, hasta 100%
    local maxIndex = math.max(1, math.floor(totalPatterns * percent))

    -- Elegir un índice aleatorio dentro del rango permitido
    local seedIndex = math.random(1, maxIndex)
    local patternIndex = boss.patternSeed[seedIndex]

    boss.pattern = boss.allPatterns[patternIndex]

    -- Mensaje informativo (opcional)
    print(string.format("[Nivel %d] Usando patrón #%d (índice seed %d de %d posibles)",
        boss.level, patternIndex, seedIndex, maxIndex))
end


function boss.triggerLevelUp()
    levelUpActive = true
    levelUpTime = 0
end

function boss.update(dt)
    if not boss.isAlive and not boss.deathAnimationFinished then
        boss.deathAnimationTime = boss.deathAnimationTime + dt
        local progress = boss.deathAnimationTime / boss.deathAnimationDuration
        
        -- Crecimiento exponencial de tentáculos (rápido al inicio, luego se desacelera)
        if progress < 0.8 then  -- Los tentáculos dejan de crecer al 80% de la animación
            boss.tentacleGrowth = 1.0 + 3.0 * math.sin(progress * math.pi * 0.8)  -- Crecimiento con curva suave
        else
            -- Desvanecimiento de tentáculos en los últimos 20%
            boss.tentacleGrowth = math.max(0, boss.tentacleGrowth - dt * 2.0)
        end
        
        -- Explosión con retardo mínimo (comienza casi inmediatamente pero alcanza su peak más tarde)
        if progress < 0.1 then
            -- Inicio suave de la explosión
            boss.explosionRadius = 50 * math.sin(progress * math.pi * 5)
        elseif progress < 0.7 then
            -- Crecimiento fuerte de la explosión
            boss.explosionRadius = 50 + 450 * (1 - math.cos((progress-0.1) * math.pi * 0.6))
        else
            -- Desvanecimiento de la explosión
            boss.explosionRadius = math.max(0, boss.explosionRadius - dt * 600)
        end
        
        -- Ojo se desvanece progresivamente durante toda la animación
        boss.eyeOpacity = 1.0 - math.pow(progress, 1.5)  -- Curva de desvanecimiento no lineal
        
        -- Marcar como terminada cuando todo haya desaparecido
        if progress >= 1.0 and boss.explosionRadius <= 0 and boss.tentacleGrowth <= 0 then
            boss.deathAnimationFinished = true
        end
        
        return
    end

    -- Verificar si el boss murió
    if boss.hp <= 0 and boss.isAlive then
        boss.hp = 0
        boss.isAlive = false
        boss.bullets = {}  -- Eliminar todas las balas
        boss.deathAnimationTime = 0
        boss.deathAnimationFinished = false
        boss.tentacleGrowth = 1.0
        boss.eyeOpacity = 1.0
        boss.explosionRadius = 0
        return
    end

    -- Nivel dinámico según HP
    local newLevel = 11 - math.ceil(boss.hp / 1000)
    if newLevel > boss.level then
        boss.level = newLevel
        boss.triggerLevelUp()
    end

    -- Actualizar animación de nivel
    if levelUpActive then
        levelUpTime = levelUpTime + dt
        if levelUpTime >= levelUpDuration then
            levelUpActive = false
        end
    end
    
    -- Patrón de ataque
    boss.timer = boss.timer + dt
    if boss.timer > 0.5 then
        boss.selectRandomPattern()
        boss.timer = 0
        local newBullets = boss.pattern(player, boss.x, boss.y)
        for _, b in ipairs(newBullets) do
            table.insert(boss.bullets, b)
        end
    end

    -- Movimiento de balas
    for i = #boss.bullets, 1, -1 do
        local b = boss.bullets[i]
        b.x = b.x + math.cos(b.angle) * b.speed * dt
        b.y = b.y + math.sin(b.angle) * b.speed * dt
        if b.y > 1080 or b.y < 0 or b.x < 0 or b.x > 1920 then
            table.remove(boss.bullets, i)
        end
    end

    -- Detectar daño del jugador
    for i = #player.bullets, 1, -1 do
        local b = player.bullets[i]
        local dx = b.x - boss.x
        local dy = b.y - boss.y
        if math.sqrt(dx * dx + dy * dy) < 60 then
            boss.hp = boss.hp - 10
            boss.flashTimer = 0.1
            table.remove(player.bullets, i)
        end
    end

    -- Balas del boss colisionando con el jugador
    for i = #boss.bullets, 1, -1 do
        local b = boss.bullets[i]
        local dx = b.x - player.x
        local dy = b.y - player.y
        if math.sqrt(dx * dx + dy * dy) < 15 then
            if player.difficulty == "NO HIT" then
                player.hp = 0
            else
                player.hp = player.hp - 1
            end
            table.remove(boss.bullets, i)
        end
    end

    -- Parpadeo
    if boss.flashTimer > 0 then
        boss.flashTimer = boss.flashTimer - dt
    end

    -- Animación tentáculos
    boss.tentacleTimer = boss.tentacleTimer + dt
    if boss.tentacleTimer >= 10 then
        boss.tentacleTimer = 0
        boss.rotationDirection = -boss.rotationDirection
    end

    boss.tentacleRotation = boss.tentacleRotation + boss.rotationDirection * dt * 0.2
    boss.tentacleScale = 1 + 0.05 * math.sin(boss.tentacleTimer * 2)
end

function boss.drawLevelUp()
    if not levelUpActive then return end

    local progress = levelUpTime / levelUpDuration

    love.graphics.setCanvas(levelUpCanvas)
    love.graphics.clear(0, 0, 0, 0)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.setFont(levelUpFont)
    local text = levelUpText .. " " .. boss.level
    local fw = levelUpFont:getWidth(text)
    local fh = levelUpFont:getHeight()
    love.graphics.print(text, (levelUpCanvas:getWidth() - fw) / 2, (levelUpCanvas:getHeight() - fh) / 2)

    love.graphics.setCanvas()

    levelUpShader:send("time", levelUpTime)
    levelUpShader:send("progress", progress)

    love.graphics.setShader(levelUpShader)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.draw(
        levelUpCanvas,
        boss.x, boss.y + 540,
        0,
        1 + math.sin(levelUpTime * 5) * 0.1 * progress,
        1 + math.cos(levelUpTime * 5) * 0.1 * progress,
        levelUpCanvas:getWidth()/2,
        levelUpCanvas:getHeight()/2
    )
    love.graphics.setShader()

    if progress < 0.5 then
        local alpha = 1 - (progress * 2)
        local size = 500 * (progress * 2)
        love.graphics.setBlendMode("add")
        love.graphics.setColor(0.8, 0.4, 1, alpha)
        love.graphics.circle("fill", boss.x, boss.y, size)
        love.graphics.setBlendMode("alpha")
    end
end

function boss.drawDeathAnimation()
    local progress = boss.deathAnimationTime / boss.deathAnimationDuration

    -- Dibujar tentáculos creciendo y retorciéndose
    local w, h = boss.tentacleImage:getWidth(), boss.tentacleImage:getHeight()
    love.graphics.push()
    love.graphics.translate(boss.x, boss.y)
    love.graphics.rotate(boss.tentacleRotation * (1 + progress * 2))
    love.graphics.scale(boss.scale * boss.tentacleGrowth, boss.scale * boss.tentacleGrowth)

    boss.deathShader:send("progress", progress)
    boss.deathShader:send("time", boss.deathAnimationTime)
    love.graphics.setShader(boss.deathShader)
    love.graphics.setColor(1, 1, 1, 1 - progress * 0.5)
    love.graphics.draw(boss.tentacleImage, -w / 2, -h / 2)
    love.graphics.setShader()
    love.graphics.pop()

    -- Dibujar ojo si no se desvaneció completamente
    if boss.eyeOpacity > 0 then
        local ow, oh = boss.bossImage:getWidth(), boss.bossImage:getHeight()
        love.graphics.push()
        love.graphics.translate(boss.x, boss.y)
        love.graphics.scale(boss.scale, boss.scale)

        boss.deathShader:send("progress", progress)
        boss.deathShader:send("time", boss.deathAnimationTime)
        love.graphics.setShader(boss.deathShader)
        love.graphics.setColor(1, 1, 1, boss.eyeOpacity)
        love.graphics.draw(boss.bossImage, -ow / 2, -oh / 2)
        love.graphics.setShader()
        love.graphics.pop()
    end

    -- Dibujar explosión
    if boss.explosionRadius > 0 then
        love.graphics.setBlendMode("add")
        love.graphics.setColor(1, 0.7, 0.3, 0.5)
        love.graphics.circle("fill", boss.x, boss.y, boss.explosionRadius)

        love.graphics.setColor(1, 0.8, 0.4, 0.7)
        love.graphics.draw(boss.explosionImage, boss.x, boss.y, 
                          boss.deathAnimationTime * 2, 
                          boss.explosionRadius/100, boss.explosionRadius/100,
                          boss.explosionImage:getWidth()/2, boss.explosionImage:getHeight()/2)
        love.graphics.setBlendMode("alpha")
    end
end

function boss.draw()
    -- Solo dibujar la barra de vida si el boss está vivo
    if boss.isAlive then
        local barWidth = 1920
        local barHeight = 20
        local hpPercentage = boss.hp / boss.maxHp

        love.graphics.setColor(0.2, 0.2, 0.2, 0.8)
        love.graphics.rectangle("fill", 0, 10, barWidth, barHeight)

        love.graphics.setShader(boss.electricShader)
        boss.electricShader:send("time", love.timer.getTime())
        boss.electricShader:send("health", hpPercentage)
        love.graphics.setColor(1, 1, 1, 1)
        love.graphics.rectangle("fill", 0, 10, barWidth * hpPercentage, barHeight)
        love.graphics.setShader()
    end

    -- Dibujar animación de nivel (detrás del boss)
    boss.drawLevelUp()

    if boss.isAlive then
        -- Dibujar tentáculos (detrás del ojo)
        local w, h = boss.tentacleImage:getWidth(), boss.tentacleImage:getHeight()
        love.graphics.push()
        love.graphics.translate(boss.x, boss.y)
        love.graphics.rotate(boss.tentacleRotation)
        love.graphics.scale(boss.scale * boss.tentacleScale, boss.scale * boss.tentacleScale)
        love.graphics.draw(boss.tentacleImage, -w / 2, -h / 2)
        love.graphics.pop()

        -- Parpadeo rojo del ojo
        if boss.flashTimer > 0 then
            love.graphics.setColor(1, 0.2, 0.2)
        else
            love.graphics.setColor(1, 1, 1)
        end

        -- Dibujar ojo
        local ow, oh = boss.bossImage:getWidth(), boss.bossImage:getHeight()
        love.graphics.push()
        love.graphics.translate(boss.x, boss.y)
        love.graphics.scale(boss.scale, boss.scale)
        love.graphics.draw(boss.bossImage, -ow / 2, -oh / 2)
        love.graphics.pop()
        love.graphics.setColor(1, 1, 1)

        -- Dibujar balas
        for _, b in ipairs(boss.bullets) do
            love.graphics.rectangle("fill", b.x - 3, b.y - 5, 6, 6)
        end
    elseif not boss.deathAnimationFinished then
        -- Dibujar animación de muerte solo si no ha terminado
        boss.drawDeathAnimation()
    end
end


return boss