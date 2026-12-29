-- The theme Age of Empires II: a monk among the soldiers of four players. A relic lets him sing, and whoever hears it
-- wants to be his. The portraits and the village are painted for Murgulp, in painted/aoe2; with the game on the
-- computer its own portraits, stone, sounds and music take their place, as aoe2.txt has them.

local games = require("src.games")

local Try = games.Try
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "wololo",
    [420] = "death",
    [1489] = "relic",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
local SOLDIERS = {
    warrior = { "knight", "paladin" },
    rogue = { "scout", "cavalier" },
    hunter = { "archer", "crossbowman" },
    mage = { "militia", "swordsman", "champion" },
}
local RIDERS = { knight = true, paladin = true, scout = true, cavalier = true }
-- Who hunts when the player wants creatures instead.
local BEASTS = { warrior = "boar", rogue = "wolf", hunter = "lion", mage = "bear" }
local STAND_IN = {
    level = "level",
    death = "death",
    relic = "shield",
    converted = "slay",
    cleared = "cleared",
    extraLife = "extraLife",
    over = "over",
    coin = "potion",
}
-- The colours of the players, and of who is his.
local COLORS = {
    murloc = { 0.78, 0.3, 1 },
    fleeing = { 0.78, 0.3, 1 },
    shield = { 0.78, 0.3, 1 },
    warrior = { 0.95, 0.16, 0.12 },
    rogue = { 1, 0.85, 0.1 },
    hunter = { 0.15, 0.75, 0.2 },
    mage = { 0.2, 0.42, 1 },
}
-- Of the soldiers who are only in the game, who is painted in their place; and whose colours each wears.
local PAINTED = {}
local OWNER = { monk = "murloc", car = "mage" }
for kind, beast in pairs(BEASTS) do
    OWNER[beast] = kind
end
for kind, soldiers in pairs(SOLDIERS) do
    for _, name in ipairs(soldiers) do
        PAINTED[name], OWNER[name] = soldiers[1], kind
    end
end
-- Which board each of the addon's is here. The village is there for any other.
local BOARDS = { blackfathom = "village", sunkentemple = "desert", stranglethorn = "winter" }
local LIGHT = { village = { 1, 2 }, desert = { 1, 1.7 }, winter = { 0.9, 1.6 } }
-- A portrait is a .dds of plain colours. What it lets through (its alpha) is not the background, but where the
-- player's colour goes.
local DDS_HEADER = 128
-- Of a portrait, the part with the face: its left, top and size, of 256.
local PARTS = {
    monk = { 96, 2, 100 },
    knight = { 112, 8, 110 },
    paladin = { 72, 4, 120 },
    scout = { 92, 8, 110 },
    cavalier = { 92, 24, 120 },
    archer = { 96, 8, 104 },
    crossbowman = { 110, 22, 110 },
    militia = { 70, 0, 110 },
    swordsman = { 110, 0, 110 },
    champion = { 62, 10, 110 },
    wolf = { 0, 50, 130 },
    boar = { 20, 70, 150 },
    bear = { 0, 10, 150 },
    lion = { 14, 48, 140 },
    car = { 0, 0, 256 },
}
-- It gets this much lighter, and its black background the player's colour, this strong.
local LIGHTER, BEHIND = 1.25, 0.4
-- The stone of the game shows more of its detail over this many cells.
local STONE_CELLS = 10
-- How much of the colour a painted portrait gets of who it goes over to.
local TINT = 0.45
local AGES = { "Dark Age", "Feudal Age", "Castle Age", "Imperial Age" }
-- Who catches this many with one relic sees a car, for so many seconds.
local ALL, DRIVE, CAR_SIZE = 4, 3.5, 110
-- After this part of its way its engine runs.
local STARTED = 0.3

local THEME = {
    name = "aoe2",
    title = "Age of Empires II",
    credits = {
        {
            what = "Painted portraits and village, and the horn",
            by = "Langmans, for Murgulp",
            license = "MIT",
            link = "https://github.com/Langmans/Murgulp-Desktop",
        },
        {
            what = "The game's portraits, stone, sounds and music",
            by = "Microsoft",
            license = "out of your own game, when you drag it here",
            link = "https://www.ageofempires.com/games/aoeiide/",
        },
    },
    heroes = SOLDIERS,
    foes = BEASTS,
    hunter = "knight",
    colors = COLORS,
    kits = SOUNDS,
    standIn = STAND_IN,
    made = { car = 1 },
    Playable = require("src.playable"),
    unpack = "src/unpack.lua",
}

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    if what == "death" then return "converted" end
    if BEASTS[OWNER[who]] == who then return who end
    -- A rider laughs with his horse.
    if what == "laugh" and RIDERS[who] then return "horse" end
    return what == "chicken" and "taunt" or what
end

