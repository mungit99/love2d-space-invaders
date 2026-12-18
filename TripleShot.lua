local classes = require("classes")
local TripleShot = classes.class()
local Model = require("Model")

function TripleShot:init(params)
    self.asset = params.asset
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.x = 0
    self.y = 0
    self.active = false
    self.spawnTimer = params.spawnInterval   -- seconds between spawns
end

function TripleShot:update(dt, player)
    if self.active then
        -- collision with player
        if math.abs(player.x - self.x) < (player.w / 2 + self.w / 2)
            and math.abs(player.y - self.y) < (player.h / 2 + self.h / 2) then
            player:collectTripleShot()
            self.active = false
        end
    else
        -- timer for spawning
        self.spawnTimer = self.spawnTimer - dt
        if self.spawnTimer <= 0 then
            self:spawn()
            self.spawnTimer = Model.magnetParams.spawnInterval  -- reset for next spawn
        end
    end
end

function TripleShot:spawn()
    self.x = math.random(self.w / 2, Model.stage.stageWidth - self.w / 2)
    self.y = math.random(self.h / 2, Model.stage.stageHeight - self.h / 2)
    self.active = true
end

function TripleShot:draw()
    if not self.active then 
        return 
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(self.asset, self.x - self.w / 2, self.y - self.h / 2)
end

return TripleShot