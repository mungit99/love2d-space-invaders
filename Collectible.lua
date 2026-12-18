local classes = require("classes")
local Collectible = classes.class()
local Model = require("Model")

function Collectible:init(params)
    self.asset = params.coin.asset
    self.type = params.type           -- "coin" or "health"
    self.value = params.value or 1
    self.speed = params.speed
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.x = 0
    self.y = 0
    self.isCollectible = true
    self.active = false
end

function Collectible:spawn(x, y)
    self.x = x
    self.y = y
    self.active = true
end

function Collectible:update(dt, player)
    if not self.active then 
        return 
    end

    -- Magnet effect (if player has magnet)
    if player.hasMagnet then
        local px, py = player.x, player.y
        local dx = px - self.x
        local dy = py - self.y
        local dist = math.sqrt(dx * dx + dy * dy)
        local speed = Model.collectibleParams.speed
        self.x = self.x + dx / dist * speed * dt
        self.y = self.y + dy / dist * speed * dt
    end
end

function Collectible:draw()
    if not self.active then return end
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(self.asset, self.x - self.w / 2, self.y - self.h / 2)
end

return Collectible