---@param love table
---@param list string of aoe2.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local art, own = require("src.gameart")(love, list, open, pack, THEME)
    local images = {}

    ---A picture cut round, each pixel changed.
    ---@param pixels table
    ---@param Change fun(r: number, g: number, b: number, a: number): number, number, number
    ---@return table image
    local function Round(pixels, Change)
        local middle = pixels:getWidth() / 2
        pixels:mapPixel(function(x, y, r, green, b, a)
            local away = math.sqrt((x + 0.5 - middle) ^ 2 + (y + 0.5 - middle) ^ 2)
            r, green, b = Change(r, green, b, a)
            return r, green, b, math.max(0, math.min(1, middle - away))
        end)
        return g.newImage(pixels, { mipmaps = true })
    end

    ---Somebody of the game in the colour of a player.
    ---@param who string
    ---@param color number[]
    ---@return table? image
    local function Portrait(who, color)
        return Try(function(data)
            local whole =
                love.image.newImageData(256, 256, "rgba8", data:sub(DDS_HEADER + 1, DDS_HEADER + 256 * 256 * 4))
            local left, top, size = unpack(PARTS[who])
            local part = love.image.newImageData(size, size)
            part:paste(whole, 0, 0, left, top, size, size)
            return Round(part, function(r, green, b, a)
                local behind = math.max(0, 1 - 10 * math.max(r, green, b)) * BEHIND
                local function Mix(value, colour)
                    return math.min(1, LIGHTER * value * (a + (1 - a) * colour) + behind * colour)
                end
                return Mix(r, color[1]), Mix(green, color[2]), Mix(b, color[3])
            end)
        end, open(own.pictures[who]))
    end

    ---The painted one, which has his own colour; another's goes over it.
    ---@param who string
    ---@param color number[]?
    ---@return table image
    local function Painting(who, color)
        local file = (PAINTED[who] or who) .. ".png"
        if not color then return own.Painted(file, "clamp") end
        return Round(love.image.newImageData("painted/aoe2/" .. file), function(r, green, b)
            local light = (r + green + b) / 3 * 1.5
            return r + (light * color[1] - r) * TINT,
                green + (light * color[2] - green) * TINT,
                b + (light * color[3] - b) * TINT
        end)
    end

    ---@param who string
    ---@param isConverted boolean whether he wears the monk's colour
    ---@return table image
    local function Someone(who, isConverted)
        local key = isConverted and who .. "-converted" or who
        images[key] = images[key]
            or Portrait(who, COLORS[isConverted and "murloc" or OWNER[who]])
            or Painting(who, isConverted and COLORS.murloc or nil)
        return images[key]
    end

    ---A small picture of the game, or the painted one.
    ---@param name string
    local function Thing(name)
        images[name] = images[name]
            or Try(function(data)
                local file = love.filesystem.newFileData(data, name .. ".png")
                return g.newImage(love.image.newImageData(file), { mipmaps = true })
            end, open(own.pictures[name]))
            or own.Painted(name .. ".png", "clamp")
        return images[name]
    end

    ---@param name string
    ---@return table? image
    function art.Icon(name)
        if name == "murloc" then return Someone("monk", false) end
        if name == "coin" then return Thing("gold") end
        if name == "big" then return Thing("relic") end
        local face = name:match("^converted%-(.+)$")
        local who = own.Who(face or name)
        return who and Someone(who, face ~= nil) or nil
    end
    -- Who flees keeps his face, in the monk's colour.
    art.converts = true

    ---@param name string
    ---@return string? board nil for the plain one
    local function Board(name)
        return name ~= "plain" and (BOARDS[name] or "village") or nil
    end

    ---@param name string a board of the addon
    ---@return boolean
    function art.HasBoard(name)
        return name == "plain" or BOARDS[name] ~= nil and (BOARDS[name] == "village" or art.Taken())
    end

    ---@param name string a board of the addon
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image
    ---@return number? light
    ---@return number? cells after how many it repeats
    function art.Board(name, part)
        local board = Board(name)
        if not board then return end
        local file = own.boards[board][part]
        if images[file] == nil then
            images[file] = Try(function(data)
                return g.newImage(love.image.newCompressedData(love.filesystem.newFileData(data, "stone.dds")))
            end, open(file)) or false
            if images[file] then images[file]:setWrap("repeat", "repeat") end
        end
        if images[file] then return images[file], LIGHT[board][part], STONE_CELLS end
        return own.Painted(part == 1 and "village-wall.jpg" or "village-floor.jpg", "repeat"), part == 2 and 2 or 1
    end

    local caught, driveFrom, isStarted = 0, nil, false

    ---@param event string
    function art.OnEvent(event)
        if event == "shield" then caught = 0 end
        if event == "level" or event == "death" then driveFrom = nil end
        if event == "over" and Addon.db.profile.sounds then art.Play("over") end
        if event ~= "slay" then return end
        caught = caught + 1
        if caught < ALL then return end
        driveFrom, isStarted = love.timer.getTime(), false
        if not Addon.db.profile.sounds then return end
        art.Play("car")
        art.Play("engine")
    end

    ---How far the car is on its way.
    ---@return number? part from 0 to 1, nil when there is none
    local function Drive()
        local part = driveFrom and (love.timer.getTime() - driveFrom) / DRIVE
        return part and part < 1 and part or nil
    end

    ---Every frame: the engine has started, and off it goes.
    function art.Watch()
        if isStarted or (Drive() or 0) < STARTED then return end
        isStarted = true
        if Addon.db.profile.sounds then art.Play("drive") end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return AGES[math.min(game.level, #AGES)] end
        if text == "" and Drive() then return "How do you turn this on?" end
        return text
    end

    ---@param view table
    function art.PaintOver(view)
        local part = Drive()
        if not part then return end
        local _, _, _, fullWidth, fullHeight = view:Frame()
        local car = Someone("car", false)
        g.setColor(1, 1, 1)
        local x = -CAR_SIZE + (fullWidth + CAR_SIZE) * part
        g.draw(car, x, fullHeight * 0.62, 0, CAR_SIZE / car:getWidth())
    end

    return art
end
