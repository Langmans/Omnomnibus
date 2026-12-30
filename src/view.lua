-- A view of the game in a window of LÖVE (https://love2d.org), for outside the game client: the same
-- interface as the addon's window (murgulp/UI/View.lua), its colours, and its icons when they are there.

local MARGIN, TOP, BOTTOM = 14, 46, 54
-- Above the board: the middle of that line, how far the faces for the lives are apart, and how many there are at most.
local STATS_MIDDLE, FACE_WIDTH, MOST_FACES = 23, 27, 5
-- The keys at the bottom: their letters, the height of a line, and the room in a key and after its text.
local KEY_SIZE, KEY_LINE, KEY_PAD, KEY_GAP = 8.5, 17, 4, 11
-- What each key at the bottom switches off, and which do nothing in a pack.
local SWITCHES = { M = "sounds", N = "music" }
local NOT_IN_PACK = { B = true, F = true }
-- A murloc with two pictures opens and shuts its mouth this many times a second.
local BITES = 5
-- Walls of lines: how far the line is from the edge of a cell, and how thick it is.
local INSET, LINE = 4, 2
-- The shield and the fleeing hunters blink when this many seconds are left.
local WARNING = 2
-- The stone repeats after this many cells; the floor is kept dark, so everything on it stands out.
local REPEAT, FLOOR = 5, 0.32
-- A step is heard every so many cells. Both are under the voices.
local STEP_CELLS, STEP_VOLUME, MUSIC_VOLUME = 3, 0.35, 0.3

-- A text in a theme's letters that is more than this many times too wide wraps after all.
local MOST_OVER = 1.8
-- How much is seen of a rogue that is vanished, and of a player nobody can find.
local VANISHED, HIDDEN = 0.3, 0.45
-- How large a power is, beside someone in the maze.
local POWER_SIZE = 0.85

---@param Addon table the addon's namespace
---@param love table
---@return table view
return function(Addon, love)
    local Maze, L = Addon.Maze, Addon.L
    local Window = Addon.WindowView
    local COLORS, CELL = Window.COLORS, Window.CELL
    local g = love.graphics
    local width, height = Maze.WIDTH * CELL, Maze.HEIGHT * CELL
    -- `art` is where the pictures and sounds come from: art.lua, or one of packs.lua. `fonts` have the
    -- letters LÖVE's own font lacks.
    local view = Addon.View.New({ art = nil, fonts = {} })
    local fonts = {}
    local stones, keys = {}, {}
    local Print = require("src.ink")(love)
    local powers = require("src.powers")(love, Addon)
    view.powers = powers
    local murlocLooksLeft = true

    ---The letters are made for the size they are shown at, else they blur.
    ---@param size number
    ---@param scale number
    ---@param data table? the letters of a theme; without it the plain ones
    local function Font(size, scale, data)
        local pixels = math.max(math.floor(size * scale + 0.5), 1)
        local made = fonts[data or view] or {}
        fonts[data or view] = made
        if not made[pixels] then
            local font, others = data and g.newFont(data, pixels) or g.newFont(pixels), {}
            if data then others[1] = g.newFont(pixels) end
            for _, letters in ipairs(view.fonts) do
                others[#others + 1] = g.newFont(letters, pixels)
            end
            font:setFallbacks(unpack(others))
            made[pixels] = font
        end
        return made[pixels]
    end

    ---@param text string
    ---@param size number
    ---@param x number
    ---@param y number
    ---@param limit number how wide it can be
    ---@param align string
    ---@param scale number
    ---@param art table? the theme of which it has the letters; those get smaller before they wrap
    ---@param kind string? which of the theme's colours it has; without it the one that is set
    local function Text(text, size, x, y, limit, align, scale, art, kind)
        local font = Font(size, scale)
        local data, larger
        if art and art.Letters then
            data, larger = art.Letters(text)
        end
        if data then
            local stands = font:getAscent()
            if art.Written then text = art.Written(text) end
            size = size * larger
            font = Font(size, scale, data)
            local over = font:getWidth(text) / (limit * scale)
            if over > 1 then font = Font(math.floor(size * scale / math.min(over, MOST_OVER)) / scale, scale, data) end
            -- On the same line as the plain ones.
            y = y + (stands - font:getAscent()) / scale
        end
        g.setFont(font)
        if art then
            Print(art.ink, kind, size, text, x, y, limit, align, scale)
        else
            g.printf(text, x, y, limit * scale, align, 0, 1 / scale)
        end
    end
    view.Text = Text

    ---How high a text is, with the lines it takes in this width.
    ---@return number
    function view.TextHeight(text, size, limit, scale)
        local font = Font(size, scale)
        local _, lines = font:getWrap(text, limit * scale)
        return math.max(#lines, 1) * font:getHeight() / scale
    end

    ---How the picture lies in the window.
    ---@return number scale
    ---@return number left
    ---@return number top
    ---@return number fullWidth before the scale
    ---@return number fullHeight
    function view:Frame()
        local windowWidth, windowHeight = g.getDimensions()
        local fullWidth, fullHeight = width + 2 * MARGIN, height + TOP + BOTTOM
        local scale = math.min(windowWidth / fullWidth, windowHeight / fullHeight)
        local left, top = (windowWidth - fullWidth * scale) / 2, (windowHeight - fullHeight * scale) / 2
        return scale, left, top, fullWidth, fullHeight
    end

    local function Color(name, alpha)
        local rgb = view.art.colors and view.art.colors[name] or COLORS[name]
        g.setColor(rgb[1], rgb[2], rgb[3], alpha or 1)
    end

    local function Disc(x, y, size, color, alpha)
        Color(color, alpha)
        g.circle("fill", (x - 0.5) * CELL, (y - 0.5) * CELL, size * CELL / 2)
    end

    ---@return table? image nil for the look of plain discs, and for an icon that is not there
    local function Icon(name, grey)
        if not name or Addon.db.profile.look == "discs" then return end
        return view.art.Icon(name, grey) or powers.Icon(name)
    end

    local function DrawIcon(image, x, y, size, alpha, mirrored)
        g.setColor(1, 1, 1, alpha or 1)
        local w, h = image:getDimensions()
        local scale = size * CELL / math.max(w, h)
        g.draw(image, (x - 0.5) * CELL, (y - 0.5) * CELL, 0, mirrored and -scale or scale, scale, w / 2, h / 2)
    end

    ---An icon by itself, or a disc when there is none.
    ---@param x number of its middle
    ---@param y number
    ---@param size number? in cells
    function view.Picture(name, color, x, y, size)
        local image = Icon(name)
        size = size or 1.2
        x, y = x / CELL + 0.5, y / CELL + 0.5
        if image then
            DrawIcon(image, x, y, size)
        else
            Disc(x, y, size * 0.67, color)
        end
    end

    ---A crown, for the best score.
    ---@param x number its middle
    ---@param y number
    local function Crown(x, y)
        local ink = view.art.ink
        local light = ink and ink.score[1] or Window.COLORS.big
        for _, layer in ipairs({ { 1, 0, 0, 0 }, { 0, light[1], light[2], light[3] } }) do
            local left, top = x - 8 + layer[1], y - 7 + layer[1]
            g.setColor(layer[2], layer[3], layer[4])
            -- Three points, each a triangle, on a band.
            g.polygon("fill", left, top + 2, left + 6, top + 10, left, top + 10)
            g.polygon("fill", left + 8, top - 1, left + 13, top + 10, left + 3, top + 10)
            g.polygon("fill", left + 16, top + 2, left + 16, top + 10, left + 10, top + 10)
            g.rectangle("fill", left, top + 11.5, 16, 2.5)
        end
    end

    ---How it stands, above the board: the coins, the best score, a face for every life, and the level.
    ---@param game table
    ---@param scale number
    local function DrawStats(game, scale)
        local quarter = width / 4
        local best, lives = MARGIN + quarter, MARGIN + 2 * quarter
        view.Picture("coin", "potion", MARGIN + 9, STATS_MIDDLE, 0.62)
        Crown(best + 9, STATS_MIDDLE)
        local shown = game.lives > MOST_FACES and 1 or game.lives
        for i = 1, shown do
            view.Picture("murloc", "murloc", lives + 11 + (i - 1) * FACE_WIDTH, STATS_MIDDLE, 0.72)
        end
        Color("warning")
        Text(tostring(game.score), 15, MARGIN + 24, 14, quarter - 28, "left", scale, view.art, "score")
        Text(tostring(view.best), 15, best + 24, 14, quarter - 28, "left", scale, view.art, "score")
        if shown < game.lives then
            Text("x" .. game.lives, 15, lives + 28, 14, quarter - 32, "left", scale, view.art, "score")
        end
        Text(L.LEVEL:format(game.level), 15, MARGIN + 3 * quarter, 14, quarter, "right", scale, view.art, "score")
    end

    ---Someone: an icon in a ring, or a disc with an eye.
    local function Figure(game, actor, color, image, size, alpha, mirrored)
        local x, y = game:Where(actor)
        if image then
            -- A pack's figures have a shape of their own; the game's icons are cut round, in a ring.
            if not view.art.own then Disc(x, y, Window.RING_SIZE * size, color, alpha) end
            DrawIcon(image, x, y, (view.art.own and Window.RING_SIZE or Window.ICON_SIZE) * size, alpha, mirrored)
            return
        end
        Disc(x, y, 0.9 * size, color, alpha)
        if size == 1 then Disc(x + Maze.DX[actor.dir] * 0.22, y + Maze.DY[actor.dir] * 0.22, 0.25, "background") end
    end

    ---A ring behind somebody in a pack, where nobody has one else.
    local function Halo(game, actor, color, alpha)
        if not view.art.own then return end
        local x, y = game:Where(actor)
        Disc(x, y, Window.RING_SIZE * 1.15, color, 0.6 * alpha)
    end

    ---Who a hunter is, small at its top right and left, as the addon has it. A pack's figures say it themselves.
    ---@param name string the icon it has now
    ---@param face string the one it has when it hunts
    local function DrawBadges(game, hunter, name, face, alpha)
        if view.art.own then return end
        local x, y = game:Where(hunter)
        y = y - Window.BADGE_AWAY
        local function Badge(badge, side)
            local image = Icon(badge, alpha < 1)
            if not image then return end
            Disc(x + side * Window.BADGE_AWAY, y, Window.BADGE_RING, hunter.kind.key, alpha)
            DrawIcon(image, x + side * Window.BADGE_AWAY, y, Window.BADGE_SIZE, alpha)
        end
        local class, race = Window.Badges(hunter, name, face)
        Badge(class, 1)
        Badge(race, -1)
    end

    ---A hunter's face, or else the icon of its class.
    local function Face(hunter, grey)
        local wantsFace = Addon.db.profile.look == "races" or not Addon.Voices.hasClasses or view.art.voices
        local face = wantsFace and Addon.Voices.faces[hunter.number] or nil
        local image = Icon(face, grey)
        if image then return image, face end
        return Icon(hunter.kind.key, grey), hunter.kind.key
    end

    ---@param shown boolean
    function view:SetShown(shown)
        if not shown then love.event.quit() end
    end

    function view:ShowLevel(game, kind)
        self.shows = kind == "demo" and "DEMO" or game.difficulty
        self:SetArt(self.art)
    end

    ---The window's title, in the language of now.
    function view:Title()
        local art = self.art
        local title = Addon.NAME .. " - " .. L[self.shows]
        love.window.setTitle(title .. (art.own and " - " .. art.title or ""))
    end

    -- Who the hunters are drawn from, and the art they were drawn for.
    local ours, castFor = {}, nil
    for _, name in ipairs({ "CLASSES", "RACES", "CREATURES" }) do
        ours[name] = Addon.Voices[name]
    end

    ---Draws who the hunters are; an art can have its own.
    local function Cast()
        for name in pairs(ours) do
            Addon.Voices[name] = (view.art.voices or ours)[name]
        end
        local art = view.art
        if art.Classes then
            art.classes = art.classes or art.Classes(ours.CLASSES)
            Addon.Voices.CLASSES = art.classes
        end
        Addon.Voices.Cast(math.random)
        castFor = view.art
    end
    view.Cast = Cast

    ---@param art table
    function view:SetArt(art)
        self.art = art
        if castFor and castFor ~= art then Cast() end
        -- Whoever was still talking, and the music.
        love.audio.stop()
        self.music = nil
        stones.key = nil
        self:Title()
    end

    function view:OnEvent(event, which)
        if event == "level" then
            if self.art.NextLevel then self.art.NextLevel() end
            Cast()
        end
        if self.art.OnEvent then self.art.OnEvent(event, which) end
        if not self.art.own then
            Addon.Voices.Play(event, which)
        elseif Addon.db.profile.sounds then
            self.art.Event(event)
            powers.Event(event, which)
        end
    end

    ---The murloc's feet, while it moves.
    function view:Walk(game)
        if game.player.cell == self.cell then return end
        self.cell, self.cells = game.player.cell, (self.cells or 0) + 1
        if self.cells % STEP_CELLS == 0 and game:State() == "playing" and Addon.db.profile.sounds then
            self.art.Step(STEP_VOLUME)
        end
    end

    ---One track after another; it waits while it is not wanted, and then goes on where it was.
    ---@param wanted boolean
    function view:PlayMusic(wanted)
        local music = self.music
        if not wanted then
            if music and not self.musicWaits then music:pause() end
            self.musicWaits = true
            return
        end
        if music and self.musicWaits then
            music:play()
        elseif music == nil or music and not music:isPlaying() then
            -- False when there is none, so it is not looked for every frame.
            self.music = self.art.Music() or false
            if self.music then
                self.music:setVolume(MUSIC_VOLUME)
                self.music:play()
            end
        end
        self.musicWaits = false
    end

    ---Only remembers what to draw: LÖVE draws when it is its time.
    function view:Draw(game, best)
        self.game, self.best = game, best
        if not self.art.own then Addon.Voices.Watch(game) end
        if self.art.Watch then self.art.Watch(game) end
        self:Walk(game)
        self:PlayMusic(Addon.db.profile.music and not game.paused)
    end

    ---Stone over a part of the board, in line with the stone next to it.
    ---@param stone table the picture, how light it is, and after how many cells it repeats
    local function DrawStone(stone, x, y, w, h, light)
        local image = stone.image
        local perPixel = image:getWidth() / (stone.cells * CELL)
        light = light * stone.light
        local quad = g.newQuad(x * perPixel, y * perPixel, w * perPixel, h * perPixel, image:getDimensions())
        g.setColor(light, light, light)
        g.draw(image, quad, x, y, 0, 1 / perPixel)
    end

    local function IsWall(x, y)
        return x >= 1 and x <= Maze.WIDTH and y >= 1 and y <= Maze.HEIGHT and Maze.Kind(Maze.Index(x, y)) == "#"
    end

    ---All walls as one shape, this much smaller than their cells.
    local function DrawWalls(inset)
        for cell = 1, Maze.WIDTH * Maze.HEIGHT do
            local x, y = Maze.Position(cell)
            if IsWall(x, y) then
                local left, top = (x - 1) * CELL, (y - 1) * CELL
                g.rectangle("fill", left + inset, top + inset, CELL - 2 * inset, CELL - 2 * inset)
                -- On to the walls next to it, and between four of them.
                for side = -1, 1, 2 do
                    local across = side < 0 and left or left + CELL - inset
                    local down = side < 0 and top or top + CELL - inset
                    if IsWall(x + side, y) then
                        g.rectangle("fill", across, top + inset, inset, CELL - 2 * inset)
                        for other = -1, 1, 2 do
                            if IsWall(x, y + other) and IsWall(x + side, y + other) then
                                g.rectangle("fill", across, other < 0 and top or top + CELL - inset, inset, inset)
                            end
                        end
                    end
                    if IsWall(x, y + side) then g.rectangle("fill", left + inset, down, CELL - 2 * inset, inset) end
                end
            end
        end
    end

    local function DrawStones(wall, floor)
        DrawStone(floor, 0, 0, width, height, FLOOR)
        for cell = 1, Maze.WIDTH * Maze.HEIGHT do
            local x, y = Maze.Position(cell)
            if IsWall(x, y) then
                local left, top = (x - 1) * CELL, (y - 1) * CELL
                -- Its shadow falls on the floor below it.
                if y < Maze.HEIGHT and not IsWall(x, y + 1) then
                    g.setColor(0, 0, 0, 0.5)
                    g.rectangle("fill", left, top + CELL, CELL, CELL / 4)
                end
                DrawStone(wall, left, top, CELL, CELL, 0.85)
                -- Light on the edges above and left, dark on those below and right.
                g.setColor(1, 1, 1, 0.35)
                if not IsWall(x, y - 1) then g.rectangle("fill", left, top, CELL, 1.5) end
                if not IsWall(x - 1, y) then g.rectangle("fill", left, top, 1.5, CELL) end
                g.setColor(0, 0, 0, 0.6)
                if not IsWall(x, y + 1) then g.rectangle("fill", left, top + CELL - 2, CELL, 2) end
                if not IsWall(x + 1, y) then g.rectangle("fill", left + CELL - 2, top, 2, CELL) end
            end
        end
    end

    ---The walls and the floor of a board, once into a picture of its own: they never change.
    ---@return table? canvas nil without the stone for it
    local function Stones(board, scale)
        local key = board .. scale
        if stones.key == key then return stones.canvas end
        stones.key, stones.canvas = key, nil
        local function Stone(part)
            local image, light, cells = view.art.Board(board, part)
            return image and { image = image, light = light or 1, cells = cells or REPEAT }
        end
        local wall, floor = Stone(1), Stone(2)
        local lines = view.art.lines
        if not lines and not (wall and floor) then return end
        local canvas = g.newCanvas(math.ceil(width * scale), math.ceil(height * scale))
        g.push("all")
        g.reset()
        g.setCanvas(canvas)
        g.scale(scale)
        if lines then
            g.clear(0, 0, 0, 1)
            g.setColor(lines)
            DrawWalls(INSET)
            g.setColor(lines[1] * 0.15, lines[2] * 0.15, lines[3] * 0.15)
            DrawWalls(INSET + LINE)
        else
            DrawStones(wall, floor)
        end
        g.pop()
        stones.canvas = canvas
        return canvas
    end

    local function DrawMaze(game, scale)
        local canvas = Stones(Addon.db.profile.board, scale)
        if canvas then
            g.setColor(1, 1, 1)
            g.draw(canvas, 0, 0, 0, 1 / scale)
        end
        if view.art.PaintBoard then view.art.PaintBoard(game, CELL) end
        local coin = Icon("coin")
        for cell = 1, Maze.WIDTH * Maze.HEIGHT do
            local kind = Maze.Kind(cell)
            local x, y = Maze.Position(cell)
            if kind == "#" and not canvas then
                Color("wall")
                g.rectangle("fill", (x - 1) * CELL, (y - 1) * CELL, CELL, CELL)
            elseif kind == "-" then
                Color("door")
                g.rectangle("fill", (x - 1) * CELL, (y - 0.5) * CELL - 2, CELL, 4)
            end
            if game.potions[cell] == "." then
                if coin then
                    DrawIcon(coin, x, y, Window.COIN_SIZE)
                else
                    Disc(x, y, 0.2, "potion")
                end
            end
            if game.potions[cell] == "o" then
                local image = Icon("big")
                if image then
                    DrawIcon(image, x, y, 0.95)
                else
                    Disc(x, y, 0.6, "big")
                end
            end
        end
    end

    local function DrawEveryone(game)
        local player = game.player
        local blink = game.shield < WARNING and math.floor(game.shield * 6) % 2 == 0
        local bite = view.art.own and math.floor(love.timer.getTime() * 2 * BITES) % 2 == 1
        local murloc = bite and Icon("murloc2") or Icon("murloc")
        if game.shield > 0 and not blink or game.shield <= 0 and game.ward then
            local x, y = game:Where(player)
            Disc(x, y, murloc and 1.7 or 1.5, game.shield > 0 and "shield" or "ward", 0.45)
        end
        local power = game.power
        -- It blinks before it goes.
        if power and (power.time > WARNING or math.floor(power.time * 6) % 2 == 1) then
            Figure(game, power, power.kind, Icon(power.kind), POWER_SIZE, 1)
        end
        -- Its icon looks right; up and down it stays as it was.
        if Maze.DX[player.dir] ~= 0 then murlocLooksLeft = player.dir == Maze.LEFT end
        -- Slain, it shrinks away.
        local size = game:State() == "dying" and math.max(1 - game.machine.time, 0.05) or 1
        local hidden = game.vanish > 0 and HIDDEN or 1
        if game.haste > 0 then Halo(game, player, "haste", hidden) end
        Figure(game, player, game.haste > 0 and "haste" or "murloc", murloc, size, hidden, murlocLooksLeft)
        for _, hunter in ipairs(game.hunters) do
            local state = hunter.machine.name
            local isSpirit = state == "spirit"
            local alpha = isSpirit and 0.35 or 1
            local image, face = Face(hunter, isSpirit)
            local name, color = face, isSpirit and state or hunter.kind.key
            if state == "fleeing" then
                name, color = state, blink and "warning" or state
                -- With an art that converts them, they keep their face in another colour.
                image = Icon(view.art.converts and "converted-" .. face or state)
            elseif state == "escape" then
                -- Only the game itself has icons for their spells; a pack's figures have no ring else.
                color = state
                alpha = hunter.kind.key == "rogue" and VANISHED or 1
                image = Icon(hunter.kind.key .. "Escape") or image
                Halo(game, hunter, color, alpha)
            end
            if game.freeze > 0 and not isSpirit then
                color = "freeze"
                Halo(game, hunter, color, alpha)
            end
            Figure(game, hunter, color, image, 1, alpha)
            DrawBadges(game, hunter, name, face, alpha)
        end
    end

    ---The keys that do something now, in lines of keys with their text, made again when that changes.
    local function KeyLines(scale)
        local art = view.art
        if keys.bar == L.BAR and keys.scale == scale and keys.art == art and keys.news == view.news then
            return keys.lines
        end
        local without = art.own and NOT_IN_PACK or {}
        local font = Font(KEY_SIZE, scale)
        local line = { width = 0 }
        local lines = { line }
        for item in (L.BAR .. "  "):gmatch("(.-)  ") do
            local names, text = item:match("^(.-)|(.+)$")
            if not without[names] then
                local isNews = names == "U" and view.news ~= nil
                if isNews then text = L.UPDATE_SHORT:format(view.news) end
                local one = { text = text, caps = {}, switch = SWITCHES[names], isNews = isNews }
                local x = 0
                for name in names:gmatch("%S+") do
                    local cap = { name = name, x = x, width = font:getWidth(name) / scale + 2 * KEY_PAD }
                    one.caps[#one.caps + 1] = cap
                    x = x + cap.width + 2
                end
                one.textX, one.width = x + 2, x + 2 + font:getWidth(text) / scale + 1
                if #line > 0 and line.width + KEY_GAP + one.width > width then
                    line = { width = 0 }
                    lines[#lines + 1] = line
                end
                one.x = #line > 0 and line.width + KEY_GAP or 0
                line.width = one.x + one.width
                line[#line + 1] = one
            end
        end
        keys = { bar = L.BAR, scale = scale, art = art, news = view.news, lines = lines }
        return lines
    end

    ---The keys at the bottom, as keys; faint for what is switched off.
    local function DrawKeys(scale)
        local y = TOP + height + 5
        for _, line in ipairs(KeyLines(scale)) do
            local left = MARGIN + (width - line.width) / 2
            for _, one in ipairs(line) do
                local alpha = one.switch and not Addon.db.profile[one.switch] and 0.35 or 1
                for _, cap in ipairs(one.caps) do
                    local x = left + one.x + cap.x
                    g.setColor(0.35, 0.45, 0.5, alpha)
                    g.rectangle("fill", x, y, cap.width, KEY_LINE - 3, 3)
                    g.setColor(0.13, 0.19, 0.23, alpha)
                    g.rectangle("fill", x + 0.7, y + 0.7, cap.width - 1.4, KEY_LINE - 5.6, 2.5)
                    Color("big", alpha)
                    Text(cap.name, KEY_SIZE, x, y + 1, cap.width, "center", scale)
                end
                Color(one.isNews and "big" or "spirit", alpha)
                Text(one.text, KEY_SIZE, left + one.x + one.textX, y + 1, one.width, "left", scale)
            end
            y = y + KEY_LINE
        end
    end

    ---The whole picture, as large as the window lets it be.
    ---@param covered boolean whether a screen comes over it
    function view:Paint(covered)
        local game = self.game
        local scale, left, top = self:Frame()
        Color("background")
        g.rectangle("fill", 0, 0, g.getDimensions())
        g.push()
        g.translate(left, top)
        g.scale(scale)
        g.push()
        g.translate(MARGIN, TOP)
        DrawMaze(game, scale)
        DrawEveryone(game)
        g.pop()
        DrawStats(game, scale)
        Color("big")
        local message = self.Message(game)
        if self.art.Message then message = self.art.Message(game, message) end
        Text(message, 22, MARGIN, TOP + height / 2 + CELL, width, "center", scale, self.art, "said")
        DrawKeys(scale)
        if self.art.PaintOver and not covered then self.art.PaintOver(self, game) end
        g.pop()
    end

    return view
end
