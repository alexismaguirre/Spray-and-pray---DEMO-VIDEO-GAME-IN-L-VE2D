local bullet = require("bullet")
local pattern = {}

function pattern.getRandomPattern()
    local patterns = {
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

    return patterns[math.random(#patterns)]
end

function pattern.radial(_, x, y)
    local bullets = {}
    for i = 0, 11 do
        table.insert(bullets, bullet.create(x, y, 200, math.rad(i * 30)))
    end
    return bullets
end

function pattern.wave(_, x, y)
    local bullets = {}
    for i = 0, 9 do
        local angle = math.rad(90 + math.sin(love.timer.getTime() + i) * 45)
        table.insert(bullets, bullet.create(x + i * 40, y, 300, angle))
    end
    return bullets
end

function pattern.randomSpray(_, x, y)
    local bullets = {}
    for i = 1, 20 do
        local angle = math.rad(math.random(360))
        table.insert(bullets, bullet.create(x, y, 250, angle))
    end
    return bullets
end

function pattern.spiral(_, x, y)
    local bullets = {}
    local base_angle = love.timer.getTime() * 5
    for i = 0, 12 do
        local angle = base_angle + i * math.pi / 6
        table.insert(bullets, bullet.create(x, y, 200, angle))
    end
    return bullets
end

function pattern.circleExpand(_, x, y)
    local bullets = {}
    for i = 0, 23 do
        table.insert(bullets, bullet.create(x, y, 100 + i * 5, math.rad(i * 15)))
    end
    return bullets
end

function pattern.cross(_, x, y)
    local bullets = {}
    local angles = {0, math.pi/2, math.pi, 3*math.pi/2}
    for _, a in ipairs(angles) do
        table.insert(bullets, bullet.create(x, y, 300, a))
    end
    return bullets
end

function pattern.grid(player, x, y)
    local bullets = {}
    for i = -3, 3 do
        for j = -3, 3 do
            local bx = x + i * 40
            local by = y + j * 40
            local angle = math.atan2(player.y - by, player.x - bx)
            table.insert(bullets, bullet.create(bx, by, 200, angle))
        end
    end
    return bullets
end

function pattern.snake(_, x, y)
    local bullets = {}
    for i = 0, 9 do
        local angle = math.rad(90 + math.sin(love.timer.getTime() * 10 + i) * 60)
        table.insert(bullets, bullet.create(x + i * 15, y, 250, angle))
    end
    return bullets
end

function pattern.sineCircle(_, x, y)
    local bullets = {}
    local time = love.timer.getTime()
    for i = 0, 23 do
        local angle = math.rad(i * 15) + time
        local radius = 100 + math.sin(time * 5 + i) * 30
        local bx = x + math.cos(angle) * radius
        local by = y + math.sin(angle) * radius
        local dir = math.atan2(by - y, bx - x)
        table.insert(bullets, bullet.create(bx, by, 200, dir))
    end
    return bullets
end

function pattern.doubleSpiral(_, x, y)
    local bullets = {}
    local time = love.timer.getTime() * 3
    for i = 0, 11 do
        local angle1 = time + i * math.pi / 6
        local angle2 = -time + i * math.pi / 6
        table.insert(bullets, bullet.create(x, y, 220, angle1))
        table.insert(bullets, bullet.create(x, y, 220, angle2))
    end
    return bullets
end

function pattern.hexagon(_, x, y)
    local bullets = {}
    local angles = {0, math.pi/3, 2*math.pi/3, math.pi, 4*math.pi/3, 5*math.pi/3}
    for _, angle in ipairs(angles) do
        table.insert(bullets, bullet.create(x, y, 280, angle))
    end
    return bullets
end

function pattern.fan(_, x, y)
    local bullets = {}
    local start_angle = math.rad(60)
    local end_angle = math.rad(120)
    local steps = 7
    for i = 0, steps-1 do
        local angle = start_angle + i * (end_angle - start_angle) / (steps - 1)
        table.insert(bullets, bullet.create(x, y, 300, angle))
    end
    return bullets
end

function pattern.clockwiseCircle(_, x, y)
    local bullets = {}
    local time = love.timer.getTime()
    for i = 0, 15 do
        local angle = math.rad(i * 24) + time
        table.insert(bullets, bullet.create(x, y, 180, angle))
    end
    return bullets
end

function pattern.sineWave(_, x, y)
    local bullets = {}
    local time = love.timer.getTime()
    for i = 0, 15 do
        local angle = math.rad(90) + math.sin(time * 5 + i) * math.rad(45)
        table.insert(bullets, bullet.create(x + i * 25, y, 250, angle))
    end
    return bullets
end

function pattern.scatter(_, x, y)
    local bullets = {}
    for i = 1, 30 do
        local angle = math.rad(math.random(360))
        local speed = 150 + math.random() * 150
        table.insert(bullets, bullet.create(x, y, speed, angle))
    end
    return bullets
end

function pattern.vShape(_, x, y)
    local bullets = {}
    local base_angle = math.rad(60)
    for i = -3, 3 do
        local angle = base_angle + i * math.rad(10)
        table.insert(bullets, bullet.create(x + i * 20, y, 250, angle))
    end
    for i = -3, 3 do
        local angle = -base_angle + i * math.rad(10)
        table.insert(bullets, bullet.create(x + i * 20, y, 250, angle))
    end
    return bullets
end



-- Patrón de flor con pétalos
function pattern.flower(_, x, y)
    local bullets = {}
    for i = 0, 7 do
        local angle = math.rad(i * 45)
        table.insert(bullets, bullet.create(x, y, 150, angle))
        table.insert(bullets, bullet.create(x, y, 100, angle + math.rad(22.5)))
    end
    return bullets
end

-- Patrón de estrella con puntas
function pattern.star(_, x, y)
    local bullets = {}
    for i = 0, 4 do
        local angle = math.rad(i * 72)
        table.insert(bullets, bullet.create(x, y, 250, angle))
        table.insert(bullets, bullet.create(x, y, 250, angle + math.rad(36)))
    end
    return bullets
end

-- Patrón de corazón (disparo en forma de V)
function pattern.heart(_, x, y)
    local bullets = {}
    for i = 0, 5 do
        table.insert(bullets, bullet.create(x, y, 180, math.rad(210 + i * 10)))
        table.insert(bullets, bullet.create(x, y, 180, math.rad(330 - i * 10)))
    end
    return bullets
end

-- Patrón de diamante (rombos concéntricos)
function pattern.diamond(_, x, y)
    local bullets = {}
    for i = 1, 3 do
        local dist = 50 * i
        table.insert(bullets, bullet.create(x + dist, y, 100, math.rad(0)))
        table.insert(bullets, bullet.create(x, y + dist, 100, math.rad(90)))
        table.insert(bullets, bullet.create(x - dist, y, 100, math.rad(180)))
        table.insert(bullets, bullet.create(x, y - dist, 100, math.rad(270)))
    end
    return bullets
end

-- Patrón en zigzag
function pattern.zigzag(_, x, y)
    local bullets = {}
    for i = 0, 7 do
        local offset = (i % 2 == 0) and 30 or -30
        table.insert(bullets, bullet.create(x + offset, y + i * 40, 200, math.rad(90)))
    end
    return bullets
end

-- Patrón de mariposa (simétrico)
function pattern.butterfly(_, x, y)
    local bullets = {}
    for i = 0, 5 do
        local angle1 = math.rad(20 + i * 15)
        local angle2 = math.rad(340 - i * 15)
        table.insert(bullets, bullet.create(x, y, 180, angle1))
        table.insert(bullets, bullet.create(x, y, 180, angle2))
    end
    return bullets
end

-- Patrón caótico (direcciones aleatorias)
function pattern.chaos(_, x, y)
    local bullets = {}
    for i = 0, 15 do
        table.insert(bullets, bullet.create(x, y, math.random(100, 250), math.rad(math.random(0, 359))))
    end
    return bullets
end

-- Patrón de lluvia (desde arriba con variación)
function pattern.rain(_, x, y)
    local bullets = {}
    for i = 0, 9 do
        table.insert(bullets, bullet.create(x + (i * 40) - 180, y - 50, 300, math.rad(90 + math.random(-10, 10))))
    end
    return bullets
end

-- Patrón de nieve (movimiento lento y ondulado)
function pattern.snow(_, x, y)
    local bullets = {}
    for i = 0, 12 do
        local angle = math.rad(90 + math.sin(i) * 5)
        table.insert(bullets, bullet.create(x + (i * 40) - 240, y - 50, 150, angle))
    end
    return bullets
end

-- Patrón de meteoros (grupos de balas)
function pattern.meteor(_, x, y)
    local bullets = {}
    for i = 0, 3 do
        local angle = math.rad(i * 90 + 45)
        for j = 1, 5 do
            table.insert(bullets, bullet.create(x, y, 100 + j * 20, angle + math.rad(j * 5)))
        end
    end
    return bullets
end

-- Patrón de agujero negro (espiral hacia dentro)
function pattern.blackHole(_, x, y)
    local bullets = {}
    for i = 0, 36 do
        local angle = math.rad(i * 10)
        table.insert(bullets, bullet.create(x + math.cos(angle) * 300, y + math.sin(angle) * 300, 100, angle + math.rad(180)))
    end
    return bullets
end

-- Patrón de explosión solar (radial con variación)
function pattern.sunburst(_, x, y)
    local bullets = {}
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        local speed_variation = 150 + math.random(-50, 50)
        table.insert(bullets, bullet.create(x, y, speed_variation, angle))
    end
    return bullets
end

-- Patrón fractal de Mandelbrot (versión simplificada)
function pattern.mandelbrot(_, x, y)
    local bullets = {}
    local max_iter = 8
    for i = -5, 5 do
        for j = -5, 5 do
            local zx, zy = i/5, j/5
            local c = 0
            local zx2, zy2 = zx*zx, zy*zy
            while zx2 + zy2 < 4 and c < max_iter do
                zy = 2*zx*zy + j/10
                zx = zx2 - zy2 + i/10
                zx2, zy2 = zx*zx, zy*zy
                c = c + 1
            end
            if c < max_iter then
                table.insert(bullets, bullet.create(x + i*20, y + j*20, 100, math.rad(c*45)))
            end
        end
    end
    return bullets
end

-- Patrón espiral galáctica
function pattern.galaxy(_, x, y)
    local bullets = {}
    local arms = 3
    for i = 0, 72 do
        local arm = i % arms
        local angle = math.rad(i * 5)
        local radius = 10 + (i * 3)
        local spiral_offset = math.rad(arm * 120 + i * 2)
        local bx = x + math.cos(angle + spiral_offset) * radius
        local by = y + math.sin(angle + spiral_offset) * radius
        table.insert(bullets, bullet.create(bx, by, 100, angle + spiral_offset))
    end
    return bullets
end

-- Patrón de tornado (espiral vertical)
function pattern.tornado(_, x, y)
    local bullets = {}
    for i = 0, 24 do
        local height = i * 15
        local radius = 5 + i * 2
        local angle = math.rad(i * 30)
        local bx = x + math.cos(angle) * radius
        local by = y + height
        table.insert(bullets, bullet.create(bx, by, 50 + height/2, angle))
    end
    return bullets
end

-- Patrón de estructura atómica
function pattern.atom(_, x, y)
    local bullets = {}
    local electrons = 8
    local nucleus = 3
    -- Núcleo
    for i = 1, nucleus do
        table.insert(bullets, bullet.create(x, y, 0, 0))
    end
    -- Electrones en órbitas
    for i = 0, electrons-1 do
        local orbit_radius = 60 + (i%2)*30
        local angle = math.rad(i * 360/electrons)
        table.insert(bullets, bullet.create(
            x + math.cos(angle)*orbit_radius, 
            y + math.sin(angle)*orbit_radius, 
            120, angle + math.rad(90)))
    end
    return bullets
end

-- Patrón de doble hélice de ADN
function pattern.dna(_, x, y)
    local bullets = {}
    local strands = 2
    local steps = 12
    local height = 40
    local twist = math.rad(120)
    
    for i = 0, steps do
        for s = 0, strands-1 do
            local angle = twist * i + math.rad(s * 180)
            local bx = x + math.cos(angle) * 30
            local by = y + i * height/steps - height/2
            table.insert(bullets, bullet.create(bx, by, 150, angle + math.rad(90)))
        end
    end
    return bullets
end

-- Patrón de péndulo oscilante
function pattern.pendulum(_, x, y)
    local bullets = {}
    local count = 9
    local length = 150
    local max_angle = math.rad(60)
    
    for i = 0, count-1 do
        local phase = 2 * math.pi * i / count
        local current_angle = max_angle * math.sin(phase)
        local bx = x + math.sin(current_angle) * length
        local by = y + math.cos(current_angle) * length
        table.insert(bullets, bullet.create(bx, by, 100, current_angle + math.rad(180)))
    end
    return bullets
end

-- Patrón de curvas de Lissajous
function pattern.lissajous(_, x, y)
    local bullets = {}
    local a = 3
    local b = 2
    local delta = math.pi/2
    local steps = 24
    
    for i = 0, steps do
        local t = 2 * math.pi * i / steps
        local bx = x + 50 * math.sin(a * t + delta)
        local by = y + 50 * math.sin(b * t)
        table.insert(bullets, bullet.create(bx, by, 80, math.atan2(
            a * math.cos(a * t + delta), 
            b * math.cos(b * t))))
    end
    return bullets
end

-- Patrón de búmeran (trayectorias curvas)
function pattern.boomerang(_, x, y)
    local bullets = {}
    local count = 5
    local curve = math.rad(30)
    
    for i = 0, count-1 do
        local angle = math.rad(i * 360/count)
        local speed = 150 + i * 20
        table.insert(bullets, bullet.create(x, y, speed, angle, {
            curve = curve * (i%2 == 0 and 1 or -1)
        }))
    end
    return bullets
end

-- Patrón de diente de sierra (velocidad alternante)
function pattern.sawtooth(_, x, y)
    local bullets = {}
    local count = 12
    local max_speed = 200
    
    for i = 0, count-1 do
        local speed = max_speed * (i%3 + 1)/3
        local angle = math.rad(i * 360/count)
        table.insert(bullets, bullet.create(x, y, speed, angle))
    end
    return bullets
end

-- Patrón triangular (ondas triangulares)
function pattern.triangle(_, x, y)
    local bullets = {}
    local layers = 4
    local per_layer = 6
    
    for l = 1, layers do
        local radius = l * 40
        for i = 0, per_layer-1 do
            local angle = math.rad(i * 360/per_layer)
            if i % 2 == l % 2 then  -- Alternar para crear el patrón triangular
                local bx = x + math.cos(angle) * radius
                local by = y + math.sin(angle) * radius
                table.insert(bullets, bullet.create(bx, by, 100, angle))
            end
        end
    end
    return bullets
end

-- Patrón cuadrado (ondas cuadradas)
function pattern.square(_, x, y)
    local bullets = {}
    local sides = 4
    local per_side = 3
    
    for s = 0, sides-1 do
        local angle1 = math.rad(s * 90)
        local angle2 = math.rad((s + 1) * 90)
        for p = 1, per_side do
            local t = p/(per_side + 1)
            local bx = x + math.cos(angle1) * 100 * (1-t) + math.cos(angle2) * 100 * t
            local by = y + math.sin(angle1) * 100 * (1-t) + math.sin(angle2) * 100 * t
            table.insert(bullets, bullet.create(bx, by, 120, math.rad(s * 90 + 45)))
        end
    end
    return bullets
end

-- Patrón de pentagrama (estrella de 5 puntas)
function pattern.pentagram(_, x, y)
    local bullets = {}
    local points = 5
    local outer_radius = 100
    local inner_radius = 40
    
    for i = 0, points*2-1 do
        local angle = math.rad(i * 360/(points*2))
        local radius = i % 2 == 0 and outer_radius or inner_radius
        local bx = x + math.cos(angle) * radius
        local by = y + math.sin(angle) * radius
        table.insert(bullets, bullet.create(bx, by, 150, angle))
        
        -- Conectar los puntos para formar la estrella
        if i > 0 then
            local prev_angle = math.rad((i-1) * 360/(points*2))
            local prev_radius = (i-1) % 2 == 0 and outer_radius or inner_radius
            local mid_bullets = 3
            for m = 1, mid_bullets-1 do
                local t = m/mid_bullets
                local mid_bx = x + (math.cos(prev_angle)*(1-t) + math.cos(angle)*t) * (prev_radius*(1-t) + radius*t)
                local mid_by = y + (math.sin(prev_angle)*(1-t) + math.sin(angle)*t) * (prev_radius*(1-t) + radius*t)
                table.insert(bullets, bullet.create(mid_bx, mid_by, 120, (angle + prev_angle)/2))
            end
        end
    end
    return bullets
end

-- Patrón de octágono regular
function pattern.octagon(_, x, y)
    local bullets = {}
    local sides = 8
    local radius = 100
    
    for i = 0, sides-1 do
        local angle = math.rad(i * 360/sides)
        local bx = x + math.cos(angle) * radius
        local by = y + math.sin(angle) * radius
        table.insert(bullets, bullet.create(bx, by, 120, angle))
    end
    return bullets
end

-- Patrón de círculos concéntricos
function pattern.concentric(_, x, y)
    local bullets = {}
    local circles = 4
    local bullets_per_circle = 12
    
    for c = 1, circles do
        local radius = c * 30
        for i = 0, bullets_per_circle-1 do
            local angle = math.rad(i * 360/bullets_per_circle)
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * radius,
                y + math.sin(angle) * radius,
                100 + c * 20,
                angle))
        end
    end
    return bullets
end

-- Patrón de flecha apuntando hacia abajo
function pattern.arrow(_, x, y)
    local bullets = {}
    -- Punta de la flecha
    for i = -2, 2 do
        table.insert(bullets, bullet.create(x + i * 15, y - 60, 200, math.rad(270)))
    end
    -- Cuerpo de la flecha
    for i = -1, 1 do
        table.insert(bullets, bullet.create(x + i * 10, y, 200, math.rad(270)))
    end
    -- Plumas de la flecha
    table.insert(bullets, bullet.create(x - 30, y + 20, 200, math.rad(300)))
    table.insert(bullets, bullet.create(x + 30, y + 20, 200, math.rad(240)))
    return bullets
end

-- Patrón de media luna (crescent)
function pattern.crescent(_, x, y)
    local bullets = {}
    local points = 16
    local outer_radius = 80
    local inner_radius = 50
    
    for i = 0, points-1 do
        local angle = math.rad(i * 180/points + 180) -- Rango de 180 a 360 grados
        -- Borde exterior
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * outer_radius,
            y + math.sin(angle) * inner_radius,
            100,
            angle + math.rad(90)))
        -- Borde interior
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * inner_radius,
            y + math.sin(angle) * (inner_radius - 15),
            100,
            angle + math.rad(90)))
    end
    return bullets
