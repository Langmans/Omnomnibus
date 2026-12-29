-- The theme Duke Nukem 3D: a tough guy with sunglasses among aliens, who has something to say about everything. An atom
-- gives him power. The pictures are painted for Omnomnibus, in painted/duke; with the game on the computer Duke himself is
-- there with its aliens, and his own lines, its sounds and its music are heard, as duke3d.txt has them. Without it
-- another voice says lines of our own.

local Read = require("src.bytes").Read
local Try = require("src.games").Try
local party = require("src.party")

local FOES = { warrior = "ogre", rogue = "drone", hunter = "slime", mage = "queen" }
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "get",
    [414] = "gloat",
    [420] = "death",
    [1489] = "atom",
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
-- What is said when he takes a power.
local POWERS = {
    haste = "Steroids!",
    freeze = "Freezethrower!",
    blast = "Pipe bomb!",
    vanish = "Holoduke!",
    ward = "Much better!",
}
-- What he says himself: one line at a time.
local SAID = {
    level = true,
    get = true,
    groovy = true,
    relief = true,
    gloat = true,
    king = true,
    won = true,
    idle = true,
    chat = true,
    damn = true,
    over = true,
}
-- He never holds his tongue this many seconds; he swears so long after he was caught.
-- That is just after the alien has its say.
local QUIET, SWEAR_AFTER = 9, 1.1
-- So long after he found a toilet he flushes it and feels better, as in the game: 26 of its ticks.
local RELIEF_AFTER = 1
-- The war far away, under his line.
local WAR_VOLUME = 0.6
-- The slime in the nest of the aliens glows, and that glow moves slowly.
local GLOWS, GLOW_PACE = { { 0.3, 0.9, 0.15 }, { 0.6, 0.8, 0.1 }, { 0.15, 0.7, 0.3 }, { 0.9, 0.4, 0.1 } }, 0.35
-- The bombs for who catches all four: how many, how many seconds one burns, how large it gets, in parts of the window's
-- width, and in how many pictures the game has it, of which the widest is so many dots.
local SECONDS = 4
local BOMBS, BURNS, BLAST, FRAMES, WIDEST = 9, 0.75, 0.2, 10, 121
local BETWEEN = (SECONDS - BURNS) / BOMBS
-- A portrait of the game's: the middle of the face and how much around it, in pixels of the figure, and the colour
-- behind it. It is cut round, this wide.
local ROUND = 128
-- The light of the atom, on who flees, and how much of it.
local CYAN, TINT = { 0.2, 0.9, 1 }, 0.6
local FACES = {
    hero = { x = 11, y = 14, size = 36, behind = { 0.75, 0.33, 0.05 } },
    pig = { x = 32, y = 24, size = 54, behind = { 0.5, 0.08, 0.06 } },
    lizard = { x = 28, y = 20, size = 46, behind = { 0.5, 0.36, 0.08 } },
    brute = { x = 38, y = 24, size = 54, behind = { 0.08, 0.36, 0.14 } },
    brain = { x = 31, y = 38, size = 80, behind = { 0.1, 0.2, 0.5 } },
    ogre = { x = 58, y = 38, size = 78, behind = { 0.5, 0.08, 0.06 } },
    drone = { x = 26, y = 20, size = 60, behind = { 0.5, 0.36, 0.08 } },
    slime = { x = 34, y = 20, size = 62, behind = { 0.08, 0.3, 0.14 } },
    queen = { x = 56, y = 38, size = 84, behind = { 0.1, 0.2, 0.5 } },
    atom = { x = 13, y = 12, size = 32, behind = { 0.5, 0.65, 0.7 } },
    haste = { x = 10, y = 16, size = 40, behind = { 0.5, 0.42, 0.1 } },
    freeze = { x = 35, y = 13, size = 76, behind = { 0.12, 0.4, 0.55 } },
    blast = { x = 43, y = 19, size = 92, behind = { 0.55, 0.2, 0.05 } },
    vanish = { x = 20, y = 30, size = 68, behind = { 0.33, 0.16, 0.5 } },
    ward = { x = 16, y = 28, size = 60, behind = { 0.2, 0.42, 0.5 } },
}
local STONE_LIGHT, STONE_CELLS = { 1.3, 1.7 }, 2.5

