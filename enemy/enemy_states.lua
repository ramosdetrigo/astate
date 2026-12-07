---@class EnemyState: Object
---@field speed number
---@field search_radius number
---@field debug_color table
local enemy_state = Classy.class("enemy_state")
enemy_state.speed = 0
enemy_state.search_radius = 0
enemy_state.debug_color = { 1, 1, 1 }

---@class PatrolState: EnemyState
local patrol = Classy.class("patrol_state", "enemy_state")
patrol.speed = 32
patrol.search_radius = 16 * 2.0
patrol.debug_color = { 0, 0.5, 1 }
function patrol:init()
    self.last_goal = Vec2(0, 0)
end

---@class ChaseState: EnemyState
local chase = Classy.class("chase_state", "enemy_state")
chase.speed = 48
chase.search_radius = 16 * 3.0
chase.debug_color = { 1, 0, 0 }
function chase:init()
    self.last_goal_x = 0
    self.last_goal_y = 0
    self.saw_player = true
    self.first_run = true
end

---@class SmellState: EnemyState
local smell = Classy.class("smell_state", "enemy_state")
smell.max_search_radius = 16 * 5.0
smell.debug_color = { 1, 1, 0 }
smell.smell_duration = 3.0
function smell:init()
    self.smell_timer = 0.0
    self.search_radius = chase.search_radius
    self.smell_delta = (self.max_search_radius - self.search_radius) / self.smell_duration / 2.0
    self.inhaling = true
end

function enemy_state:draw_dbg(enemy)
    lg.setLineWidth(1)
    lg.setColor(self.debug_color)

    lg.circle("line", enemy.x, enemy.y, self.search_radius)

    if type(enemy.path) == "table" then
        local last = enemy.path[1]
        for _, point in ipairs(enemy.path) do
            local px, py, lx, ly = point.x * 16.0 - 8, point.y * 16.0 - 8, last.x * 16.0 - 8, last.y * 16.0 - 8
            lg.line(px, py, lx, ly)
            last = point
        end
    end

    lg.setColor(1, 1, 1)
end

function patrol:update(dt, enemy, player, maze)
    local epos_maze = maze:convert_coords(enemy.x, enemy.y)
    if #enemy.path == 0 then
        enemy.path = maze:find_path(epos_maze, maze:random_coords())
        -- skip current cell
        if #enemy.path > 0 and enemy.path[1].x == epos_maze.x and enemy.path[1].y == epos_maze.y then
            tremove(enemy.path, 1)
        end
    end


    enemy:follow_path(dt, self.speed, maze)

    if enemy:distance_to(player) < self.search_radius then
        enemy.state = chase()
    end
end

function chase:update(dt, enemy, player, maze)
    local seeing_player = enemy:distance_to(player) < self.search_radius

    if seeing_player or self.first_run then
        local ppos_maze = maze:convert_coords(player.x, player.y)
        local goal_changed = (self.last_goal_x ~= ppos_maze.x
                              or self.last_goal_y ~= ppos_maze.y)

        if not self.saw_player or self.first_run or #enemy.path == 0 or goal_changed then
            local epos_maze = maze:convert_coords(enemy.x, enemy.y)
            self.first_run = false
            enemy.path = maze:find_path(epos_maze, ppos_maze)
            self.last_goal_x, self.last_goal_y = ppos_maze.x, ppos_maze.y
            if #enemy.path > 0
               and enemy.path[1].x == epos_maze.x
               and enemy.path[1].y == epos_maze.y then
                tremove(enemy.path, 1)
            end
        end
    end

    self.saw_player = seeing_player

    if #enemy.path == 0 and seeing_player then
        local dx, dy = player.x - enemy.x, player.y - enemy.y
        local d = math.sqrt(dx*dx + dy*dy)
        if d > 0.5 then
            local step = math.min(self.speed * dt, d)
            enemy:move(dx/d * step, dy/d * step, maze)
        end
    else
        enemy:follow_path(dt, self.speed, maze)
    end

    if #enemy.path == 0 and not seeing_player then
        enemy.state = smell()
    end
end

function smell:update(dt, enemy, player)
    local seeing_player = enemy:distance_to(player) < self.search_radius
    if seeing_player then
        enemy.state = chase()
        return
    end

    if self.inhaling then
        self.search_radius = self.search_radius + self.smell_delta * dt
        self.smell_timer = self.smell_timer + dt
        if self.smell_timer > self.smell_duration / 2 then
            self.inhaling = false
        end
    else
        self.search_radius = self.search_radius - self.smell_delta * dt
        self.smell_timer = self.smell_timer - dt
        if self.inhaling == false and self.smell_timer <= 0 then
            enemy.state = patrol()
        end
    end
end

return {
    patrol = patrol,
    chase = chase,
    smell = smell,
}