end

-- Patrón de infinito (símbolo ∞)
function pattern.infinity(_, x, y)
    local bullets = {}
    local points = 24
    local width = 60
    local height = 40

    for i = 0, points - 1 do
        local t = i * math.pi * 2 / points
        -- Fórmula paramétrica para el símbolo infinito
        local bx = x + width * math.sin(t) / (1 + math.cos(t)^2)
        local by = y + height * math.sin(t) * math.cos(t) / (1 + math.cos(t)^2)
        -- Corrección: faltaba una coma y paréntesis
        local dx = width * (1 - math.sin(t)^2)
        local dy = height * (math.cos(t)^3 + math.cos(t))
        local angle = math.atan2(dy, dx)
        table.insert(bullets, bullet.create(bx, by, 80, angle))
    end

    return bullets
end

-- Patrón de parábola (disparos en forma parabólica)
function pattern.parabola(_, x, y)
    local bullets = {}
    local count = 12
    local width = 150
    local height = 100
    
    for i = 0, count-1 do
        local tx = (i - count/2) / (count/2)  -- Rango de -1 a 1
        local bx = x + tx * width
        local by = y - (1 - tx^2) * height
        table.insert(bullets, bullet.create(bx, by, 150, math.rad(90 + tx * 30)))
    end
    return bullets
