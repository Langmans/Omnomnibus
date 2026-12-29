-- The theme of the pipes. A plumber gathers brass nuts in a cellar and in a bathroom, among all that lives in a drain. A
-- golden wrench makes them run.

local YELLOW, COPPER = { 1, 0.8, 0.15 }, { 0.95, 0.55, 0.3 }
local WATER = { 0.5, 0.8, 1 }
-- Drops in the puddles of the cellar: how many at once, how many seconds a ring grows, and how wide it gets, in cells.
local DROPS, GROWS, RING = 9, 1.8, 1.3
-- Bubbles that rise in the bathroom, and how many cells a second.
local BUBBLES, RISE = 24, 0.8

---@param g table
---@param scene DesktopScene
local function Light(g, scene)
    local cell, time = scene.cell, scene.time
    g.setLineWidth(math.max(1, cell / 14))
    if scene.board == "bath" then
        local around = scene.height + 2 * cell
        for i = 1, BUBBLES do
            local x = i * 0.618 % 1 * scene.width + 0.4 * cell * math.sin(time * 1.4 + i)
            local y = around - (i * 0.7549 % 1 * around + time * RISE * cell * (0.6 + i % 4 / 4)) % around - cell
            local radius = cell * (0.16 + 0.07 * (i % 4))
            g.setColor(WATER[1], WATER[2], WATER[3], 0.35)
            g.circle("line", x, y, radius)
            g.circle("fill", x - radius / 3, y - radius / 3, radius / 5)
        end
        return
    end
    for i = 1, DROPS do
        local turns = time / GROWS + i / DROPS
        local part = turns % 1
        -- Each drop falls in another place than the last.
        local place = i + DROPS * math.floor(turns)
        g.setColor(WATER[1], WATER[2], WATER[3], 0.45 * (1 - part))
        local x, y = place * 0.618 % 1 * scene.width, place * 0.7549 % 1 * scene.height
        g.circle("line", x, y, RING * cell * part)
        g.circle("line", x, y, RING * cell * part * 0.55)
    end
end

return require("src.original")({
    name = "plumber",
    title = "The plumber in the pipes",
    heroes = { warrior = { "snail" }, rogue = { "rat" }, hunter = { "crab" }, mage = { "frog" } },
    foes = { warrior = "turnip", rogue = "roach", hunter = "eel", mage = "clog" },
    hunter = "rat",
    letters = "Fredoka.ttf",
    -- Polished copper.
    ink = {
        said = { { 1, 0.95, 0.4 }, { 1, 0.5, 0.15 } },
        score = { { 1, 1, 1 }, { 0.55, 0.85, 1 } },
        edge = 1.6,
        bold = 0.8,
    },
    colors = { murloc = YELLOW, shield = COPPER, fleeing = WATER },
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
        snail = 1,
        rat = 1,
        crab = 1,
        frog = 1,
        turnip = 1,
        roach = 1,
        eel = 1,
        clog = 1,
    },
    tune = "pipes.ogg",
    painted = {
        big = "wrench",
        coin = "nut",
        boards = { blackfathom = "cellar", sunkentemple = "bath" },
        any = "cellar",
        tint = { 0.5, 0.85, 1.6 },
        seconds = 4,
    },
    ready = "Who called a plumber?",
    all = "Flush!",
    rain = 28,
    Light = Light,
})
