-- What several themes have for who catches all four: things that rain, and lights that go over the floor of the maze.

local party = {}

-- How many things rain.
local MANY = 46

---Lets things fall over the whole window, each at its own pace, from its own place, and turning.
---@param g table love.graphics
---@param view table
---@param part number how far it is, from 0 to 1
---@param Draw fun(i: number) draws one, around 0, 0
function party.Rain(g, view, part, Draw)
    local _, _, _, fullWidth, fullHeight = view:Frame()
    for i = 1, MANY do
        local start = (i * 0.618) % 1
        local y = (part * (1.3 + (i % 5) / 6) - start * 0.6) * (fullHeight + 60) - 30
        local x = ((i * 0.7549) % 1) * fullWidth + 14 * math.sin(part * 14 + i)
        g.push()
        g.translate(x, y)
        g.rotate(math.sin(part * 9 + i) * 0.7)
        g.scale(1, 0.25 + 0.75 * math.abs(math.cos(part * 18 + i)))
        Draw(i)
        g.pop()
    end
end

---Lets no light come outside of the maze. Between g.push("all") and g.pop().
---@param g table love.graphics
---@param width number of the maze
---@param height number
function party.Inside(g, width, height)
    -- That is measured in the window's own dots.
    local left, top = g.transformPoint(0, 0)
    local right, bottom = g.transformPoint(width, height)
    g.setScissor(left, top, right - left, bottom - top)
end

---A round light, brightest in the middle.
---@param g table love.graphics
---@param x number
---@param y number
---@param radius number
---@param color number[]
---@param light number how bright one of its five rings is
function party.Lamp(g, x, y, radius, color, light)
    g.setColor(color[1], color[2], color[3], light)
    for ring = 1, 5 do
        g.circle("fill", x, y, radius * ring / 5)
    end
end

---Coloured lights that go over the floor.
---@param g table love.graphics
---@param time number
---@param cell number how large a cell is
---@param width number of the maze
---@param height number
---@param colors number[][] one per light
---@param pace number? how many times as fast as in a quiet club
function party.Lights(g, time, cell, width, height, colors, pace)
    time = time * (pace or 1)
    g.push("all")
    party.Inside(g, width, height)
    g.setBlendMode("add")
    for i, color in ipairs(colors) do
        local x = width * (0.5 + 0.42 * math.sin(time * (0.5 + 0.13 * i) + i * 2))
        local y = height * (0.5 + 0.42 * math.cos(time * (0.4 + 0.11 * i) + i))
        party.Lamp(g, x, y, cell * 3.25, color, 0.05)
    end
    g.pop()
end

return party
