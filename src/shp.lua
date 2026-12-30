-- The first picture of a file of Tiberian Sun (.shp): per dot which of 256 colours, those in a file of their own (.pal).
-- https://moddingwiki.shikadi.net/wiki/Westwood_SHP_Format_(TS)

local Number = require("src.bytes").Read

-- Where the list of pictures begins, and in there whether the empty dots are counted.
local LIST, COUNTED = 9, 2
-- What a colour is times to go to 252.
local BRIGHTER = 4
local EMPTY = "\0\0\0\0"
-- A side of one that is larger is something else.
local LARGEST = 1024

---@param data string
---@param palette string three bytes per colour, up to 63; the first is empty
---@return number width
---@return number height
---@return string pixels red, green, blue and alpha of each
return function(data, palette)
    local width, height = Number(data, 3, 2), Number(data, 5, 2)
    assert(width <= LARGEST and height <= LARGEST, "not a picture")
    local left, top = Number(data, LIST, 2), Number(data, LIST + 2, 2)
    local wide, high = Number(data, LIST + 4, 2), Number(data, LIST + 6, 2)
    local isCounted = data:byte(LIST + 8) % (2 * COUNTED) >= COUNTED
    local at = Number(data, LIST + 20, 4) + 1

    local pixels = {}
    for i = 1, width * height do
        pixels[i] = EMPTY
    end
    local function Dot(x, y, color)
        if color == 0 then return end
        local r, g, b = palette:byte(color * 3 + 1, color * 3 + 3)
        pixels[(top + y) * width + left + x + 1] = string.char(r * BRIGHTER, g * BRIGHTER, b * BRIGHTER, 255)
    end
    for y = 0, high - 1 do
        if isCounted then
            local ends, x = at + Number(data, at, 2), 0
            at = at + 2
            while at < ends do
                local color = data:byte(at)
                if color == 0 then
                    x, at = x + data:byte(at + 1), at + 2
                else
                    Dot(x, y, color)
                    x, at = x + 1, at + 1
                end
            end
        else
            for x = 0, wide - 1 do
                Dot(x, y, data:byte(at + x))
            end
            at = at + wide
        end
    end
    return width, height, table.concat(pixels)
end
