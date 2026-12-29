-- The theme Diablo II: a cow in the Chaos Sanctuary, hunted by the heroes. The portraits and the boards are
-- painted for this game, in painted/diablo2. The voices, sounds, music, items and one more board are the player's
-- own game's, as diablo2.txt has them; without that game a pack lends its sounds. It answers what art.lua answers,
-- and has some surprises of its own.

local games = require("src.games")

local Try = games.Try
local PAINTED = "painted/diablo2/"
-- What the addon's Voices calls a sound, by its kit there, and what it is here.
local SOUNDS = {
    [416] = "moo-level",
    [417] = "moo-cry",
    [414] = "moo-gurgle",
    [420] = "moo-death",
    [1489] = "shield",
    [878] = "cleared",
    [888] = "extraLife",
    [120] = "coin",
    [2550] = "step",
}
local HEROES = {
    warrior = { "barbarian", "paladin" },
    rogue = { "assassin" },
    hunter = { "amazon", "druid" },
    mage = { "sorceress", "necromancer", "warlock" },
}
-- Who hunts when the player wants creatures instead: those who guard the sanctuary.
local SERVANTS = { warrior = "doomknight", rogue = "venomlord", hunter = "oblivionknight", mage = "stormcaster" }
-- What the pack that stands in calls them; a hunter's death is any "-death" that is not here.
local STAND_IN = {
    ["moo-level"] = "level",
    ["moo-death"] = "death",
    shield = "shield",
    shrine = "shield",
    cleared = "cleared",
    extraLife = "extraLife",
    coin = "potion",
    step = "step",
}
-- What is painted, by what the view calls it. "2" is the second step of a walk.
local PORTRAITS = { murloc = "cow", murloc2 = "cow2", fleeing = "chicken" }
local KING = { murloc = "king", murloc2 = "king2" }
-- Which board each of the addon's is here: the church, the field with the cows, or the game's own stone. The church
-- is there for any other.
local BOARDS = { blackfathom = "church", sunkentemple = "field", stranglethorn = "sanctuary" }
local WALL_LIGHT, FLOOR_LIGHT = 1.7, 1.5
local GRASS_LIGHT = 2
-- Of the picture of the gold, the coins that lie apart; of that of the leg, the leg, and how it is turned.
local COINS = { x = 60, y = 18, width = 38, height = 32 }
local LEG, LEG_TURN = { x = 8, y = 48, width = 75, height = 208 }, math.pi / 4
-- A .sprite: "SpA1", its width and height at 9 and 13, and after the header plain colours.
local SPRITE_HEADER = 40
-- A .texture: its width, height, and how many sizes of it there are; for each of those how long it is and where;
-- then the largest, in DXT5.
local TEXTURE_SIZES = 36
-- The secret is told this many seconds, to who catches this many with one leg.
local SECRET_TIME, ALL = 4, 4

---@param data string
---@param at number
---@return number
local function Little(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

---@param ... number
---@return string bytes four for each, the lowest first
local function Ints(...)
    local bytes = {}
    for i, n in ipairs({ ... }) do
        bytes[i] =
            string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216))
    end
    return table.concat(bytes)
end

---A texture as a .dds, which LÖVE reads: https://learn.microsoft.com/en-us/windows/win32/direct3ddds/dds-header
---@param data string
---@return string
local function Dds(data)
    local width, height, sizes = Little(data, 9), Little(data, 13), Little(data, 29)
    local size, from = Little(data, TEXTURE_SIZES + 1), TEXTURE_SIZES + sizes * 8
    local header = "DDS " .. Ints(124, 0x81007, height, width, size, 0, 0) .. ("\0"):rep(44)
    header = header .. Ints(32, 4) .. "DXT5" .. ("\0"):rep(20) .. Ints(0x1000, 0, 0, 0, 0)
    return header .. data:sub(from + 1, from + size)
end

