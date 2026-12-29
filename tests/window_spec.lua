-- The game in its window, on a stand-in for LÖVE.

local FILES = assert(io.open("files.txt")):read("*a")

-- What Windows would say; a spec may say otherwise.
local windows = {
    id = 9,
    Font = function(file)
        return file
    end,
}
function windows.Language()
    return windows.id
end
package.loaded["src.windows"] = windows

local function LoadAddon()
    return dofile("murgulp/tools/load.lua")(function(file)
        return loadfile("murgulp/" .. file)
    end)
end

---A stand-in for the parts of LÖVE the game uses; `files` is what is saved.
local function FakeLove(files)
    local love = {
        texts = {},
        circles = 0,
        images = {},
        played = {},
        canvases = 0,
        places = {},
        moves = {},
        quits = 0,
        files = files or {},
        time = 0,
    }
    love.graphics = setmetatable({
        getDimensions = function()
            return 900, 700
        end,
        newFont = function(size, pixels)
            return {
                getHeight = function()
                    return pixels or size
                end,
                getWrap = function(_, text)
                    return 0, { text }
                end,
                getWidth = function(_, text)
                    return 6 * #text
                end,
                setFallbacks = function() end,
            }
        end,
        circle = function()
            love.circles = love.circles + 1
        end,
        newImage = function(data)
            return {
                data = data.data or data,
                setFilter = function() end,
                setWrap = function() end,
                getWidth = function()
                    return data.width or 64
                end,
                getDimensions = function()
                    return data.width or 64, data.height or 64
                end,
            }
        end,
        newCanvas = function()
            love.canvases = love.canvases + 1
            return { data = "canvas" }
        end,
        draw = function(image)
            love.images[#love.images + 1] = image.data
        end,
        translate = function(x, y)
            love.moves[#love.moves + 1] = { x, y }
        end,
        scale = function(scale)
            love.scale = scale
        end,
        printf = function(text, x, y)
            love.texts[#love.texts + 1] = text
            love.places[text] = { x, y }
        end,
    }, {
        __index = function()
            return function() end
        end,
    })
    love.window = {
        setTitle = function(title)
            love.title = title
        end,
        setFullscreen = function(fullscreen)
            love.fullscreen = fullscreen
        end,
    }
    love.timer = {
        getTime = function()
            return love.time
        end,
    }
    love.image = {
        newImageData = function(width, height)
            -- One number for a side, a text for the bytes of a picture.
            if type(width) == "string" then
                if width == "rubbish" then error("not a picture") end
                return { data = width }
            end
            local data = { width = width, height = height, pixels = {} }
            function data:setPixel(x, y, r, g, b, a)
                self.pixels[y * width + x] = { r, g, b, a }
            end
            return data
        end,
    }
    love.audio = {
        newSource = function(data, kind)
            local source = { data = data, playing = false }
            function source.stop()
                source.playing = false
            end
            source.pause = source.stop
            source.setVolume = source.stop
            source.setLooping = source.stop
            function source.isPlaying()
                return source.playing
            end
            function source.play()
                source.playing = true
                if kind == "static" then love.played[#love.played + 1] = data end
            end
            if kind == "stream" then
                love.music = source
                love.tracks = (love.tracks or 0) + 1
            end
            return source
        end,
    }
    love.keyboard = {
        isDown = function()
            return love.alt == true
        end,
    }
    love.system = {
        openURL = function(url)
            love.opened = url
        end,
    }
    love.event = {
        quit = function()
            love.quits = love.quits + 1
        end,
    }
    love.filesystem = {
        read = function(name)
            return name == "files.txt" and FILES or love.files[name]
        end,
        load = loadfile,
        createDirectory = function() end,
        mount = function(path)
            love.mounted = path
            return true
        end,
        unmount = function()
            love.mounted = nil
        end,
        write = function(name, text)
            love.files[name] = text
            return true
        end,
        newFileData = function(data)
            return data
        end,
        getDirectoryItems = function(folder)
            local names, seen = {}, {}
            for path in pairs(love.files) do
                local name = path:match("^" .. folder .. "/([^/]+)/")
                if name and not seen[name] then
                    seen[name] = true
                    names[#names + 1] = name
                end
            end
            table.sort(names)
            return names
        end,
    }
    function love.says(text)
        for _, said in ipairs(love.texts) do
            if tostring(said):find(text, 1, true) then return true end
        end
        return false
    end
    return love
end

---@param files table<string, string>? what is saved
---@param art table<string, string>? the fetched files
---@return table love with the game started in it, by someone who has read the welcome
local function start(files, art, ...)
    files = files or {}
    files["settings.txt"] = files["settings.txt"] or "welcomed true"
    if not files["settings.txt"]:find("welcomed") then
        files["settings.txt"] = files["settings.txt"] .. "\nwelcomed true"
    end
    local love = FakeLove(files)
    local disk = {
        open = function(path)
            local data = (art or {})[path:match("^%.art/(%d+)$")]
            return data
                and {
                    read = function()
                        return data
                    end,
                    close = function() end,
                }
        end,
    }
    local env = setmetatable({ love = love, io = disk }, { __index = _G })
    setfenv(assert(loadfile("main.lua")), env)()
    love.load({ ... })
    return love
end

local function run(love, seconds)
    for _ = 1, seconds * 20 do
        love.time = love.time + 0.05
        love.update(0.05)
    end
    love.texts, love.circles, love.images = {}, 0, {}
    love.draw()
end

local function int(n)
    return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256)
end

---A picture as the game keeps it, 4 by 4, with its pixels right after the header.
local function blp(encoding, alphaSize, format, pixels)
    local header = "BLP2" .. int(1) .. string.char(encoding, alphaSize, format, 0) .. int(4) .. int(4)
    header = header .. int(148) .. int(0):rep(15) .. int(#pixels) .. int(0):rep(15)
    return header .. pixels
end

-- Red and blue in 5, 6 and 5 bits; the first row red, blue and the two between, the others red.
local DXT = "\0\248\31\0" .. string.char(228, 0, 0, 0)
local PLAIN = blp(3, 8, 8, ("\10\20\30\255"):rep(16))

describe("the game's pictures", function()
    local Read = require("src.blp")

    it("are read when they are compressed, with their transparency", function()
        local picture = Read(blp(2, 0, 0, DXT))
        assert.are.same({ 4, 4 }, { picture.width, picture.height })
        assert.are.same({ 1, 0, 0, 1 }, { picture.at(0, 0) })
        assert.are.same({ 0, 0, 1, 1 }, { picture.at(1, 0) })
        local r, _, b = picture.at(2, 0)
        assert.is_true(math.abs(r - 2 / 3) < 0.01 and math.abs(b - 1 / 3) < 0.01)
        -- Four bits each of transparency before the colours.
        local seen = Read(blp(2, 8, 1, string.char(240) .. ("\0"):rep(7) .. DXT))
        assert.are.equal(0, (select(4, seen.at(0, 0))))
        assert.are.equal(1, (select(4, seen.at(1, 0))))
        -- Or two of them, 255 and 0, and three bits each for a mix: the second, the first, 6/7 of it.
        local mixed = Read(blp(2, 8, 7, "\255\0" .. string.char(129) .. ("\0"):rep(5) .. DXT))
        assert.are.equal(0, (select(4, mixed.at(0, 0))))
        assert.are.equal(1, (select(4, mixed.at(1, 0))))
        assert.is_true(math.abs(select(4, mixed.at(2, 0)) - 6 / 7) < 0.01)
        -- With the lower one first, the last two are nothing and all.
        local ends = Read(blp(2, 8, 7, "\0\255" .. string.char(62) .. ("\0"):rep(5) .. DXT))
        assert.are.equal(0, (select(4, ends.at(0, 0))))
        assert.are.equal(1, (select(4, ends.at(1, 0))))
    end)

    it("are read when they are not", function()
        local r, g, b, a = Read(PLAIN).at(3, 3)
        assert.are.same({ 30, 20, 10, 255 }, { r * 255, g * 255, b * 255, a * 255 })
    end)

    it("are nothing when they are something else", function()
        assert.is_nil(Read("<html>"))
        assert.is_nil(Read(blp(2, 8, 9, DXT)))
        assert.is_nil(Read(PLAIN:sub(1, 160)))
    end)
end)

describe("the desktop game", function()
    it("draws the maze with everyone in it, and says how it stands", function()
        local love = start()
        run(love, 0.5)
        assert.is_true(love.circles > 150)
        for _, text in ipairs({ "Score 0", "Lives 3", "Level 1", "Mrglglgl!" }) do
            assert.is_true(love.says(text), text)
        end
        assert.is_truthy(love.title:find("Normal", 1, true))
    end)

    it("moves on the arrows and on WASD, and pauses", function()
        local love = start()
        love.keypressed("left")
        run(love, 3)
        assert.is_false(love.says("Score 0"))
        love.keypressed("p")
        run(love, 0.1)
        assert.is_true(love.says("Paused"))
        love.keypressed("p")
        love.keypressed("d")
        run(love, 0.1)
        assert.is_false(love.says("Paused"))
    end)

    it("pauses when another window gets the keys, and stays paused", function()
        local love = start()
        love.focus(false)
        run(love, 0.1)
        assert.is_true(love.says("Paused"))
        love.focus(true)
        run(love, 0.1)
        assert.is_true(love.says("Paused"))
    end)

    it("takes the difficulty from its keys and from the command line, and begins at once", function()
        local love = start(nil, nil, "hard")
        assert.is_truthy(love.title:find("Hard", 1, true))
        love.keypressed("1")
        assert.is_truthy(love.title:find("Easy", 1, true))
        run(love, 0.1)
        assert.is_false(love.says("Paused"))
    end)

    it("plays by itself with Tab, until Tab again", function()
        local love = start()
        love.keypressed("tab")
        assert.is_truthy(love.title:find("demo", 1, true))
        run(love, 5)
        assert.is_false(love.says("Score 0"))
        love.focus(false)
        run(love, 0.1)
        assert.is_false(love.says("Paused"))
        love.keypressed("tab")
        run(love, 0.1)
        assert.is_true(love.says("Score 0"))
        assert.is_truthy(start(nil, nil, "demo").title:find("demo", 1, true))
    end)

    it("keeps the best scores and their games", function()
        local love = start()
        love.keypressed("left")
        run(love, 4)
        love.keypressed("escape")
        assert.are.equal(1, love.quits)
        love.quit()
        local again = start(love.files)
        run(again, 0.1)
        assert.is_true(again.says("Score 0"))
        assert.is_false(again.says("Best 0"))
        local text = love.files["scores.txt"]
        again.quit()
        assert.are.equal(text, love.files["scores.txt"])
    end)

    it("starts at nothing when the saved scores are damaged", function()
        local love = start({ ["scores.txt"] = "rubbish\nnormal x 1 1 1 a\nnightmare 5 5 1 1 a" })
        run(love, 0.1)
        assert.is_true(love.says("Best 0"))
    end)
end)

describe("the welcome", function()
    after_each(function()
        windows.id = 9
    end)

    local function first(id)
        windows.id = id or 9
        local love = start({ ["settings.txt"] = "welcomed false" })
        run(love, 0.5)
        return love
    end

    it("is there at the first start, while the game waits, and not again", function()
        local love = first()
        assert.is_true(love.says("Welcome to Murgulp"))
        assert.is_true(love.says("Drag your World of Warcraft folder"))
        assert.is_true(love.says("Score 0"))
        run(love, 5)
        assert.is_true(love.says("Mrglglgl!"))
        love.keypressed("return")
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Murgulp"))
        assert.is_false(love.says("Paused"))
        -- Saved at once, not only when the game is left well.
        local again = start(love.files)
        run(again, 0.1)
        assert.is_false(again.says("Welcome to Murgulp"))
        again.keypressed("h")
        run(again, 0.1)
        assert.is_true(again.says("Welcome to Murgulp"))
        again.keypressed("h")
        run(again, 0.1)
        assert.is_false(again.says("Welcome to Murgulp"))
    end)

    it("starts the game on a click too, and goes on to the themes on T", function()
        local love = first()
        local at = love.places["Enter to start"]
        local scale, left, top = love.scale, love.moves[#love.moves][1], love.moves[#love.moves][2]
        love.mousepressed(left + (at[1] + 5) * scale, top + (at[2] + 5) * scale)
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Murgulp"))
        love = first()
        love.keypressed("t")
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Murgulp"))
        assert.is_true(love.says("Theme"))
    end)

    it("does not come before a demo", function()
        local love = start({ ["settings.txt"] = "welcomed false" }, nil, "demo")
        run(love, 1)
        assert.is_false(love.says("Welcome to Murgulp"))
    end)

    it("is in the language of Windows, or in the one the player chooses, as is the game", function()
        local love = first(19)
        assert.is_true(love.says("Welkom bij Murgulp"))
        assert.is_true(love.says("Levens 3"))
        assert.is_truthy(love.title:find("Normaal", 1, true))
        love.keypressed("right")
        run(love, 0.1)
        assert.is_true(love.says("Willkommen bei Murgulp"))
        assert.is_true(love.says("Leben 3"))
        assert.is_truthy(love.title:find("Normal", 1, true))
        love.keypressed("return")
        local again = start(love.files)
        run(again, 0.1)
        assert.is_true(again.says("Leben 3"))
        -- One it does not have.
        assert.is_true(first(1).says("Welcome to Murgulp"))
    end)

    it("has every text in every language", function()
        local english = dofile("locales/en.lua")
        for _, code in ipairs({ "nl", "de", "es", "fr", "ru", "ko" }) do
            local texts = dofile("locales/" .. code .. ".lua")
            for key in pairs(english) do
                assert.is_string(texts[key], code .. " lacks " .. key)
            end
            assert.are.equal(select(2, english.BAR:gsub("|", "")), select(2, texts.BAR:gsub("|", "")), code)
        end
        -- The addon has no Dutch, so all the window says of it is here.
        local L, dutch = LoadAddon().L, dofile("locales/nl.lua")
        for _, key in ipairs({ "easy", "hard", "BEST", "LIVES", "CLEARED", "PAUSED", "OVER", "DEMO" }) do
            assert.are_not.equal(L[key], dutch[key])
        end
        for _, key in ipairs({ "normal", "SCORE", "BEST", "LIVES", "LEVEL", "READY", "CLEARED" }) do
            assert.are.equal(L[key]:match("%%%a"), dutch[key]:match("%%%a"), key)
        end
    end)

    it("offers no language whose letters this computer lacks", function()
        local Font = windows.Font
        windows.Font = function() end
        local love = first(18)
        windows.Font = Font
        assert.is_true(love.says("Welcome to Murgulp"))
        assert.is_true(love.says("Nederlands"))
        assert.is_false(love.says("한국어"))
    end)
end)

describe("the window", function()
    it("shows the keys as keys, but not those that do nothing in this theme", function()
        local love = start()
        run(love, 0.1)
        for _, text in ipairs({ "WASD", "move", "F11", "full screen", "board", "foes" }) do
            assert.is_true(love.says(text), text)
        end
        assert.is_false(love.says("|"))
        love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        run(love, 0.1)
        assert.is_true(love.says("full screen"))
        assert.is_false(love.says("foes"))
    end)

    it("fills the screen on F11 or Alt+Enter, and the next time too", function()
        local love = start()
        love.keypressed("f11")
        assert.is_true(love.fullscreen)
        love.quit()
        local again = start(love.files)
        assert.is_true(again.fullscreen)
        again.alt = true
        again.keypressed("return")
        assert.is_false(again.fullscreen)
    end)
end)

describe("the desktop game with the game's own files", function()
    ---Every file of files.txt: the icons a picture, the sounds their number.
    local function art()
        local all = {}
        for line in io.lines("files.txt") do
            local kind, rest = line:match("^(%l+) %S+ (.+)$")
            for id in (rest or ""):gmatch("%d+") do
                all[id] = (kind == "icon" or kind == "board") and PLAIN or id
                if kind == "icon" then break end
            end
        end
        return all
    end

    it("knows a file for every sound and every icon the window has", function()
        local Addon = LoadAddon()
        local text = "\n" .. assert(io.open("files.txt")):read("*a")
        for name in pairs(Addon.WindowView.ICONS) do
            assert.is_truthy(text:find("\nicon " .. name .. " %d"), name)
        end
        for creature, voice in pairs(Addon.Voices.CREATURES) do
            for what, kit in pairs(voice) do
                if what ~= "name" then assert.is_truthy(text:find("\nsound " .. kit .. " %d"), creature .. what) end
            end
        end
        for race, voices in pairs(Addon.Voices.RACES) do
            for _, voice in ipairs(voices) do
                for _, kit in pairs(voice) do
                    assert.is_truthy(text:find("\nsound " .. kit .. " %d"), race .. kit)
                end
            end
        end
    end)

    it("has a board of stone, B for the next, drawn once each", function()
        local love = start(nil, art())
        run(love, 0.1)
        run(love, 0.1)
        assert.are.equal("canvas", love.images[1])
        assert.are.equal(1, love.canvases)
        for _ = 1, 3 do
            love.keypressed("b")
            run(love, 0.1)
        end
        assert.are.equal(4, love.canvases)
        -- The fifth is the plain one.
        love.keypressed("b")
        love.keypressed("l")
        run(love, 0.1)
        assert.are.equal(9, #love.images)
        love.keypressed("b")
        run(love, 0.1)
        assert.are.equal(5, love.canvases)
    end)

    it("shows faces, the classes' icons or discs, as L has it", function()
        local love = start(nil, art())
        for _ = 1, 4 do
            love.keypressed("b")
        end
        run(love, 0.1)
        -- The murloc, four hunters and four shields, and the class beside each face.
        assert.is_true(#love.images > 9)
        love.keypressed("l")
        run(love, 0.1)
        assert.are.equal(9, #love.images)
        love.keypressed("l")
        run(love, 0.1)
        assert.are.equal(0, #love.images)
        love.keypressed("l")
        run(love, 0.1)
        assert.is_true(#love.images > 9)
    end)

    it("plays the sounds, the late ones too, unless M silenced them", function()
        local love = start(nil, art())
        -- Standing still it is slain before long.
        run(love, 30)
        assert.is_true(#love.played >= 2)
        local heard = {}
        for _, id in ipairs(love.played) do
            heard[id] = true
        end
        assert.is_true(heard["555995"])
        local silent = start(nil, art())
        silent.keypressed("m")
        -- The cry it began with.
        silent.played = {}
        run(silent, 30)
        assert.are.equal(0, #silent.played)
        silent.quit()
        silent = start(silent.files, art())
        assert.are.equal(0, #silent.played)
    end)

    it("has music, that waits with the game and goes on after a track", function()
        local love = start(nil, art())
        run(love, 0.1)
        assert.is_true(love.music.playing)
        love.keypressed("p")
        run(love, 0.1)
        assert.is_false(love.music.playing)
        love.keypressed("p")
        run(love, 0.1)
        assert.is_true(love.music.playing)
        assert.are.equal(1, love.tracks)
        local first = love.music.data
        love.music.playing = false
        run(love, 0.1)
        assert.are.equal(2, love.tracks)
        assert.are_not.equal(first, love.music.data)
        love.keypressed("n")
        run(love, 0.1)
        assert.is_false(love.music.playing)
    end)

    it("lets the murloc's feet be heard as it moves, not when it stands still", function()
        local feet = { ["540184"] = true, ["540103"] = true, ["540165"] = true, ["540098"] = true }
        local function steps(love)
            local count = 0
            for _, id in ipairs(love.played) do
                if feet[id] then count = count + 1 end
            end
            return count
        end
        local love = start(nil, art())
        love.keypressed("left")
        run(love, 4)
        local heard = steps(love)
        assert.is_true(heard >= 2)
        love.keypressed("p")
        run(love, 2)
        assert.are.equal(heard, steps(love))
    end)

    it("remembers the look, the board and the sounds", function()
        local love = start(nil, art())
        for _, key in ipairs({ "l", "b", "f", "m", "n" }) do
            love.keypressed(key)
        end
        love.quit()
        assert.are.equal(
            "look classes\nboard sunkentemple\nfoes creatures\nsounds false\nmusic false\nfullscreen false\nwelcomed true\nlanguage en",
            love.files["settings.txt"]
        )
        local again = start(love.files, art())
        run(again, 30)
        assert.are.equal(0, #again.played)
        assert.is_nil(again.music)
        again.quit()
        assert.are.equal(love.files["settings.txt"], again.files["settings.txt"])
        -- What it does not know stays as it was.
        local odd = start({ ["settings.txt"] = "look upside\nboard moon\nsounds perhaps\nrubbish" }, art())
        odd.quit()
        assert.are.equal(
            "look races\nboard blackfathom\nfoes adventurers\nsounds true\nmusic true\nfullscreen false\nwelcomed true\nlanguage en",
            odd.files["settings.txt"]
        )
    end)

    it("has creatures for adventurers after F, at once", function()
        local love = start(nil, art())
        love.keypressed("l")
        love.keypressed("f")
        run(love, 0.1)
        run(love, 0.1)
        assert.are.equal(10, #love.images)
    end)

    it("does without a file that is missing or damaged", function()
        local some = art()
        some["134169"], some["626008"], some["555995"] = "<html>", nil, nil
        local love = start(nil, some)
        love.keypressed("l")
        run(love, 0.1)
        run(love, 0.1)
        -- The board, three hunters and four big potions.
        assert.are.equal(8, #love.images)
        run(love, 30)
    end)
end)

describe("a folder dragged onto the window", function()
    local casc = package.loaded["src.casc"]
    after_each(function()
        package.loaded["src.casc"], package.loaded["src.take"] = casc, nil
    end)

    ---An installed game that has these files.
    local function installed(files)
        package.loaded["src.take"] = nil
        package.loaded["src.casc"] = function(_, _, list)
            if not files then return nil, "nothing there" end
            list("Data/data")
            return function(ids, found)
                for id, data in pairs(files) do
                    if ids[id] then found(id, data) end
                end
            end
        end
    end

    local function drop(love)
        love.directorydropped("D:\\Games\\World of Warcraft")
        -- It says what it does before the window stands still for it.
        love.texts = {}
        love.draw()
        assert.is_true(love.says("One moment"))
        run(love, 0.1)
    end

    it("gives the theme World of Warcraft, which is there the next time too", function()
        installed({ [134169] = PLAIN, [1] = "not asked for" })
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        love.keypressed("t")
        run(love, 0.1)
        assert.is_true(love.says("Drag your World of Warcraft folder"))
        drop(love)
        assert.is_falsy(love.title:find("Coral Reef", 1, true))
        assert.is_true(love.says("World of Warcraft"))
        assert.is_true(love.says("Coral Reef"))
        assert.is_false(love.says("Drag your World of Warcraft folder"))
        -- Dragging went by way of another window, which pauses; Enter plays on all the same.
        love.focus(false)
        love.keypressed("return")
        run(love, 0.1)
        assert.is_false(love.says("Paused"))
        assert.are.equal(PLAIN, love.files["art/134169"])
        assert.is_nil(love.files["art/1"])
        assert.is_nil(love.mounted)
        drop(love)
        local count = 0
        for _, text in ipairs(love.texts) do
            if text == "World of Warcraft" then count = count + 1 end
        end
        assert.are.equal(1, count)
        love.quit()
        assert.is_falsy(start(love.files).title:find("Coral Reef", 1, true))
    end)

    it("takes the place of the plain discs when there is no other theme", function()
        installed({ [134169] = PLAIN })
        local love = start()
        drop(love)
        assert.is_true(love.says("World of Warcraft"))
        assert.is_false(love.says("Plain discs"))
    end)

    it("says so when it is another folder, and leaves the theme as it was", function()
        installed(nil)
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        drop(love)
        assert.is_true(love.says("not found in that folder"))
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
        love.keypressed("escape")
        love.keypressed("t")
        run(love, 0.1)
        assert.is_true(love.says("Drag your World of Warcraft folder"))
    end)
end)

describe("the desktop game with a pack of someone's own", function()
    local function packs()
        return {
            ["packs/reef/theme.txt"] = "name Coral Reef\r\n"
                .. "credit Fish and coral | Someone | CC0 | https://example.com/fish\r\ncredit half a line\r\n",
            ["packs/reef/murloc.png"] = "fish",
            ["packs/reef/warrior.png"] = "crab",
            ["packs/reef/wall.png"] = "coral",
            ["packs/reef/floor.png"] = "sand",
            ["packs/reef/shield.ogg"] = "bubble",
            ["packs/reef/death.wav"] = "bye",
            ["packs/reef/music.mp3"] = "song",
            ["packs/reef/step.ogg"] = "splash",
            ["packs/torn/murloc.png"] = "rubbish",
        }
    end

    local function has(list, sought)
        for _, item in ipairs(list) do
            if item == sought then return true end
        end
        return false
    end

    it("takes its pictures and sounds, and discs for what it lacks", function()
        local love = start(packs())
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
        run(love, 0.1)
        run(love, 0.1)
        assert.is_true(has(love.images, "canvas"))
        assert.is_true(has(love.images, "fish"))
        assert.is_true(has(love.images, "crab"))
        assert.are.equal(3, #love.images)
        run(love, 30)
        assert.is_true(has(love.played, "bye"))
        assert.are.equal("song", love.music.data)
        love.keypressed("left")
        run(love, 4)
        assert.is_true(has(love.played, "splash"))
    end)

    it("has a screen of themes on T, which shows each at once while the game waits", function()
        local love = start(packs(), { ["134169"] = PLAIN })
        assert.is_falsy(love.title:find("Coral Reef", 1, true))
        love.keypressed("left")
        run(love, 1)
        love.keypressed("t")
        run(love, 0.1)
        for _, text in ipairs({ "World of Warcraft", "Coral Reef", "torn" }) do
            assert.is_true(love.says(text), text)
        end
        love.keypressed("down")
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
        run(love, 1)
        assert.is_true(love.music.playing)
        local score = love.texts[1]
        run(love, 2)
        assert.are.equal(score, love.texts[1])
        -- A key of the game does nothing here.
        love.keypressed("2")
        love.keypressed("up")
        love.keypressed("up")
        assert.is_truthy(love.title:find("torn", 1, true))
        run(love, 0.1)
        assert.are.equal(0, #love.images)
        love.keypressed("escape")
        assert.are.equal(0, love.quits)
        run(love, 2)
        assert.is_false(love.says("Coral Reef"))
        assert.are_not.equal(score, love.texts[1])
    end)

    it("says who made a theme, with links to click", function()
        local love = start(packs())
        love.mousepressed(1, 1, 1)
        love.keypressed("t")
        run(love, 0.1)
        assert.is_true(love.says("Fish and coral: Someone (CC0)"))
        assert.is_false(love.says("half a line"))
        local function click(text)
            local place, move = love.places[text], love.moves[1]
            love.mousepressed(move[1] + (place[1] + 5) * love.scale, move[2] + (place[2] + 5) * love.scale, 1)
        end
        click("https://example.com/fish")
        assert.are.equal("https://example.com/fish", love.opened)
        click("torn")
        assert.is_truthy(love.title:find("torn", 1, true))
        love.mousepressed(1, 1, 1)
        love.keypressed("t")
        run(love, 0.1)
        assert.is_false(love.says("Coral Reef"))
    end)

    it("remembers the theme, and does without one that is gone", function()
        local love = start(packs(), { ["134169"] = PLAIN })
        love.keypressed("t")
        love.keypressed("down")
        love.quit()
        assert.is_truthy(start(love.files, { ["134169"] = PLAIN }).title:find("Coral Reef", 1, true))
        local files = { ["settings.txt"] = love.files["settings.txt"] }
        assert.is_falsy(start(files, { ["134169"] = PLAIN }).title:find("Coral Reef", 1, true))
    end)

    it("can have walls of lines, and a second picture of the murloc for its mouth", function()
        local love = start({
            ["packs/neon/theme.txt"] = "name Neon\nlines 0 0 255",
            ["packs/neon/murloc.png"] = "open",
            ["packs/neon/murloc2.png"] = "shut",
        })
        run(love, 0.1)
        assert.is_true(has(love.images, "canvas"))
        local seen = {}
        for _ = 1, 10 do
            run(love, 0.05)
            seen[love.images[2]] = true
        end
        assert.are.same({ open = true, shut = true }, seen)
    end)

    it("lets the sound of swallowing end before it begins again", function()
        local files = packs()
        files["packs/reef/potion.ogg"] = "gulp"
        local love = start(files)
        love.keypressed("left")
        run(love, 4)
        local count = 0
        for _, sound in ipairs(love.played) do
            if sound == "gulp" then count = count + 1 end
        end
        assert.are.equal(1, count)
    end)

    it("has plain discs when there is nothing else", function()
        local love = start()
        local title = love.title
        love.keypressed("t")
        love.keypressed("down")
        run(love, 0.1)
        assert.is_true(love.says("Plain discs"))
        assert.are.equal(title, love.title)
    end)
end)

describe("the themes in the repository", function()
    for _, name in ipairs({ "arcade", "dungeoncrawl", "kenney" }) do
        it("say who made them, and lack nothing: " .. name, function()
            local folder = "packs/" .. name .. "/"
            local function has(file)
                local handle = io.open(folder .. file, "rb")
                return handle and handle:close() and true or false
            end
            for _, picture in ipairs({ "murloc", "warrior", "rogue", "hunter", "mage", "fleeing", "coin", "big" }) do
                assert.is_true(has(picture .. ".png"), picture)
            end
            local events = { "potion", "shield", "shieldEnd", "slay", "death", "level", "cleared", "extraLife", "over" }
            events[#events + 1] = "music"
            for _, sound in ipairs(events) do
                assert.is_true(has(sound .. ".wav") or has(sound .. ".ogg"), sound)
            end
            local text = assert(io.open(folder .. "theme.txt")):read("*a")
            assert.is_truthy(text:find("^name %S"))
            local credits = 0
            for line in text:gmatch("credit [^\n]+") do
                assert.is_truthy(line:find("^credit [^|]+ | [^|]+ | [^|]+ | https://%S+$"), line)
                credits = credits + 1
            end
            assert.is_true(credits > 0)
        end)
    end
end)
