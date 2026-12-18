local Enemy = require("Enemy")
local Model = require("Model")
local LevelManager = require("LevelManager")

local EnemyManager = {}
EnemyManager.pool = {}

function EnemyManager.init()
    local params = Model.enemyParams
    -- pre-allocate enemies
    for i = 1, params.poolSize do
        local e = Enemy.new(params)
        table.insert(EnemyManager.pool, e)
    end
end

-- return the first free enemy from the pool
function EnemyManager.getEnemy()
    for _, e in ipairs(EnemyManager.pool) do
        if not e.active then
            return e
        end
    end
    return nil
end

-- update all enemies
function EnemyManager.update(dt)
    -- spawn enemy if can
    if LevelManager.enemiesToSpawn > 0 then
        Model.spawnEnemyTimer = Model.spawnEnemyTimer or 0
        local spawnRate = Model.enemyParams.spawnRate
        Model.spawnEnemyTimer = Model.spawnEnemyTimer - dt
        if(Model.spawnEnemyTimer <= 0) then
        -- print(LevelManager.enemiesToSpawn)
            local e = EnemyManager.getEnemy()
            if e then
                e:spawn()
                
                -- randomize spawn rate a little
                Model.spawnEnemyTimer = spawnRate - math.random()
                
                LevelManager.enemiesToSpawn = LevelManager.enemiesToSpawn - 1
            end
        end
    end
    
    -- move enemies
    for _, e in ipairs(EnemyManager.pool) do
        e:update(dt)
    end
end

-- draw all bullets
function EnemyManager.draw()
    for _, e in ipairs(EnemyManager.pool) do
        e:draw()
    end
end

return EnemyManager