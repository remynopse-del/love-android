-- Starlink Touch Demo: a tiny portrait-friendly LÖVE 12.0 vertical slice.
-- Controls: drag/tap to steer, WASD/arrows on desktop, P to pause.
local W, H = 480, 800
local player, gem, walls, score, elapsed
local paused, gameOver, focusPaused = false, false, false
local target = { x = W / 2, y = H * 0.72 }
local best = 0
local touchTargets = {}

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end
local function distance(ax, ay, bx, by)
    local dx, dy = ax - bx, ay - by
    return math.sqrt(dx * dx + dy * dy)
end

local function toWorld(x, y)
    local sw, sh = love.graphics.getDimensions()
    local scale = math.min(sw / W, sh / H)
    local ox, oy = (sw - W * scale) / 2, (sh - H * scale) / 2
    return (x - ox) / scale, (y - oy) / scale
end

local function spawnGem()
    for _ = 1, 80 do
        local x, y = love.math.random(36, W - 36), love.math.random(130, H - 50)
        local clear = distance(x, y, player.x, player.y) > 110
        for _, wall in ipairs(walls) do
            if x > wall.x - 28 and x < wall.x + wall.w + 28
                and y > wall.y - 28 and y < wall.y + wall.h + 28 then clear = false end
        end
        if clear then gem = { x = x, y = y, r = 13 }; return end
    end
    gem = { x = W * 0.5, y = H * 0.35, r = 13 }
end

local function loadBest()
    local ok, data = pcall(love.filesystem.read, "starlink-best.txt")
    if ok and data then best = math.max(0, tonumber(data) or 0) end
end

local function saveBest()
    -- A failed write must never interrupt the game session.
    pcall(love.filesystem.write, "starlink-best.txt", tostring(best))
end

local function reset()
    player = { x = W / 2, y = H * 0.72, r = 17, speed = 245 }
    walls = {
        { x = 65, y = 300, w = 150, h = 22 },
        { x = 265, y = 465, w = 150, h = 22 },
        { x = 95, y = 610, w = 115, h = 22 }
    }
    score, elapsed = 0, 0
    paused, gameOver, focusPaused = false, false, false
    target.x, target.y = player.x, player.y
    spawnGem()
end

local function circleRect(cx, cy, r, rect)
    local nx = clamp(cx, rect.x, rect.x + rect.w)
    local ny = clamp(cy, rect.y, rect.y + rect.h)
    return distance(cx, cy, nx, ny) < r
end

function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    love.math.setRandomSeed(os.time())
    loadBest()
    reset()
end

function love.update(dt)
    if paused or focusPaused or gameOver then return end
    elapsed = elapsed + dt

    -- Keyboard fallback: keep a short moving target in the pressed direction.
    local kx, ky = 0, 0
    if love.keyboard.isDown("left", "a") then kx = kx - 1 end
    if love.keyboard.isDown("right", "d") then kx = kx + 1 end
    if love.keyboard.isDown("up", "w") then ky = ky - 1 end
    if love.keyboard.isDown("down", "s") then ky = ky + 1 end
    if kx ~= 0 or ky ~= 0 then
        local length = math.sqrt(kx * kx + ky * ky)
        target.x = player.x + kx / length * 120
        target.y = player.y + ky / length * 120
    end

    local dx, dy = target.x - player.x, target.y - player.y
    local d = math.sqrt(dx * dx + dy * dy)
    local previousX, previousY = player.x, player.y
    if d > 3 then
        local step = math.min(d, player.speed * dt)
        player.x = player.x + dx / d * step
        player.y = player.y + dy / d * step
    end
    player.x = clamp(player.x, player.r, W - player.r)
    player.y = clamp(player.y, 105 + player.r, H - player.r)
    for _, wall in ipairs(walls) do
        if circleRect(player.x, player.y, player.r, wall) then
            -- Restore the last known safe position; don't reverse the full target vector.
            player.x, player.y = previousX, previousY
            break
        end
    end
    if distance(player.x, player.y, gem.x, gem.y) < player.r + gem.r then
        score = score + 1
        if score > best then
            best = score
            saveBest()
        end
        spawnGem()
    end
    if elapsed >= 75 then gameOver = true end
end

-- Freeze gameplay while the app is unfocused (for example, when Android backgrounds it).
function love.focus(focused)
    focusPaused = not focused
end

function love.keypressed(key)
    if key == "p" or key == "escape" then paused = not paused
    elseif key == "r" and gameOver then reset() end
end

