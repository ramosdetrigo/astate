---@class Vec2: Object
---@field x number
---@field y number
local vec2 = Classy.class("vec2")
local sqrt = math.sqrt

function vec2:init(x, y)
    self.x = x
    self.y = y
end

function vec2:__add(rhs)
    return Vec2(self.x + rhs.x, self.y + rhs.y)
end

function vec2:__mul(rhs)
    return Vec2(self.x * rhs, self.y * rhs)
end

function vec2:distance_to(rhs)
    local dx = self.x - rhs.x;
    local dy = self.y - rhs.y;
	return sqrt(dx * dx + dy * dy)
end

function vec2:unpack()
    return self.x, self.y
end

function vec2:__sub(rhs)
	return Vec2(self.x - rhs.x, self.y - rhs.y)
end

return vec2
