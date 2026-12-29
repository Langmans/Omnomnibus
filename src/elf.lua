-- The theme of a fairy tale. A young elf gathers rubies in a meadow and in an old temple, among goblins, scarecrows and
-- worse. A fairy in a lantern makes them run.

local party = require("src.party")

local GREEN, GOLD = { 0.45, 0.85, 0.35 }, { 1, 0.85, 0.4 }
-- The fireflies of the meadow, and how far each flies about, in cells.
local FLIES, ABOUT = 26, 1.5
-- The torches of the temple: where they are, in parts of the maze. And what the elf has with it.
local TORCHES, FIRE, GLOW =
    { { 0.2, 0.2 }, { 0.8, 0.2 }, { 0.2, 0.8 }, { 0.8, 0.8 } }, { 1, 0.55, 0.2 }, { 0.3, 0.7, 1 }

---@param g table
---@param scene DesktopScene
local function Light(g, scene)
    local cell, time = scene.cell, scene.time
    if scene.board == "temple" then
        for i, at in ipairs(TORCHES) do
            local flicker = 1 + 0.07 * math.sin(time * 9 + i * 2) + 0.05 * math.sin(time * 15 + i)
            party.Lamp(g, at[1] * scene.width, at[2] * scene.height, 4 * cell * flicker, FIRE, 0.035)
        end
        party.Lamp(g, scene.x, scene.y, 2.5 * cell, GLOW, 0.04)
        return
    end
    for i = 1, FLIES do
        local x = i * 0.618 % 1 * scene.width + ABOUT * cell * math.sin(time * 0.5 + i * 2)
        local y = i * 0.7549 % 1 * scene.height + ABOUT * cell * math.cos(time * 0.4 + i * 3)
        party.Lamp(g, x, y, 0.4 * cell, GOLD, 0.16 * math.max(0, math.sin(time * 1.3 + i)))
    end
end

return require("src.original")({
    name = "elf",
    title = "The elf and the lantern",
    heroes = { warrior = { "pumpkin" }, rogue = { "scarecrow" }, hunter = { "stag" }, mage = { "witch" } },
    foes = { warrior = "beetle", rogue = "chest", hunter = "owl", mage = "ghost" },
    hunter = "pumpkin",
    letters = "CinzelDecorative-Bold.ttf",
    -- Old gold.
    ink = {
        said = { { 1, 0.97, 0.7 }, { 0.85, 0.62, 0.15 } },
        score = { { 0.95, 1, 0.85 }, { 0.6, 0.85, 0.45 } },
        edge = 1.2,
        bold = 0.4,
    },
    colors = { murloc = GREEN, shield = GOLD, fleeing = GOLD },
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
        pumpkin = 1,
        scarecrow = 1,
        stag = 1,
        witch = 1,
        beetle = 1,
        chest = 1,
        owl = 1,
        ghost = 1,
    },
    tune = "road.ogg",
    painted = {
        big = "lamp",
        coin = "gem",
        boards = { blackfathom = "meadow", sunkentemple = "temple" },
        any = "meadow",
        tint = { 0.6, 0.85, 1.5 },
        seconds = 4,
    },
    ready = "The road is yours.",
    all = "Treasure!",
    rain = 28,
    Light = Light,
})
