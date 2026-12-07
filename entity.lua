---@class Entity: Vec2
---@field hitbox Vec2
local entity = Classy.class("entity", "vec2")
entity.hitbox = Vec2(4, 6)

function entity:move(dx, dy, maze)
    local next_x = self.x + dx
    if not maze:blocked_at(next_x, self.y, self.hitbox) then
        self.x = next_x
    end

    local next_y = self.y + dy
    if not maze:blocked_at(self.x, next_y, self.hitbox) then
        self.y = next_y
    end
end
