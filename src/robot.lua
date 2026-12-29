-- The theme of a robot from the future, by itself: there is no game of it. A machine of steel hunts, and is hunted by, the
-- resistance in a city at night. A power cell shows the maze as a machine sees it. Everything is made for Omnomnibus, in
-- painted/robot.

local FOES = { warrior = "tank", rogue = "drone", hunter = "spider", mage = "mercury" }
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "level",
    [417] = "power",
    [414] = "down",
    [420] = "death",
    [1489] = "charge",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
}
local SPOKEN = { "soldier", "scout", "sniper", "engineer" }
local RED = { 1, 0.12, 0.08 }
-- After this much of its fall it is dark, but for an eye that fades so many seconds.
local DARK_AFTER, FADES = 0.5, 1.6
-- As a machine sees: how far apart the lines are, in points, and how many times a second a line of numbers changes.
local SCAN, CHANGES, NUMBERS = 4, 9, 7
-- How many seconds a bar of light takes to go over the maze.
local SWEEP = 1.7

local made = {
    level = 3,
    power = 1,
    down = 3,
    death = 1,
    cleared = 1,
    all = 1,
    over = 1,
    charge = 2,
    extraLife = 1,
    coin = 2,
    step = 2,
    machine = 3,
    ["machine-death"] = 2,
}
for _, who in ipairs(SPOKEN) do
    for _, what in ipairs({ "laugh", "chicken", "rude", "death" }) do
        made[who .. "-" .. what] = 1
    end
end

local THEME = {
    name = "robot",
    title = "Robot from the future",
    credits = {
        {
            what = "Painted portraits and city, sounds, lines and music",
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
    },
    heroes = {
        warrior = { "soldier" },
        rogue = { "scout" },
        hunter = { "sniper" },
        mage = { "engineer" },
    },
    foes = FOES,
    hunter = "soldier",
    letters = "Orbitron.ttf",
    -- A red display.
    ink = {
        said = { { 1, 0.5, 0.42 }, { 0.95, 0.12, 0.08 } },
        score = { { 0.85, 0.92, 1 }, { 0.5, 0.6, 0.72 } },
        edge = 1,
        bold = 0.6,
    },
    colors = { murloc = RED, shield = RED, fleeing = { 0.55, 0.12, 0.1 } },
    kits = SOUNDS,
    standIn = {},
    made = made,
    tune = "night.ogg",
    Playable = function(data)
        return data, "sound.ogg"
    end,
}

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    for _, foe in pairs(FOES) do
        if foe == who then return what == "death" and "machine-death" or "machine" end
    end
    return who .. "-" .. what
end

---@param love table
---@param Addon table
---@return table art
return function(love, Addon)
    local g = love.graphics
    local art, own = require("src.gameart")(love, "", function() end, nil, THEME)
    local Now = love.timer.getTime

    require("src.painted")(love, art, own, {
        big = "cell",
        coin = "bolt",
        boards = { blackfathom = "ruin", sunkentemple = "factory" },
        any = "ruin",
        light = { ruin = { 0.6, 2 }, factory = { 0.75, 1.8 } },
        tint = RED,
        seconds = 3,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("all") end
        end,
    })

    local isBack = false
    ---@param event string
    function own.OnEvent(event)
        if event == "death" then isBack = true end
        if event == "level" then isBack = false end
        if event == "over" and Addon.db.profile.sounds then art.Play("over") end
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then
            return isBack and "I'll be back." or ("UNIT %02d ONLINE"):format(game.level)
        end
        if text == "" and own.Part() then return "4 / 4 TARGETS" end
        return text
    end

    ---An eye that goes out where it fell, and the maze as the machine sees it.
    ---@param game table
    ---@param cell number how large a cell is
    function art.PaintBoard(game, cell)
        local state = game:State()
        if state == "dying" and game.machine.time > DARK_AFTER then
            local left = math.max(0, 1 - (game.machine.time - DARK_AFTER) / FADES)
            local x, y = game:Where(game.player)
            g.push("all")
            g.setBlendMode("add")
            for _, ring in ipairs({ { 0.5, 0.12 }, { 0.26, 0.3 }, { 0.1, 1 } }) do
                g.setColor(RED[1], RED[2], RED[3], left * ring[2])
                g.circle("fill", (x - 0.5) * cell, (y - 0.5) * cell, cell * ring[1])
            end
            g.pop()
        end
        if game.shield <= 0 then return end
        local width, height = Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell
        g.push("all")
        g.setBlendMode("multiply", "premultiplied")
        g.setColor(1, 0.22, 0.18)
        g.rectangle("fill", 0, 0, width, height)
        g.setBlendMode("add")
        g.setColor(1, 0.1, 0.05, 0.1)
        for y = 0, height - 1, SCAN do
            g.rectangle("fill", 0, y, width, 1)
        end
        g.setColor(1, 0.2, 0.1, 0.22)
        g.rectangle("fill", 0, Now() % SWEEP / SWEEP * height, width, cell * 0.4)
        g.pop()
    end

    ---What the machine reads in a corner of the maze, while the cell works, and marks around who it is after.
    ---@param view table
    ---@param game table
    function art.PaintOver(view, game)
        if game.shield <= 0 or game:State() ~= "playing" then return end
        local scale, _, _, fullWidth = view:Frame()
        local turn = math.floor(Now() * CHANGES)
        g.setColor(1, 0.45, 0.35, 0.85)
        view.Text(("POWER %04.1f"):format(game.shield), 8, 18, 50, 90, "left", scale)
        for i = 1, NUMBERS do
            -- Numbers that look like something: each line its own, and one more every turn.
            local number = (turn + i) * 7919 % 65536
            view.Text(("%04X %05d"):format(number, number * 31 % 99991), 7, 18, 52 + i * 9, 90, "left", scale)
        end
        local left = 0
        for _, hunter in ipairs(game.hunters) do
            if hunter.machine.name == "fleeing" then left = left + 1 end
        end
        view.Text(("TARGETS %d"):format(left), 8, fullWidth - 108, 50, 90, "right", scale)
    end

    return art
end
