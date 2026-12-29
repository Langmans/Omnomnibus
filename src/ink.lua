-- How a text in a theme's letters is put down: a black shadow and an edge under it, so it can be read over anything,
-- and in it the theme's own colours, from light at the top to dark at the bottom, as the old games have them.

---@class Ink
---@field said? table two colours, light and dark, of what is said across the board
---@field score? table the same, of the score
---@field edge? number how thick the black edge is; none without it
---@field bold? number how much thicker thin letters are made

-- How far the shadow falls and how thick the edge is, for letters of this size; more for larger ones.
local SHADOW, SIZE = 1.6, 22
-- Of a pack.
local PLAIN = { edge = 0.8, bold = 0.4 }
-- Around a text, for its edge.
local AROUND = { { -1, 0 }, { 1, 0 }, { 0, -1 }, { 0, 1 }, { -0.7, -0.7 }, { 0.7, -0.7 }, { -0.7, 0.7 }, { 0.7, 0.7 } }

local FADE = [[
extern vec3 light;
extern vec3 dark;
extern number top;
extern number line;
vec4 effect(vec4 color, Image letters, vec2 at, vec2 screen) {
    number down = mod(screen.y - top, line) / line;
    return vec4(mix(light, dark, smoothstep(0.25, 0.85, down)), color.a * Texel(letters, at).a);
}
]]

---@param love table
---@return fun(ink: Ink?, kind: string?, size: number, text: string, x: number, y: number, limit: number, align: string, scale: number) Print
return function(love)
    local g = love.graphics
    local shader

    return function(ink, kind, size, text, x, y, limit, align, scale)
        ink = ink or PLAIN
        local colors = kind and ink[kind]
        local much = math.max(size / SIZE, 0.6)
        local r, green, b, a = g.getColor()
        local function Put(aside, down)
            g.printf(text, x + aside, y + down, limit * scale, align, 0, 1 / scale)
        end

        g.setColor(0, 0, 0, a)
        Put(SHADOW * much, SHADOW * much)
        if ink.edge then
            for _, way in ipairs(AROUND) do
                Put(way[1] * ink.edge * much, way[2] * ink.edge * much)
            end
        end
        g.setColor(r, green, b, a)
        if colors then
            shader = shader or g.newShader(FADE)
            local font = g.getFont()
            local _, top = g.transformPoint(x, y)
            shader:send("light", colors[1])
            shader:send("dark", colors[2])
            shader:send("top", top)
            shader:send("line", font:getHeight() * font:getLineHeight())
            g.setShader(shader)
        end
        Put(0, 0)
        if ink.bold then
            Put(ink.bold * much, 0)
            Put(ink.bold * much / 2, ink.bold * much / 2)
        end
        if colors then g.setShader() end
    end
end
