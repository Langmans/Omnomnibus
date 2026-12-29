-- What the themes that are of no game share: everything of them was made for Omnomnibus, in painted/. A theme says who is
-- who, what is said, and what light there is.

---@class DesktopOriginal: DesktopTheme
---@field painted DesktopPaintedTheme without its Surprise
---@field ready string what is said when a level begins
---@field all string and to who catches all four with one big potion
---@field rain number? how large the coins are that rain on him then
---@field Light fun(g: table, scene: DesktopScene)? over the floor of a painted board
---@field Over fun(g: table, view: table, part: number)? over the whole window, after all four, from 0 to 1

---@class DesktopScene
---@field board string which of the painted boards it is
---@field cell number how large a cell is
---@field width number of the maze
---@field height number
---@field x number where the player is
---@field y number
---@field time number in seconds

local party = require("src.party")

-- What the addon's Voices calls a sound, by its kit there, and what it is in most of these themes.
local SOUNDS = {
    [416] = "level",
    [417] = "cheer",
    [414] = "bonk",
    [420] = "death",
    [1489] = "power",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}

---@param theme DesktopOriginal
---@return fun(love: table, Addon: table): table art
return function(theme)
    theme.credits = {
        {
            what = "Painted portraits and boards, sounds and music",
            by = "Langmans, for Omnomnibus",
            license = "MIT",
            link = "https://github.com/Langmans/Omnomnibus",
        },
    }
    theme.kits = theme.kits or SOUNDS
    theme.standIn = {}
    function theme.Voice(who, what)
        return what == "death" and "foe-death" or who
    end
    function theme.Playable(data)
        return data, "sound.ogg"
    end

    return function(love, Addon)
        local g = love.graphics
        local art, own = require("src.gameart")(love, "", function() end, nil, theme)

        local function Play(name)
            if Addon.db.profile.sounds then art.Play(name) end
        end
        function theme.painted.Surprise()
            Play("all")
        end
        require("src.painted")(love, art, own, theme.painted)

        ---@param event string
        function own.OnEvent(event)
            if event == "over" then Play("over") end
        end

        ---What is said across the board, in place of the addon's own text.
        ---@param game table
        ---@param text string
        ---@return string
        function art.Message(game, text)
            if game:State() == "ready" and not game.paused then return theme.ready end
            if text == "" and own.Part() then return theme.all end
            return text
        end

        local scene = {}
        ---@param game table
        ---@param cell number how large a cell is
        function art.PaintBoard(game, cell)
            scene.board = own.Board(Addon.db.profile.board)
            if not scene.board or not theme.Light then return end
            local x, y = game:Where(game.player)
            scene.cell, scene.width, scene.height = cell, Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell
            scene.x, scene.y, scene.time = (x - 0.5) * cell, (y - 0.5) * cell, love.timer.getTime()
            g.push("all")
            party.Inside(g, scene.width, scene.height)
            g.setBlendMode("add")
            theme.Light(g, scene)
            g.pop()
        end

        ---@param view table
        function art.PaintOver(view)
            local part = own.Part()
            if not part then return end
            if theme.Over then
                g.push("all")
                theme.Over(g, view, part)
                g.pop()
            end
            if not theme.rain then return end
            local coin = own.Painted(theme.painted.coin .. ".png", "clamp")
            local wide, high = coin:getDimensions()
            local scale = theme.rain / math.max(wide, high)
            party.Rain(g, view, part, function()
                g.setColor(1, 1, 1)
                g.draw(coin, 0, 0, 0, scale, scale, wide / 2, high / 2)
            end)
        end

        return art
    end
end