end

-- Patrón de hipérbola (dos ramas curvas)
function pattern.hyperbola(_, x, y)
    local bullets = {}
    local count = 16
    local scale = 40
    
    for i = 0, count-1 do
        local t = (i - count/2) * 0.2 + 0.1  -- Evitar división por cero
        -- Rama derecha
        table.insert(bullets, bullet.create(
            x + scale * math.cosh(t),
            y + scale * math.sinh(t),
            120,
            math.atan(math.sinh(t))))
        -- Rama izquierda
        table.insert(bullets, bullet.create(
            x - scale * math.cosh(t),
            y + scale * math.sinh(t),
            120,
            math.atan(math.sinh(t)) + math.rad(180)))
    end
    return bullets
end

-- Patrón de elipse
function pattern.ellipse(_, x, y)
    local bullets = {}
    local points = 24
    local a = 80  -- Semieje mayor
    local b = 50  -- Semieje menor
    
    for i = 0, points-1 do
        local angle = math.rad(i * 360/points)
        local bx = x + a * math.cos(angle)
        local by = y + b * math.sin(angle)
        -- Ángulo de movimiento perpendicular a la tangente
        local move_angle = math.atan2(-a * math.sin(angle), b * math.cos(angle))
        table.insert(bullets, bullet.create(bx, by, 100, move_angle))
    end
    return bullets
end

-- Double helix spiral pattern
function pattern.helix(_, x, y)
    local bullets = {}
    for i = 0, 36 do
        local angle = math.rad(i * 10)
        local height = i * 8
        -- Left spiral
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * 40,
            y + height,
            120,
            angle + math.rad(90)))
        -- Right spiral
        table.insert(bullets, bullet.create(
            x + math.cos(angle + math.pi) * 40,
            y + height,
            120,
            angle + math.rad(90)))
    end
    return bullets
end

-- Intense swirling vortex pattern
function pattern.vortex(_, x, y)
    local bullets = {}
    for i = 0, 72 do
        local angle = math.rad(i * 5)
        local radius = 5 + i * 2
        local speed = 200 - i * 2
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * radius,
            y + math.sin(angle) * radius,
            speed,
            angle + math.rad(90)))
    end
    return bullets
end

-- Concentric expanding rings
function pattern.rings(_, x, y)
    local bullets = {}
    local ring_count = 5
    for r = 1, ring_count do
        for i = 0, 12 do
            local angle = math.rad(i * 30)
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * r * 40,
                y + math.sin(angle) * r * 40,
                80 + r * 20,
                angle))
        end
    end
    return bullets
end

-- Explosive big bang pattern
function pattern.bigbang(_, x, y)
    local bullets = {}
    for i = 0, 48 do
        local angle = math.rad(i * 7.5)
        local speed = 50 + math.random(150)
        table.insert(bullets, bullet.create(
            x, y, speed, angle, {
                acceleration = -speed * 0.2,
                max_speed = speed
            }))
    end
    return bullets
end

-- Fireworks explosion pattern
function pattern.fireworks(_, x, y)
    local bullets = {}
    local clusters = 8
    for c = 0, clusters-1 do
        local cluster_angle = math.rad(c * 45)
        local cluster_speed = 50 + math.random(50)
        local cluster_x = x + math.cos(cluster_angle) * 20
        local cluster_y = y + math.sin(cluster_angle) * 20
        
        for i = 0, 5 do
            local angle = cluster_angle + math.rad(-15 + math.random(30))
            table.insert(bullets, bullet.create(
                cluster_x, cluster_y,
                cluster_speed + math.random(20),
                angle, {
                    acceleration = -1.5,
                    color = {255, math.random(150, 255), 0}
                }))
        end
    end
    return bullets
end

-- Rotating laser beam pattern
function pattern.laser(_, x, y)
    local bullets = {}
    local beams = 3
    for b = 0, beams-1 do
        local angle = math.rad(b * 120 + math.random(15))
        for i = 0, 10 do
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * i * 15,
                y + math.sin(angle) * i * 15,
                0, angle, {
                    lifetime = 60,
                    width = 10,
                    length = 200,
                    color = {255, 0, 0, 200}
                }))
        end
    end
    return bullets
