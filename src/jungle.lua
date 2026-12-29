-- The theme of the jungle, by itself: there is no game of it. A gorilla wants his bananas back from the crocodiles. A barrel
-- to throw makes them run. Everything is made for Omnomnibus, in painted/jungle.

local party = require("src.party")

local HEROES = { warrior = { "crocodile" }, rogue = { "cobra" }, hunter = { "wasp" }, mage = { "vulture" } }
local FOES = { warrior = "boar", rogue = "piranha", hunter = "chameleon", mage = "octopus" }
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "roar",
    [414] = "bonk",
    [420] = "death",
    [1489] = "barrel",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
local BROWN, YELLOW = { 0.62, 0.36, 0.14 }, { 1, 0.85, 0.2 }
local BANANA, SECONDS = 34, 4
-- Sun that falls through the leaves: how many beams, how wide in cells, and how much further to the left they end.
local BEAMS, BEAM_WIDTH, LEAN = 6, 1.6, 5
local SUN, LAMP = { 1, 0.95, 0.6 }, { 1, 0.72, 0.35 }

local made = {
    level = 2,
    roar = 2,
    bonk = 2,
    death = 2,
    barrel = 2,
    cleared = 1,
    extraLife = 1,
    coin = 3,
    step = 2,
    all = 1,
    over = 1,
    ["animal-death"] = 1,
}
for _, some in pairs(HEROES) do
    made[some[1]] = 2
end
for _, who in pairs(FOES) do
    made[who] = 2
end

local THEME = {
    name = "jungle",
    title = "Gorilla in the jungle",
    credits = {
        {
            what = "Painted animals and jungle, sounds and music",
            by = "Langmans, for Omnomnibus",
            license = "MIT",
            link = "https://github.com/Langmans/Omnomnibus",
        },
    },
    heroes = HEROES,
    foes = FOES,
    hunter = "crocodile",
    letters = "Bangers-Regular.ttf",
    -- Ripe bananas.
    ink = {
        said = { { 1, 0.95, 0.35 }, { 1, 0.55, 0.05 } },
        score = { { 1, 0.97, 0.6 }, { 1, 0.72, 0.15 } },
        edge = 1.6,
    },
    colors = { murloc = BROWN, shield = YELLOW, fleeing = YELLOW },
    kits = SOUNDS,
    standIn = {},
    made = made,
    tune = "drums.ogg",
    Voice = function(who, what)
        return what == "death" and "animal-death" or who
    end,
    Playable = function(data)
        return data, "sound.ogg"
    end,
}

---@param love table
---@param Addon table
---@return table art
return function(love, Addon)
    local g = love.graphics
    local art, own = require("src.gameart")(love, "", function() end, nil, THEME)
    local Now = love.timer.getTime

    require("src.painted")(love, art, own, {
        big = "barrel",
        coin = "banana",
        boards = { blackfathom = "forest", sunkentemple = "mine" },
        any = "forest",
        tint = { 0.6, 0.85, 1.5 },
        seconds = SECONDS,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("all") end
        end,
    })

    ---@param event string
    function own.OnEvent(event)
        if event == "over" and Addon.db.profile.sounds then art.Play("over") end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "Ook ook!" end
        if text == "" and own.Part() then return "Bananas!" end
        return text
    end

    ---Sun through the leaves of the forest, and a lamp for who is in the mine.
    ---@param game table
    ---@param cell number how large a cell is
    function art.PaintBoard(game, cell)
        local board = own.Board(Addon.db.profile.board)
        if not board then return end
        local width, height = Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell
        g.push("all")
        party.Inside(g, width, height)
        g.setBlendMode("add")
        if board == "mine" then
            local x, y = game:Where(game.player)
            local flicker = 1 + 0.06 * math.sin(Now() * 11) + 0.04 * math.sin(Now() * 17)
            party.Lamp(g, (x - 0.5) * cell, (y - 0.5) * cell, 3.6 * cell * flicker, LAMP, 0.05)
        else
            for i = 1, BEAMS do
                -- The leaves move, so each comes and goes in its own time.
                local light = 0.5 + 0.5 * math.sin(Now() * (0.25 + 0.07 * i) + i * 2)
                local x = (i - 0.5) / BEAMS * (width + LEAN * cell)
                local half = BEAM_WIDTH * cell / 2
                g.setColor(SUN[1], SUN[2], SUN[3], 0.09 * light)
                g.polygon(
                    "fill",
                    x - half,
                    0,
                    x + half,
                    0,
                    x + 2 * half - LEAN * cell,
                    height,
                    x - 2 * half - LEAN * cell,
                    height
                )
            end
        end
        g.pop()
    end

    ---It rains bananas on who caught them all.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local banana = own.Painted("banana.png", "clamp")
        local wide, high = banana:getDimensions()
        local scale = BANANA / math.max(wide, high)
        party.Rain(g, view, part, function()
            g.setColor(1, 1, 1)
            g.draw(banana, 0, 0, 0, scale, scale, wide / 2, high / 2)
        end)
    end

    return art
end
