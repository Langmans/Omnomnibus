-- The theme Tiberian Sun: a visceroid and a harvester by turns, after crystals, hunted by GDI, Nod or the mutants. The
-- computer of those two sides has something to say about it. Two small visceroids melt into a large one; the harvester
-- has its blue load. The pictures are painted for Omnomnibus, in painted/tibsun; with the game on the computer its own
-- faces, voices, sounds and music take their place, as tibsun.txt has them.

local KINDS = { "warrior", "rogue", "hunter", "mage" }
-- In the order of KINDS, and which side's computer speaks.
local ARMIES = {
    { side = "gdi", "disc", "jumpjet", "infantry", "medic" },
    { side = "nod", "cyborg", "reaper", "rocket", "commando" },
    { side = "gdi", "ghost", "hijacker", "sniper", "elder" },
}
local GREEN, BLUE, GREY = { 0.4, 1, 0.35 }, { 0.35, 0.65, 1 }, { 0.75, 0.75, 0.75 }
-- One after another: its colour, its big potion and what it looks like while that lasts, what hunts it when the player
-- wants creatures, and what is said across the board as its level begins.
local HEROES = {
    {
        name = "visceroid",
        color = GREY,
        big = "visceroid",
        grown = "blob",
        creatures = { "mammoth", "buggy", "gunship", "stealth" },
        says = "Blub.",
    },
    {
        name = "harvester",
        color = GREEN,
        big = "blue",
        grown = "harvester",
        creatures = { "blob", "fiend", "floater", "veinhole" },
        says = "Mind the paint.",
    },
}
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "power",
    [414] = "pleased",
    [420] = "death",
    [1489] = "control",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
-- What is said when a power is taken.
local POWERS = {
    haste = "Full thrust!",
    freeze = "EMP!",
    blast = "Ion cannon!",
    vanish = "Stealth generator!",
    ward = "Firestorm!",
}
-- The lines: one at a time, each to its end.
local SAID = {
    level = true,
    power = true,
    pleased = true,
    damn = true,
    idle = true,
    chat = true,
    cleared = true,
    extraLife = true,
    over = true,
    storm = true,
}
-- Which of those are of the hero itself; the others are of the computer.
local OF_HERO = {
    visceroid = { power = true, chat = true, death = true },
    harvester = { level = true, power = true, pleased = true, idle = true, chat = true, death = true },
}
-- Seconds without a line before there is one of those in between, and after it was caught before the computer speaks of it.
local QUIET, AFTER = 14, 1.6
-- The ion storm: how long, and at which parts of it there is lightning, which lasts for such a part.
local SECONDS, STRIKES, FLASH = 5, { 0.3, 0.42, 0.55, 0.61, 0.76, 0.88 }, 0.07
-- Of a bolt: how many bends, and how far those go to the side.
local BENDS, ASIDE = 9, 34
-- What is shown of the picture on a button: the left, top and size.
local CAMEO = { 8, 0, 48 }

local THEME = {
    name = "tibsun",
    title = "Tiberian Sun",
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
            by = "Westwood and Electronic Arts",
            license = "out of your own game, when you drag it here",
            link = "https://www.ea.com/games/command-and-conquer",
        },
    },
    heroes = {},
    foes = {},
    hunter = "infantry",
    letters = "Orbitron.ttf",
    -- Lit by the crystals.
    ink = {
        said = { { 0.9, 1, 0.8 }, { 0.3, 0.85, 0.25 } },
        score = { { 1, 0.95, 0.7 }, { 0.85, 0.65, 0.2 } },
        edge = 1,
    },
    kits = SOUNDS,
    standIn = { control = "shield", coin = "potion" },
    made = {
        ["visceroid-power"] = 3,
        ["visceroid-chat"] = 3,
        ["visceroid-death"] = 3,
        ["harvester-level"] = 2,
        ["harvester-power"] = 2,
        ["harvester-pleased"] = 2,
        ["harvester-idle"] = 2,
        ["harvester-chat"] = 2,
        ["harvester-death"] = 1,
        thunder = 3,
    },
    Playable = require("src.oldsound"),
    unpack = "src/unpackold.lua",
}
require("src.style").Give(THEME, POWERS)
for _, side in ipairs({ "gdi", "nod" }) do
    for sound, count in pairs({
        level = 2,
        pleased = 2,
        damn = 1,
        idle = 2,
        cleared = 1,
        extraLife = 1,
        over = 1,
        storm = 1,
    }) do
        THEME.made[side .. "-" .. sound] = count
    end
