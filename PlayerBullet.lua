local classes = require("classes")
local PlayerBullet = classes.class()

function PlayerBullet:init(params)
    self.active = false         -- is bullet in use?
    self.speed = params.speed or 700
    self.asset = params.asset   -- sprite
    self.x = 0
    self.y = 0
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.isPlayerBullet = true
end

function PlayerBullet:fire(x, y)
    self.x = x
    self.y = y
    self.active = true
end

function PlayerBullet:update(dt)
    if not self.active then 
        return 
    end
    
    -- move bullet
    self.y = self.y - self.speed * dt
    
    -- deactivate if offscreen
    if self.y + self.h < 0 then
        self.active = false
    end
end

function PlayerBullet:draw()
    if not self.active then
        return 
    end
    
    love.graphics.draw(self.asset, self.x - self.w/2, self.y - self.h/2)
end

return PlayerBullet