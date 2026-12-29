-- The theme of the jungle. A gorilla wants his bananas back from the crocodiles. A barrel to throw makes them run.

local party = require("src.party")

local BROWN, YELLOW = { 0.62, 0.36, 0.14 }, { 1, 0.85, 0.2 }
-- Sun that falls through the leaves: how many beams, how wide in cells, and how much further to the left they end.
local BEAMS, BEAM_WIDTH, LEAN = 6, 1.6, 5
local SUN, LAMP = { 1, 0.95, 0.6 }, { 1, 0.72, 0.35 }

---Sun through the leaves of the forest, and a lamp for who is in the mine.
---@param g table
---@param scene DesktopScene
local function Light(g, scene)
    local cell, time = scene.cell, scene.time
    if scene.board == "mine" then
        local flicker = 1 + 0.06 * math.sin(time * 11) + 0.04 * math.sin(time * 17)
        party.Lamp(g, scene.x, scene.y, 3.6 * cell * flicker, LAMP, 0.05)
        return
    end
    for i = 1, BEAMS do
        -- The leaves move, so each comes and goes in its own time.
        local light = 0.5 + 0.5 * math.sin(time * (0.25 + 0.07 * i) + i * 2)
        local x, half = (i - 0.5) / BEAMS * (scene.width + LEAN * cell), BEAM_WIDTH * cell / 2
        local left, right, low = x - 2 * half - LEAN * cell, x + 2 * half - LEAN * cell, scene.height
        g.setColor(SUN[1], SUN[2], SUN[3], 0.09 * light)
        g.polygon("fill", x - half, 0, x + half, 0, right, low, left, low)
    end
end

return require("src.original")({
    name = "jungle",
    title = "Gorilla in the jungle",
    heroes = { warrior = { "crocodile" }, rogue = { "cobra" }, hunter = { "wasp" }, mage = { "vulture" } },
    foes = { warrior = "boar", rogue = "piranha", hunter = "chameleon", mage = "octopus" },
    hunter = "crocodile",
    letters = "Bangers-Regular.ttf",
    -- Ripe bananas.
    ink = {
        said = { { 1, 0.95, 0.35 }, { 1, 0.55, 0.05 } },
        score = { { 1, 0.97, 0.6 }, { 1, 0.72, 0.15 } },
        edge = 1.6,
    },
    colors = { murloc = BROWN, shield = YELLOW, fleeing = YELLOW },
    -- How many there are of each sound.
    made = {
        level = 2,
        cheer = 2,
        bonk = 2,
        death = 2,
        power = 2,
        cleared = 1,
        extraLife = 1,
        coin = 3,
        step = 2,
        all = 1,
        over = 1,
        ["foe-death"] = 1,
        crocodile = 2,
        cobra = 2,
        wasp = 2,
        vulture = 2,
        boar = 2,
        piranha = 2,
        chameleon = 2,
        octopus = 2,
    },
    tune = "drums.ogg",
    painted = {
        big = "barrel",
        coin = "banana",
        boards = { blackfathom = "forest", sunkentemple = "mine" },
        any = "forest",
        tint = { 0.6, 0.85, 1.5 },
        seconds = 4,
    },
    ready = "Ook ook!",
    all = "Bananas!",
    rain = 34,
    Light = Light,
})
