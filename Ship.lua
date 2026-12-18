local classes = require("classes")
local Ship = classes.class()
local PlayerBulletManager = require("PlayerBulletManager")
local Model = require("Model")

function Ship:init(params)
    print("Ship init!")
    self.speed = params.speed
    self.asset = params.asset
    self.x = Model.stage.stageWidth / 2
    self.y = Model.stage.stageHeight / 2
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.fireTimer = 0
    self.fireRate = params.fireRate
    self.maxHealth = params.maxHealth
    self.health = params.health
    self.magnetDuration = params.magnetDuration
    self.shieldDuration = params.shieldDuration
    self.tripleShotDuration = params.tripleShotDuration
    self.invincibleTimer = 0
    self.flashTimer = 0
    self.hasMagnet = false
    self.hasShield = false
    self.hasTripleShot = false
    self.visible = true
end

function Ship:move(dt)
    local left = Model.movement.left
    local right = Model.movement.right
    local up = Model.movement.up
    local down = Model.movement.down

    local x = 0
    local y = 0

    if left then
        x = x - 1
    end
    if right then
        x = x + 1
    end

    if up then
        y = y - 1
    end
    if down then
        y = y + 1
    end

    -- normalize when moving diagonally
    if x ~= 0 and y ~= 0 then
        local length = math.sqrt(x * x + y * y)
        x = x / length
        y = y / length
    end

    self.x = self.x + (x * self.speed * dt)
    self.y = self.y + (y * self.speed * dt)
end

function Ship:boundToScreen()
    local stageW = Model.stage.stageWidth
    local stageH = Model.stage.stageHeight
    if self.x < self.w / 2 then 
        self.x = self.w / 2 
    end
    if self.x > stageW - self.w / 2 then 
        self.x = stageW - self.w / 2
    end
    if self.y < self.h / 2 then 
        self.y = self.h / 2
    end
    if self.y > stageH - self.h / 2 then 
        self.y = stageH - self.h / 2
    end
end

function Ship:fireBullet(dt)
    self.fireTimer = self.fireTimer - dt
    if Model.movement.space and self.fireTimer <= 0 then
        local pb = PlayerBulletManager.getBullet()
        if pb then
            if self.hasTripleShot then
                pb.damage = 3
                pb.asset = Model.playerBulletParams.tripleShotAsset
            else
                pb.damage = 1
                pb.asset = Model.playerBulletParams.asset
            end
            pb:fire(self.x, self.y - self.h/2)
            self.fireTimer = self.fireRate
        end
    end
end

function Ship:updateInvincibilityDuration(dt)
    -- update invincibillity duration if player was hit
    if self.invincibleTimer > 0 then
        self.invincibleTimer = self.invincibleTimer - dt
        self.flashTimer = self.flashTimer - dt

        if self.flashTimer <= 0 then
            self.flashTimer = 0.1 -- toggle visibility every 0.1s
            self.visible = not self.visible
        end

        if self.invincibleTimer <= 0 then
            self.visible = true
        end
    end
end

function Ship:updateMagnetDuration(dt)
    -- update magnet duration if player has it
    if self.hasMagnet then
        self.magnetDuration = self.magnetDuration - dt
        if self.magnetDuration <= 0 then
            self.hasMagnet = false
            self.magnetDuration = Model.shipParams.magnetDuration
        end
    end
end

function Ship:updateShieldDuration(dt, shield)
    -- update shield duration if player has it
    if self.hasShield then
        self.shieldDuration = self.shieldDuration - dt
        if self.shieldDuration <= 0 then
            self.hasShield = false
            shield.active = false
            self.shieldDuration = Model.shipParams.shieldDuration
        end
    end
end

function Ship:updateTripleShotDuration(dt)
    -- update tripleShot duration if player has it
    if self.hasTripleShot then
        self.tripleShotDuration = self.tripleShotDuration - dt
        if self.tripleShotDuration <= 0 then
            self.hasTripleShot = false
            self.tripleShotDuration = Model.shipParams.tripleShotDuration
        end
    end
end

function Ship:update(dt, shield)
    self:move(dt)
    self:boundToScreen()
    self:fireBullet(dt)
    self:updateInvincibilityDuration(dt)
    self:updateMagnetDuration(dt)
    self:updateShieldDuration(dt, shield)
    self:updateTripleShotDuration(dt)
end

-- health bar for player
function Ship:drawPlayerHealthBar()
    local barWidth = 150
    local barHeight = 10
    local x = Model.stage.stageWidth / 2 - barWidth / 2
    local y = 5
    local ratio = self.health / self.maxHealth

    -- background
    love.graphics.setColor(0.2, 0.2, 0.2)
    love.graphics.rectangle("fill", x, y, barWidth, barHeight)

    -- health
    love.graphics.setColor(1 - ratio, ratio, 0) -- red→green
    love.graphics.rectangle("fill", x, y, barWidth * ratio, barHeight)

    -- outline
    love.graphics.setColor(1, 1, 1)
    love.graphics.rectangle("line", x, y, barWidth, barHeight)
end

function Ship:draw()
    if self.visible == false then
        return
    end
    love.graphics.draw(self.asset, self.x - self.w / 2, self.y - self.h / 2)
    self:drawPlayerHealthBar()
end

function Ship:hit()
    -- check if ship is currently invincible
    if self.invincibleTimer > 0 then
        return
    end
  
    self.health = self.health - 1    -- take damage
    
    self.invincibleTimer = 1         -- 1 second invincibility
    self.flashTimer = 0.1            -- quick flash to indicate being hit
end

function Ship:die()
    self.health = 0
end

function Ship:collect(collectible)
    if collectible.type == "coin" then
        Model.score = Model.score + collectible.value
    elseif collectible.type == "health" then
        self.health = math.min(self.health + 1, self.maxHealth)
    end
end

function Ship:collectMagnet()
    self.hasMagnet = true
end

function Ship:collectShield()
    self.hasShield = true
end

function Ship:collectTripleShot()
    self.hasTripleShot = true
end


return Ship