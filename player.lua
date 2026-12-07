---Player hitbox: 8x12
---@class Player: Entity
local player = Classy.class("player", "entity")

local lk = love.keyboard

function player:init(x, y, speed)
    self.x = x
    self.y = y
    self.speed = speed or 64
end

---@param player_img love.Image
function player:draw(player_img)
    lg.draw(player_img, self.x - player_img:getWidth() / 2, self.y - player_img:getHeight() / 2)
end

---@param dt number
---@param maze Maze
function player:update(dt, maze)
    local dx, dy = 0, 0

    if lk.isDown("w") then dy = dy - self.speed * dt end
    if lk.isDown("s") then dy = dy + self.speed * dt end
    if lk.isDown("a") then dx = dx - self.speed * dt end
    if lk.isDown("d") then dx = dx + self.speed * dt end

    self:move(dx, dy, maze)
end

return player
