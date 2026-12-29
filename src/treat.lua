-- The surprise of the themes that are only pictures and sounds: the packs, and World of Warcraft.

local party = require("src.party")

local SECONDS = 4
-- The letters of a machine that ran out of levels: how large, and how many go by a second.
local GLYPHS, GLYPH, CHANGES = "0123456789ABCDEF#%&*+=?!<>/$@", 13, 6
-- How large what rains is, and who walks by; how many there are in that row, and how high they hop.
local RAIN, WALKER, ROW, HOP = 26, 34, 12, 16
local MARGIN, TOP = 14, 46
-- World of Warcraft's sound for a job that is done.
local CLEARED = 878

---@class DesktopTreat
---@field said string
---@field icon string? what rains
---@field Over fun(g: table, view: table, art: table, part: number, time: number)? over the window, in place of rain

---@param g table love.graphics
---@param image table
---@param size number
local function Draw(g, image, size)
    local wide, high = image:getDimensions()
    local scale = size / math.max(wide, high)
    g.setColor(1, 1, 1)
    g.draw(image, 0, 0, 0, scale, scale, wide / 2, high / 2)
end

---The right half of the maze falls apart into letters, as after the last level of an old machine.
local function Broken(g, view, _, part, time)
    local scale, _, _, fullWidth, fullHeight = view:Frame()
    local middle, right, bottom = fullWidth / 2, fullWidth - MARGIN, fullHeight - 54
    local turn = math.floor(time * CHANGES)
    -- It comes and goes; whoever is behind it stays in sight.
    local light = math.min(1, part * 8, (1 - part) * 4)
    for row = 0, math.floor((bottom - TOP) / GLYPH) - 1 do
        for column = 0, math.floor((right - middle) / GLYPH) - 1 do
            local number = (row * 7919 + column * 104729 + (row + column) % 5 * turn * 31) % 65521
            local x, y = middle + column * GLYPH, TOP + row * GLYPH
            if number % 7 > 2 then
                g.setColor(number % 2, number % 3 / 2, number % 5 / 4, 0.4 * light)
                g.rectangle("fill", x, y, GLYPH - 1, GLYPH - 1)
                local at = number % #GLYPHS + 1
                g.setColor(1, 1, 1, 0.75 * light)
                view.Text(GLYPHS:sub(at, at), 9, x, y, GLYPH, "center", scale)
            end
        end
    end
end

---Everybody walks by, one behind the other.
local function Conga(g, view, art, part)
    local _, _, _, fullWidth, fullHeight = view:Frame()
    local way = fullWidth + ROW * WALKER
    for i = 1, ROW do
        local image = art.Icon(({ "murloc", "hunter", "mage", "rogue", "warrior" })[(i - 1) % 5 + 1])
        if image then
            local x = part * way - (i - 1) * WALKER
            local beat = math.abs(math.sin(part * 26 + i * 0.6))
            g.push()
            g.translate(x, fullHeight / 2 + 90 - beat * HOP)
            g.rotate((beat - 0.5) * 0.4)
            Draw(g, image, WALKER)
            g.pop()
        end
    end
end

---@type table<string, DesktopTreat> by the name of the theme
local TREATS = {
    arcade = { said = "LEVEL 256", Over = Broken },
    kenney = { said = "Conga!", Over = Conga },
    dungeoncrawl = { said = "You are burdened.", icon = "big" },
    wow = { said = "At least I have chicken.", icon = "chicken" },
}
-- For a pack of someone's own.
local OTHER = { said = "", icon = "big" }

---@param love table
---@param Addon table
---@param art table of packs.lua or art.lua
return function(love, Addon, art)
    local g = love.graphics
    local treat = TREATS[art.name] or OTHER
    local Tell, Part, Begin = require("src.four")(love, SECONDS, function()
        if not Addon.db.profile.sounds then return end
        if art.Event then
            art.Event("cleared")
        else
            art.Play(CLEARED)
        end
    end)
    art.OnEvent, art.Secret = Tell, Begin

    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        -- The addon's own word for it is a murloc's.
        if art.own and game:State() == "ready" and not game.paused then return Addon.L.GO end
        return text == "" and Part() and treat.said or text
    end

    ---@param view table
    function art.PaintOver(view)
        local part = Part()
        if not part then return end
        g.push("all")
        if treat.Over then
            treat.Over(g, view, art, part, love.timer.getTime())
        else
            local image = art.Icon(treat.icon)
            if image then party.Rain(g, view, part, function()
                Draw(g, image, RAIN)
            end) end
        end
        g.pop()
    end
end