local THEME = {
    name = "duke",
    title = "Duke Nukem 3D",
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
            what = "The game's figures, stone, lines, sounds and music",
            by = "3D Realms",
            license = "out of your own game, when you drag it here",
            link = "https://infosuite.duke4.net",
        },
    },
    heroes = { warrior = { "pig" }, rogue = { "lizard" }, hunter = { "brute" }, mage = { "brain" } },
    foes = FOES,
    hunter = "pig",
    letters = "BlackOpsOne-Regular.ttf",
    -- Fire.
    ink = {
        said = { { 1, 0.88, 0.2 }, { 0.93, 0.16, 0.04 } },
        score = { { 1, 0.8, 0.3 }, { 0.95, 0.35, 0.08 } },
        edge = 1.2,
    },
    colors = { murloc = { 1, 0.5, 0.1 }, shield = CYAN, fleeing = CYAN },
    kits = SOUNDS,
    standIn = {
        atom = "shield",
        death = "death",
        cleared = "cleared",
        extraLife = "extraLife",
        coin = "potion",
        step = "step",
    },
    made = { level = 4, boom = 2, get = 3, gloat = 5, king = 2, idle = 4, damn = 3, over = 1 },
    Playable = require("src.oldsound"),
}

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    return (what == "death" or what == "rude") and who .. "-" .. what or who
end

