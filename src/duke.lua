-- The theme Duke Nukem 3D: a tough guy with sunglasses among aliens, who has something to say about everything. An atom
-- gives him power. The pictures are painted for Murgulp, in painted/duke; with the game on the computer Duke himself is
-- there with its aliens, and his own lines, its sounds and its music are heard, as duke3d.txt has them. Without it
-- another voice says lines of our own.

local Read = require("src.bytes").Read
local Try = require("src.games").Try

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
}
-- What he says himself: one line at a time.
local SAID = { level = true, club = true, get = true, gloat = true, king = true, idle = true, damn = true, over = true }
-- He never holds his tongue this many seconds; he swears so long after he was caught.
local QUIET, SWEAR_AFTER = 9, 0.7
-- In the club: the middles of the thick walls, in cells, where a stage is each, and who is on it; how large that is,
-- how large the dancer is, and how many times a second they step.
local DANCERS =
    { { 1.5, 7.5, "dancer3" }, { 17.5, 7.5, "dancer2" }, { 1.5, 11.5, "dancer" }, { 17.5, 11.5, "dancer3" } }
local STAGE_CELLS, DANCER_CELLS, BEAT = 2.7, 2.1, 2
-- Lights that go over that floor.
local LIGHTS = { { 1, 0.1, 0.6 }, { 0.1, 0.7, 1 }, { 1, 0.75, 0.1 }, { 0.5, 0.2, 1 } }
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
}
local STONE_LIGHT, STONE_CELLS = { 1.3, 1.7 }, 2.5
local NOTES, NOTE_WIDTH, NOTE_HEIGHT = 46, 26, 12

