local classes = require("classes")
local EnemyBullet = classes.class()
local Model = require("Model")

function EnemyBullet:init(params)
    self.active = false        
    self.speed = params.speed or 400
    self.asset = params.asset  
    self.x = 0
    self.y = 0
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.isEnemyBullet = true
end

function EnemyBullet:fire(x, y)
    self.x = x
    self.y = y
    self.active = true
end

function EnemyBullet:update(dt)
    if not self.active then 
        return 
    end
    self.y = self.y + self.speed * dt
    -- deactivate if offscreen
    if self.y + self.h > Model.stage.stageHeight then
        self.active = false
    end
end

function EnemyBullet:draw()
    if not self.active then
        return 
    end
    love.graphics.draw(self.asset, self.x - self.w / 2, self.y + self.h / 2, 0, 1, -1, 0, 0)
end

return EnemyBullet