end

-- Scanning radar pattern
function pattern.radar(_, x, y)
    local bullets = {}
    local sweep_angle = (os.clock() * 60) % 360  -- One rotation per second
    for i = 0, 5 do
        local angle = math.rad(sweep_angle + i * 5)
        table.insert(bullets, bullet.create(
            x, y, 300, angle, {
                width = 5,
                length = 800,
                color = {0, 255, 0, 150},
                pierce = true
            }))
    end
    return bullets
end

-- Hypnotic swirl pattern
function pattern.swirl(_, x, y)
    local bullets = {}
    local arms = 5
    local current_time = os.clock()
    for i = 0, 36 do
        local base_angle = math.rad(i * 10)
        local swirl_offset = math.rad(math.sin(current_time + i * 0.2) * 60)
        table.insert(bullets, bullet.create(
            x + math.cos(base_angle) * 50,
            y + math.sin(base_angle) * 50,
            100,
            base_angle + swirl_offset))
    end
    return bullets
end

-- Maze-like pattern (requires custom collision)
function pattern.maze(_, x, y)
    local bullets = {}
    local grid_size = 8
    local cell_size = 40
    -- Horizontal walls
    for i = 0, grid_size do
        for j = 0, grid_size-1 do
            if math.random() > 0.7 then  -- 30% chance of wall
                local length = cell_size * (0.5 + math.random())
                table.insert(bullets, bullet.create(
                    x - grid_size*cell_size/2 + j*cell_size,
                    y - grid_size*cell_size/2 + i*cell_size,
                    0, 0, {
                        width = length,
                        height = 8,
                        stationary = true,
                        color = {100, 100, 255}
                    }))
            end
        end
    end
    -- Vertical walls
    for i = 0, grid_size-1 do
        for j = 0, grid_size do
            if math.random() > 0.7 then  -- 30% chance of wall
                local length = cell_size * (0.5 + math.random())
                table.insert(bullets, bullet.create(
                    x - grid_size*cell_size/2 + j*cell_size,
                    y - grid_size*cell_size/2 + i*cell_size,
                    0, math.rad(90), {
                        width = length,
                        height = 8,
                        stationary = true,
                        color = {100, 100, 255}
                    }))
            end
        end
    end
    return bullets
end

-- Recursive fractal pattern
function pattern.fractal(_, x, y, depth)
    depth = depth or 0
    local bullets = {}
    local branches = 4
    local max_depth = 3
    
    if depth < max_depth then
        for i = 0, branches-1 do
            local angle = math.rad(i * 90 + depth * 15)
            local length = 80 / (depth + 1)
            local bx = x + math.cos(angle) * length
            local by = y + math.sin(angle) * length
            
            table.insert(bullets, bullet.create(
                x, y, 100, angle, {
                    lifetime = 30,
                    color = {255, 255 - depth * 80, 0}
                }))
            
            -- Recursive call
            if math.random() > 0.5 then  -- 50% chance to branch
                local child_bullets = pattern.fractal(nil, bx, by, depth + 1)
                for _, b in ipairs(child_bullets) do
                    table.insert(bullets, b)
                end
            end
        end
    end
    return bullets
end

-- Quantum uncertainty pattern
function pattern.quantum(_, x, y)
    local bullets = {}
    local count = 12
    for i = 0, count-1 do
        local angle = math.rad(i * 30)
        -- Create bullet with random teleportation behavior
        table.insert(bullets, bullet.create(
            x, y, 150, angle, {
                quantum = true,
                teleport_distance = 100,
                teleport_chance = 0.1,
                color = {0, 255, 255}
            }))
    end
    return bullets
end

-- Magnetic attraction/repulsion pattern
function pattern.magnetic(_, x, y)
    local bullets = {}
    local poles = 8
    for i = 0, poles-1 do
        local angle = math.rad(i * 45)
        local polarity = (i % 2 == 0) and 1 or -1  -- Alternating poles
        
        -- North poles (repel)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * 60,
            y + math.sin(angle) * 60,
            0, 0, {
                magnetic_charge = 1 * polarity,
                radius = 120,
                color = polarity > 0 and {255, 0, 0} or {0, 0, 255}
            }))
    end
    return bullets
end

-- Electric arc pattern
function pattern.electric(_, x, y)
    local bullets = {}
    local arcs = 3
    local current_time = os.clock()
    
    for a = 0, arcs-1 do
        local start_angle = math.rad(a * 120 + current_time * 30)
        local segments = 5 + math.random(5)
        local last_x, last_y = x, y
        
        for s = 1, segments do
            local segment_length = 30 + math.random(30)
            local angle_variation = math.rad(-20 + math.random(40))
            local angle = start_angle + angle_variation
            
            local new_x = last_x + math.cos(angle) * segment_length
            local new_y = last_y + math.sin(angle) * segment_length
            
            table.insert(bullets, bullet.create(
                last_x, last_y, 0, angle, {
                    electric_arc = true,
                    target_x = new_x,
                    target_y = new_y,
                    lifetime = 15,
                    color = {100 + math.random(155), 100 + math.random(155), 255}
                }))
            
            last_x, last_y = new_x, new_y
        end
    end
    return bullets
end

-- Gravity well pattern
function pattern.gravity(_, x, y)
    local bullets = {}
    -- Create central gravity well
    table.insert(bullets, bullet.create(
        x, y, 0, 0, {
            gravity_well = true,
            gravity_strength = 500,
            radius = 200,
            color = {150, 0, 150}
        }))
    
    -- Create orbiting bullets
    for i = 0, 12 do
        local angle = math.rad(i * 30)
        local distance = 80 + math.random(40)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * distance,
            y + math.sin(angle) * distance,
            50 + math.random(50),
            angle + math.rad(90), {
                affected_by_gravity = true,
                color = {255, 255, 0}
            }))
    end
    return bullets
end

-- Black hole with accretion disk
function pattern.blackhole2(_, x, y)
    local bullets = {}
    -- Event horizon
    table.insert(bullets, bullet.create(
        x, y, 0, 0, {
            black_hole = true,
            radius = 60,
            pull_strength = 800,
            color = {0, 0, 0}
        }))
    
    -- Accretion disk
    for i = 0, 36 do
        local angle = math.rad(i * 10)
        local distance = 80 + math.random(40)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * distance,
            y + math.sin(angle) * distance,
            100,
            angle + math.rad(90), {
                orbit = true,
                orbit_center_x = x,
                orbit_center_y = y,
                color = {100 + math.random(155), 100, 255}
            }))
    end
    return bullets
end

-- Wormhole with connecting portals
function pattern.wormhole(_, x, y)
    local bullets = {}
    local offset = 120
    local angle = math.rad((os.clock() * 45) % 360)
    
    -- Primary wormhole entrance
    table.insert(bullets, bullet.create(
        x + math.cos(angle) * offset,
        y + math.sin(angle) * offset,
        0, 0, {
            wormhole = true,
            paired_id = 1,
            radius = 40,
            color = {0, 200, 255}
        }))
    
    -- Secondary wormhole exit
    table.insert(bullets, bullet.create(
        x + math.cos(angle + math.pi) * offset,
        y + math.sin(angle + math.pi) * offset,
        0, 0, {
            wormhole = true,
            paired_id = 1,
            radius = 40,
            color = {255, 100, 0}
        }))
    
    -- Particles being sucked in
    for i = 0, 8 do
        local particle_angle = angle + math.rad(i * 45 + (os.clock() * 100) % 360)
        table.insert(bullets, bullet.create(
            x + math.cos(particle_angle) * (offset + 60),
            y + math.sin(particle_angle) * (offset + 60),
            150,
            particle_angle + math.rad(180), {
                wormhole_particle = true,
                color = {255, 255, 255}
            }))
    end
    return bullets
end

