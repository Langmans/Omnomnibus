-- The faces out of the player's own game, cut round, in place of the painted ones. Who has none there keeps the painted one.

local Try = require("src.games").Try

---@class DesktopPortraits
---@field tint number[] the colour that who flees gets over his face
---@field share number how much of that colour, from 0 to 1
---@field Square fun(data: string, picture: string): table the pixels of a square out of a file of the game

---@param art table of painted.lua
---@param own table
---@param open fun(name: string): string? the data of a file
---@param theme DesktopPortraits
return function(art, own, open, theme)
    local images, Painted = {}, art.Icon

    ---@param name string
    ---@return table? image
    function art.Icon(name)
        local picture, flees = own.Which(name)
        if not picture then return end
        local key, file = flees and picture .. "-flees" or picture, own.pictures[picture]
        if images[key] == nil then
            images[key] = Try(function(data)
                return own.Round(theme.Square(data, picture), function(r, green, b)
                    if flees then return own.Over(r, green, b, theme.tint, theme.share) end
                    return r, green, b
                end)
            end, file and open(file)) or false
        end
        return images[key] or Painted(name)
    end
end