---@param love table
---@param list string of duke3d.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)
    local Now = love.timer.getTime

    require("src.painted")(love, art, own, {
        big = "atom",
        coin = "gum",
        boards = { blackfathom = "street", sunkentemple = "hive" },
        any = "street",
        light = { street = { 0.9, 1.1 }, hive = { 1.1, 1.3 } },
        tint = CYAN,
        seconds = SECONDS,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("king") end
        end,
    })

    -- Nobody here cries for him: they have a line more often instead.
    for _, cast in ipairs({ art.voices.RACES, art.voices.CREATURES }) do
        for _, voice in pairs(cast) do
            voice = voice[1] or voice
            voice.cry = voice.rude
        end
    end

    local images = {}
    ---@param key string of what is made
    ---@param name string of the list
    ---@param Make fun(pixels: table, width: number, height: number): table
    ---@return table? image nil without the game
    local function OfGame(key, name, Make)
        if images[key] == nil then
            images[key] = Try(function(data)
                local width, height = Read(data, 1, 2), Read(data, 3, 2)
                return Make(love.image.newImageData(width, height, "rgba8", data:sub(5)), width, height)
            end, open(name)) or false
        end
        return images[key] or nil
    end

    local Icon, Board = art.Icon, art.Board
    ---@param name string
    ---@return table? image
    function art.Icon(name)
        local who, flees = own.Which(name)
        if POWERS[name] then who = name end
        local face = own.pictures[who] and FACES[who]
        return face
                and OfGame(name, own.pictures[who], function(pixels, width, height)
                    local round = love.image.newImageData(ROUND, ROUND)
                    round:mapPixel(function(x, y)
                        local r, green, b, a = 0, 0, 0, 0
                        local fromX = math.floor(face.x + ((x + 0.5) / ROUND - 0.5) * face.size)
                        local fromY = math.floor(face.y + ((y + 0.5) / ROUND - 0.5) * face.size)
                        if fromX >= 0 and fromX < width and fromY >= 0 and fromY < height then
                            r, green, b, a = pixels:getPixel(fromX, fromY)
                        end
                        if a == 0 then
                            r, green, b = unpack(face.behind)
                        end
                        if flees then
                            r, green, b = own.Over(r, green, b, CYAN, TINT)
                        end
                        local away = math.sqrt((x + 0.5 - ROUND / 2) ^ 2 + (y + 0.5 - ROUND / 2) ^ 2)
                        return r, green, b, math.max(0, math.min(1, ROUND / 2 - away))
                    end)
                    return g.newImage(round, { mipmaps = true })
                end)
            or Icon(name)
    end

    ---@param name string a board of the addon
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image
    ---@return number? light
    ---@return number? cells after how many it repeats
    function art.Board(name, part)
        local files = own.boards[own.Board(name)]
        local image = files
            and OfGame(files[part], files[part], function(pixels)
                local stone = g.newImage(pixels)
                stone:setFilter("nearest", "nearest")
                stone:setWrap("repeat", "repeat")
                return stone
            end)
        if image then return image, STONE_LIGHT[part], STONE_CELLS end
        return Board(name, part)
    end

    -- A joke about whom he caught waits for no one, but not over the best one.
    require("src.speaker")(love, art, own, Addon, {
        said = SAID,
        joke = "gloat",
        idle = "idle",
        chat = "chat",
        quiet = QUIET,
        caught = "damn",
        after = SWEAR_AFTER,
        foe = "%-rude$",
    })

    -- Every level begins with the war far away, nearer the harder it is.
    local OnEvent, Watch, begins = own.OnEvent, art.Watch, false
    -- How many of the bombs have gone off.
    local gone = 0
    -- When he feels better.
    local reliefAt
    ---@param event string
    ---@param which number? the number of the power he took
    function own.OnEvent(event, which)
        if event == "level" then begins = true end
        if event == "cleared" and Addon.db.profile.sounds then art.Play("won") end
        if event == "take" then
            local isToilet = Addon.Powers.ORDER[which] == "ward" and own.pictures.ward and open(own.pictures.ward)
            reliefAt = isToilet and Now() + RELIEF_AFTER or nil
            if not isToilet and Addon.db.profile.sounds and not art.Play("groovy") then art.Play("get") end
        end
        if event == "level" or event == "death" then reliefAt = nil end
        OnEvent(event)
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        if begins and Addon.db.profile.sounds then art.Play("war-" .. game.difficulty, WAR_VOLUME) end
        begins = false
        if reliefAt and Now() >= reliefAt then
            reliefAt = nil
            if Addon.db.profile.sounds then
                art.Play("flush")
                art.Play("relief")
            end
        end
        local part = own.Part()
        local now = part and math.min(BOMBS, math.floor(part * SECONDS / BETWEEN) + 1) or 0
        if now > gone and Addon.db.profile.sounds then art.Play("boom") end
        gone = now
        Watch(game)
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "Come get some!" end
        if text == "" and own.Part() then return "What a mess!" end
        if game.took and text == Addon.L[game.took] then return POWERS[game.took] end
        return text
    end

    ---The nest glows.
    ---@param _ table
    ---@param cell number how large a cell is
    function art.PaintBoard(_, cell)
        if own.Board(Addon.db.profile.board) ~= "hive" then return end
        party.Lights(g, Now(), cell, Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell, GLOWS, GLOW_PACE)
    end

    ---The bombs, each in its own place, of the game or painted.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local _, _, _, fullWidth, fullHeight = view:Frame()
        local time = part * SECONDS
        g.push("all")
        for i = 1, BOMBS do
            local burnt = (time - (i - 1) * BETWEEN) / BURNS
            if burnt >= 0 and burnt < 1 then
                local x, y = (0.12 + 0.76 * (i * 0.618 % 1)) * fullWidth, (0.12 + 0.72 * (i * 0.7549 % 1)) * fullHeight
                local file = own.pictures["blast" .. math.floor(burnt * FRAMES) + 1]
                local image = file
                    and OfGame(file, file, function(pixels)
                        local fire = g.newImage(pixels)
                        fire:setFilter("nearest", "nearest")
                        return fire
                    end)
                -- The pictures of the game differ in size, as the fire does.
                local size, across = BLAST * fullWidth, WIDEST
                if image then
                    g.setBlendMode("alpha")
                    g.setColor(1, 1, 1)
                else
                    image = own.Painted("blast.png", "clamp")
                    across = image:getWidth()
                    size = size * (0.35 + 0.65 * math.sqrt(burnt))
                    g.setBlendMode("add")
                    g.setColor(1, 1, 1, 1 - burnt * burnt)
                end
                local wide, high = image:getDimensions()
                local scale = size / across
                g.draw(image, x, y, 0, scale, scale, wide / 2, high / 2)
            end
        end
        g.pop()
    end

    return art
end
