-- The theme Dungeon Keeper 2: an imp in its own cellar, among heroes who came for the gold. The heart of the dungeon wakes
-- the reaper for a while. The pictures are painted for Omnomnibus, in painted/keeper; with the game on the computer its
-- adviser, creatures and music are heard, as dk2.txt has them. Without it other voices say lines of our own.

local party = require("src.party")

local HEROES = {
    warrior = { "knight", "guard" },
    rogue = { "thief", "dwarf" },
    hunter = { "archer" },
    mage = { "wizard", "monk" },
}
local FOES = { warrior = "bile", rogue = "goblin", hunter = "skeleton", mage = "warlock" }
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "reaper",
    [414] = "gloat",
    [420] = "death",
    [1489] = "heart",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
    [3339] = "haste",
    [3076] = "freeze",
    [3077] = "blast",
    [3324] = "vanish",
    [2562] = "ward",
    [39] = "broken",
}
-- What is said when a power is taken.
local POWERS = {
    haste = "Run, imp, run!",
    freeze = "Cold feet?",
    blast = "Fire in the hole!",
    vanish = "Nobody here but us rocks.",
    ward = "Iron skin!",
}
-- What the adviser says himself: one line at a time.
local SAID =
    { level = true, idle = true, chat = true, damn = true, cleared = true, extraLife = true, king = true, over = true }
-- He makes fun of who does nothing after this many seconds, and of who was caught after so many.
local QUIET, AFTER = 12, 1.6
local EMBER, GOLD = { 1, 0.16, 0.05 }, { 1, 0.75, 0.25 }
-- The disco: its lights, how fast they go, how many seconds it takes and for how many of those it rains gold.
local LIGHTS = { { 1, 0.1, 0.6 }, { 0.1, 0.7, 1 }, { 1, 0.75, 0.1 }, { 0.5, 0.2, 1 }, { 0.2, 1, 0.3 } }
local PACE, DISCO, RAINS = 3, 14, 5
-- How loud it is, and in how many seconds it dies away.
local DISCO_VOLUME, DIES = 0.5, 1.5
local COIN = 26
-- Where the heart glows in the maze, in cells from its top; and how many times a second it beats, asleep and awake.
local HEART_ROW, CALM, AWAKE = 9.5, 0.8, 1.9

local made = {
    level = 3,
    reaper = 3,
    gloat = 3,
    death = 2,
    damn = 3,
    cleared = 2,
    extraLife = 1,
    king = 1,
    idle = 2,
    chat = 3,
    over = 1,
    disco = 1,
    broken = 1,
}
for power in pairs(POWERS) do
    made[power] = 1
end
for _, cast in ipairs({ { FOES }, HEROES }) do
    for _, some in pairs(cast) do
        for _, who in pairs(some) do
            for _, what in ipairs({ "laugh", "chicken", "rude", "death" }) do
                made[who .. "-" .. what] = 1
            end
        end
    end
end

local THEME = {
    name = "keeper",
    title = "Dungeon Keeper 2",
    credits = {
        {
            what = "Painted portraits and boards, the disco and the lines without the game",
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
            what = "The game's voices, sounds and music",
            by = "Bullfrog, Electronic Arts",
            license = "out of your own game, when you drag it here",
            link = "https://store.steampowered.com/app/2616460",
        },
    },
    heroes = HEROES,
    foes = FOES,
    hunter = "knight",
    letters = "NewRocker-Regular.ttf",
    -- Bone, lit by the fire below.
    ink = {
        said = { { 1, 0.93, 0.72 }, { 0.9, 0.34, 0.06 } },
        score = { { 0.96, 0.9, 0.76 }, { 0.72, 0.52, 0.32 } },
        edge = 1,
    },
    colors = { murloc = EMBER, shield = EMBER, fleeing = GOLD },
    kits = SOUNDS,
    standIn = { heart = "shield", coin = "potion", step = "step" },
    made = made,
    powers = POWERS,
    Voice = function(who, what)
        return who .. "-" .. what
    end,
    Playable = function(data)
        return data, "sound.mp3"
    end,
}

---How bright a heart is that beats twice and rests.
---@param time number in beats
---@return number light from 0 to about 1
local function Beat(time)
    return math.exp(-(time % 1) * 9) + 0.6 * math.exp(-((time + 0.74) % 1) * 9)
end

---@param love table
---@param list string of dk2.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)
    local Now = love.timer.getTime

    require("src.painted")(love, art, own, {
        big = "heart",
        coin = "gold",
        boards = { blackfathom = "rock", sunkentemple = "fort" },
        any = "rock",
        powers = POWERS,
        light = { rock = { 1, 1.6 }, fort = { 2.6, 1.2 } },
        tint = GOLD,
        seconds = DISCO,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("king") end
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

    local isAwake = false
    local Icon = art.Icon
    ---@param name string
    ---@return table? image
    function art.Icon(name)
        if name == "murloc" and isAwake then return own.Painted("reaper.png", "clamp") end
        return Icon(name)
    end

    -- The theme's own music, and that of the disco with how loud the other was.
    local music, disco, loud
    local Music = art.Music
    ---@return table? source
    function art.Music()
        music = Music()
        -- A next track can begin while the disco is on.
        if disco and music then loud = nil end
        return music
    end

    ---The disco is over, or a screen came over the game.
    function art.Stop()
        if not disco then return end
        disco:stop()
        if loud then music:setVolume(loud) end
        disco, loud = nil, nil
    end

    ---@param game table
    local function Dance(game)
        local part = own.Part()
        local isOn = part ~= nil and Addon.db.profile.sounds and not game.paused
        if isOn and not disco then disco = art.Play("disco", DISCO_VOLUME) end
        if isOn and disco then disco:setVolume(DISCO_VOLUME * math.min(1, (1 - part) * DISCO / DIES)) end
        if isOn and disco and music and not loud then
            loud = music:getVolume()
            music:setVolume(0)
        end
        if not isOn then art.Stop() end
    end

    local Watch = art.Watch
    ---Every frame.
    ---@param game table
    function art.Watch(game)
        isAwake = game.shield > 0
        Dance(game)
        Watch(game)
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "The cellar is open." end
        if text == "" and own.Part() then return "Jackpot!" end
        return own.Say(game, Addon.L, text)
    end

    ---The heart that beats in the middle of the maze, and the lights of the disco.
    ---@param game table
    ---@param cell number how large a cell is
    function art.PaintBoard(game, cell)
        if not own.Board(Addon.db.profile.board) then return end
        local width, height = Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell
        local works = game.shield > 0
        local beat = Beat(Now() * (works and AWAKE or CALM))
        g.push("all")
        party.Inside(g, width, height)
        g.setBlendMode("add")
        party.Lamp(
            g,
            width / 2,
            HEART_ROW * cell,
            cell * (3 + 1.2 * beat),
            EMBER,
            0.035 + (works and 0.1 or 0.06) * beat
        )
        g.pop()
        if own.Part() then party.Lights(g, Now(), cell, width, height, LIGHTS, PACE) end
    end

    ---It rains gold on who caught them all.
    ---@param view table
    function art.PaintOver(view)
        local part = (own.Part() or 1) * DISCO / RAINS
        if part >= 1 then return end
        local coin = own.Painted("gold.png", "clamp")
        local size = coin:getWidth()
        party.Rain(g, view, part, function()
            g.setColor(1, 1, 1)
            g.draw(coin, 0, 0, 0, COIN / size, COIN / size, size / 2, size / 2)
        end)
    end

    return art
end
