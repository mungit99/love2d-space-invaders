--this is how you require files in directories
package.path = package.path .. ";utils/?.lua;"
----------------------
--for debugging in zero brane, add breakpoints. be sure to activate "start debugging server" under "Project"
require("mobdebug").start()

--this is to make prints appear right away in zerobrane
io.stdout:setvbuf("no")

----INSTANTIARING A CLASS
local ShipCls = require("Ship")--import the class
local ship = nil

local StarsCls = require("Stars")
local stars = nil

local AssetsManager = require("AssetsManager")
local Model = require("Model")

local PlayerBulletManager = require("PlayerBulletManager")
local EnemyBulletManager = require("EnemyBulletManager")

local EnemyManager = require("EnemyManager")

local CollisionGrid = require("CollisionGrid")
local CollisionSystem = require("CollisionSystem")

local LevelManager = require("LevelManager")

local CollectibleManager = require("CollectibleManager")

local MagnetCls = require("Magnet")
local magnet = nil

local ShieldCls = require("Shield")
local shield = nil

local TripleShotCls = require("TripleShot")
local tripleShot = nil

local LEFT_KEY = "left"
local RIGHT_KEY = "right"
local UP_KEY = "up"
local DOWN_KEY = "down"
local SPACE_KEY = "space"

local gameState = "menu"

local fonts = {
    big = love.graphics.newFont(48),
    medium = love.graphics.newFont(28),
    small = love.graphics.newFont(20)
}


function love.load()
    print("love.load")
    math.randomseed(os.time())
    AssetsManager.init() 
    Model.init()
    PlayerBulletManager.init()
    EnemyBulletManager.init()
    EnemyManager.init()
    CollectibleManager.init()
    stars = StarsCls.new(Model.starsParams)
    ship = ShipCls.new(Model.shipParams)
    magnet = MagnetCls.new(Model.magnetParams)
    shield = ShieldCls.new(Model.shieldParams)
    tripleShot = TripleShotCls.new(Model.tripleShotParams)
end

function love.update(dt)
   -- print("update")
    if gameState == "playing" then
        ship:update(dt, shield)
        stars:update(dt)
        magnet:update(dt, ship)
        shield:update(dt, ship)
        tripleShot:update(dt, ship)
        PlayerBulletManager.update(dt)
        EnemyBulletManager.update(dt)
        EnemyManager.update(dt)
        LevelManager.update(dt)
        CollectibleManager.update(dt, ship)
        CollisionSystem.updateGrid(ship, shield)
        CollisionSystem.checkPlayerBullet_EnemyCollisions()
        CollisionSystem.checkShieldCollisions(shield, ship)
        CollisionSystem.checkPlayerCollisions(ship)
        
        -- check gameover
        if ship.health <= 0 then
            gameState = "gameover"
        end
        
        -- check if level is finished
        if LevelManager.aliveEnemies == 0 then
            LevelManager.startLevel(LevelManager.currentLevel + 1)
        end
    end
end

function love.draw()
    --love.graphics.draw(AssetsManager.sprites.fireAngles, 0,0 )
    if gameState == "menu" then
        -- menu screen
        love.graphics.setFont(fonts.big)
        love.graphics.printf("SPACE INVADERS", 0, 150, love.graphics.getWidth(), "center")
        love.graphics.setFont(fonts.medium)
        love.graphics.printf("Press ENTER to Play", 0, 350, love.graphics.getWidth(), "center")
        love.graphics.setFont(fonts.small)
        love.graphics.printf("Press ESC to Exit", 0, 500, love.graphics.getWidth(), "center")
    elseif gameState == "playing" then
        stars:draw()
        ship:draw()
        magnet:draw()
        shield:draw()
        tripleShot:draw()
        -- draws player bullets
        PlayerBulletManager.draw()
        
        -- draws enemy bullets
        EnemyBulletManager.draw()
        
        -- draws collectibles
        CollectibleManager.draw()
        
        -- draws enemies 
        EnemyManager.draw()
        
        -- draws Level X at the start of every level
        LevelManager.draw()
        
        -- draws score
        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(love.graphics.newFont(17))
        love.graphics.print("Score: " .. Model.score, Model.stage.stageWidth - 120, 0)
    elseif gameState == "gameover" then
        -- GameOver screen
        love.graphics.setFont(fonts.big)
        love.graphics.printf("GAME OVER", 0, 200, love.graphics.getWidth(), "center")
        love.graphics.setFont(fonts.medium)
        love.graphics.printf("Score: " .. Model.score, 0, 300, love.graphics.getWidth(), "center")
        love.graphics.printf("Press ENTER to Restart", 0, 400, love.graphics.getWidth(), "center")
        love.graphics.setFont(fonts.small)
        love.graphics.printf("Press ESC to Exit", 0, 500, love.graphics.getWidth(), "center")
    end
end

function resetGameStats()
    -- remove all enemies
    for _, e in ipairs(EnemyManager.pool) do
        e.active = false
    end
    
    -- remove all player bullets
    for _, pb in ipairs(PlayerBulletManager.pool) do
        pb.active = false
    end
    
    -- remove all enemy bullets
    for _, eb in ipairs(EnemyBulletManager.pool) do
        eb.active = false
    end
    
    -- remove all collectibles
    for _, c in ipairs(CollectibleManager.pool) do
        c.active = false
    end
    
    -- make new player
    ship = ShipCls.new(Model.shipParams)
    
    -- deletes magnet if it was on screen when we died
    magnet = MagnetCls.new(Model.magnetParams)
    
    -- deletes shield if it was on screen when we died
    shield = ShieldCls.new(Model.shieldParams)
    
    -- deletes tripleShot if it was on screen when we died
    tripleShot = TripleShotCls.new(Model.tripleShotParams)
    
    -- reset score
    Model.score = 0
    
    -- reset coin spawn timer
    Model.collectibleParams.coin.spawnTimer = Model.collectibleParams.coin.spawnInterval
    
    -- reset movement if we died while holding some arrow key
    Model.movement = {
        up = false,
        down = false,
        left = false,
        right = false,
        space = false
    }
end

function love.keypressed(key)
    if gameState == "menu" then
        if key == "return" then
            -- start game
            LevelManager.startLevel(1)
            gameState = "playing"
        elseif key == "escape" then
            -- quits game
            love.event.quit()
        end
        return
    elseif gameState == "gameover" then
        if key == "return" then
            -- restart game
            resetGameStats()
            LevelManager.startLevel(1)
            gameState = "playing"
        elseif key == "escape" then
            love.event.quit()
        end
        return
    end    
    
    if key == LEFT_KEY then
        Model.movement.left = true
    elseif key == RIGHT_KEY then
        Model.movement.right = true
    end
    
    if key == UP_KEY then
        Model.movement.up = true
    elseif key == DOWN_KEY then
        Model.movement.down = true
    end
    
    if key == SPACE_KEY then
        Model.movement.space = true
    end
end

function love.keyreleased(key)
    if gameState ~= "playing" then
        return 
    end
  
    if key == LEFT_KEY then
        Model.movement.left = false
    elseif key == RIGHT_KEY then
        Model.movement.right = false
    end
    
    if key == UP_KEY then
        Model.movement.up = false
    elseif key == DOWN_KEY then
        Model.movement.down = false
    end
    
    if key == SPACE_KEY then
        Model.movement.space = false
    end
end