-- Massive exploding star pattern
function pattern.supernova(_, x, y)
    local bullets = {}
    local layers = 5
    local current_time = os.clock()
    
    -- Core explosion
    for i = 0, 72 do
        local angle = math.rad(i * 5)
        local pulse = math.sin(current_time * 5) * 0.5 + 0.5
        table.insert(bullets, bullet.create(
            x, y, 50 + pulse * 200, angle, {
                color = {255, 150 + math.random(105), 0},
                acceleration = -2,
                pulsating = true
            }))
    end
    
    -- Shockwave rings
    for l = 1, layers do
        for i = 0, 36 do
            local angle = math.rad(i * 10)
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * l * 40,
                y + math.sin(angle) * l * 40,
                100 + l * 30, angle, {
                    color = {255, 255 - l * 30, 100, 150},
                    wave_motion = true,
                    amplitude = 10 + l * 5
                }))
        end
    end
    return bullets
end

-- Colorful interstellar cloud pattern
function pattern.nebula(_, x, y)
    local bullets = {}
    local clouds = 8
    local current_time = os.clock()
    
    for c = 0, clouds-1 do
        local cloud_angle = math.rad(c * 45 + current_time * 10)
        local cloud_dist = 40 + math.random(60)
        local cloud_x = x + math.cos(cloud_angle) * cloud_dist
        local cloud_y = y + math.sin(cloud_angle) * cloud_dist
        
        for i = 0, 12 do
            local angle = math.rad(math.random(360))
            local speed = 10 + math.random(40)
            table.insert(bullets, bullet.create(
                cloud_x, cloud_y, speed, angle, {
                    color = {
                        100 + math.random(155),
                        100 + math.random(155),
                        200 + math.random(55),
                        180
                    },
                    drift = true,
                    lifetime = 90 + math.random(60)
                }))
        end
    end
    return bullets
end

-- Comet with trailing particles
function pattern.comet(_, x, y)
    local bullets = {}
    local angle = math.rad((os.clock() * 30) % 360)
    local head_speed = 200
    
    -- Comet head
    table.insert(bullets, bullet.create(
        x, y, head_speed, angle, {
            radius = 15,
            color = {255, 255, 200},
            trail = 20
        }))
    
    -- Tail particles
    for i = 1, 24 do
        table.insert(bullets, bullet.create(
            x - math.cos(angle) * i * 10,
            y - math.sin(angle) * i * 10,
            head_speed * (0.3 + math.random() * 0.2), angle + math.rad(-5 + math.random(10)), {
                color = {150 + math.random(105), 150 + math.random(105), 255, 150},
                acceleration = -1,
                lifetime = 30 + math.random(20)
            }))
    end
    return bullets
end

-- Asteroid field pattern
function pattern.asteroid(_, x, y)
    local bullets = {}
    local count = 16
    local current_time = os.clock()
    
    for i = 0, count-1 do
        local angle = math.rad(i * 22.5 + current_time * 5)
        local distance = 50 + i * 20
        local speed = 30 + math.random(40)
        local size = 5 + math.random(10)
        
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * distance,
            y + math.sin(angle) * distance,
            speed, angle + math.rad(90), {
                radius = size,
                color = {150 + math.random(105), 120 + math.random(50), 100},
                rotation_speed = math.rad(-2 + math.random(4)),
                hp = 1 + math.floor(size/3)
            }))
    end
    return bullets
end

-- Orbiting satellite pattern
function pattern.satellite(_, x, y)
    local bullets = {}
    local satellites = 4
    local current_time = os.clock()
    
    for s = 0, satellites-1 do
        local orbit_angle = math.rad(s * 90 + current_time * 45)
        local orbit_radius = 80
        local sat_x = x + math.cos(orbit_angle) * orbit_radius
        local sat_y = y + math.sin(orbit_angle) * orbit_radius
        
        -- Satellite core
        table.insert(bullets, bullet.create(
            sat_x, sat_y, 0, orbit_angle, {
                radius = 8,
                color = {200, 200, 200},
                stationary = true
            }))
        
        -- Solar panels
        table.insert(bullets, bullet.create(
            sat_x + math.cos(orbit_angle + math.rad(90)) * 15,
            sat_y + math.sin(orbit_angle + math.rad(90)) * 15,
            0, 0, {
                width = 5,
                height = 25,
                color = {100, 200, 255},
                stationary = true
            }))
        table.insert(bullets, bullet.create(
            sat_x + math.cos(orbit_angle - math.rad(90)) * 15,
            sat_y + math.sin(orbit_angle - math.rad(90)) * 15,
            0, 0, {
                width = 5,
                height = 25,
                color = {100, 200, 255},
                stationary = true
            }))
        
        -- Occasional laser bursts
        if math.random() < 0.2 then
            table.insert(bullets, bullet.create(
                sat_x, sat_y, 300, orbit_angle + math.rad(180), {
                    width = 6,
                    length = 400,
                    color = {255, 50, 50},
                    pierce = true,
                    lifetime = 15
                }))
        end
    end
    return bullets
end

-- Solar eclipse pattern
function pattern.eclipse(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local pulse = 0.5 + math.sin(current_time * 2) * 0.5
    
    -- Sun (yellow)
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        table.insert(bullets, bullet.create(
            x, y, 50 + pulse * 50, angle, {
                color = {255, 255 - pulse * 100, 0},
                radius = 40
            }))
    end
    
    -- Moon (dark, moving across)
    local eclipse_progress = (current_time % 8)/4  -- 0-2 (0=start, 1=full eclipse, 2=end)
    local moon_x = x - 100 + eclipse_progress * 200
    for i = 0, 12 do
        local angle = math.rad(i * 30)
        table.insert(bullets, bullet.create(
            moon_x, y, 0, angle, {
                color = {50, 50, 70},
                radius = 35,
                stationary = true
            }))
    end
    
    -- Corona effect during full eclipse
    if eclipse_progress > 0.9 and eclipse_progress < 1.1 then
        for i = 0, 36 do
            local angle = math.rad(i * 10)
            local length = 60 + math.random(40)
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * 45,
                y + math.sin(angle) * 45,
                10 + math.random(20), angle, {
                    color = {255, 255, 200, 150},
                    lifetime = 30,
                    acceleration = 0.5
                }))
        end
    end
    return bullets
end

-- Moon phases pattern
function pattern.moon(_, x, y)
    local bullets = {}
    local phases = 8
    local current_phase = math.floor((os.clock() % 8))
    local radius = 50
    
    -- Full background (dark side)
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * radius * 0.9,
            y + math.sin(angle) * radius * 0.9,
            0, angle, {
                color = {50, 50, 70},
                stationary = true
            }))
    end
    
    -- Lit portion based on phase
    local start_angle = math.rad(current_phase * 45)
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        local in_phase = false
        
        if current_phase < 4 then -- Waxing
            in_phase = angle >= start_angle and angle <= start_angle + math.rad(180)
        else -- Waning
            in_phase = angle <= start_angle or angle >= start_angle - math.rad(180)
        end
        
        if in_phase then
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * radius,
                y + math.sin(angle) * radius,
                0, angle, {
                    color = {200, 200, 180},
                    stationary = true
                }))
        end
    end
    
    -- Shooting stars
    if math.random() < 0.3 then
        local star_angle = math.rad(math.random(360))
        for i = 0, 3 do
            table.insert(bullets, bullet.create(
                x + math.cos(star_angle) * (radius + 20 + i * 15),
                y + math.sin(star_angle) * (radius + 20 + i * 15),
                200 + i * 50, star_angle, {
                    color = {255, 255, 255},
                    lifetime = 20
                }))
        end
    end
    return bullets
end

-- Starfield pattern
function pattern.stars(_, x, y)
    local bullets = {}
    local count = 48
    local current_time = os.clock()
    
    for i = 0, count-1 do
        local angle = math.rad(i * 360/count + current_time * 10 % 360)
        local distance = 30 + (i % 4) * 60
        local speed = 50 + (i % 3) * 40
        local twinkle = 0.5 + math.sin(current_time * 5 + i) * 0.5
        
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * distance,
            y + math.sin(angle) * distance,
            speed, angle, {
                radius = 2 + twinkle,
                color = {255, 255, 255, 150 + twinkle * 105},
                twinkling = true
            }))
    end
    return bullets
end

