-- Headless regression checks for the Starlink Touch Demo.
-- Keep these checks deterministic so CI failures are reproducible.
-- Run from examples/starlink-touch-demo with: lua5.1 tests/test_game.lua

local savedBest
local printed = {}
local filledCircles = {}

love = {
    graphics = {
        getDimensions = function() return 480, 800 end,
        setDefaultFilter = function() end,
        clear = function() end,
        push = function() end,
        pop = function() end,
        translate = function() end,
        scale = function() end,
        setColor = function() end,
        rectangle = function() end,
        line = function() end,
        print = function(value) printed[#printed + 1] = tostring(value) end,
        printf = function(value) printed[#printed + 1] = tostring(value) end,
        circle = function(mode, x, y, radius)
            if mode == "fill" then
                filledCircles[#filledCircles + 1] = { x = x, y = y, radius = radius }
            end
        end
    },
    math = {
        setRandomSeed = function() end,
        random = function(minimum, maximum)
            if minimum == 36 then return 240 end
            if minimum == 130 then return 350 end
            return minimum
        end
    },
    keyboard = { isDown = function() return false end },
    filesystem = {
        read = function() return savedBest end,
        write = function(_, value) savedBest = value; return true end
    }
}

local function assertContains(list, expected, message)
    for _, value in ipairs(list) do
        if value == expected then return end
    end
    error(message or ("Expected output to contain: " .. expected))
end

local function assertNotContains(list, expected, message)
    for _, value in ipairs(list) do
        if value == expected then error(message or ("Unexpected output: " .. expected)) end
    end
end

dofile("main.lua")

-- A collected orb increments score and persists a new personal best.
love.load()
love.touchpressed(1, 240, 350)
love.update(1)
assert(savedBest == "1", "Best score should be written after a new record")

-- Pausing must freeze the timer.
love.touchpressed(2, 440, 30)
love.update(75)
love.touchpressed(2, 440, 30)
love.update(74)
printed = {}
love.draw()
assertContains(printed, "TIME UP", "Timer should resume after unpausing")

-- A new session should restore the stored best score.
savedBest = "9"
love.load()
printed = {}
love.draw()
assertContains(printed, "BEST  9", "Saved best score should load on startup")

-- Losing focus pauses the game; regaining focus requires a deliberate resume.
love.load()
love.focus(false)
love.update(75)
love.focus(true)
love.update(74)
printed = {}
love.draw()
assertContains(printed, "PAUSED", "The game should remain paused after focus returns")
assertNotContains(printed, "TIME UP", "Background time must not consume the round")
love.touchpressed(4, 440, 30)
love.update(74)
printed = {}
love.draw()
assertNotContains(printed, "TIME UP", "The round should continue only after manual resume")
love.update(1.1)
printed = {}
love.draw()
assertContains(printed, "TIME UP", "Timer should advance after manual resume")

-- Hitting the second barrier must restore the previous safe player position.
love.load()
love.touchpressed(3, 330, 476)
love.update(1)
filledCircles = {}
love.draw()
local playerCircle = filledCircles[#filledCircles]
assert(playerCircle, "Player circle should be drawn")
assert(playerCircle.x == 240 and playerCircle.y == 576,
    "Collision should restore the last safe player position")

print("Starlink regression checks passed: score persistence, pause timer, reload, app focus/manual resume and collision.")
