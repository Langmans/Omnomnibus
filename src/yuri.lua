-- The theme Red Alert 2: Yuri's Revenge. A mind reader among the soldiers of both sides. A
-- brain in a jar makes his thoughts theirs: who flees wears his purple. The pictures are painted for Omnomnibus, in
-- painted/yuri; with the game on the computer its voices, sounds and music are heard, as ra2.txt has them.

local FOES = { warrior = "bruiser", rogue = "spider", hunter = "dog", mage = "squid" }
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "mind",
    [414] = "pleased",
    [420] = "death",
    [1489] = "control",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
local PURPLE = { 0.72, 0.25, 1 }
-- The wave of who took all four: how many rings, and how far apart.
local RINGS, APART = 3, 0.13

local THEME = {
    name = "yuri",
    title = "Red Alert 2: Yuri's Revenge",
    credits = {
        {
            what = "Painted portraits and boards, and the lines without the game",
            by = "Langmans, for Omnomnibus",
            license = "MIT",
            link = "https://github.com/Langmans/Omnomnibus",
        },
        {
            what = "The voice of those lines",
            by = "Kokoro",
            license = "Apache 2.0",
            link = "https://github.com/hexgrad/kokoro",
        },
        {
            what = "The game's voices, sounds and music",
            by = "Westwood and Electronic Arts",
            license = "out of your own game, when you drag it here",
            link = "https://www.ea.com/games/command-and-conquer",
        },
    },
    heroes = {
        warrior = { "tesla" },
        rogue = { "commando" },
        hunter = { "conscript" },
        mage = { "soldier" },
    },
    foes = FOES,
    hunter = "tesla",
    letters = "RussoOne-Regular.ttf",
    -- A mind that shines through.
    ink = {
        said = { { 0.95, 0.8, 1 }, { 0.62, 0.25, 0.95 } },
        score = { { 1, 0.92, 0.45 }, { 0.92, 0.62, 0.1 } },
        edge = 1,
    },
    colors = { murloc = PURPLE, shield = PURPLE, fleeing = PURPLE },
    kits = SOUNDS,
    standIn = {
        control = "shield",
        cleared = "cleared",
        extraLife = "extraLife",
        coin = "potion",
        step = "step",
    },
    made = { level = 3, mind = 3, pleased = 3, prime = 1, death = 2, over = 1 },
    Playable = require("src.oldsound"),
    unpack = "src/unpackold.lua",
}

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    return what == "death" and who .. "-death" or who
end

---@param love table
---@param list string of ra2.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)

    require("src.painted")(love, art, own, {
        big = "brain",
        coin = "ore",
        boards = { blackfathom = "base", sunkentemple = "snow" },
        any = "base",
        light = { base = { 0.9, 1.9 }, snow = { 1, 1.2 } },
        tint = PURPLE,
        seconds = 3,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("prime") end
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
        if game:State() == "ready" and not game.paused then return "Your mind is open." end
        if text == "" and own.Part() then return "Yuri is master!" end
        return text
    end

    ---Purple rings that go out from where he is, over the whole board.
    ---@param game table
    ---@param cell number how large a cell is
    function art.PaintBoard(game, cell)
        local part = own.Part()
        if not part then return end
        local x, y = game:Where(game.player)
        g.push("all")
        g.setBlendMode("add")
        for ring = 0, RINGS - 1 do
            local out = part * (1 + RINGS * APART) - ring * APART
            if out > 0 and out < 1 then
                g.setLineWidth(cell * 0.6)
                g.setColor(PURPLE[1], PURPLE[2], PURPLE[3], 0.5 * (1 - out))
                g.circle("line", (x - 0.5) * cell, (y - 0.5) * cell, out * Addon.Maze.HEIGHT * cell, 96)
            end
        end
        g.pop()
    end

    return art
end
