local CollisionGrid = require("CollisionGrid")
local EnemyManager = require("EnemyManager")
local PlayerBulletManager = require("PlayerBulletManager")
local EnemyBulletManager = require("EnemyBulletManager")
local CollectibleManager = require("CollectibleManager")

local CollisionSystem = {}

-- fill grid with active objects
function CollisionSystem.updateGrid(player, shield)
    CollisionGrid:clear()

    -- insert all active enemies
    for _, e in ipairs(EnemyManager.pool) do
        if e.active then
            CollisionGrid:insert(e)
        end
    end

    -- insert all active player bullets
    for _, pb in ipairs(PlayerBulletManager.pool) do
        if pb.active then
            CollisionGrid:insert(pb)
        end
    end

    -- insert all active enemy bullets
    for _, eb in ipairs(EnemyBulletManager.pool) do
        if eb.active then
            CollisionGrid:insert(eb)
        end
    end
    
    -- insert all active collectibles
    for _, c in ipairs(CollectibleManager.pool) do
        if c.active then
            CollisionGrid:insert(c)
        end
    end

end

function CollisionSystem.checkPlayerCollisions(player)
    local possibles = CollisionGrid:retrieve(player)
    for _, o in ipairs(possibles) do
        -- checks if player collides with enemy bullet
        if o.isEnemyBullet and o.active and CollisionSystem.aabb(o, player) then
            o.active = false
            player:hit()
        -- checks if player collides with enemy
        elseif o.isEnemy and o.active and not o.exploding and CollisionSystem.aabb(o, player) then
            player:die()
        -- checks if player collides with collectible
        elseif o.isCollectible and o.active and CollisionSystem.aabb(o, player) then
            o.active = false
            player:collect(o)
        end
    end
end

function CollisionSystem.checkShieldCollisions(shield, player)
    local possibles = CollisionGrid:retrieve(shield)
    for _, o in ipairs(possibles) do
        -- checks if shield collides with enemy bullet
        if o.isEnemyBullet and o.active and player.hasShield and CollisionSystem.aabb(o, shield) then
            o.active = false
        end
    end
end

-- PlayerBullet-Enemy collisions
function CollisionSystem.checkPlayerBullet_EnemyCollisions()
    for _, pb in ipairs(PlayerBulletManager.pool) do
        if pb.active then
            local possibles = CollisionGrid:retrieve(pb)
            for _, e in ipairs(possibles) do
                if e.active and e.isEnemy and not e.exploding and CollisionSystem.aabb(pb, e) then
                    pb.active = false
                    e:hit(pb.damage)
                    break
                end
            end
        end
    end
end

-- AABB collision check
function CollisionSystem.aabb(a, b)
    return math.abs(a.x - b.x) * 2 < (a.w + b.w)
       and math.abs(a.y - b.y) * 2 < (a.h + b.h)
end

return CollisionSystem
