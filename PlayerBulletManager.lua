local PlayerBullet = require("PlayerBullet")
local Model = require("Model")

local PlayerBulletManager = {}
PlayerBulletManager.pool = {}

function PlayerBulletManager.init()
    local params = Model.playerBulletParams
    -- pre-allocate player bullets
    for i = 1, params.poolSize do
        local pb = PlayerBullet.new(params)
        table.insert(PlayerBulletManager.pool, pb)
    end
end

-- return the first free player bullet from the pool
function PlayerBulletManager.getBullet()
    for _, pb in ipairs(PlayerBulletManager.pool) do
        if not pb.active then
            return pb
        end
    end
    return nil
end

-- update all player bullets
function PlayerBulletManager.update(dt)
    for _, pb in ipairs(PlayerBulletManager.pool) do
        pb:update(dt)
    end
end

-- draw all player bullets
function PlayerBulletManager.draw()
    for _, pb in ipairs(PlayerBulletManager.pool) do
        pb:draw()
    end
end

return PlayerBulletManager