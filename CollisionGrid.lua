local CollisionGrid = {}
CollisionGrid.cells = {}
CollisionGrid.cellSize = 100
CollisionGrid.cols = math.ceil(love.graphics.getWidth() / CollisionGrid.cellSize)
CollisionGrid.rows = math.ceil(love.graphics.getHeight() / CollisionGrid.cellSize)

-- clear grid
function CollisionGrid:clear()
    self.cells = {}
end

-- insert object into all overlapping cells
function CollisionGrid:insert(obj)
    local x1 = math.floor((obj.x - obj.w / 2) / self.cellSize) + 1
    local y1 = math.floor((obj.y - obj.h / 2) / self.cellSize) + 1
    local x2 = math.floor((obj.x + obj.w / 2) / self.cellSize) + 1
    local y2 = math.floor((obj.y + obj.h / 2) / self.cellSize) + 1

    for i = x1, x2 do
        for j = y1, y2 do
            local key = i .. "," .. j
            if not self.cells[key] then self.cells[key] = {} end
            table.insert(self.cells[key], obj)
        end
    end
end

-- retrieve possible objects for collisions
function CollisionGrid:retrieve(obj)
    local possibles = {}
    local x1 = math.floor((obj.x - obj.w/2) / self.cellSize) + 1
    local y1 = math.floor((obj.y - obj.h/2) / self.cellSize) + 1
    local x2 = math.floor((obj.x + obj.w/2) / self.cellSize) + 1
    local y2 = math.floor((obj.y + obj.h/2) / self.cellSize) + 1

    local seen = {}
    for i = x1, x2 do
        for j = y1, y2 do
            local key = i .. "," .. j
            if self.cells[key] then
                for _, o in ipairs(self.cells[key]) do
                    if not seen[o] then
                        possibles[#possibles+1] = o
                        seen[o] = true
                    end
                end
            end
        end
    end

    return possibles
end

return CollisionGrid
