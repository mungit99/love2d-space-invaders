local AssetsManager = require("AssetsManager")

local Model = {
    movement = {
        up = false,
        down = false,
        left = false,
        right = false,
        space = false
    }
}

Model.shipParams = {
    assetName = "ship",
    maxHealth = 4,
    health = 4,
    fireRate = 0.4,      -- seconds between shots
    speed = 500,
    magnetDuration = 6,
    shieldDuration = 10,
    tripleShotDuration = 8
}

Model.starsParams = {
    radius = 1,
    speed = 100,
    numStars = 200
}

Model.playerBulletParams = {
    assetName = "bullet",
    tripleShotAssetName = "fireRate",
    speed = 700,
    poolSize = 4         -- number of bullets in the pool
}

Model.tripleShotParams = {
    assetName = "fireRate",
    spawnInterval = 16
}

Model.enemyParams = {
    assetName = "enemy",
    explosionAssetName = "explosion",
    explosionDuration = 0.3,
    maxHealth = 2,
    health = 2,
    speed = 200,
    maxSpeed = 500,
    spawnRate = 2,       -- seconds between spawning enemies
    fireRate = 1,        -- seconds between firing a bullet for enemy
    poolSize = 20        -- number of enemies in the pool
}

Model.enemyBulletParams = {
    assetName = "bullet",
    tripleShotAssetName = "fireRate",
    speed = 300,
    poolSize = 60
}

Model.magnetParams = {
    assetName = "magnet",
    spawnInterval = 15,
    spawnTimer = 15
}

Model.shieldParams = {
    assetName = "shield",
    radius = 60,
    rotationSpeed = 6,
    spawnInterval = 10
  }

Model.collectibleParams = {
    poolSize = 50,
    coinAssetName = "coin",
    healthAssetName = "health",
    speed = 150,
    coin = {
        asset = love.graphics.newImage("assets/coin.png"),
        type = "coin",
        value = 20,
        spawnInterval = 7,                -- spawn a coin every spwanInterval seconds
        spawnTimer = 7                    -- seconds until next coin spawns
    },
    health = {
        asset = love.graphics.newImage("assets/health.png"),
        type = "health",
        value = 1,
    }
}

Model.score = 0

Model.init = function()
    Model.stage = {
        stageHeight = love.graphics.getHeight(),
        stageWidth = love.graphics.getWidth()
    }
    
    
    --init assets dynamically
    Model.shipParams.asset = AssetsManager.sprites[Model.shipParams.assetName]
    Model.playerBulletParams.asset = AssetsManager.sprites[Model.playerBulletParams.assetName]
    Model.playerBulletParams.tripleShotAsset = AssetsManager.sprites[Model.playerBulletParams.tripleShotAssetName]
    Model.enemyParams.asset = AssetsManager.sprites[Model.enemyParams.assetName]
    Model.enemyParams.explosionAsset = AssetsManager.sprites[Model.enemyParams.explosionAssetName]
    Model.enemyBulletParams.asset = AssetsManager.sprites[Model.enemyBulletParams.assetName]
    Model.collectibleParams.healthAsset = AssetsManager.sprites[Model.collectibleParams.healthAssetName]
    Model.collectibleParams.coinAsset = AssetsManager.sprites[Model.collectibleParams.coinAssetName]
    Model.magnetParams.asset = AssetsManager.sprites[Model.magnetParams.assetName]
    Model.shieldParams.asset = AssetsManager.sprites[Model.shieldParams.assetName]
    Model.tripleShotParams.asset = AssetsManager.sprites[Model.tripleShotParams.assetName]

end

return Model