end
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

---@param love table
---@param list string of tibsun.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)

    -- Who is played, by its number, and nobody yet before the first level. Its big potion has worked, or not.
    local number, hero, side, isGrown = 0, nil, nil, false

    ---@param next number
    local function Choose(next)
        number, hero = next, HEROES[next]
        local army = ARMIES[math.random(#ARMIES)]
        side, isGrown = army.side, false
        art.colors = { murloc = hero.color, shield = BLUE, fleeing = BLUE }
        for i, kind in ipairs(KINDS) do
            art.voices.CLASSES[kind] = { army[i] }
            art.voices.CREATURES[kind] = own.Voice(hero.creatures[i])
        end
    end
    -- The theme has its own, not that of all who can be in it.
    art.voices.CLASSES = {}
    Choose(1)
    number = 0

    ---A level begins: the next hero, and who hunts it.
    function art.NextLevel()
        Choose(number % #HEROES + 1)
    end

    ---@param sound number|string
    ---@return number|string
    function own.Sound(sound)
        if sound ~= "death" and not SAID[sound] then return sound end
        return (OF_HERO[hero.name][sound] and hero.name or side) .. "-" .. sound
    end

    -- How many bolts there were.
    local struck = 0
    require("src.painted")(love, art, own, {
        big = "blue",
        coin = "crystal",
        boards = { blackfathom = "field", sunkentemple = "snow" },
        any = "field",
        powers = POWERS,
        light = { field = { 0.75, 1.1 }, snow = { 1.1, 0.8 } },
        tint = BLUE,
        seconds = SECONDS,
        Surprise = function()
            struck = 0
            if Addon.db.profile.sounds then art.Play("storm") end
        end,
    })
    local Which = own.Which
    ---@param name string
    ---@return string? picture
    ---@return boolean flees
    function own.Which(name)
        if name == "murloc" then return isGrown and hero.grown or hero.name, false end
        if name == "big" then return hero.big, false end
        return Which(name)
    end
    require("src.cameos")(love, art, own, open, BLUE, CAMEO)

    require("src.speaker")(love, art, own, Addon, {
        said = SAID,
        idle = "idle",
        chat = "chat",
        quiet = QUIET,
        patient = true,
        caught = "damn",
        after = AFTER,
    })

    local Watch = art.Watch
    ---Every frame.
    ---@param game table
    function art.Watch(game)
        Watch(game)
        isGrown = game.shield > 0
        local part, strike = own.Part(), STRIKES[struck + 1]
        if not part or not strike or part < strike then return end
        struck = struck + 1
        if Addon.db.profile.sounds then art.Play("thunder") end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return hero.says end
        if text == "" and own.Part() then return "Ion storm!" end
        return own.Say(game, Addon.L, text)
    end

    ---A bolt from the top of the window, the same as long as it is there.
    ---@param strike number which one
    ---@param width number
    ---@param height number
    ---@return number[] points
    local function Bolt(strike, width, height)
        local x, y, points = width * (0.5 + 0.42 * math.sin(strike * 2.4)), 0, {}
        for bend = 1, BENDS do
            points[#points + 1], points[#points + 2] = x, y
            x = x + ASIDE * math.sin(strike * 7 + bend * bend * 1.7)
            y = y + height * 0.85 / BENDS
        end
        return points
    end

    ---The storm: a green dark over everything, and lightning.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local _, _, _, width, height = view:Frame()
        g.push("all")
        g.setColor(0.02, 0.1, 0.05, 0.45 * math.min(1, 8 * part, 8 * (1 - part)))
        g.rectangle("fill", 0, 0, width, height)
        g.setBlendMode("add")
        for strike, from in ipairs(STRIKES) do
            local left = 1 - (part - from) / FLASH
            if left > 0 and left <= 1 then
                g.setColor(0.5, 0.8, 1, 0.3 * left)
                g.rectangle("fill", 0, 0, width, height)
                local points = Bolt(strike, width, height)
                for _, line in ipairs({ { 9, 0.25 }, { 2.5, 1 } }) do
                    g.setLineWidth(line[1])
                    g.setColor(0.75, 0.9, 1, line[2] * left)
                    g.line(points)
                end
            end
        end
        g.pop()
    end

    return art
end