function love.touchpressed(id, x, y)
    local wx, wy = toWorld(x, y)
    if wx > W - 88 and wy < 90 then
        paused = not paused
    elseif gameOver then
        reset()
    elseif not paused then
        target.x, target.y = wx, wy
        touchTargets[id] = true
    end
end

function love.touchmoved(id, x, y)
    if touchTargets[id] then target.x, target.y = toWorld(x, y) end
end

function love.touchreleased(id)
    touchTargets[id] = nil
end

function love.mousepressed(x, y, button, istouch)
    -- Android may synthesize mouse events for touch input; handle each touch once.
    if istouch or button ~= 1 then return end
    local wx, wy = toWorld(x, y)
    if wx > W - 88 and wy < 90 then paused = not paused
    elseif gameOver then reset()
    elseif not paused then target.x, target.y = wx, wy end
end

function love.draw()
    local sw, sh = love.graphics.getDimensions()
    local scale = math.min(sw / W, sh / H)
    love.graphics.clear(0.035, 0.055, 0.10, 1)
    love.graphics.push()
    love.graphics.translate((sw - W * scale) / 2, (sh - H * scale) / 2)
    love.graphics.scale(scale, scale)

    love.graphics.setColor(0.08, 0.12, 0.20, 1)
    love.graphics.rectangle("fill", 0, 0, W, H)
    love.graphics.setColor(0.16, 0.23, 0.34, 1)
    for x = 0, W, 40 do love.graphics.line(x, 100, x, H) end
    for y = 100, H, 40 do love.graphics.line(0, y, W, y) end

    love.graphics.setColor(0.95, 0.98, 1, 1)
    love.graphics.print("STARLINK  /  TOUCH RUNNER", 22, 24, 0, 1.25, 1.25)
    love.graphics.setColor(0.55, 0.68, 0.82, 1)
    love.graphics.print("Collect the light orbs. Avoid the barriers.", 22, 58)
    love.graphics.setColor(0.12, 0.22, 0.32, 1)
    love.graphics.rectangle("fill", 20, 91, W - 40, 2, 1)
    love.graphics.setColor(0.96, 0.98, 1, 1)
    love.graphics.print("SCORE  " .. score, 22, 112, 0, 1.5, 1.5)
    love.graphics.setColor(0.58, 0.72, 0.86, 1)
    love.graphics.print("BEST  " .. best, 180, 117, 0, 1.1, 1.1)
    love.graphics.setColor(0.12, 0.18, 0.27, 1)
    love.graphics.rectangle("fill", W - 94, 18, 72, 48, 12)
    love.graphics.setColor(0.85, 0.93, 1, 1)
    love.graphics.printf(paused and "PLAY" or "PAUSE", W - 94, 34, 72, "center")

    for _, wall in ipairs(walls) do
        love.graphics.setColor(0.20, 0.34, 0.48, 1)
        love.graphics.rectangle("fill", wall.x, wall.y, wall.w, wall.h, 8)
        love.graphics.setColor(0.30, 0.54, 0.70, 1)
        love.graphics.rectangle("line", wall.x, wall.y, wall.w, wall.h, 8)
    end
    love.graphics.setColor(1, 0.78, 0.25, 1)
    love.graphics.circle("fill", gem.x, gem.y, gem.r)
    love.graphics.setColor(1, 0.93, 0.64, 1)
    love.graphics.circle("line", gem.x, gem.y, gem.r + 5)
    love.graphics.setColor(0.20, 0.85, 0.72, 1)
    love.graphics.circle("fill", player.x, player.y, player.r)
    love.graphics.setColor(0.72, 1, 0.94, 1)
    love.graphics.circle("line", player.x, player.y, player.r + 4)

    love.graphics.setColor(0.58, 0.70, 0.82, 1)
    love.graphics.printf("DRAG OR TAP TO MOVE", 0, H - 34, W, "center")
    if paused or gameOver then
        love.graphics.setColor(0, 0, 0, 0.72)
        love.graphics.rectangle("fill", 0, 0, W, H)
        love.graphics.setColor(0.96, 0.98, 1, 1)
        love.graphics.printf(gameOver and "TIME UP" or "PAUSED", 30, 330, W - 60, "center", 0, 2, 2)
        love.graphics.setColor(0.72, 0.84, 0.94, 1)
        love.graphics.printf(gameOver and ("Final score: " .. score .. "\nTap to play again") or "Tap PLAY or press P to continue", 30, 390, W - 60, "center")
    end
    love.graphics.pop()
end
