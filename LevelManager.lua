local Model = require("Model")

local LevelManager = {
    currentLevel = 0,
    enemiesToSpawn = 0,
    aliveEnemies = 0,
    showTimer = 0,
    showMessage = "",
    showDuration = 2, -- seconds to show message
}

function LevelManager.startLevel(level)
    LevelManager.currentLevel = level
    LevelManager.enemiesToSpawn = math.min(level, Model.enemyParams.poolSize)
    LevelManager.aliveEnemies = LevelManager.enemiesToSpawn
    LevelManager.showMessage = "Level " .. level
    LevelManager.showTimer = LevelManager.showDuration

    print("Starting Level " .. level)

end

function LevelManager.update(dt)
    if LevelManager.showTimer > 0 then
        LevelManager.showTimer = LevelManager.showTimer - dt
    end
end

function LevelManager.draw()
    if LevelManager.showTimer > 0 then
        love.graphics.setColor(1, 1, 1)
        love.graphics.setFont(love.graphics.newFont(48))
        love.graphics.printf(LevelManager.showMessage, 0, love.graphics.getHeight() / 2 - 30, love.graphics.getWidth(), "center")
    end
end

return LevelManager
