-- The theme Warcraft III: every level another worker, of the orcs, the humans, the undead or the night elves, who is after
-- gold with the army of another race behind it. Bloodlust makes those run, red in the face. The pictures are painted for
-- Omnomnibus, in painted/warcraft3; with the game on the computer its portraits, ground, voices and music take their
-- place, as warcraft3.txt has them.

local Try = require("src.games").Try

local KINDS = { "warrior", "rogue", "hunter", "mage" }
-- In the order of KINDS.
local ARMIES = {
    human = { "footman", "knight", "rifleman", "sorceress" },
    orc = { "grunt", "raider", "headhunter", "shaman" },
    nightElf = { "druid", "huntress", "archer", "dryad" },
    undead = { "abomination", "ghoul", "cryptfiend", "necromancer" },
}
local RACES = { "human", "orc", "nightElf", "undead" }
-- One after another, the colour each wears, and what is said across the board as its level begins.
local WORKERS = {
    { name = "peon", race = "orc", color = { 1, 0.3, 0.2 }, says = "Me dig." },
    { name = "peasant", race = "human", color = { 0.35, 0.55, 1 }, says = "Gold, gold and more gold." },
    { name = "acolyte", race = "undead", color = { 0.7, 0.35, 1 }, says = "The dark has a price." },
    { name = "wisp", race = "nightElf", color = { 0.45, 1, 0.5 }, says = "Ting!" },
}
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "rage",
    [414] = "pleased",
    [420] = "death",
    [1489] = "control",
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
-- What a power is there, and what is said when it is taken.
local POWERS = {
    haste = "Scroll of Speed!",
    freeze = "Frost Nova!",
    blast = "Goblin Land Mine!",
    vanish = "Wind Walk!",
    ward = "Divine Shield!",
}
-- What the worker says: a line at a time, each to its end. The list has these per worker.
local SAID = { level = true, rage = true, pleased = true, damn = true, what = true, chat = true }
local PER_WORKER = { death = true, poke = true }
for sound in pairs(SAID) do
    PER_WORKER[sound] = true
end
-- Seconds without a line before there is one of those in between, and after it was caught before it speaks of it.
local QUIET, AFTER = 14, 1.6
-- It answers this many clicks before it has had enough, and forgets them after so many seconds.
local PATIENCE, FORGETS = 3, 12
local RED, TINT = { 1, 0.12, 0.08 }, 0.6
-- Of a portrait, which has a grey frame: the left, top and size of what is shown. And of the pictures that only the
-- graphics card can read.
local FACE, PACKED = { 6, 6, 52 }, { coin = { 0, 2, 104 }, sheep = { 16, 16, 224 } }
-- Which board each of the addon's is here; the ice is only in the game.
local BOARDS = { blackfathom = "keep", sunkentemple = "mine", stranglethorn = "ice" }
local LIGHT = { keep = { 0.95, 1.1 }, mine = { 1.15, 1.2 }, ice = { 1.5, 0.75 } }
-- After how many cells a tile of its ground repeats.
local TILE_CELLS = 3
-- The sheep: how long it takes, after which part of that it goes off, and how large it is.
local SECONDS, GOES_OFF, SHEEP = 4, 0.8, 110

local THEME = {
    name = "warcraft3",
    title = "Warcraft III",
    credits = {
        {
            what = "Painted portraits and boards, and the sounds without the game",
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
            what = "The game's portraits, ground, voices, sounds and music",
            by = "Blizzard Entertainment",
            license = "out of your own game, when you drag it here",
            link = "https://warcraft3.blizzard.com",
        },
    },
    heroes = {},
    foes = { warrior = "ogre", rogue = "lurker", hunter = "gnoll", mage = "kobold" },
    hunter = "footman",
    letters = "MedievalSharp.ttf",
    -- The gold of its menus.
    ink = {
        said = { { 1, 0.93, 0.5 }, { 0.95, 0.65, 0.1 } },
        score = { { 1, 0.98, 0.85 }, { 0.98, 0.78, 0.25 } },
        edge = 1,
    },
    kits = SOUNDS,
    standIn = {
        control = "shield",
        cleared = "cleared",
        extraLife = "extraLife",
        over = "over",
        coin = "potion",
        ["wisp-death"] = "death",
    },
    made = { ["wisp-chime"] = 3, sheep = 1, boom = 1, broken = 1 },
    powers = POWERS,
}
for power in pairs(POWERS) do
    THEME.made[power] = 1