---@param love table
---@param list string of diablo2.txt
---@param open fun(name: string): string? the data of a file
---@param Addon table
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@return table art
return function(love, list, open, Addon, pack)
    local g = love.graphics
    local pictures, sounds, boards, tracks = {}, {}, {}, {}
    for kind, name, files in games.Lines(list) do
        if kind == "picture" then pictures[name] = files[1] end
        if kind == "board" then boards[name] = files end
        if kind == "sound" then sounds[name] = files end
        if kind == "music" then tracks = files end
    end

    local art = {
        name = "diablo2",
        title = "Diablo II",
        credits = {
            {
                what = "Portraits, church and field",
                by = "Langmans, for Murgulp",
                license = "MIT",
                link = "https://github.com/Langmans/Murgulp-Desktop",
            },
            {
                what = "Voices, sounds, music and items",
                by = "Blizzard Entertainment",
                license = "out of your own game, when you drag it here",
                link = "https://diablo2.blizzard.com",
            },
        },
        -- Who the addon's Voices draws from, in place of the races of World of Warcraft.
        voices = { CLASSES = HEROES, RACES = {}, CREATURES = {} },
        -- Who stands for the four on the welcome.
        hunter = "barbarian",
        -- A ring of blood around the cow.
        colors = { murloc = { 0.8, 0.07, 0.05 } },
    }
    local servants = {}
    for kind, name in pairs(SERVANTS) do
        local laugh = name .. "-laugh"
        art.voices.CREATURES[kind] =
            { name = name, laugh = laugh, chicken = laugh, rude = name .. "-rude", death = name .. "-death" }
        servants[name] = true
    end
    for _, heroes in pairs(HEROES) do
        for _, hero in ipairs(heroes) do
            local voice = {}
            for _, what in ipairs({ "laugh", "chicken", "rude", "death" }) do
                voice[what] = hero .. "-" .. what
            end
            -- The addon has a man and a woman of each; here they are the same.
            art.voices.RACES[hero] = { voice, voice }
        end
    end

    ---Whether the game's own files are there.
    ---@return boolean
    function art.Taken()
        return open(sounds.coin[1]) ~= nil
    end
    art.Complete = art.Taken

    ---@return boolean always, as the pictures come along
    function art.Ready()
        return true
    end

    local images, sources = {}, {}

    ---@param file string
    ---@param wrap string
    local function Painted(file, wrap)
        if not images[file] then
            images[file] = g.newImage(PAINTED .. file, { mipmaps = true })
            images[file]:setWrap(wrap, wrap)
        end
        return images[file]
    end

    ---A picture of the game, or a part of it, turned and in the middle of a square.
    ---@param name string
    ---@param part table
    ---@param turn number
    ---@return table? image nil when it is not there
    local function Picture(name, part, turn)
        if images[name] == nil then
            images[name] = false
            local width, height
            local whole = Try(function(data)
                width, height = Little(data, 9), Little(data, 13)
                local colours = data:sub(SPRITE_HEADER + 1, SPRITE_HEADER + width * height * 4)
                return g.newImage(love.image.newImageData(width, height, "rgba8", colours))
            end, open(pictures[name]))
            if whole then
                local size = math.ceil(
                    math.max(
                        part.width * math.cos(turn) + part.height * math.sin(turn),
                        part.width * math.sin(turn) + part.height * math.cos(turn)
                    )
                )
                local canvas = g.newCanvas(size, size)
                g.push("all")
                g.reset()
                g.setCanvas(canvas)
                g.draw(
                    whole,
                    g.newQuad(part.x, part.y, part.width, part.height, width, height),
                    size / 2,
                    size / 2,
                    turn,
                    1,
                    1,
                    part.width / 2,
                    part.height / 2
                )
                g.pop()
                images[name] = g.newImage(canvas:newImageData(), { mipmaps = true })
            end
        end
        return images[name] or nil
    end

    ---Which board one of the addon's is.
    ---@param name string
    ---@return string? board nil for the plain one
    local function Board(name)
        return name ~= "plain" and (BOARDS[name] or "church") or nil
    end

    local isKing = false

    ---@param name string
    ---@return table? image
    function art.Icon(name)
        if name == "coin" then return Picture("coin", COINS, 0) or Painted("coin.png", "clamp") end
        -- In the church a shrine does what the leg does in the field.
        if name == "big" and Board(Addon.db.profile.board) ~= "field" then return Painted("shrine.png", "clamp") end
        if name == "big" then return Picture("leg", LEG, LEG_TURN) or Painted("leg.png", "clamp") end
        local portrait = isKing and KING[name] or PORTRAITS[name]
        -- A face is a hero, with 1 or 2 behind it for who it is.
        local hero = name:match("^(%l+)[12]$")
        if servants[name] or name == art.hunter then portrait = name end
        if not portrait and art.voices.RACES[hero] then portrait = hero end
        return portrait and Painted(portrait .. ".png", "clamp") or nil
    end

    ---Whether a board is one of its own here.
    ---@param name string a board of the addon
    ---@return boolean
    function art.HasBoard(name)
        return name == "plain" or BOARDS[name] ~= nil and (BOARDS[name] ~= "sanctuary" or art.Taken())
    end

    ---@param name string a board of the addon
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image
    ---@return number? light
    function art.Board(name, part)
        local board = Board(name)
        if not board then return end
        if board == "sanctuary" then
            local file = boards[board][part]
            if images[file] == nil then
                images[file] = Try(function(data)
                    local dds = love.filesystem.newFileData(Dds(data), "stone.dds")
                    return g.newImage(love.image.newCompressedData(dds))
                end, open(file)) or false
                -- It was made for walls with corners: mirrored, its edges meet.
                if images[file] then images[file]:setWrap("mirroredrepeat", "mirroredrepeat") end
            end
            if images[file] then return images[file], part == 1 and WALL_LIGHT or FLOOR_LIGHT end
            board = "church"
        end
        local stone = Painted(("%s-%s.jpg"):format(board, part == 1 and "wall" or "floor"), "repeat")
        return stone, board == "field" and part == 2 and GRASS_LIGHT or 1
    end

    ---@param file string
    ---@param kind string "static" for a short one, "stream" for music
    ---@return table? source
    local function Sound(file, kind)
        return Try(function(data)
            return love.audio.newSource(love.filesystem.newFileData(data, "sound.flac"), kind)
        end, open(file))
    end

    ---Plays one of the files of a sound.
    ---@param sound number|string a sound kit of World of Warcraft, or a name in diablo2.txt
    ---@param volume number?
    ---@return table? source
    function art.Play(sound, volume)
        sound = SOUNDS[sound] or sound
        if sound == "shield" and Board(Addon.db.profile.board) ~= "field" then sound = "shrine" end
        local files = sounds[sound]
        local file = files and files[math.random(#files)]
        if not file then return end
        if sources[file] == nil then sources[file] = Sound(file, "static") or false end
        local source = sources[file]
        if not source then
            local event = STAND_IN[sound] or sound:find("-death$") and "slay"
            if event and pack then pack.Event(event, volume) end
            return
        end
        source:stop()
        source:setVolume(volume or 1)
        source:play()
        return source
    end

    ---@param volume number
    function art.Step(volume)
        art.Play("step", volume)
    end

    ---The next track, by chance and never the same twice in a row.
    ---@return table? source
    function art.Music()
        -- The one that was played last waits at the end of the list.
        local file = table.remove(tracks, math.random(#tracks - 1))
        tracks[#tracks + 1] = file
        return Sound(file, "stream") or pack and pack.Music()
    end

    -- The surprises. The leg, or a shrine, makes you the king as long as it works; who catches all four with one is told a
    -- secret; and there is a story for whoever waits.
    local caught, secretUntil = 0, 0
    local story, waited = nil, false

    ---@param event string
    function art.OnEvent(event)
        if event == "shield" then caught = 0 end
        if event == "level" or event == "death" then secretUntil = 0 end
        if event ~= "slay" then return end
        caught = caught + 1
        if caught < ALL then return end
        secretUntil = love.timer.getTime() + SECRET_TIME
        if Addon.db.profile.sounds then art.Play("king") end
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        isKing = game.shield > 0
        local waits = game.paused and game:State() ~= "over"
        -- Not to somebody who is in another window by now.
        if waits and not waited and Addon.db.profile.sounds and love.window.hasFocus() then story = art.Play("cain") end
        if waited and not waits and story then story:stop() end
        waited = waits
    end

    ---What is said across the board, in place of the addon's own text.
    ---@param game table
    ---@param text string
    ---@return string
    function art.Message(game, text)
        if game:State() == "over" then return text end
        if game.paused then return "" end
        if game:State() == "ready" then return "Moo moo, moo moo moo!" end
        if text == "" and love.timer.getTime() < secretUntil then return "There is no cow level." end
        return text
    end

    ---A pentagram of light around the pen, on the board; it burns brighter while the shrine works.
    ---@param game table
    ---@param cell number how large a cell is
    function art.PaintBoard(game, cell)
        local board = Board(Addon.db.profile.board)
        if not board or board == "field" then return end
        local works = game.shield > 0
        local x, y, radius = Addon.Maze.WIDTH / 2 * cell, 9.5 * cell, 3.7 * cell
        local pulse = 0.5 + 0.5 * math.sin(love.timer.getTime() * (works and 7 or 1.6))
        local light = (works and 0.5 or 0.24) + 0.14 * pulse
        local points = {}
        for i = 0, 5 do
            local turn = math.pi / 2 + i * 4 * math.pi / 5
            points[#points + 1] = x + math.cos(turn) * radius
            points[#points + 1] = y + math.sin(turn) * radius
        end
        g.push("all")
        g.setBlendMode("add")
        g.setLineJoin("bevel")
        -- Wide and faint under narrow and bright, as a glow.
        for _, line in ipairs({ { 9, 0.16 }, { 5, 0.3 }, { 1.8, 1 } }) do
            g.setLineWidth(line[1])
            g.setColor(1, 0.13, 0.04, light * line[2])
            g.circle("line", x, y, radius, 96)
            g.line(points)
        end
        g.pop()
    end

    ---The storyteller, over everything, while the game waits.
    ---@param view table
    ---@param game table
    function art.PaintOver(view, game)
        if not game.paused or game:State() == "over" then return end
        local scale, _, _, fullWidth, fullHeight = view:Frame()
        local size, picture = 190, Painted("storyteller.jpg", "clamp")
        local x, y = (fullWidth - size) / 2, (fullHeight - size) / 2 - 40
        g.setColor(0, 0, 0, 0.6)
        g.rectangle("fill", 0, 0, fullWidth, fullHeight)
        g.setColor(0.09, 0.07, 0.05)
        g.rectangle("fill", x - 14, y - 14, size + 28, size + 82, 4)
        g.setColor(0.62, 0.5, 0.28)
        g.rectangle("line", x - 14, y - 14, size + 28, size + 82, 4)
        g.setColor(1, 1, 1)
        g.draw(picture, x, y, 0, size / picture:getWidth())
        g.setColor(0.85, 0.72, 0.42)
        view.Text("Stay a while and listen!", 14, x - 10, y + size + 10, size + 20, "center", scale)
        g.setColor(0.75, 0.75, 0.72)
        view.Text(Addon.L.PAUSED, 9, x - 10, y + size + 38, size + 20, "center", scale)
    end

    return art
end