-- Galactic spiral pattern
function pattern.milkyway(_, x, y)
    local bullets = {}
    local arms = 2
    local current_time = os.clock()
    
    for i = 0, 144 do
        local arm = i % arms
        local angle = math.rad(i * 2.5)
        local spiral_offset = math.rad(arm * 180 + i * 0.5 + current_time * 10)
        local radius = 20 + i * 1.5
        local speed = 50 + (i % 3) * 20
        
        table.insert(bullets, bullet.create(
            x + math.cos(angle + spiral_offset) * radius,
            y + math.sin(angle + spiral_offset) * radius,
            speed, angle + spiral_offset + math.rad(90), {
                color = {
                    150 + math.random(50),
                    150 + math.random(50),
                    255,
                    200
                },
                radius = 1 + (i % 2)
            }))
    end
    return bullets
end

-- High-energy quasar pattern
function pattern.quasar(_, x, y)
    local bullets = {}
    local jets = 2
    local current_time = os.clock()
    
    -- Core
    for i = 0, 36 do
        local angle = math.rad(i * 10)
        local pulse = 0.5 + math.sin(current_time * 10 + angle) * 0.5
        table.insert(bullets, bullet.create(
            x, y, 20 + pulse * 80, angle, {
                color = {255, 100 + pulse * 155, 0},
                radius = 3 + pulse * 4
            }))
    end
    
    -- Relativistic jets
    for j = 0, jets-1 do
        local jet_angle = math.rad(j * 180 + current_time * 30 % 360)
        for i = 1, 5 do
            table.insert(bullets, bullet.create(
                x + math.cos(jet_angle) * i * 40,
                y + math.sin(jet_angle) * i * 40,
                300 + i * 50, jet_angle, {
                    color = {100 + i * 30, 150 + i * 30, 255},
                    width = 10 - i * 1.5,
                    length = 200 - i * 30,
                    lifetime = 30
                }))
        end
    end
    return bullets
end

-- Pulsar beam pattern
function pattern.pulsar(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local pulse_phase = (current_time * 3) % 1  -- 0-1
    
    -- Pulsar core
    table.insert(bullets, bullet.create(
        x, y, 0, 0, {
            radius = 10 + pulse_phase * 10,
            color = {255, 255 - pulse_phase * 155, 0},
            stationary = true
        }))
    
    -- Rotating beams
    local beams = 2
    for b = 0, beams-1 do
        local beam_angle = math.rad(b * 180 + current_time * 360 % 360)
        if pulse_phase > 0.7 then  -- Active phase
            table.insert(bullets, bullet.create(
                x, y, 0, beam_angle, {
                    width = 10,
                    length = 500,
                    color = {255, 255, 100, 200},
                    pierce = true,
                    lifetime = 10
                }))
        end
        
        -- Particle beams
        if pulse_phase > 0.9 then
            for i = 1, 3 do
                table.insert(bullets, bullet.create(
                    x + math.cos(beam_angle) * i * 60,
                    y + math.sin(beam_angle) * i * 60,
                    400, beam_angle, {
                        color = {255, 100 + i * 50, 0},
                        radius = 3 + i
                    }))
            end
        end
    end
    return bullets
end

-- Cosmic background pattern
function pattern.cosmic(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    
    -- Cosmic microwave background
    for i = 0, 72 do
        local angle = math.rad(i * 5)
        local variation = math.sin(current_time + angle * 2)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * 150,
            y + math.sin(angle) * 150,
            30 + variation * 20, angle + math.rad(90), {
                color = {
                    100 + variation * 50,
                    100 + variation * 50,
                    150 + variation * 50,
                    100
                },
                radius = 2 + variation
            }))
    end
    
    -- Random cosmic rays
    if math.random() < 0.1 then
        local ray_angle = math.rad(math.random(360))
        table.insert(bullets, bullet.create(
            x + math.cos(ray_angle) * 200,
            y + math.sin(ray_angle) * 200,
            500, ray_angle, {
                width = 3,
                length = 600,
                color = {255, 255, 255, 150},
                pierce = true
            }))
    end
    return bullets
end

-- Atomic structure pattern
function pattern.atomic(_, x, y)
    local bullets = {}
    local shells = 3
    local current_time = os.clock()
    
    -- Nucleus
    table.insert(bullets, bullet.create(
        x, y, 0, 0, {
            radius = 15,
            color = {255, 100, 100},
            stationary = true
        }))
    
    -- Electron shells
    for s = 1, shells do
        local shell_electrons = s * 2
        local shell_radius = s * 40
        local shell_speed = 50 + s * 20
        
        for e = 0, shell_electrons-1 do
            local orbit_angle = math.rad(e * 360/shell_electrons + current_time * (20 + s * 10) % 360)
            table.insert(bullets, bullet.create(
                x + math.cos(orbit_angle) * shell_radius,
                y + math.sin(orbit_angle) * shell_radius,
                shell_speed, orbit_angle + math.rad(90), {
                    radius = 3 + s,
                    color = {100, 100, 255},
                    orbit_center_x = x,
                    orbit_center_y = y
                }))
        end
    end
    return bullets
end

-- Molecular bond pattern
function pattern.molecular(_, x, y)
    local bullets = {}
    local atoms = 3
    local bond_length = 60
    local current_time = os.clock()
    
    -- Atoms
    for a = 0, atoms-1 do
        local angle = math.rad(a * 120 + current_time * 15 % 360)
        local atom_x = x + math.cos(angle) * bond_length
        local atom_y = y + math.sin(angle) * bond_length
        
        table.insert(bullets, bullet.create(
            atom_x, atom_y, 0, 0, {
                radius = 20,
                color = a == 0 and {255, 100, 100} or 
                       a == 1 and {100, 255, 100} or 
                                 {100, 100, 255},
                stationary = true
            }))
        
        -- Bonding electrons
        for e = 0, 3 do
            local orbit_angle = angle + math.rad(e * 90 + current_time * 30 % 360)
            table.insert(bullets, bullet.create(
                atom_x + math.cos(orbit_angle) * 15,
                atom_y + math.sin(orbit_angle) * 15,
                50, orbit_angle + math.rad(90), {
                    radius = 4,
                    color = {255, 255, 100},
                    orbit_center_x = atom_x,
                    orbit_center_y = atom_y
                }))
        end
    end
    
    -- Covalent bonds
    for a = 0, atoms-1 do
        local next_a = (a + 1) % atoms
        local angle1 = math.rad(a * 120 + current_time * 15 % 360)
        local angle2 = math.rad(next_a * 120 + current_time * 15 % 360)
        
        for i = 1, 3 do
            local t = i / 4
            local bond_x = x + math.cos(angle1) * bond_length * (1-t) + math.cos(angle2) * bond_length * t
            local bond_y = y + math.sin(angle1) * bond_length * (1-t) + math.sin(angle2) * bond_length * t
            
            table.insert(bullets, bullet.create(
                bond_x, bond_y, 0, 0, {
                    radius = 2,
                    color = {200, 200, 200, 150},
                    stationary = true
                }))
        end
    end
    return bullets
end

-- Celestial alignment pattern
function pattern.celestial(_, x, y)
    local bullets = {}
    local bodies = 5
    local current_time = os.clock()
    local alignment = (current_time % 10)/10  -- 0-1
    
    for b = 0, bodies-1 do
        local body_angle = math.rad(b * 72)
        local body_distance = 30 + b * 40
        local body_x = x + math.cos(body_angle) * body_distance * (1 - alignment)
        local body_y = y + math.sin(body_angle) * body_distance * (1 - alignment)
        
        -- Celestial body
        table.insert(bullets, bullet.create(
            body_x, body_y, 0, 0, {
                radius = 10 + b * 3,
                color = b == 0 and {255, 200, 0} or  -- Sun
                       b == 1 and {200, 200, 200} or  -- Mercury
                       b == 2 and {255, 150, 50} or  -- Venus
                       b == 3 and {100, 100, 255} or  -- Earth
                                  {255, 50, 50},  -- Mars
                stationary = true
            }))
        
        -- Alignment beam when aligned
        if alignment > 0.95 then
            table.insert(bullets, bullet.create(
                x, y, 0, body_angle, {
                    width = 5,
                    length = 500,
                    color = {255, 255, 255, 150},
                    pierce = true,
                    lifetime = 10
                }))
        end
    end
    return bullets
