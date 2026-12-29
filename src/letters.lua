-- The letters of a theme, for the score, what is said across the board and the names on the screens: those of the player's
-- own game, or else one of the free fonts in fonts/. Long texts keep the plain ones.

local Try = require("src.games").Try

local FOLDER = "fonts/"
-- How many times as large they have to be, to look as large as the plain ones.
local SIZES = {
    ["VT323-Regular.ttf"] = 1.35,
    ["NewRocker-Regular.ttf"] = 1.15,
    ["MedievalSharp.ttf"] = 1.15,
    ["Bangers-Regular.ttf"] = 1.2,
    ["Fredoka.ttf"] = 1.1,
}

---@param love table
---@param Open (fun(): string?)? the data of the theme's own font
---@param file string? else the name of one in fonts/
---@return fun(text: string): table?, number? Letters the font as LÖVE reads it, and how many times as large it has to
---be; nil when it lacks a letter of the text, which would else be in two fonts
return function(love, Open, file)
    local font, size, tried

    ---A damaged one is found out here, not while it is drawn.
    local function Make(data)
        local made = love.filesystem.newFileData(data, "font")
        tried = love.graphics.newFont(made, 12)
        return made
    end

    return function(text)
        if font == nil then
            font = Try(Make, Open and Open())
            if not font and file then
                font, size = Try(Make, love.filesystem.read(FOLDER .. file)), SIZES[file]
            end
            font = font or false
        end
        if font and tried:hasGlyphs(text) then return font, size or 1 end
    end
end
