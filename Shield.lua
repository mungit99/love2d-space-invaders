local classes = require("classes")
local Shield = classes.class()
local Model = require("Model")

function Shield:init(params)
    self.asset = params.asset
    self.w = self.asset:getWidth()
    self.h = self.asset:getHeight()
    self.x = 0
    self.y = 0
    self.angle = 0
    self.active = false
    self.spawnTimer = params.spawnInterval   -- seconds between spawns
    self.rotationSpeed = params.rotationSpeed
    self.radius = params.radius
end

function Shield:update(dt, player)
    if self.active then
        if player.hasShield then
            -- rotate shield if player has it 
            self.angle = self.angle + self.rotationSpeed * dt
            self.x = player.x + math.cos(self.angle) * self.radius
            self.y = player.y + math.sin(self.angle) * self.radius
        else
            if math.abs(player.x - self.x) < (player.w / 2 + self.w / 2)
                and math.abs(player.y - self.y) < (player.h / 2 + self.h / 2) then
                -- player picks up shield
                player:collectShield()
          end
        end
    else
        -- timer for spawning
        self.spawnTimer = self.spawnTimer - dt
        if self.spawnTimer <= 0 then
            self:spawn()
            self.spawnTimer = Model.shieldParams.spawnInterval  -- reset for next spawn
        end
    end
end

function Shield:spawn()
    self.x = math.random(self.w / 2, Model.stage.stageWidth - self.w / 2)
    self.y = math.random(self.h / 2, Model.stage.stageHeight - self.h / 2)
    self.active = true
end

function Shield:draw()
    if not self.active then 
        return 
    end
    love.graphics.setColor(1, 1, 1)
    love.graphics.draw(self.asset, self.x - self.w / 2, self.y - self.h / 2)
end

return Shield