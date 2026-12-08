---@class Maze: Object
local maze = Classy.class("maze")
local astar = require "lua-star"

---@param width number
---@param height number
---@param path any
---@param wall any
function maze:init(width, height, path, wall)
    path = path or 1
    wall = wall or 0

    local cols = {}
    for h = 1, height * 2 + 1 do
        local row = {}
        for w = 1, width * 2 + 1 do
            if w % 2 == 0 and h % 2 == 0 then
                row[w] = path
            else
                row[w] = wall
            end
        end
        cols[h] = row
    end

    self.wall = wall
    self.path = path
    self.grid = cols
    self.width = width
    self.height = height
    self.is_open_function = function(x, y)
        return self:get(x, y) == 0
    end
end

---@param x number
---@param y number
function maze:at_coords(x, y)
    return self:get(floor(x / 16 + 1), floor(y / 16 + 1))
end

---@param x number
---@param y number
function maze:convert_coords(x, y)
    return Vec2(floor(x / 16 + 1), floor(y / 16 + 1))
end

---@param x number
---@param y number
function maze:inv_convert_coords(x, y)
    return Vec2(floor((x - 1) * 16), floor((y - 1) * 16))
end

---@return Vec2
function maze:random_coords()
    return Vec2(rand(1, self.width), rand(1, self.height)) * 2.0
end

---@param x number
---@param y number
function maze:get(x, y)
    return self.grid[y] and self.grid[y][x]
end

function maze:blocked_at(x, y, HBOX)
    return self:at_coords(x - HBOX.x, y - HBOX.y) == 1
        or self:at_coords(x + HBOX.x, y - HBOX.y) == 1
        or self:at_coords(x - HBOX.x, y + HBOX.y) == 1
        or self:at_coords(x + HBOX.x, y + HBOX.y) == 1
end

---@param width number
---@param height number
---@param delete_rate number
---@return Maze
function maze.prim(width, height, delete_rate)
    local new_maze = maze(width, height, 2, 1)
    new_maze.path = 0

    local wall_list = {}

    local cell = Vec2(rand(1, width) * 2, rand(1, height) * 2)
    new_maze.grid[cell.y][cell.x] = 0

    for _, wall in ipairs(new_maze:get_walls(cell.x, cell.y)) do
        tinsert(wall_list, wall)
    end

    while #wall_list > 0 do
        local wall_idx = rand(1, #wall_list)
        local wall = tremove(wall_list, wall_idx)

        if new_maze.grid[wall.y][wall.x] == 1 then
            local neighbours = new_maze:get_wall_neighbours(wall.x, wall.y)
            local visited_count = 0
            local unvisited

            for _, neighbour in ipairs(neighbours) do
                if new_maze.grid[neighbour.y][neighbour.x] == 0 then
                    visited_count = visited_count + 1
                else
                    unvisited = neighbour
                end
            end

            if visited_count == 1 and unvisited then
                new_maze.grid[wall.y][wall.x] = 0
                new_maze.grid[unvisited.y][unvisited.x] = 0

                for _, next_wall in ipairs(
                    new_maze:get_walls(unvisited.x, unvisited.y)
                ) do
                    tinsert(wall_list, next_wall)
                end
            end
        end
    end

    for y, row in ipairs(new_maze.grid) do
        for x, cell in ipairs(row) do
            if x > 1 and x < width * 2 + 1 and y < height * 2 + 1 and y > 1
                and x % 2 ~= y % 2 and cell == new_maze.wall
                and rand() < delete_rate then
                new_maze.grid[y][x] = 0
            end
        end
    end

    return new_maze
end

function maze:get_walls(x, y)
    local walls = {}
    local max_x = self.width * 2
    local max_y = self.height * 2

    if x > 2 and self.grid[y][x - 1] == 1 then
        tinsert(walls, Vec2(x - 1, y))
    end
    if x < max_x and self.grid[y][x + 1] == 1 then
        tinsert(walls, Vec2(x + 1, y))
    end
    if y > 2 and self.grid[y - 1][x] == 1 then
        tinsert(walls, Vec2(x, y - 1))
    end
    if y < max_y and self.grid[y + 1][x] == 1 then
        tinsert(walls, Vec2(x, y + 1))
    end

    return walls
end

function maze:get_wall_neighbours(x, y)
    local neighbours = {}
    local max_x = self.width * 2
    local max_y = self.height * 2

    if x % 2 == 1 and y % 2 == 0 then
        -- Vertical wall: adjacent cells are left and right.
        if x > 1 then
            tinsert(neighbours, Vec2(x - 1, y))
        end
        if x < max_x then
            tinsert(neighbours, Vec2(x + 1, y))
        end
    elseif x % 2 == 0 and y % 2 == 1 then
        -- Horizontal wall: adjacent cells are above and below.
        if y > 1 then
            tinsert(neighbours, Vec2(x, y - 1))
        end
        if y < max_y then
            tinsert(neighbours, Vec2(x, y + 1))
        end
    else
        error("Not a wall: " .. x .. ", " .. y)
    end

    return neighbours
end

---@param wall_img love.Image|nil
---@param floor_img love.Image|nil
function maze:draw(wall_img, floor_img)
    local wall_w = wall_img and wall_img:getWidth()
    local wall_h = wall_img and wall_img:getHeight()
    local floor_w = floor_img and floor_img:getWidth()
    local floor_h = floor_img and floor_img:getHeight()

    for y, row in ipairs(self.grid) do
        for x, cell in ipairs(row) do
            if cell == self.wall and wall_img then
                lg.draw(wall_img, (x - 1) * wall_w, (y - 1) * wall_h)
            elseif floor_img then
                lg.draw(floor_img, (x - 1) * floor_w, (y - 1) * floor_h)
            end
        end
    end
end

---@param from Vec2
---@param to Vec2
function maze:find_path(from, to)
    return astar:find(
        self.width * 2 + 1,
        self.height * 2 + 1,
        from,
        to,
        self.is_open_function,
        false,
        true
    )
end

return maze
