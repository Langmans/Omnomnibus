-- Reads the first and largest picture of a .blp file, the game's own kind: plain colours, or compressed
-- in blocks of 4 by 4 (DXT1, DXT3 and DXT5). https://wowdev.wiki/BLP

local PLAIN, COMPRESSED = 3, 2
local DXT1, DXT3, DXT5 = 0, 1, 7

---@param data string
---@param at number the first byte
---@return number
local function Int(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

---A colour in 5, 6 and 5 bits.
---@param value number
---@return number r, number g, number b
local function Color565(value)
    return math.floor(value / 2048) / 31, math.floor(value / 32) % 64 / 63, value % 32 / 31
end

---The transparency of a pixel in DXT5: two in a block, and three bits per pixel for a mix of them.
---@param data string
---@param block number the first byte
---@param pixel number 0 to 15
---@return number
local function Mixed(data, block, pixel)
    local first, second = data:byte(block, block + 1)
    -- The bits of eight pixels are three bytes.
    local at = block + 2 + (pixel > 7 and 3 or 0)
    local a, b, c = data:byte(at, at + 2)
    local pick = math.floor((a + b * 256 + c * 65536) / 8 ^ (pixel % 8)) % 8
    if pick == 0 then return first / 255 end
    if pick == 1 then return second / 255 end
    if first > second then return ((8 - pick) * first + (pick - 1) * second) / 7 / 255 end
    if pick > 5 then return pick - 6 end
    return ((6 - pick) * first + (pick - 1) * second) / 5 / 255
end

---@param data string of a file
---@return { width: number, height: number, at: fun(x: number, y: number): number, number, number, number }?
return function(data)
    if data:sub(1, 4) ~= "BLP2" or #data < 148 then return end
    local encoding, alphaSize, format = data:byte(9, 11)
    local width, height, offset = Int(data, 13), Int(data, 17), Int(data, 21)
    local picture = { width = width, height = height }

    if encoding == PLAIN then
        if #data < offset + width * height * 4 then return end
        function picture.at(x, y)
            local b, g, r, a = data:byte(offset + (y * width + x) * 4 + 1, offset + (y * width + x) * 4 + 4)
            return r / 255, g / 255, b / 255, a / 255
        end
        return picture
    end

    if encoding ~= COMPRESSED or format ~= DXT1 and format ~= DXT3 and format ~= DXT5 then return end
    local size = format == DXT1 and 8 or 16
    if #data < offset + math.ceil(width / 4) * math.ceil(height / 4) * size then return end
    function picture.at(x, y)
        local block = offset + (math.floor(y / 4) * math.ceil(width / 4) + math.floor(x / 4)) * size + 1
        local column, row, alpha = x % 4, y % 4, 1
        if format == DXT3 then
            local pair = data:byte(block + row * 2 + math.floor(column / 2))
            alpha = (column % 2 == 0 and pair % 16 or math.floor(pair / 16)) / 15
        elseif format == DXT5 then
            alpha = Mixed(data, block, row * 4 + column)
        end
        if format ~= DXT1 then block = block + 8 end
        local low1, high1, low2, high2 = data:byte(block, block + 3)
        local first, second = low1 + high1 * 256, low2 + high2 * 256
        local pick = math.floor(data:byte(block + 4 + row) / 4 ^ column) % 4
        -- The share of the second colour; in order 0, all, a third, two thirds.
        local share = pick == 2 and 1 / 3 or pick == 3 and 2 / 3 or pick
        if format == DXT1 and first <= second and pick > 1 then
            if pick == 3 then return 0, 0, 0, alphaSize > 0 and 0 or 1 end
            share = 1 / 2
        end
        local r1, g1, b1 = Color565(first)
        local r2, g2, b2 = Color565(second)
        return r1 + (r2 - r1) * share, g1 + (g2 - g1) * share, b1 + (b2 - b1) * share, alpha
    end
    return picture
end
