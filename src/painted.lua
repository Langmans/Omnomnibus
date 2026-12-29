-- What the themes of which every picture is painted share: who is on which picture, the boards, and the surprise for
-- whoever catches all four with one big potion.

---@class DesktopPaintedTheme
---@field big string the picture of the big potion
---@field coin string that of the small one
---@field boards table<string, string> per board of the addon, what it is here; the first letters of its pictures
---@field any string the board there is for one that has none here
---@field light table<string, number[]>? of the walls and the floor of a board
---@field tint number[] the colour that who flees gets over his face
---@field seconds number how long the surprise lasts
---@field Surprise fun() as it begins

-- That many are all.
local ALL = 4
-- How much of the colour who flees gets.
local TINT = 0.6

---@param love table
---@param art table of gameart.lua
---@param own table
---@param theme DesktopPaintedTheme
return function(love, art, own, theme)
    local PICTURES = { murloc = "hero", coin = theme.coin, big = theme.big }

    ---Which picture this is.
    ---@param name string
    ---@return string? picture
    ---@return boolean flees whether it is of somebody who flees
    function own.Which(name)
        local face = name:match("^converted%-(.+)$")
        return PICTURES[name] or own.Who(face or name), face ~= nil
    end

    local fleeing = {}
    ---@param name string
    ---@return table? image
    function art.Icon(name)
        local picture, flees = own.Which(name)
        if not picture then return end
        if not flees then return own.Painted(picture .. ".png", "clamp") end
        fleeing[picture] = fleeing[picture] or own.Tinted(picture .. ".png", theme.tint, TINT)
        return fleeing[picture]
    end
    -- Who flees keeps his face, in another colour.
    art.converts = true

    ---@param name string a board of the addon
    ---@return string? board nil for the plain one
    function own.Board(name)
        return name ~= "plain" and (theme.boards[name] or theme.any) or nil
    end

    ---@param name string a board of the addon
    ---@return boolean
    function art.HasBoard(name)
        return name == "plain" or theme.boards[name] ~= nil
    end

    ---@param name string a board of the addon
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image
    ---@return number? light
    function art.Board(name, part)
        local board = own.Board(name)
        if not board then return end
        local light = theme.light and theme.light[board]
        return own.Painted(("%s-%s.jpg"):format(board, part == 1 and "wall" or "floor"), "repeat"),
            light and light[part] or 1
    end

    local caught, from = 0, nil

    ---@param event string
    function art.OnEvent(event)
        if own.OnEvent then own.OnEvent(event) end
        if event == "shield" then caught = 0 end
        if event == "level" or event == "death" then from = nil end
        if event ~= "slay" then return end
        caught = caught + 1
        if caught < ALL then return end
        from = love.timer.getTime()
        theme.Surprise()
    end

    ---How far the surprise is.
    ---@return number? part from 0 to 1, nil when there is none
    function own.Part()
        local part = from and (love.timer.getTime() - from) / theme.seconds
        return part and part < 1 and part or nil
    end
end
