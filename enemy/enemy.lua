local state = require "enemy.enemy_states"

---Enemy hitbox: 8x12
---@class Enemy: Entity
local enemy = Classy.class("enemy", "entity")

function enemy:init(x, y, speed, running_speed)
    self.x = x
    self.y = y
    self.path = {}

    self.state = state.patrol()
end

---@param dt number
---@param maze Maze
function enemy:follow_path(dt, speed, maze)
    if #self.path == 0 then return end

    local node = self.path[1]
    local goal_x = (node.x - 1) * 16 + 8
    local goal_y = (node.y - 1) * 16 + 8
    local dx = goal_x - self.x
    local dy = goal_y - self.y
    local distance = math.sqrt(dx * dx + dy * dy)
    local step = speed * dt

    if distance <= step then
        -- Snap the rest of the way to the waypoint and consume it.
        -- The waypoint came from find_path, so it's guaranteed reachable.
        self.x = goal_x
        self.y = goal_y
        tremove(self.path, 1)
    else
        self:move(dx / distance * step, dy / distance * step, maze)
    end
end

---@param dt number
---@param player Player
---@param maze Maze
function enemy:update(dt, player, maze)
    self.state:update(dt, self, player, maze)
end

---@param enemy_img love.Image
function enemy:draw(enemy_img)
    lg.draw(enemy_img, self.x - enemy_img:getWidth() / 2, self.y - enemy_img:getHeight() / 2)
end

function enemy:draw_dbg()
    self.state:draw_dbg(self)
end

return enemy