end
for i, kind in ipairs(KINDS) do
    THEME.heroes[kind] = {}
    for _, race in ipairs(RACES) do
        table.insert(THEME.heroes[kind], ARMIES[race][i])
    end
end
for _, worker in ipairs({ "peon", "peasant", "acolyte" }) do
    for sound, count in pairs({ level = 2, rage = 2, pleased = 2, damn = 1, what = 2, chat = 1, poke = 4, death = 1 }) do
        THEME.made[worker .. "-" .. sound] = count
    end
end

-- The lines of the others, which wait for nobody but the worker's answer to a click.
local OTHERS = {}
for _, names in ipairs({ ARMIES.orc, ARMIES.human, ARMIES.undead, ARMIES.nightElf, THEME.foes }) do
    for _, name in pairs(names) do
        OTHERS[name], OTHERS[name .. "-rude"] = true, true
    end
end

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    return (what == "death" or what == "rude") and who .. "-" .. what or who
end

---Its sounds are what they are called, or something else by that name.
---@param data string
---@return string data
---@return string name
function THEME.Playable(data)
    local begins = data:sub(1, 4)
    return data, begins == "OggS" and "sound.ogg" or begins == "fLaC" and "sound.flac" or "sound.mp3"
end

---@param love table
---@param list string of warcraft3.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)
    local isTaken = art.Taken()

    -- Who works, by its number, and nobody yet before the first level.
    local number, worker = 0, nil

    ---@param next number
    local function Choose(next)
        number, worker = next, WORKERS[next]
        art.colors = { murloc = worker.color, shield = RED, fleeing = RED }
        local others = {}
        for _, race in ipairs(RACES) do
            if race ~= worker.race then others[#others + 1] = race end
        end
        local army = ARMIES[others[math.random(#others)]]
        for i, kind in ipairs(KINDS) do
            art.voices.CLASSES[kind] = { army[i] }
        end
    end
    -- The theme has its own, not that of all who can be in it.
    art.voices.CLASSES = {}
    Choose(1)
    number = 0

    ---A level begins: the next worker, and who hunts it.
    function art.NextLevel()
        Choose(number % #WORKERS + 1)
    end

    ---@param sound number|string
    ---@return number|string
    function own.Sound(sound)
        if not PER_WORKER[sound] then return sound end
        -- A wisp has no words.
        if not isTaken and worker.name == "wisp" and sound ~= "death" then return "wisp-chime" end
        return worker.name .. "-" .. sound
    end

    local hasGoneOff = false
    require("src.painted")(love, art, own, {
        big = "rage",
        coin = "coin",
        boards = { blackfathom = "keep", sunkentemple = "mine" },
        any = "keep",
        powers = POWERS,
        tint = RED,
        seconds = SECONDS,
        Surprise = function()
            hasGoneOff = false
            if Addon.db.profile.sounds then art.Play("sheep") end
        end,
    })

    require("src.speaker")(love, art, own, Addon, {
        said = SAID,
        idle = "what",
        chat = "chat",
        quiet = QUIET,
        patient = true,
        caught = "damn",
        after = AFTER,
        -- When it has had enough it cuts itself short.
        foe = "^poke$",
    })

    local Which = own.Which
    ---@param name string
    ---@return string? picture
    ---@return boolean flees
    function own.Which(name)
        if name == "murloc" then return worker.name, false end
        if name == "sheep" then return name, false end
        return Which(name)
    end

    ---A square out of a picture of the game that only the graphics card can read.
    ---@param whole table image
    ---@param left number
    ---@param top number
    ---@param size number
    ---@return table pixels
    local function Cut(whole, left, top, size)
        local canvas = g.newCanvas(size, size)
        g.push("all")
        g.reset()
        g.setCanvas(canvas)
        -- As it is, also where it lets something through.
        g.setBlendMode("replace")
        g.draw(whole, -left, -top)
        g.pop()
        return canvas:newImageData()
    end

    ---@param data string
    ---@return table image
    local function Packed(data)
        return g.newImage(love.image.newCompressedData(love.filesystem.newFileData(data, "picture.dds")))
    end

    require("src.portraits")(art, own, open, {
        tint = RED,
        share = TINT,
        Square = function(data, picture)
            if PACKED[picture] then return Cut(Packed(data), unpack(PACKED[picture])) end
            local left, top, size = unpack(FACE)
            local pixels = love.image.newImageData(size, size)
            local whole = love.image.newImageData(love.filesystem.newFileData(data, "picture.png"))
            pixels:paste(whole, 0, 0, left, top, size, size)
            return pixels
        end,
    })

    ---@param name string a board of the addon
    ---@return boolean
    function art.HasBoard(name)
        return name == "plain" or BOARDS[name] ~= nil and (BOARDS[name] ~= "ice" or isTaken)
    end

    local images, PaintedBoard = {}, art.Board
    ---@param name string a board of the addon
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image
    ---@return number? light
    ---@return number? cells after how many it repeats
    function art.Board(name, part)
        if name == "plain" then return end
        local board = BOARDS[name] or "keep"
        local key = board .. part
        if images[key] == nil then
            images[key] = Try(function(data)
                local whole = Packed(data)
                local width, height = whole:getDimensions()
                -- The left of a wide one is for the edges of a field; the right has four by four tiles that fit
                -- together. Of a square one the first tile is whole.
                local wide = width > height
                local size = wide and height or height / 4
                local image = g.newImage(Cut(whole, wide and width - height or 0, 0, size), { mipmaps = true })
                image:setWrap("repeat", "repeat")
                return { image = image, cells = wide and 4 * TILE_CELLS or TILE_CELLS }
            end, open(own.boards[board][part])) or false
        end
        local stone = images[key]
        if stone then return stone.image, LIGHT[board][part], stone.cells end
        return PaintedBoard(name, part)
    end

    -- How often it was clicked on, and when last.
    local clicks, clickedAt = 0, 0
    -- The line it answers with.
    local answer
    -- What anybody said last.
    local said

    local Play = art.Play
    ---@param sound number|string
    ---@param volume number?
    ---@param which number?
    ---@return table? source
    function art.Play(sound, volume, which)
        local name = own.Named(sound)
        if OTHERS[name] and answer and answer:isPlaying() then return end
        local source = Play(sound, volume, which)
        if OTHERS[name] or PER_WORKER[name] or tostring(name):find("-death$") then said = source or said end
        return source
    end

    ---A click, wherever it is: hitting somebody who runs is too much to ask. No answer while anybody talks.
    function art.Click()
        if not Addon.db.profile.sounds or own.Part() or said and said:isPlaying() then return end
        local now = love.timer.getTime()
        if now - clickedAt > FORGETS then clicks = 0 end
        clicks, clickedAt = clicks + 1, now
        if clicks <= PATIENCE then
            answer = art.Play("what")
            return
        end
        local poke = own.Sound("poke")
        local lines = isTaken and #own.sounds[poke] or THEME.made[poke]
        local line = clicks - PATIENCE
        if line <= lines then
            answer = art.Play("poke", nil, line)
        else
            clicks = 0
            art.Surprise()
        end
    end
    art.Surprise, art.Secret = art.Secret, art.Click

    local OnEvent, Watch = own.OnEvent, art.Watch
    ---@param event string
    function own.OnEvent(event)
        OnEvent(event)
        if event == "level" then clicks = 0 end
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        Watch(game)
        local part = own.Part()
        if hasGoneOff or not part or part < GOES_OFF then return end
        hasGoneOff = true
        if Addon.db.profile.sounds then art.Play("boom") end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return worker.says end
        if text == "" and own.Part() then return "Baaa!" end
        return own.Say(game, Addon.L, text)
    end

    ---A sheep that flies over, until it goes off.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local _, _, _, fullWidth, fullHeight = view:Frame()
        local way = math.min(part / GOES_OFF, 1)
        local x = -SHEEP / 2 + (fullWidth * 0.6 + SHEEP / 2) * way
        local y = fullHeight * (0.45 + 0.05 * math.sin(way * 5 * math.pi))
        if part < GOES_OFF then
            local sheep = art.Icon("sheep")
            local size = SHEEP / sheep:getWidth()
            g.setColor(1, 1, 1)
            g.draw(sheep, x - SHEEP / 2, y - SHEEP / 2, 0, size)
            return
        end
        local out = (part - GOES_OFF) / (1 - GOES_OFF)
        g.push("all")
        g.setBlendMode("add")
        for _, ring in ipairs({ { 1, 0.35, 0.05, 2.2 }, { 1, 0.75, 0.2, 1.5 }, { 1, 1, 0.8, 0.8 } }) do
            g.setColor(ring[1], ring[2], ring[3], 0.8 * (1 - out))
            g.circle("fill", x, y, SHEEP * ring[4] * math.sqrt(out))
        end
        g.pop()
    end

    return art
end