end

-- Orbital mechanics pattern
function pattern.orbital(_, x, y)
    local bullets = {}
    local planets = 4
    local current_time = os.clock()
    
    -- Sun
    table.insert(bullets, bullet.create(
        x, y, 0, 0, {
            radius = 25,
            color = {255, 200, 0},
            stationary = true
        }))
    
    -- Planets with moons
    for p = 0, planets-1 do
        local orbit_angle = math.rad(p * 90 + current_time * (10 + p * 5) % 360)
        local orbit_radius = 60 + p * 50
        local planet_x = x + math.cos(orbit_angle) * orbit_radius
        local planet_y = y + math.sin(orbit_angle) * orbit_radius
        
        -- Planet
        table.insert(bullets, bullet.create(
            planet_x, planet_y, 50 + p * 20, orbit_angle + math.rad(90), {
                radius = 8 + p * 2,
                color = p == 0 and {200, 150, 100} or
                       p == 1 and {100, 100, 255} or
                       p == 2 and {255, 100, 100} or
                                 {200, 200, 100},
                orbit_center_x = x,
                orbit_center_y = y
            }))
        
        -- Moons
        local moons = 1 + p
        for m = 0, moons-1 do
            local moon_angle = math.rad(m * 360/moons + current_time * (20 + p * 10 + m * 5) % 360)
            local moon_radius = 15 + p * 5
            table.insert(bullets, bullet.create(
                planet_x + math.cos(moon_angle) * moon_radius,
                planet_y + math.sin(moon_angle) * moon_radius,
                30 + p * 10, moon_angle + math.rad(90), {
                    radius = 3 + m,
                    color = {150, 150, 150},
                    orbit_center_x = planet_x,
                    orbit_center_y = planet_y
                }))
        end
    end
    return bullets
end

-- Solar system pattern with orbiting planets
function pattern.solar(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    
    -- Sun (center)
    table.insert(bullets, bullet.create(x, y, 0, 0, {
        radius = 30,
        color = {255, 200, 0},
        stationary = true
    }))
    
    -- Planets (8 planets with different orbits)
    local planets = {
        {distance = 60, speed = 50, size = 4, color = {200, 150, 100}}, -- Mercury
        {distance = 90, speed = 45, size = 6, color = {255, 200, 150}}, -- Venus
        {distance = 120, speed = 40, size = 6, color = {100, 100, 255}}, -- Earth
        {distance = 150, speed = 35, size = 5, color = {255, 100, 50}}, -- Mars
        {distance = 200, speed = 30, size = 12, color = {255, 200, 100}}, -- Jupiter
        {distance = 250, speed = 25, size = 10, color = {255, 255, 150}}, -- Saturn
        {distance = 280, speed = 20, size = 8, color = {150, 200, 255}}, -- Uranus
        {distance = 310, speed = 15, size = 8, color = {100, 150, 255}}  -- Neptune
    }
    
    for i, planet in ipairs(planets) do
        local angle = math.rad(current_time * planet.speed % 360)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * planet.distance,
            y + math.sin(angle) * planet.distance,
            planet.speed, angle + math.rad(90), {
                radius = planet.size,
                color = planet.color,
                orbit_center_x = x,
                orbit_center_y = y
            }))
    end
    
    -- Solar flares
    if math.random() < 0.1 then
        local flare_angle = math.rad(math.random(360))
        for i = 1, 5 do
            table.insert(bullets, bullet.create(
                x + math.cos(flare_angle) * 25,
                y + math.sin(flare_angle) * 25,
                200 + i * 30, flare_angle, {
                    color = {255, 100 + i * 30, 0},
                    lifetime = 20,
                    acceleration = -2
                }))
        end
    end
    
    return bullets
end

