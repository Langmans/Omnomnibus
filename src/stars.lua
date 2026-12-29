-- The theme of the stars. A knight of the stars gathers crystals on a station and in a desert, out of the hands of an
-- empire. A small white sun makes them run.

local party = require("src.party")

local BLUE, WHITE = { 0.35, 0.65, 1 }, { 0.8, 0.92, 1 }
-- The stars in the shining floor of the station, and how many cells they drift per second.
local STARS, DRIFT = 70, 0.25
-- The two suns over the desert, and how wide their light is, in cells.
local SUNS, SUN_WIDTH = { { 1, 0.6, 0.25 }, { 1, 0.85, 0.5 } }, 7
-- At light speed: how many stars there are, and how long they get, in parts of the window.
local STREAKS, LENGTH = 90, 0.5

---@param i number
---@param by number
---@return number from 0 to 1, spread evenly
local function Spread(i, by)
    return i * by % 1
end

---@param g table
---@param scene DesktopScene
local function Light(g, scene)
    local cell, time = scene.cell, scene.time
    if scene.board == "desert" then
        for i, color in ipairs(SUNS) do
            local x = scene.width * (0.5 + 0.45 * math.sin(time * 0.11 + i * 0.9))
            party.Lamp(g, x, scene.height * 0.25 * i, SUN_WIDTH * cell, color, 0.025)
        end
        return
    end
    for i = 1, STARS do
        local x = (Spread(i, 0.618) * scene.width + time * DRIFT * cell * (0.5 + i % 3 / 2)) % scene.width
        local light = 0.35 + 0.3 * math.sin(time * (1 + i % 5 / 3) + i)
        g.setColor(WHITE[1], WHITE[2], WHITE[3], light)
        g.circle("fill", x, Spread(i, 0.7549) * scene.height, cell * (0.03 + 0.02 * (i % 3)))
    end
end

---The stars become lines, away from the middle.
---@param g table
---@param view table
---@param part number
local function Over(g, view, part)
    local _, _, _, width, height = view:Frame()
    local reach = math.sqrt(width * width + height * height) / 2
    -- It begins and ends softly.
    local light = math.min(1, part * 6, (1 - part) * 4)
    g.translate(width / 2, height / 2)
    g.setBlendMode("add")
    g.setLineWidth(2)
    for i = 1, STREAKS do
        local turn = Spread(i, 0.618) * 2 * math.pi
        local from = (Spread(i, 0.7549) + part * 3) % 1
        local to = math.min(1, from + LENGTH * part * from)
        local x, y = math.cos(turn) * reach, math.sin(turn) * reach
        g.setColor(WHITE[1], WHITE[2], WHITE[3], 0.7 * light * from)
        g.line(x * from, y * from, x * to, y * to)
    end
end

return require("src.original")({
    name = "stars",
    title = "Knight of the stars",
    heroes = { warrior = { "tyrant" }, rogue = { "smuggler" }, hunter = { "bounty" }, mage = { "oracle" } },
    foes = { warrior = "soldier", rogue = "toad", hunter = "yeti", mage = "probe" },
    hunter = "tyrant",
    letters = "RussoOne-Regular.ttf",
    -- Gold on black, as on the cover of an old book.
    ink = {
        said = { { 1, 0.95, 0.55 }, { 0.95, 0.68, 0.1 } },
        score = { { 1, 1, 1 }, { 0.6, 0.78, 1 } },
        edge = 1.2,
    },
    colors = { murloc = BLUE, shield = WHITE, fleeing = BLUE },
    -- How many there are of each sound.
    made = {
        level = 1,
        cheer = 1,
        bonk = 2,
        death = 1,
        power = 1,
        cleared = 1,
        extraLife = 1,
        coin = 3,
        step = 2,
        all = 1,
        over = 1,
        ["foe-death"] = 2,
        tyrant = 1,
        smuggler = 1,
        bounty = 1,
        oracle = 1,
        soldier = 1,
        toad = 1,
        yeti = 1,
        probe = 1,
    },
    tune = "march.ogg",
    painted = {
        big = "sun",
        coin = "crystal",
        boards = { blackfathom = "station", sunkentemple = "desert" },
        any = "station",
        tint = { 0.4, 0.7, 1.6 },
        seconds = 3,
    },
    ready = "To the stars!",
    all = "Light speed!",
    Light = Light,
    Over = Over,
})
