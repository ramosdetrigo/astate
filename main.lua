---@diagnostic disable:lowercase-global
function love.load()
    lg = love.graphics
    rand = love.math.random
    tinsert = table.insert
    tremove = table.remove
    floor = math.floor

    Classy = require "classy"
    Vec2 = require "vec2"
    Maze = require "maze"
    Entity = require "entity"
    Player = require "player"
    Enemy = require "enemy.enemy"

    lg.setDefaultFilter("nearest", "nearest")
    Assets = {
        brick = lg.newImage("brick.png"),
        player = lg.newImage("player.png"),
        enemy = lg.newImage("zombie.png"),
    }

    love.window.setMode(816, 816)


    maze = Maze.prim(9, 9, 0.2)
    player = Player(24, 24, 64)
    a()
end

function love.update(dt)
    player:update(dt, maze)
    for _, enemy in ipairs(enemies) do
        enemy:update(dt, player, maze)

        if enemy:distance_to(player) < 5 then
            a()
            return
        end
    end
end

function love.draw()
    lg.setLineWidth(12)
    lg.setColor(0.67450980, 0.19607843, 0.19607843)
    lg.rectangle("line", 0, 1, 816, 816)
    lg.setColor(1, 1, 1)

    lg.push()
    lg.scale(3.0, 3.0)
    lg.translate(-16, -16)

    maze:draw(Assets.brick)
    player:draw(Assets.player)
    for _, enemy in ipairs(enemies) do
        enemy:draw(Assets.enemy)
        enemy:draw_dbg(player)
    end

    lg.pop()
end

function love.keypressed(key)
    if key == "space" then
        a()
    end
end

function a()
    maze = Maze.prim(9, 9, 0.1)

    local pp_maze = maze:random_coords()
    local pp = maze:inv_convert_coords(pp_maze:unpack()) + Vec2(8, 8)
    player.x, player.y = pp.x, pp.y

    enemies = {}
    for _ = 1, 5 do
        local epos = maze:inv_convert_coords(maze:random_coords():unpack()) + Vec2(8,8)
        tinsert(enemies, Enemy(epos.x, epos.y, 32))
    end
end
