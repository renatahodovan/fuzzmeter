function initCanvas (width, height)
    local c = love.graphics.newCanvas(width, height)
    love.graphics.setCanvas(c) -- Switch to drawing on canvas 'c'
    love.graphics.circle("fill", width / 2, height / 2, 2, 100)
    love.graphics.setCanvas() -- Switch back to drawing on main screen
    return c
end
function initPartSys (image, maxParticles)
    local ps = love.graphics.newParticleSystem(image, maxParticles)
    ps:setParticleLifetime(3, 5) -- (min, max)
    ps:setDirection(math.pi * 1.5)
    ps:setSpeed(700)
    ps:setLinearAcceleration(-100, 500, 100, 700) -- (minX, minY, maxX, maxY)
    ps:setEmissionRate(1000)
    ps:setPosition(400, 550)
    ps:setColors(1, 1, 1, 1, 0, 0, 1, 0) -- Start solid white, fade to transluscent blue
    return ps
end
