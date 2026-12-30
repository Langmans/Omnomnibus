-- The theme Red Alert 2: Yuri's Revenge. A mind reader among the soldiers of both sides. A
-- brain in a jar makes his thoughts theirs: who flees wears his purple. The pictures are painted for Omnomnibus, in
-- painted/yuri; with the game on the computer its own faces, voices, sounds and music take their place, as ra2.txt has them.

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
-- What is said when a power is taken.
local POWERS = {
    haste = "Speed upgrade!",
    freeze = "Chrono freeze!",
    blast = "Nuclear strike!",
    vanish = "Mirage!",
    ward = "Iron Curtain!",
}
-- What he says himself: a line at a time, each to its end.
local SAID =
    { level = true, mind = true, pleased = true, prime = true, damn = true, idle = true, chat = true, over = true }
-- The computers of the three sides, one of them by chance every level, and what each has news of. Only the game has them.
local COMPUTERS = { "allied", "soviet", "psychic" }
local NEWS = { cleared = true, extraLife = true, death = true, over = true }
for _, computer in ipairs(COMPUTERS) do
    for what in pairs(NEWS) do
        SAID[computer .. "-" .. what] = true
    end
end
-- Seconds without a line before there is one of those in between, and after he was caught before he speaks of it.
local QUIET, AFTER = 14, 1.6
-- And after the brain before one of those who run cries out: his own line comes first.
local FEAR_AFTER = 2.6
local PURPLE = { 0.72, 0.25, 1 }
-- What is shown of the picture on a button: the left, top and size, over the name on it.
local CAMEO = { 11, 1, 37 }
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
            what = "The game's faces, voices, sounds and music",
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
    made = { level = 3, mind = 3, pleased = 3, prime = 1, death = 2, over = 1, damn = 2, idle = 2, chat = 2 },
    Playable = require("src.oldsound"),
    unpack = "src/unpackold.lua",
}
require("src.style").Give(THEME, POWERS)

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
        powers = POWERS,
        light = { base = { 0.9, 1.9 }, snow = { 1, 1.2 } },
        tint = PURPLE,
        seconds = 3,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("prime") end
        end,
    })

    require("src.cameos")(love, art, own, open, PURPLE, CAMEO)

    require("src.speaker")(love, art, own, Addon, {
        said = SAID,
        idle = "idle",
        chat = "chat",
        quiet = QUIET,
        patient = true,
        caught = "damn",
        after = AFTER,
    })

    local computer = COMPUTERS[1]
    ---A level begins: whose computer has the news.
    function art.NextLevel()
        computer = COMPUTERS[math.random(#COMPUTERS)]
    end

    local Play = art.Play
    ---The computer first, and what Yuri says himself after it.
    ---@param sound number|string
    ---@param volume number?
    ---@param which number?
    ---@return table? source
    function art.Play(sound, volume, which)
        local name = own.Named(sound)
        local news = NEWS[name] and computer .. "-" .. name
        if news and own.sounds[news] then Play(news, volume) end
        return Play(sound, volume, which)
    end

    local OnEvent, Watch, fearAt = own.OnEvent, art.Watch, nil
    ---@param event string
    function own.OnEvent(event)
        OnEvent(event)
        if event == "shield" then fearAt = love.timer.getTime() + FEAR_AFTER end
        if event == "level" or event == "death" then fearAt = nil end
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        Watch(game)
        if not fearAt or love.timer.getTime() < fearAt then return end
        fearAt = nil
        if not Addon.db.profile.sounds or game.shield <= 0 then return end
        -- Not everybody has a word for it.
        local afraid = {}
        for _, face in ipairs(Addon.Voices.faces) do
            local who = own.Who(face)
            if who and own.sounds[who .. "-fear"] then afraid[#afraid + 1] = who .. "-fear" end
        end
        if afraid[1] then art.Play(afraid[math.random(#afraid)]) end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "Your mind is open." end
        if text == "" and own.Part() then return "Yuri is master!" end
        return own.Say(game, Addon.L, text)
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
