local Collectible = require("Collectible")
local Model = require("Model")

local CollectibleManager = {}
CollectibleManager.pool = {}

function CollectibleManager.init()
    local params = Model.collectibleParams
    -- pre-alocate collectibles
    for i = 1, params.poolSize do
        local c = Collectible.new(params)
        table.insert(CollectibleManager.pool, c)
    end
end

-- Return an inactive collectible from pool
function CollectibleManager.getCollectible()
    for _, c in ipairs(CollectibleManager.pool) do
        if not c.active then
            return c
        end
    end
    return nil
end

function CollectibleManager.spawn(x, y, type)
    local c = CollectibleManager.getCollectible()
    if not c then return end

    local params = Model.collectibleParams[type]
    if params then
        c.asset = params.asset
        c.type = type
        c.value = params.value
        c.speed = params.speed
    end

    c:spawn(x, y)
end

function CollectibleManager.update(dt, player)
    -- moves collectibles towards player if player has magnet
    for _, c in ipairs(CollectibleManager.pool) do
        c:update(dt, player)
    end
    
    -- handle timed coin spawning
    Model.collectibleParams.coin.spawnTimer = Model.collectibleParams.coin.spawnTimer - dt
    if Model.collectibleParams.coin.spawnTimer <= 0 then
        -- spawn coin at random x, y position
        local x = math.random(25, Model.stage.stageWidth - 50)
        local y = math.random(25, Model.stage.stageHeight - 25)
        CollectibleManager.spawn(x, y, "coin") 
        Model.collectibleParams.coin.spawnTimer = Model.collectibleParams.coin.spawnInterval
    end
end

function CollectibleManager.draw()
    for _, c in ipairs(CollectibleManager.pool) do
        c:draw()
    end
end

return CollectibleManager
