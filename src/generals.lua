-- The theme Generals: a worker without shoes who carries supplies, while the armies of all three sides want him off the
-- field. A pair of new shoes makes him outrun them all. The pictures are painted for Omnomnibus, in painted/generals; with
-- the game on the computer its own faces, voices, sounds and music take their place, as generals.txt has them.

local KINDS = { "warrior", "rogue", "hunter", "mage" }
-- In the order of KINDS.
local ARMIES = {
    { "ranger", "burton", "pathfinder", "defender" },
    { "redguard", "lotus", "tankhunter", "hacker" },
    { "rebel", "hijacker", "kell", "rocketeer" },
}
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "shoes",
    [414] = "pleased",
    [420] = "death",
    [1489] = "control",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
-- What is said when a power is taken.
local POWERS = {
    haste = "Who left this bike here?",
    freeze = "Flashbang!",
    blast = "TNT!",
    vanish = "Camouflage!",
    ward = "Dug in!",
}
-- What he says himself: a line at a time, each to its end.
local SAID = {
    level = true,
    shoes = true,
    pleased = true,
    damn = true,
    idle = true,
    chat = true,
    thanks = true,
    over = true,
}
-- Seconds without a line before there is one of those in between, and after he was caught before he speaks of it.
local QUIET, AFTER = 12, 1.6
local RED, TINT = { 1, 0.3, 0.2 }, 0.6
-- The left and top of what is shown of a portrait, from its corner, and its size.
local FACE = { 13, 1, 94 }
-- Shoes for everybody: how long they come down, how many, how large, and how far they swing.
local SECONDS, PAIRS, SHOES, SWING = 6, 9, 44, 14

local THEME = {
    name = "generals",
    title = "Generals: Zero Hour",
    credits = {
        {
            what = "Painted portraits and boards, and the lines and sounds without the game",
            by = "Langmans, for Omnomnibus",
            license = "MIT",
            link = "https://github.com/Langmans/Omnomnibus",
        },
        {
            what = "The voices of those lines",
            by = "Kokoro",
            license = "Apache 2.0",
            link = "https://github.com/hexgrad/kokoro",
        },
        {
            what = "The game's faces, voices, sounds and music",
            by = "Electronic Arts",
            license = "out of your own game, when you drag it here",
            link = "https://www.ea.com/games/command-and-conquer",
        },
    },
    heroes = {},
    foes = { warrior = "overlord", rogue = "humvee", hunter = "comanche", mage = "tractor" },
    hunter = "ranger",
    letters = "BlackOpsOne-Regular.ttf",
    -- Sand in the evening sun.
    ink = {
        said = { { 1, 0.95, 0.75 }, { 0.9, 0.65, 0.3 } },
        score = { { 1, 1, 0.9 }, { 0.85, 0.75, 0.45 } },
        edge = 1,
    },
    colors = { murloc = { 0.95, 0.8, 0.45 }, shield = RED, fleeing = RED },
    kits = SOUNDS,
    standIn = { control = "shield", cleared = "cleared", extraLife = "extraLife", coin = "potion", drop = "shield" },
    made = { level = 3, shoes = 3, pleased = 2, damn = 2, idle = 3, chat = 3, thanks = 1, death = 2, over = 1 },
}
require("src.style").Give(THEME, POWERS)
for i, kind in ipairs(KINDS) do
    THEME.heroes[kind] = {}
    for _, army in ipairs(ARMIES) do
        table.insert(THEME.heroes[kind], army[i])
    end
end

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    return what == "death" and who .. "-death" or who
end

---@param data string
---@return string data
---@return string name
function THEME.Playable(data)
    return data, data:sub(1, 4) == "RIFF" and "sound.wav" or "sound.mp3"
end

---@param love table
---@param list string of generals.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)

    -- The theme has its own, not that of all who can be in it.
    art.voices.CLASSES = {}
    ---A level begins, with another army.
    function art.NextLevel()
        local army = ARMIES[math.random(#ARMIES)]
        for i, kind in ipairs(KINDS) do
            art.voices.CLASSES[kind] = { army[i] }
        end
    end
    art.NextLevel()

    require("src.painted")(love, art, own, {
        big = "shoes",
        coin = "supplies",
        boards = { blackfathom = "desert", sunkentemple = "city" },
        any = "desert",
        powers = POWERS,
        light = { desert = { 0.95, 0.75 }, city = { 0.8, 0.75 } },
        tint = RED,
        seconds = SECONDS,
        Surprise = function()
            if not Addon.db.profile.sounds then return end
            art.Play("drop")
            art.Play("thanks")
        end,
    })

    require("src.portraits")(art, own, open, {
        tint = RED,
        share = TINT,
        Square = function(data, picture)
            local place = own.places[picture]
            local left, top, size = unpack(FACE)
            local pixels = love.image.newImageData(size, size)
            local whole = love.image.newImageData(love.filesystem.newFileData(data, "picture.tga"))
            pixels:paste(whole, 0, 0, place[1] + left, place[2] + top, size, size)
            return pixels
        end,
    })

    require("src.speaker")(love, art, own, Addon, {
        said = SAID,
        idle = "idle",
        chat = "chat",
        quiet = QUIET,
        patient = true,
        caught = "damn",
        after = AFTER,
    })

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "New day. Old shoes." end
        if text == "" and own.Part() then return "Shoes for everybody!" end
        return own.Say(game, Addon.L, text)
    end

    ---Shoes that come down, each pair on a parachute.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local _, _, _, width, height = view:Frame()
        local shoes = art.Icon("big")
        local size = SHOES / shoes:getWidth()
        g.push("all")
        for i = 1, PAIRS do
            -- Not all at once, and next to each other in no order.
            local late = (i * 5 % PAIRS) / PAIRS * 0.35
            local down = (part - late) / (1 - 0.35)
            if down > 0 and down < 1 then
                local x = width * (i - 0.5) / PAIRS + SWING * math.sin(part * 12 + i)
                local y = -SHOES + (height + 3 * SHOES) * down
                local top = y - 1.5 * SHOES
                g.setLineWidth(1)
                g.setColor(0.9, 0.9, 0.85, 0.8)
                for _, side in ipairs({ -0.8, -0.27, 0.27, 0.8 }) do
                    g.line(x + side * SHOES, top, x, y - 0.4 * SHOES)
                end
                g.setColor(0.5, 0.56, 0.35)
                g.arc("fill", x, top, 0.85 * SHOES, math.pi, 2 * math.pi)
                g.setColor(0.62, 0.68, 0.45)
                g.arc("fill", x, top, 0.3 * SHOES, math.pi, 2 * math.pi)
                g.setColor(1, 1, 1)
                g.draw(shoes, x - SHOES / 2, y - SHOES / 2, 0, size)
            end
        end
        g.pop()
    end

    return art
end
