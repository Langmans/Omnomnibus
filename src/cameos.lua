-- The small pictures on the buttons of Tiberian Sun and Red Alert 2 as the faces of a theme (portraits.lua).

-- Of the colours. The list has these as "palette".
local PALETTE = "palette"

---@param love table
---@param art table of painted.lua
---@param own table
---@param open fun(name: string): string? the data of a file
---@param tint number[] the colour that who flees gets over his face
---@param part number[] the left, top and size of what is shown of each
return function(love, art, own, open, tint, part)
    require("src.portraits")(art, own, open, {
        tint = tint,
        share = 0.6,
        Square = function(data)
            local width, height, bytes = require("src.shp")(data, open(own.pictures[PALETTE]))
            local left, top, size = unpack(part)
            local pixels = love.image.newImageData(size, size)
            pixels:paste(love.image.newImageData(width, height, "rgba8", bytes), 0, 0, left, top, size, size)
            return pixels
        end,
    })
end
