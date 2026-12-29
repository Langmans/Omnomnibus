-- Reads files out of a package of the Build engine (.grp), that of Duke Nukem 3D: a list of names of twelve letters
-- with a size each, and then the files one after another. https://moddingwiki.shikadi.net/wiki/GRP_Format
-- Pictures are in files of 256, by their number: "tile/2000" is one of them, and comes with its colours.
-- https://moddingwiki.shikadi.net/wiki/ART_Format_(Build)

local bytes = require("src.bytes")
local Number = bytes.Read

local MARK, HEADER, ENTRY = "KenSilverman", 16, 16
local PALETTE, IN_FILE, SEE_THROUGH = "PALETTE.DAT", 256, 255

---A picture out of a file of them.
---@param data string
---@param palette string three bytes per colour, up to 63
---@param tile number
---@return string? picture its width and height in two bytes each, and then red, green, blue and alpha per pixel
local function Picture(data, palette, tile)
    local first, last = Number(data, 9, 4), Number(data, 13, 4)
    if tile < first or tile > last then return end
    local count = last - first + 1
    local function Size(i)
        return Number(data, 17 + 2 * i, 2), Number(data, 17 + 2 * (count + i), 2)
    end
    local at = 17 + 8 * count
    for i = 0, tile - first - 1 do
        local width, height = Size(i)
        at = at + width * height
    end
    local width, height = Size(tile - first)
    if width * height == 0 then return end
    local pixels = {}
    for y = 0, height - 1 do
        for x = 0, width - 1 do
            -- They are kept column by column.
            local color = data:byte(at + x * height + y)
            local r, g, b = palette:byte(color * 3 + 1, color * 3 + 3)
            pixels[#pixels + 1] = color == SEE_THROUGH and "\0\0\0\0" or string.char(r * 4, g * 4, b * 4, 255)
        end
    end
    return bytes.Write(width, 2) .. bytes.Write(height, 2) .. table.concat(pixels)
end

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per name what to call it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local head = Read(path, 0, HEADER)
    if not head or head:sub(1, #MARK) ~= MARK then return end
    local count = Number(head, 13, 4)
    local list, at = Read(path, HEADER, count * ENTRY), HEADER + count * ENTRY
    -- Per file with pictures, which of them.
    local tiles = {}
    for id, name in pairs(wanted) do
        local tile = tonumber(id:match("^tile/(%d+)$"))
        if tile then
            local file = ("TILES%03d.ART"):format(math.floor(tile / IN_FILE))
            tiles[file] = tiles[file] or {}
            tiles[file][tile] = name
        end
    end
    local files = {}
    for i = 1, #list, ENTRY do
        local size = Number(list, i + 12, 4)
        local file = list:sub(i, i + 11):match("^%Z+")
        local name = wanted[file]
        local isArt = tiles[file] or file == PALETTE and next(tiles)
        local data = (name or isArt) and Read(path, at, size)
        if data and #data == size then
            if name then Do(name, data) end
            if isArt then files[file] = data end
        end
        at = at + size
    end
    for file, some in pairs(files[PALETTE] and tiles or {}) do
        for tile, name in pairs(files[file] and some or {}) do
            local picture = Picture(files[file], files[PALETTE], tile)
            if picture then Do(name, picture) end
        end
    end
end