local THEME = {
    name = "duke",
    title = "Duke Nukem 3D",
    credits = {
        {
            what = "Painted portraits and boards, and the lines without the game",
            by = "Langmans, for Murgulp",
            license = "MIT",
            link = "https://github.com/Langmans/Murgulp-Desktop",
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
    made = { level = 4, club = 2, get = 3, gloat = 5, king = 2, idle = 4, damn = 3, over = 1 },
    Playable = require("src.oldsound"),
}

---@param who string
---@param what string
---@return string
function THEME.Voice(who, what)
    return what == "death" and who .. "-death" or who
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
    -- His last line, when he began it, and when he swears.
    local line, lineAt, swearAt = nil, 0, nil

    require("src.painted")(love, art, own, {
        big = "atom",
        coin = "gum",
        boards = { blackfathom = "street", sunkentemple = "club" },
        any = "street",
        light = { street = { 0.9, 1.1 }, club = { 1.5, 2.2 } },
        tint = CYAN,
        seconds = 4,
        Surprise = function()
            if Addon.db.profile.sounds then art.Play("king") end
        end,
    })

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

    -- In the club he has something else to say.
    function own.Sound(sound)
        return sound == "level" and own.Board(Addon.db.profile.board) == "club" and "club" or sound
    end

    local PlayAny = art.Play
    ---@param sound number|string
    ---@param volume number?
    ---@return table? source
    function art.Play(sound, volume)
        local name = SOUNDS[sound] or sound
        if not SAID[name] then return PlayAny(sound, volume) end
        -- A joke about whom he caught waits for no one, but not over the best one.
        if name == "gloat" and own.Part() then return end
        if line then line:stop() end
        line, lineAt = PlayAny(sound, volume), Now()
        return line
    end

    ---@param event string
    function own.OnEvent(event)
        if event == "over" and Addon.db.profile.sounds then art.Play("over") end
        if event == "death" then swearAt = Now() + SWEAR_AFTER end
        if event == "level" then swearAt = nil end
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        if not Addon.db.profile.sounds then return end
        if swearAt and Now() >= swearAt then
            swearAt = nil
            art.Play("damn")
        end
        -- Also while the game waits for the player, but not when he is in another window.
        if game:State() == "over" or Now() - lineAt < QUIET or not love.window.hasFocus() then return end
        art.Play("idle")
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "ready" and not game.paused then return "Come get some!" end
        if text == "" and own.Part() then return "Hail to the king, baby!" end
        return text
    end

    ---A stage in the wall: dark, with a floor, a lamp above it and a neon tube around it.
    ---@param x number its middle
    ---@param y number
    ---@param half number half as wide as it is
    ---@param floor number how low its floor is
    ---@param color number[]
    local function Stage(x, y, half, floor, color)
        local r, green, b = color[1], color[2], color[3]
        local left, top = x - half, y - half
        g.setColor(0.05, 0.02, 0.09)
        g.rectangle("fill", left, top, 2 * half, 2 * half, half * 0.16)
        g.setColor(r, green, b, 0.2)
        g.polygon("fill", x - half * 0.12, top, x + half * 0.12, top, x + half * 0.72, floor, x - half * 0.72, floor)
        g.setColor(r * 0.45, green * 0.45, b * 0.45)
        g.ellipse("fill", x, floor, half * 0.8, half * 0.16)
        g.setColor(r, green, b, 0.35)
        g.setLineWidth(5)
        g.rectangle("line", left, top, 2 * half, 2 * half, half * 0.16)
        g.setColor(r, green, b)
        g.setLineWidth(2)
        g.rectangle("line", left, top, 2 * half, 2 * half, half * 0.16)
        g.setLineWidth(1)
    end

    ---The club: lights over its floor, and who dances there.
    ---@param _ table
    ---@param cell number how large a cell is
    function art.PaintBoard(_, cell)
        if own.Board(Addon.db.profile.board) ~= "club" then return end
        local time = Now()
        local width, height = Addon.Maze.WIDTH * cell, Addon.Maze.HEIGHT * cell
        g.push("all")
        -- They stay on the board; that is measured in the window's own dots.
        local left, top = g.transformPoint(0, 0)
        local right, bottom = g.transformPoint(width, height)
        g.setScissor(left, top, right - left, bottom - top)
        g.setBlendMode("add")
        for i, color in ipairs(LIGHTS) do
            local x = width * (0.5 + 0.42 * math.sin(time * (0.5 + 0.13 * i) + i * 2))
            local y = height * (0.5 + 0.42 * math.cos(time * (0.4 + 0.11 * i) + i))
            -- Rings of less and less, as a lamp gives.
            for ring = 1, 5 do
                g.setColor(color[1], color[2], color[3], 0.05)
                g.circle("fill", x, y, cell * 0.65 * ring)
            end
        end
        g.pop()
        for i, place in ipairs(DANCERS) do
            local image = own.Painted(place[3] .. ".png", "clamp")
            local step = math.sin((time * BEAT + i / 2) * math.pi)
            local wide, high = image:getDimensions()
            local scale = DANCER_CELLS * cell / high
            local side = math.floor(time * BEAT / 2 + i / 2) % 2 == 0 and 1 or -1
            local x, y, half = place[1] * cell, place[2] * cell, STAGE_CELLS * cell / 2
            -- Where the feet are.
            local floor = y + half * 0.74
            Stage(x, y, half, floor, LIGHTS[i])
            -- Who dances leans from the feet, which stay on the floor.
            g.setColor(1, 1, 1)
            g.draw(image, x, floor, step * 0.06, scale * side, scale * (1 - 0.03 * math.abs(step)), wide / 2, high)
        end
    end

    ---It rains money on who caught them all.
    ---@param view table
    function art.PaintOver(view)
        local part = own.Part()
        if not part then return end
        local _, _, _, fullWidth, fullHeight = view:Frame()
        for i = 1, NOTES do
            -- Each falls at its own pace, from its own place, and turns.
            local start = (i * 0.618) % 1
            local y = (part * (1.3 + (i % 5) / 6) - start * 0.6) * (fullHeight + 60) - 30
            local x = ((i * 0.7549) % 1) * fullWidth + 14 * math.sin(part * 14 + i)
            local flat = math.cos(part * 18 + i)
            g.push()
            g.translate(x, y)
            g.rotate(math.sin(part * 9 + i) * 0.7)
            g.scale(1, 0.25 + 0.75 * math.abs(flat))
            g.setColor(0.2, 0.52, 0.27)
            g.rectangle("fill", -NOTE_WIDTH / 2, -NOTE_HEIGHT / 2, NOTE_WIDTH, NOTE_HEIGHT, 1.5)
            g.setColor(0.72, 0.88, 0.66)
            g.rectangle("line", -NOTE_WIDTH / 2 + 1.5, -NOTE_HEIGHT / 2 + 1.5, NOTE_WIDTH - 3, NOTE_HEIGHT - 3, 1)
            g.circle("fill", 0, 0, 3.4)
            g.pop()
        end
    end

    return art
end