-- Lunar phase pattern with orbiting debris
function pattern.lunar(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local phase = math.floor((current_time % 8)) -- 8 phases
    
    -- Earth
    table.insert(bullets, bullet.create(x, y, 0, 0, {
        radius = 25,
        color = {100, 100, 255},
        stationary = true
    }))
    
    -- Moon
    local moon_angle = math.rad(current_time * 30 % 360)
    local moon_distance = 80
    local moon_x = x + math.cos(moon_angle) * moon_distance
    local moon_y = y + math.sin(moon_angle) * moon_distance
    
    -- Draw moon phase
    local lit_angle_start = math.rad(phase * 45 - 90)
    local lit_angle_end = lit_angle_start + math.rad(180)
    
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        local is_lit = false
        
        if phase < 4 then -- Waxing phases
            is_lit = angle >= lit_angle_start and angle <= lit_angle_end
        else -- Waning phases
            is_lit = angle <= lit_angle_start or angle >= lit_angle_end
        end
        
        if is_lit then
            table.insert(bullets, bullet.create(
                moon_x + math.cos(angle) * 15,
                moon_y + math.sin(angle) * 15,
                0, 0, {
                    radius = 2,
                    color = {200, 200, 200},
                    stationary = true
                }))
        end
    end
    
    -- Lunar debris field
    for i = 0, 36 do
        local debris_angle = math.rad(i * 10 + current_time * 5 % 360)
        local debris_distance = moon_distance + 20 + (i % 3) * 10
        table.insert(bullets, bullet.create(
            x + math.cos(debris_angle) * debris_distance,
            y + math.sin(debris_angle) * debris_distance,
            30 + (i % 3) * 10, debris_angle + math.rad(90), {
                radius = 1 + (i % 3),
                color = {150, 150, 150},
                orbit_center_x = x,
                orbit_center_y = y
            }))
    end
    
    return bullets
end

-- Planetary system with multiple moons
function pattern.planetary(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    
    -- Central star
    table.insert(bullets, bullet.create(x, y, 0, 0, {
        radius = 20,
        color = {255, 255, 150},
        stationary = true
    }))
    
    -- Gas giant with rings
    local planet_angle = math.rad(current_time * 15 % 360)
    local planet_distance = 100
    local planet_x = x + math.cos(planet_angle) * planet_distance
    local planet_y = y + math.sin(planet_angle) * planet_distance
    
    table.insert(bullets, bullet.create(planet_x, planet_y, 40, planet_angle + math.rad(90), {
        radius = 15,
        color = {255, 200, 100},
        orbit_center_x = x,
        orbit_center_y = y
    }))
    
    -- Ring system
    for i = 0, 36 do
        local ring_angle = math.rad(i * 10)
        table.insert(bullets, bullet.create(
            planet_x + math.cos(ring_angle) * 25,
            planet_y + math.sin(ring_angle) * 25,
            60, ring_angle + math.rad(90), {
                radius = 1 + (i % 2),
                color = {200, 200, 150, 180},
                orbit_center_x = planet_x,
                orbit_center_y = planet_y
            }))
    end
    
    -- Moons (4 with different orbits)
    for m = 0, 3 do
        local moon_angle = math.rad(m * 90 + current_time * (25 + m * 5) % 360)
        local moon_distance = 30 + m * 10
        table.insert(bullets, bullet.create(
            planet_x + math.cos(moon_angle) * moon_distance,
            planet_y + math.sin(moon_angle) * moon_distance,
            20 + m * 5, moon_angle + math.rad(90), {
                radius = 3 + m,
                color = {200, 200, 200},
                orbit_center_x = planet_x,
                orbit_center_y = planet_y
            }))
    end
    
    return bullets
end

-- Stellar cluster pattern
function pattern.stellar(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local stars = 7  -- Number of main stars
    
    -- Central massive star
    table.insert(bullets, bullet.create(x, y, 0, 0, {
        radius = 25,
        color = {255, 150, 50},
        stationary = true,
        pulsating = true
    }))
    
    -- Surrounding stars
    for i = 0, stars-1 do
        local angle = math.rad(i * (360/stars) + current_time * 5 % 360)
        local distance = 80 + math.sin(current_time + i) * 20
        local star_size = 10 + math.sin(current_time * 2 + i) * 3
        
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * distance,
            y + math.sin(angle) * distance,
            30 + math.sin(current_time + i) * 10, angle + math.rad(90), {
                radius = star_size,
                color = {
                    255 - i * 20,
                    200 - i * 20,
                    100 + i * 20
                },
                orbit_center_x = x,
                orbit_center_y = y,
                pulsating = true
            }))
        
        -- Binary companion for some stars
        if i % 2 == 0 then
            local comp_angle = angle + math.rad(30 + math.sin(current_time) * 15)
            local comp_distance = 15 + math.sin(current_time * 3) * 5
            table.insert(bullets, bullet.create(
                x + math.cos(angle) * distance + math.cos(comp_angle) * comp_distance,
                y + math.sin(angle) * distance + math.sin(comp_angle) * comp_distance,
                40, comp_angle + math.rad(90), {
                    radius = star_size * 0.6,
                    color = {200, 200, 255},
                    orbit_center_x = x + math.cos(angle) * distance,
                    orbit_center_y = y + math.sin(angle) * distance
                }))
        end
    end
    
    return bullets
end

-- Interstellar nebula pattern
function pattern.interstellar(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local clouds = 5  -- Number of nebula clouds
    
    -- Nebula cores
    for i = 0, clouds-1 do
        local angle = math.rad(i * (360/clouds) + current_time * 3 % 360)
        local distance = 120 + math.sin(current_time + i) * 40
        local cloud_x = x + math.cos(angle) * distance
        local cloud_y = y + math.sin(angle) * distance
        
        -- Core
        table.insert(bullets, bullet.create(cloud_x, cloud_y, 0, 0, {
            radius = 20 + math.sin(current_time * 2 + i) * 5,
            color = {
                100 + math.sin(i) * 155,
                100 + math.cos(i * 0.7) * 155,
                200 + math.sin(i * 0.3) * 55,
                180
            },
            stationary = true,
            pulsating = true
        }))
        
        -- Gas clouds
        for j = 0, 24 do
            local cloud_angle = math.rad(j * 15)
            local cloud_dist = 30 + math.random(40)
            table.insert(bullets, bullet.create(
                cloud_x + math.cos(cloud_angle) * cloud_dist,
                cloud_y + math.sin(cloud_angle) * cloud_dist,
                10 + math.random(20), cloud_angle, {
                    radius = 3 + math.random(5),
                    color = {
                        50 + math.random(205),
                        50 + math.random(205),
                        150 + math.random(105),
                        100 + math.random(155)
                    },
                    drift = true,
                    lifetime = 60 + math.random(60)
                }))
        end
    end
    
    -- Protostars
    if math.random() < 0.2 then
        local star_angle = math.rad(math.random(360))
        local star_dist = math.random(200)
        table.insert(bullets, bullet.create(
            x + math.cos(star_angle) * star_dist,
            y + math.sin(star_angle) * star_dist,
            0, 0, {
                radius = 5,
                color = {255, 255, 150},
                growing = true,
                max_radius = 15,
                lifetime = 120
            }))
    end
    
    return bullets
end

-- Intergalactic cluster pattern
function pattern.intergalactic(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local galaxies = 4  -- Number of galaxies
    
    -- Central supermassive black hole
    table.insert(bullets, bullet.create(x, y, 0, 0, {
        radius = 40,
        color = {0, 0, 0},
        stationary = true,
        gravity_well = true
    }))
    
    -- Event horizon glow
    for i = 0, 24 do
        local angle = math.rad(i * 15)
        table.insert(bullets, bullet.create(
            x + math.cos(angle) * 45,
            y + math.sin(angle) * 45,
            0, angle, {
                radius = 2 + math.sin(current_time * 3 + angle) * 2,
                color = {255, 100 + math.sin(angle) * 155, 0, 200},
                stationary = true
            }))
    end
    
    -- Orbiting galaxies
    for g = 0, galaxies-1 do
        local galaxy_angle = math.rad(g * (360/galaxies) + current_time * (5 + g) % 360)
        local galaxy_distance = 200 + g * 50
        local galaxy_x = x + math.cos(galaxy_angle) * galaxy_distance
        local galaxy_y = y + math.sin(galaxy_angle) * galaxy_distance
        
        -- Galaxy core
        table.insert(bullets, bullet.create(galaxy_x, galaxy_y, 0, 0, {
            radius = 15 + g * 3,
            color = {
                150 + g * 20,
                100 + g * 10,
                255 - g * 20
            },
            stationary = true
        }))
        
        -- Spiral arms
        for i = 0, 36 do
            local arm_angle = math.rad(i * 10 + current_time * (10 + g * 2) % 360)
            local arm_offset = math.sin(arm_angle * 2) * 0.5
            local arm_distance = 30 + i * 2
            
            table.insert(bullets, bullet.create(
                galaxy_x + math.cos(arm_angle + arm_offset) * arm_distance,
                galaxy_y + math.sin(arm_angle + arm_offset) * arm_distance,
                50 + g * 10, arm_angle + arm_offset + math.rad(90), {
                    radius = 1 + (i % 2),
                    color = {
                        100 + math.sin(i) * 155,
                        100 + math.cos(i) * 155,
                        255,
                        180
                    },
                    orbit_center_x = galaxy_x,
                    orbit_center_y = galaxy_y
                }))
        end
    end
    
    return bullets
end

-- Universal cosmic web pattern
function pattern.universal(_, x, y)
    local bullets = {}
    local current_time = os.clock()
    local nodes = 6  -- Number of cosmic web nodes
    
    -- Cosmic web nodes (galaxy clusters)
    for i = 0, nodes-1 do
        local angle = math.rad(i * (360/nodes) + current_time * 2 % 360)
        local distance = 150 + math.sin(current_time + i) * 50
        local node_x = x + math.cos(angle) * distance
        local node_y = y + math.sin(angle) * distance
        
        -- Node core
        table.insert(bullets, bullet.create(node_x, node_y, 0, 0, {
            radius = 20 + math.sin(current_time + i) * 5,
            color = {
                150 + math.sin(i) * 105,
                150 + math.cos(i) * 105,
                255,
                200
            },
            stationary = true,
            pulsating = true
        }))
        
        -- Filaments to other nodes
        for j = 0, nodes-1 do
            if j ~= i then
                local target_angle = math.rad(j * (360/nodes) + current_time * 2 % 360)
                local target_distance = 150 + math.sin(current_time + j) * 50
                local target_x = x + math.cos(target_angle) * target_distance
                local target_y = y + math.sin(target_angle) * target_distance
                
                -- Draw filament with particles
                for k = 1, 5 do
                    local t = k / 6
                    local filament_x = node_x * (1-t) + target_x * t
                    local filament_y = node_y * (1-t) + target_y * t
                    
                    table.insert(bullets, bullet.create(filament_x, filament_y, 0, 0, {
                        radius = 2 + math.sin(current_time + k) * 1,
                        color = {
                            100 + math.sin(i + j) * 155,
                            100 + math.cos(i + j) * 155,
                            255,
                            100
                        },
                        stationary = true
                    }))
                end
            end
        end
        
        -- Orbiting galaxies
        for g = 0, 12 do
            local galaxy_angle = math.rad(g * 30 + current_time * (15 + i) % 360)
            local galaxy_distance = 40 + math.sin(current_time + g) * 20
            table.insert(bullets, bullet.create(
                node_x + math.cos(galaxy_angle) * galaxy_distance,
                node_y + math.sin(galaxy_angle) * galaxy_distance,
                30 + i * 5, galaxy_angle + math.rad(90), {
                    radius = 3 + math.sin(g) * 2,
                    color = {
                        100 + math.sin(g) * 155,
                        100 + math.cos(g) * 155,
                        255,
                        180
                    },
                    orbit_center_x = node_x,
                    orbit_center_y = node_y
                }))
        end
    end
    
    -- Dark matter background
    for i = 0, 36 do
        local dm_angle = math.rad(i * 10)
        local dm_distance = 250 + math.sin(current_time + i) * 50
        table.insert(bullets, bullet.create(
            x + math.cos(dm_angle) * dm_distance,
            y + math.sin(dm_angle) * dm_distance,
            0, 0, {
                radius = 15 + math.sin(i) * 5,
                color = {50, 50, 100, 50},
                stationary = true,
                invisible = true,  -- Only visible through gravity effects
                gravity_well = true
            }))
    end
    
    return bullets
end

return pattern

