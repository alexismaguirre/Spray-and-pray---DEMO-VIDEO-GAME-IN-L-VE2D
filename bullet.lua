local bullet = {}

function bullet.create(x, y, speed, angle)
    return { x = x, y = y, speed = speed, angle = angle }
end

function bullet.update(b, dt)
    b.x = b.x + math.cos(b.angle) * b.speed * dt
    b.y = b.y + math.sin(b.angle) * b.speed * dt
end

function bullet.draw(b)
    love.graphics.rectangle("fill", b.x, b.y, 6, 6)
end

return bullet
