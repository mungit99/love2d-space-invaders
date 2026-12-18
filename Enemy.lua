local classes = require("classes")
local Enemy = classes.class()
local EnemyBulletManager = require("EnemyBulletManager")
local LevelManager = require("LevelManager")
local CollectibleManager = require("CollectibleManager")
local Model = require("Model")

function Enemy:init(params)
    self.speed = params.speed
    self.asset = params.asset
    self.explosionAsset = params.explosionAsset
    self.health = params.health
    self.maxHealth = params.maxHealth
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.x = 0
    self.y = 0
    self.fireRate = params.fireRate
    self.fireTimer = self.fireRate
    self.isEnemy = true
    self.hitTimer = 0
    self.exploding = false
    self.explosionTimer = 0
    self.explosionDuration = params.explosionDuration
end

function Enemy:update(dt)
    -- return if not active
    if not self.active then 
        return 
    end
    
    -- drawing explosion sprite if enemy is dead
    if self.exploding then
        self.explosionTimer = self.explosionTimer - dt
        if self.explosionTimer <= 0 then
            self.active = false
            self.exploding = false
            self.asset = Model.enemyParams.asset -- reset asset for reuse from pool
        end
        return
    end
    
    -- move to the right
    self.x = self.x + self.speed * dt
    
    -- move down if offscrean
    if self.x > Model.stage.stageWidth + self.w / 2 then
        self.x = -self.w
        self.y = self.y + self.h
        if self.y > Model.stage.stageHeight then
            self.active = false
            LevelManager.aliveEnemies = LevelManager.aliveEnemies - 1
            -- if enemy went down the screen we lose 50 points
            Model.score = Model.score - 50
        end
    end
    
    -- fire enemy bullet
    self.fireTimer = self.fireTimer - dt
    if self.fireTimer <= 0 then
        local eb = EnemyBulletManager.getBullet()
        if eb then
            eb:fire(self.x, self.y + self.h / 2)
            self.fireTimer = self.fireRate
        end
    end
    
    -- indicate if enemy was hit 
    if self.hitTimer > 0 then
        self.hitTimer = self.hitTimer - dt
        if self.hitTimer < 0 then
            self.hitTimer = 0
        end
    end
end

function Enemy:drawEnemyHealthBar()
    local barWidth = 45
    local barHeight = 5
    local x = self.x - barWidth / 2
    local y = self.y - self.h / 2 - 5  -- 5px above the enemy

    local ratio = self.health / self.maxHealth
    if ratio < 0 then ratio = 0 end

    -- background
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", x, y, barWidth, barHeight)

    -- health portion
    love.graphics.setColor(1 - ratio, ratio, 0)
    love.graphics.rectangle("fill", x, y, barWidth * ratio, barHeight)

    -- outline
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", x, y, barWidth, barHeight)
end

function Enemy:draw()
    if not self.active then
        return 
    end
    
    if self.hitTimer > 0 then
        -- flash red using color modulation
        love.graphics.setColor(1, 0, 0)  -- red
    else
        love.graphics.setColor(1, 1, 1)  -- normal color
    end
    
    if self.exploding then
        love.graphics.setColor(1, 1, 1)
    end
      
    love.graphics.draw(self.asset, self.x - self.w/2, self.y - self.h/2)
    if not self.exploding then
        self:drawEnemyHealthBar()
    end
end

function Enemy:spawn()
    self.x = -self.w / 2
    self.y = self.h + 8
    -- every level enemy gains speed
    self.speed = math.min(Model.enemyParams.maxSpeed, Model.enemyParams.speed + 15 * LevelManager.currentLevel)
    self.maxHealth = Model.enemyParams.health + math.floor(LevelManager.currentLevel / 5)    -- every 5 levels enemy gains 1 more maxHealth
    self.health = self.maxHealth
    self.fireTimer = math.random()
    self.hitTimer = 0
    self.active = true
end

function Enemy:hit(damage)
    self.health = self.health - damage
    if self.health <= 0 then
      -- set explosion sprite and timer once we kill enemy 
      self.exploding = true
      self.explosionTimer = self.explosionDuration
      self.asset = self.explosionAsset
      
      --
      LevelManager.aliveEnemies = LevelManager.aliveEnemies - 1
      Model.score = Model.score + 10
      
      -- spawn health pack(maybe)
      if math.random() < 0.2 then
          CollectibleManager.spawn(self.x, self.y, "health")
      end
    end
    
    self.hitTimer = 0.2
end


return Enemy