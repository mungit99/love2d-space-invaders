local EnemyBullet = require("EnemyBullet")
local Model = require("Model")

local EnemyBulletManager = {}
EnemyBulletManager.pool = {}

function EnemyBulletManager.init()
    local params = Model.enemyBulletParams
    -- pre-allocate player bullets
    for i = 1, params.poolSize do
        local eb = EnemyBullet.new(params)
        table.insert(EnemyBulletManager.pool, eb)
    end
end

-- return the first free player bullet from the pool
function EnemyBulletManager.getBullet()
    for _, eb in ipairs(EnemyBulletManager.pool) do
        if not eb.active then
            return eb
        end
    end
    return nil
end

-- update all player bullets
function EnemyBulletManager.update(dt)
    for _, eb in ipairs(EnemyBulletManager.pool) do
        eb:update(dt)
    end
end

-- draw all player bullets
function EnemyBulletManager.draw()
    for _, eb in ipairs(EnemyBulletManager.pool) do
        eb:draw()
    end
end

return EnemyBulletManager