-- The game in its window, on a stand-in for LÖVE.

local LISTS = {}
for _, name in ipairs({
    "files.txt",
    "diablo2.txt",
    "aoe2.txt",
    "duke3d.txt",
    "ra2.txt",
    "dk2.txt",
    "warcraft3.txt",
    "tibsun.txt",
    "generals.txt",
}) do
    local file = assert(io.open(name))
    LISTS[name] = file:read("*a")
    file:close()
end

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
function windows.IsFile(path)
    return windows.isInstalled and path == "C:/Games/uninstall.exe"
end
function windows.Run(path, words)
    windows.ran = path .. " " .. words
    return not windows.refuses
end
package.loaded["src.windows"] = windows

local function LoadAddon()
    return dofile("murgulp/tools/load.lua")(function(file)
        return loadfile("murgulp/" .. file)
    end)
end

---The score or the best one, beside its picture at the top, as it was last drawn.
---@param love table
---@param which "score"|"best"
---@return string?
local function Stat(love, which)
    for i = #love.prints, 1, -1 do
        local one = love.prints[i]
        if one.text:find("^%d+$") and one.y < 40 and (one.x < 100) == (which == "score") then return one.text end
    end
end

---A stand-in for the parts of LÖVE the game uses; `files` is what is saved.
local function FakeLove(files)
    local love = {
        texts = {},
        prints = {},
        circles = 0,
        images = {},
        played = {},
        sources = {},
        canvases = 0,
        places = {},
        fonts = {},
        moves = {},
        quits = 0,
        files = files or {},
        time = 0,
    }
    love.graphics = setmetatable({
        getDimensions = function()
            return 900, 700
        end,
        newQuad = function(...)
            return { ... }
        end,
        newFont = function(size, pixels)
            if size == "rubbish" then error("no font") end
            return {
                data = pixels and size or nil,
                pixels = pixels or size,
                getAscent = function()
                    return pixels or size
                end,
                hasGlyphs = function(_, text)
                    return not text:find("[\128-\255]")
                end,
                getLineHeight = function()
                    return 1
                end,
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
        setFont = function(font)
            love.font = font
        end,
        getFont = function()
            return love.font
        end,
        getColor = function()
            return unpack(love.rgb or { 1, 1, 1 })
        end,
        setColor = function(r, green, b)
            love.rgb = type(r) == "table" and r or { r, green, b }
            love.color = ("%s %s %s"):format(tostring(r), tostring(green), tostring(b))
        end,
        newShader = function()
            local shader = { sent = {} }
            function shader.send(self, name, value)
                self.sent[name] = value
            end
            return shader
        end,
        setShader = function(shader)
            love.shader = shader
        end,
        circle = function()
            love.circles = love.circles + 1
            -- The colour of who saves itself from the shield.
            if love.color == "1 0.5 0.1" then love.escapes = (love.escapes or 0) + 1 end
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
            return {
                data = "canvas",
                newImageData = function()
                    return {
                        data = "item",
                        getWidth = function()
                            return 64
                        end,
                        mapPixel = function() end,
                    }
                end,
            }
        end,
        draw = function(image)
            love.images[#love.images + 1] = image.data
        end,
        transformPoint = function(x, y)
            return x, y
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
            love.prints[#love.prints + 1] =
                { text = text, x = x, y = y, color = love.color, dark = love.shader and love.shader.sent.dark }
            love.fonts[text] = love.font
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
        hasFocus = function()
            return not love.away
        end,
    }
    love.timer = {
        getTime = function()
            return love.time
        end,
    }
    love.image = {
        newImageData = function(width, height, _, bytes)
            if bytes and #bytes ~= width * height * 4 then error("not so many pixels") end
            -- One number for a side, a text for the bytes of a picture.
            if type(width) == "string" then
                if width == "rubbish" then error("not a picture") end
                local file = { data = width }
                function file:mapPixel(change)
                    self.data = width .. (" %.2f %.2f %.2f"):format(change(0, 0, 1, 1, 1, 1))
                end
                return file
            end
            local data = { width = width, height = height, pixels = {} }
            function data.getPixel()
                return 1, 0.5, 0.25, 1
            end
            function data.getWidth()
                return width
            end
            function data:paste(from)
                self.data = "portrait"
                self.from = from
            end
            -- Two pixels say enough: one with the player's colour, and one without.
            function data:mapPixel(change)
                self.data = "portrait"
                    .. (" %.2f %.2f %.2f"):format(change(width / 2, height / 2, 1, 1, 1, 0))
                    .. (" %.2f"):format((change(width / 2, height / 2, 0.5, 1, 1, 1)))
            end
            function data:setPixel(x, y, r, g, b, a)
                self.pixels[y * width + x] = { r, g, b, a }
            end
            return data
        end,
        newCompressedData = function(data)
            if data:find("rubbish", 1, true) then error("not a picture") end
            return { data = data }
        end,
    }
    love.audio = {
        stop = function()
            for _, source in pairs(love.sources) do
                source.stop()
            end
        end,
        newSource = function(data, kind)
            if data == "rubbish" then error("not a sound") end
            local source = { data = data, playing = false }
            function source.stop()
                source.playing = false
            end
            source.pause = source.stop
            local volume = 1
            function source.setVolume(_, wanted)
                volume = wanted
            end
            function source.getVolume()
                return volume
            end
            source.setLooping = source.stop
            function source.isPlaying()
                return source.playing
            end
            function source.play()
                source.playing = true
                if kind == "static" then love.played[#love.played + 1] = data end
            end
            love.sources[data] = source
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
    love.thread = {
        newChannel = function()
            local channel = {}
            function channel:push(data)
                self.data = data
            end
            function channel:pop()
                local data = self.data
                self.data = nil
                return data
            end
            return channel
        end,
        newThread = function(file)
            return {
                start = function(_, ...)
                    -- No spec asks the internet something.
                    if file == "src/fetch.lua" then
                        love.asked = { ... }
                        return
                    end
                    love.threads = (love.threads or 0) + 1
                    loadfile(file)(...)
                end,
            }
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
            return LISTS[name] or love.files[name]
        end,
        load = loadfile,
        createDirectory = function() end,
        getSourceBaseDirectory = function()
            return "C:/Games"
        end,
        getSaveDirectory = function()
            return "C:/Saved"
        end,
        remove = function(name)
            love.files[name] = nil
        end,
        getInfo = function(name)
            return love.files[name] and {} or nil
        end,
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
                local name = path:match("^" .. folder .. "/([^/]+)")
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
    -- What is missing of the games was said before.
    if not files["settings.txt"]:find("asked") then files["settings.txt"] = files["settings.txt"] .. "\nasked 9999" end
    local love = FakeLove(files)
    local disk = {
        open = function(path)
            local data = (art or {})[path:match("^%.art/(.+)$")]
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
    -- What runs the game is its own; here it is handed out.
    local file = assert(io.open("main.lua"))
    love.controller, love.voices = setfenv(
        assert(
            loadstring(
                file:read("*a") .. "\nreturn function() return controller end, function() return Addon.Voices end",
                "@main.lua"
            )
        ),
        env
    )()
    file:close()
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
local function blp(encoding, alphaSize, format, pixels, width)
    local header = "BLP2" .. int(1) .. string.char(encoding, alphaSize, format, 0) .. int(width or 4) .. int(width or 4)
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
        for _, text in ipairs({ "Level 1", "Mrglglgl!" }) do
            assert.is_true(love.says(text), text)
        end
        assert.is_truthy(love.title:find("Normal", 1, true))
        assert.are.equal("0", Stat(love, "score"))
        assert.are.equal("0", Stat(love, "best"))
    end)

    it("has a face for every life, and a number when there are more than fit", function()
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef", ["packs/reef/murloc.png"] = PLAIN })
        run(love, 0.1)
        local game = love.controller().game
        local function faces(lives)
            game.lives = lives
            love.images, love.prints = {}, {}
            love.draw()
            return #love.images
        end
        local none = faces(0)
        assert.are.equal(3, faces(3) - none)
        assert.is_false(love.says("x6"))
        assert.are.equal(1, faces(6) - none)
        assert.is_true(love.says("x6"))
    end)

    it("moves on the arrows and on WASD, and pauses", function()
        local love = start()
        love.keypressed("left")
        run(love, 3)
        assert.are_not.equal("0", Stat(love, "score"))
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
        assert.are_not.equal("0", Stat(love, "score"))
        love.focus(false)
        run(love, 0.1)
        assert.is_false(love.says("Paused"))
        love.keypressed("tab")
        run(love, 0.1)
        assert.are.equal("0", Stat(love, "score"))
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
        assert.are.equal("0", Stat(again, "score"))
        assert.are_not.equal("0", Stat(again, "best"))
        local text = love.files["scores.txt"]
        again.quit()
        assert.are.equal(text, love.files["scores.txt"])
    end)

    it("starts at nothing when the saved scores are damaged", function()
        local love = start({ ["scores.txt"] = "rubbish\nnormal x 1 1 1 a\nnightmare 5 5 1 1 a" })
        run(love, 0.1)
        assert.are.equal("0", Stat(love, "best"))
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
        assert.is_true(love.says("Welcome to Omnomnibus"))
        assert.is_true(love.says("World of Warcraft"))
        assert.are.equal("0", Stat(love, "score"))
        run(love, 5)
        assert.is_true(love.says("Mrglglgl!"))
        love.keypressed("return")
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Omnomnibus"))
        assert.is_false(love.says("Paused"))
        -- Saved at once, not only when the game is left well.
        local again = start(love.files)
        run(again, 0.1)
        assert.is_false(again.says("Welcome to Omnomnibus"))
        again.keypressed("h")
        run(again, 0.1)
        assert.is_true(again.says("Welcome to Omnomnibus"))
        again.keypressed("h")
        run(again, 0.1)
        assert.is_false(again.says("Welcome to Omnomnibus"))
    end)

    it("starts the game on a click too, and goes on to the themes on T", function()
        local love = first()
        local at = love.places["Enter to start"]
        local scale, left, top = love.scale, love.moves[#love.moves][1], love.moves[#love.moves][2]
        love.mousepressed(left + (at[1] + 5) * scale, top + (at[2] + 5) * scale)
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Omnomnibus"))
        love = first()
        love.keypressed("t")
        run(love, 0.1)
        assert.is_false(love.says("Welcome to Omnomnibus"))
        assert.is_true(love.says("Theme"))
    end)

    it("does not come before a demo", function()
        local love = start({ ["settings.txt"] = "welcomed false" }, nil, "demo")
        run(love, 1)
        assert.is_false(love.says("Welcome to Omnomnibus"))
    end)

    it("is in the language of Windows, or in the one the player chooses, as is the game", function()
        local love = first(19)
        assert.is_true(love.says("Welkom bij Omnomnibus"))
        assert.is_true(love.says("bewegen"))
        assert.is_truthy(love.title:find("Normaal", 1, true))
        love.keypressed("right")
        run(love, 0.1)
        assert.is_true(love.says("Willkommen bei Omnomnibus"))
        assert.is_true(love.says("bewegen"))
        assert.is_truthy(love.title:find("Normal", 1, true))
        love.keypressed("return")
        local again = start(love.files)
        run(again, 0.1)
        assert.is_true(again.says("bewegen"))
        -- One it does not have.
        assert.is_true(first(1).says("Welcome to Omnomnibus"))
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
        assert.is_true(love.says("Welcome to Omnomnibus"))
        assert.is_true(love.says("Nederlands"))
        assert.is_false(love.says("한국어"))
    end)
end)

describe("the window", function()
    it("shows the keys as keys, but not those that do nothing in this theme", function()
        local love = start()
        run(love, 0.1)
        for _, text in ipairs({ "W", "D", "4", "move", "F11", "full screen", "board", "foes" }) do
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

describe("the updates", function()
    local HASH = ("ab"):rep(32)
    local RELEASES = "https://github.com/Langmans/Omnomnibus/releases/"

    ---What GitHub answers: a release per version.
    local function releases(...)
        local all = {}
        for i, version in ipairs({ ... }) do
            local setup = "Omnomnibus-" .. version .. "-setup.exe"
            all[i] = ('{"tag_name":"v%s","html_url":"%stag/v%s","assets":[{"name":"%s","digest":"sha256:%s",'):format(
                version,
                RELEASES,
                version,
                setup,
                HASH
            ) .. ('"browser_download_url":"%sdownload/v%s/%s"}]}'):format(RELEASES, version, setup)
        end
        return { text = "[" .. table.concat(all, ",") .. "]" }
    end

    local function begin(settings, ...)
        local love = start({ ["version.txt"] = "1.0.0", ["settings.txt"] = settings }, nil, ...)
        run(love, 0.1)
        return love
    end

    local function answer(love, what)
        love.asked[4]:push(what)
        love.asked = nil
        run(love, 0.1)
    end

    local function press(love, key)
        love.keypressed(key)
        run(love, 0.1)
    end

    before_each(function()
        windows.isInstalled, windows.ran, windows.refuses = true, nil, nil
    end)

    it("are asked for at the start, and a newer version shows at its key", function()
        local love = begin()
        assert.are.equal("https://api.github.com/repos/Langmans/Omnomnibus/releases?per_page=30", love.asked[1])
        assert.is_true(love.says("updates"))
        answer(love, releases("1.0.1", "1.1.0-beta.1", "1.0.0"))
        assert.is_true(love.says("1.0.1 is here"))
        assert.is_false(love.says("updates"))
        assert.is_false(love.says("beta"))
    end)

    it("say nothing at the start when there is none, or no answer", function()
        for _, what in ipairs({ releases("1.0.0"), { problem = true }, { text = "<html>" } }) do
            local love = begin()
            answer(love, what)
            assert.is_true(love.says("updates"))
        end
    end)

    it("are not asked for when they are switched off, until somebody does", function()
        local love = begin("updates false")
        assert.is_nil(love.asked)
        press(love, "u")
        assert.is_true(love.says("This is Omnomnibus 1.0.0"))
        assert.is_nil(love.asked)
        press(love, "return")
        assert.is_true(love.says("One moment"))
        answer(love, releases("1.0.0"))
        assert.is_true(love.says("the newest"))
    end)

    it("can be switched off, and betas on, which stays so", function()
        local love = begin()
        answer(love, releases("1.1.0-beta.1", "1.0.0"))
        press(love, "u")
        assert.is_true(love.says("the newest"))
        press(love, "2")
        assert.is_true(love.says("1.1.0-beta.1 is here"))
        -- What is no longer wanted is no longer there.
        press(love, "2")
        assert.is_false(love.says("1.1.0-beta.1 is here"))
        press(love, "2")
        press(love, "1")
        local again = start(love.files)
        assert.is_nil(again.asked)
        press(again, "u")
        press(again, "return")
        answer(again, releases("1.1.0-beta.1"))
        assert.is_true(again.says("1.1.0-beta.1 is here"))
    end)

    it("are downloaded and put in place on Enter, and the game stops for that", function()
        local love = begin()
        answer(love, releases("1.0.1"))
        press(love, "u")
        press(love, "return")
        assert.are.equal(RELEASES .. "download/v1.0.1/Omnomnibus-1.0.1-setup.exe", love.asked[1])
        assert.are.equal("update/Omnomnibus-1.0.1-setup.exe", love.asked[2])
        assert.are.equal(HASH, love.asked[3])
        love.asked[4]:push({ part = 0.42 })
        run(love, 0.1)
        assert.is_true(love.says("42%"))
        -- Not twice.
        local first = love.asked
        press(love, "return")
        assert.are.equal(first, love.asked)
        assert.are.equal(0, love.quits)
        answer(love, { saved = true })
        assert.are.equal("C:/Saved/update/Omnomnibus-1.0.1-setup.exe /S /START", windows.ran)
        assert.are.equal(1, love.quits)
    end)

    it("wait when the player went on playing meanwhile", function()
        local love = begin()
        answer(love, releases("1.0.1"))
        press(love, "u")
        press(love, "return")
        press(love, "escape")
        answer(love, { saved = true })
        assert.is_nil(windows.ran)
        assert.is_true(love.says("1.0.1 is here"))
        press(love, "u")
        press(love, "return")
        assert.is_truthy(windows.ran)
        assert.are.equal(1, love.quits)
    end)

    it("leave the game on when they do not come, or do not start", function()
        local love = begin()
        answer(love, releases("1.0.1"))
        press(love, "u")
        press(love, "return")
        answer(love, { problem = true })
        assert.is_true(love.says("no good answer"))
        press(love, "return")
        windows.refuses = true
        answer(love, releases("1.0.1"))
        press(love, "return")
        answer(love, { saved = true })
        assert.are.equal(0, love.quits)
        assert.is_true(love.says("no good answer"))
    end)

    it("open their page for who has the zip", function()
        windows.isInstalled = false
        local love = begin()
        answer(love, releases("1.0.1"))
        press(love, "u")
        press(love, "return")
        assert.are.equal(RELEASES .. "tag/v1.0.1", love.opened)
        assert.is_nil(love.asked)
    end)

    it("are for a release: from the source there is nothing to ask", function()
        local love = start()
        run(love, 0.1)
        assert.is_nil(love.asked)
        press(love, "u")
        assert.is_true(love.says("source"))
        press(love, "return")
        assert.is_nil(love.asked)
    end)

    it("clean up after themselves at the next start", function()
        local love = start({ ["version.txt"] = "1.0.1", ["update/Omnomnibus-1.0.1-setup.exe"] = "program" })
        assert.is_nil(love.files["update/Omnomnibus-1.0.1-setup.exe"])
    end)

    it("stop asking when the game stops", function()
        local love = begin()
        love.quit()
        assert.is_true(love.asked[5]:pop())
    end)
end)

---Every file of files.txt: the icons a picture, the sounds their number.
local function WowFiles()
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

describe("the desktop game with the game's own files", function()
    local art = WowFiles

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
        assert.are.equal(12, #love.images)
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
        assert.are.equal(12, #love.images)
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
            "look classes\nboard sunkentemple\nfoes creatures\nsounds false\nmusic false\nfullscreen false\nwelcomed true\nupdates true\nbetas false\nasked 0\nlanguage en",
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
            "look races\nboard blackfathom\nfoes adventurers\nsounds true\nmusic true\nfullscreen false\nwelcomed true\nupdates true\nbetas false\nasked 0\nlanguage en",
            odd.files["settings.txt"]
        )
    end)

    it("does without sounds and music that are damaged", function()
        local files = art()
        for name, data in pairs(files) do
            if data ~= PLAIN then files[name] = "rubbish" end
        end
        local love = start(nil, files)
        run(love, 5)
        assert.are.equal(0, #love.played)
        assert.is_nil(love.music)
    end)

    it("has creatures for adventurers after F, at once", function()
        local love = start(nil, art())
        love.keypressed("l")
        love.keypressed("f")
        run(love, 0.1)
        run(love, 0.1)
        assert.are.equal(13, #love.images)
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

    it("takes the game its shortcut leads to", function()
        local asked
        package.loaded["src.shortcut"] = function(name, Content)
            asked = name .. Content()
            return "D:\\Games\\World of Warcraft"
        end
        finally(function()
            package.loaded["src.shortcut"] = nil
        end)
        installed({ [134169] = PLAIN })
        local love = start()
        local closed = false
        love.filedropped({
            getFilename = function()
                return "D:\\Desk\\WoW.lnk"
            end,
            open = function()
                return true
            end,
            read = function()
                return "!"
            end,
            close = function()
                closed = true
            end,
        })
        love.draw()
        run(love, 0.1)
        assert.are.equal("D:\\Desk\\WoW.lnk!", asked)
        assert.is_true(closed)
        assert.are.equal(PLAIN, love.files["art/134169"])
    end)

    it("gives the theme World of Warcraft, which is there the next time too", function()
        installed({ [134169] = PLAIN, [1] = "not asked for" })
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        love.keypressed("g")
        run(love, 0.1)
        assert.is_true(love.says("Drag the folder World of Warcraft onto"))
        drop(love)
        assert.is_falsy(love.title:find("Coral Reef", 1, true))
        assert.is_true(love.says("World of Warcraft"))
        assert.is_true(love.says("Coral Reef"))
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
        -- Its shadow, and itself.
        assert.are.equal(2, count)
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
        assert.is_true(love.says("None of the games that lend a theme"))
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
    end)
end)

describe("the screen with the games", function()
    local casc = package.loaded["src.casc"]
    after_each(function()
        package.loaded["src.casc"], package.loaded["src.take"] = casc, nil
    end)

    ---All files of Duke Nukem 3D, but these.
    ---@param without string? a pattern
    local function duke(without, settings)
        local files = { ["settings.txt"] = settings or "theme robot" }
        for name in LISTS["duke3d.txt"]:gsub("#[^\n]*", ""):gmatch("%S+/%S+") do
            local kept = name:gsub("/", "-")
            if not (without and kept:find(without)) then files["duke3d/" .. kept] = "x" end
        end
        return files
    end
    local function open(files)
        local love = start(files)
        love.keypressed("g")
        run(love, 0.1)
        return love
    end

    it("says which folder to drag for a game that is not there", function()
        local love = open()
        assert.is_true(love.says("Your games"))
        for _, folder in ipairs({
            "World of Warcraft",
            "Diablo II Resurrected",
            "AoE2DE",
            "Command & Conquer Red Alert II",
        }) do
            assert.is_true(love.says("Drag the folder " .. folder .. " onto"), folder)
        end
        love.keypressed("g")
        run(love, 0.1)
        assert.is_false(love.says("Your games"))
        assert.is_false(love.says("Paused"))
    end)

    it("is a step from the themes and back to the game", function()
        local love = start(duke())
        love.keypressed("t")
        run(love, 0.1)
        assert.is_true(love.says("G: your games"))
        love.keypressed("g")
        run(love, 0.1)
        assert.is_false(love.says("Up and down to choose"))
        assert.is_true(love.says("files are here."))
        love.keypressed("return")
        run(love, 0.1)
        assert.is_false(love.says("Your games"))
    end)

    it("names what a new version asks for, and to drag the folder once more", function()
        local love = open(duke("tile%-55$"))
        assert.is_true(love.says("missing: haste. Drag the folder Duke Nukem 3D onto this window once more"))
        love = open(duke("tile"))
        assert.is_true(love.says("and "))
        assert.is_true(love.says("missing: hero, pig, lizard and "))
    end)

    it("comes by itself when a new version asks for more, but once", function()
        local love = start(duke("tile%-55$", "theme robot\nasked 0"))
        run(love, 0.1)
        assert.is_true(love.says("Your games"))
        love.keypressed("return")
        love.quit()
        love = start(love.files)
        run(love, 0.1)
        assert.is_false(love.says("Your games"))
        love = start(duke(nil, "theme robot\nasked 0"))
        run(love, 0.1)
        assert.is_false(love.says("Your games"))
    end)

    it("does not ask again for what the player's own copy does not have", function()
        package.loaded["src.take"] = nil
        package.loaded["src.casc"] = function(_, _, list)
            list("Data/data")
            return function(ids, found)
                for id in pairs(ids) do
                    if id ~= 132307 then found(id, PLAIN) end
                end
            end
        end
        package.loaded["src.db2"] = function()
            return { { 1, 1 } }
        end
        finally(function()
            package.loaded["src.db2"] = nil
        end)
        local love = start()
        love.directorydropped("D:\\Games\\World of Warcraft\\_classic_era_")
        love.draw()
        run(love, 0.1)
        love.keypressed("g")
        run(love, 0.1)
        assert.is_true(love.says("Your copy of the game does not have: haste."))
        assert.is_true(love.says("Races and classes of: Classic Era."))
        love.quit()
        love.files["settings.txt"] = love.files["settings.txt"]:gsub("asked %d+", "asked 0")
        love = start(love.files)
        run(love, 0.1)
        assert.is_false(love.says("Your games"))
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
        assert.are.equal(6, #love.images)
        run(love, 30)
        assert.is_true(has(love.played, "bye"))
        assert.are.equal("song", love.music.data)
        love.keypressed("left")
        run(love, 4)
        assert.is_true(has(love.played, "splash"))
    end)

    it("begins a level with a plain word, as nobody in it is a murloc", function()
        local love = start(packs())
        love.draw()
        assert.is_true(love.says("Ready!"))
        assert.is_false(love.says("Mrglglgl!"))
        love = start({})
        love.draw()
        assert.is_true(love.says("Mrglglgl!"))
    end)

    it("has a screen of themes on T, which shows each at once while the game waits", function()
        local love = start(packs(), { ["134169"] = PLAIN })
        -- The packs come first, also for who has World of Warcraft.
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
        love.keypressed("left")
        run(love, 1)
        love.keypressed("t")
        run(love, 0.1)
        for _, text in ipairs({ "World of Warcraft", "Coral Reef", "torn" }) do
            assert.is_true(love.says(text), text)
        end
        run(love, 1)
        assert.is_true(love.music.playing)
        local score = love.texts[1]
        run(love, 2)
        assert.are.equal(score, love.texts[1])
        -- A key of the game does nothing here.
        love.keypressed("2")
        love.keypressed("down")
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
        assert.is_truthy(start(love.files, { ["134169"] = PLAIN }).title:find("torn", 1, true))
        local files = packs()
        files["packs/torn/murloc.png"] = nil
        files["settings.txt"] = love.files["settings.txt"]
        assert.is_truthy(start(files, { ["134169"] = PLAIN }).title:find("Coral Reef", 1, true))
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

describe("the theme Diablo II", function()
    local LIST = LISTS["diablo2.txt"]

    ---All files of the game, each with its own name in it.
    local function game()
        local files = {}
        for name in LIST:gmatch("data/%S+") do
            files[name] = name
        end
        local function sprite(width, height)
            return "SpA1" .. int(0) .. int(width) .. int(height) .. ("\0"):rep(24) .. ("\1"):rep(width * height * 4)
        end
        files["data/hd/global/ui/items/misc/gold/gold.sprite"] = sprite(98, 98)
        files["data/hd/global/ui/items/weapon/club/wirts_leg.sprite"] = sprite(10, 30)
        for _, name in ipairs({ "walls_c", "cathedral_pentagram01_a" }) do
            -- Two sizes, the larger one first: where they are, then what they are.
            local texture = "<DE(" .. int(0) .. int(8) .. int(4) .. ("\0"):rep(12) .. int(2) .. ("\0"):rep(4)
            texture = texture .. int(32) .. ("\0"):rep(12) .. name:sub(1, 1):rep(32) .. ("s"):rep(16)
            files["data/hd/env/texture/act4/diab/act4_diab_" .. name .. "_alb.texture"] = texture
        end
        return files
    end

    ---As it is kept after it was dragged onto the window.
    local function taken(settings)
        local files = { ["settings.txt"] = "theme diablo2\n" .. (settings or "") }
        for name, data in pairs(game()) do
            files["diablo2/" .. name:gsub("/", "-")] = data
        end
        return files
    end

    local function heard(love, pattern)
        for _, name in ipairs(love.played) do
            if name:find(pattern) then return true end
        end
        return false
    end

    local function drew(love, pattern)
        for _, image in ipairs(love.images) do
            if type(image) == "string" and image:find(pattern) then return true end
        end
        return false
    end

    it("does not look like Diablo 11 in its own letters", function()
        local love = start(taken())
        love.keypressed("t")
        run(love, 0.1)
        assert.is_true(love.says("Diablo ii"))
        assert.is_false(love.says("Diablo II"))
    end)

    it("is there without the game, painted, after the other themes", function()
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        assert.is_truthy(love.title:find("Coral Reef", 1, true))
        love.keypressed("t")
        for _ = 1, 20 do
            if not drew(love, "painted/diablo2/cow") then
                love.keypressed("down")
                run(love, 0.1)
            end
        end
        assert.is_true(love.says("Diablo II"))
        assert.is_true(love.says("G: your games"))
        for _, name in ipairs({ "cow", "coin", "shrine", "church" }) do
            assert.is_true(drew(love, "painted/diablo2/" .. name), name)
        end
    end)

    it("has every sound that was made for it", function()
        for sound in ("moo-level moo-cry moo-gurgle moo-death"):gmatch("%S+") do
            for i = 1, 2 do
                local file = io.open(("painted/diablo2/%s-%d.ogg"):format(sound, i), "rb")
                assert.are.equal("OggS", file and file:read(4), sound)
                file:close()
            end
        end
    end)

    it("moos by itself then, and borrows the rest", function()
        local love = start({
            ["packs/dungeoncrawl/music.ogg"] = "tune",
            ["settings.txt"] = "theme diablo2",
        })
        run(love, 0.1)
        assert.are.equal(1, #love.played)
        assert.is_truthy(love.played[1]:find("painted/diablo2/moo%-level%-%d%.ogg"))
        assert.are.equal("tune", love.music.data)
    end)

    it("has the sounds, music and items of the game once they are taken", function()
        local love = start(taken())
        run(love, 0.1)
        assert.is_true(heard(love, "moo/neutral"))
        assert.is_truthy(love.music.data:find("data/global/music", 1, true))
        assert.is_true(love.says("Moo moo, moo moo moo!"))
        assert.is_false(drew(love, "coin.png"))
        -- A shrine in the church, the leg in the field.
        assert.is_true(drew(love, "shrine.png"))
        love.keypressed("b")
        run(love, 0.1)
        assert.is_false(drew(love, "shrine.png") or drew(love, "leg.png"))
        -- The heroes hunt.
        local heroes = 0
        for name in ("sorceress paladin druid barbarian necromancer amazon assassin warlock"):gmatch("%a+") do
            if drew(love, name) then heroes = heroes + 1 end
        end
        assert.are.equal(4, heroes)
    end)

    it("does without a file that is damaged", function()
        local files = taken("board stranglethorn")
        for name in pairs(files) do
            if name:find("^diablo2/") then files[name] = "rubbish" end
        end
        files["packs/dungeoncrawl/music.ogg"] = "tune"
        local love = start(files)
        run(love, 0.1)
        assert.is_truthy(love.played[1]:find("painted/diablo2/moo-level", 1, true))
        assert.are.equal("tune", love.music.data)
        assert.is_true(drew(love, "coin.png"))
        -- Cut short in its header, in the pixels, or of another kind.
        local stone = "diablo2/data-hd-env-texture-act4-diab-act4_diab_walls_c_alb.texture"
        local sprite = "diablo2/data-hd-global-ui-items-misc-gold-gold.sprite"
        for _, data in ipairs({ "<DE(", "<DE(" .. ("\0"):rep(30), "SpA1", "SpA1" .. ("\5"):rep(40) }) do
            files = taken("board stranglethorn")
            files[stone], files[sprite] = data, data
            run(start(files), 0.1)
        end
    end)

    it("has the four who guard the sanctuary after F, with their own voices", function()
        local love = start(taken())
        love.keypressed("f")
        run(love, 0.1)
        for _, name in ipairs({ "doomknight", "venomlord", "oblivionknight", "stormcaster" }) do
            assert.is_true(drew(love, name), name)
        end
        run(love, 120)
        assert.is_true(
            heard(love, "monster/undeadhorror") or heard(love, "monster/megademon") or heard(love, "fingermage")
        )
    end)

    it("has the church, the field, and the game's own stone when it is there", function()
        local boards = {}
        local function Boards(love, times)
            boards = {}
            for i = 1, times do
                love.keypressed("b")
                run(love, 0.1)
                love.quit()
                boards[i] = love.files["settings.txt"]:match("board (%l+)")
            end
        end
        Boards(start(taken()), 4)
        assert.are.same({ "sunkentemple", "stranglethorn", "plain", "blackfathom" }, boards)
        Boards(start({ ["settings.txt"] = "theme diablo2" }), 3)
        assert.are.same({ "sunkentemple", "plain", "blackfathom" }, boards)
        local love = start(taken("board stranglethorn"))
        love.draw()
        local wall
        for _, image in ipairs(love.images) do
            if type(image) == "string" and image:sub(1, 4) == "DDS " and image:sub(-1) == "w" then wall = image end
        end
        -- The largest size, after a header of 128 bytes.
        assert.are.equal("DDS " .. int(124), wall:sub(1, 8))
        assert.are.equal("DXT5", wall:sub(85, 88))
        assert.are.equal(("w"):rep(32), wall:sub(129))
        -- Chosen with the game's files, and now without: the church.
        love = start({ ["settings.txt"] = "theme diablo2\nboard stranglethorn" })
        run(love, 0.1)
        love.keypressed("f11")
        love.draw()
        assert.is_true(drew(love, "cow"))
    end)

    it("tells a story to who waits, but not to who is away", function()
        local love = start(taken())
        run(love, 3)
        love.keypressed("p")
        run(love, 0.1)
        assert.is_true(love.says("Stay a while and listen!"))
        assert.is_true(heard(love, "cain"))
        love = start(taken())
        run(love, 3)
        love.away = true
        love.focus(false)
        run(love, 0.1)
        assert.is_false(heard(love, "cain"))
    end)

    describe("by itself", function()
        local love, art, addon, played
        before_each(function()
            love = FakeLove()
            addon = LoadAddon()
            addon.db = { profile = { sounds = true, board = "blackfathom" } }
            local files = game()
            art = require("src.diablo")(love, LIST, function(name)
                return files[name]
            end, addon)
            played = love.played
        end)

        it("sounds as a shrine in the church, and as a portal in the field", function()
            art.Play(1489)
            addon.db.profile.board = "sunkentemple"
            art.Play(1489)
            assert.is_truthy(played[1]:find("hellshrine", 1, true))
            assert.is_truthy(played[2]:find("portalopen", 1, true))
        end)

        it("makes you the king as long as the leg works", function()
            local state = {
                shield = 5,
                State = function()
                    return "playing"
                end,
            }
            art.Watch(state)
            assert.is_truthy(art.Icon("murloc").data:find("king", 1, true))
            state.shield = 0
            art.Watch(state)
            assert.is_truthy(art.Icon("murloc").data:find("cow.png", 1, true))
            assert.is_truthy(art.Icon("fleeing").data:find("chicken", 1, true))
            assert.is_nil(art.Icon("warrior"))
        end)

        it("tells who catches all four with one leg a secret", function()
            local state = {
                shield = 5,
                State = function()
                    return "playing"
                end,
            }
            for _, event in ipairs({ "shield", "slay", "slay", "slay", "shield", "slay", "slay", "slay" }) do
                art.OnEvent(event)
            end
            assert.are.equal("", art.Message(state, ""))
            art.OnEvent("slay")
            assert.are.equal("There is no cow level.", art.Message(state, ""))
            assert.is_truthy(played[1]:find("diablo/laugh", 1, true))
            love.time = 5
            assert.are.equal("", art.Message(state, ""))
            -- What the game itself has to say goes first.
            assert.are.equal("Level 2", art.Message(state, "Level 2"))
        end)
    end)

    it("is dragged onto the window as World of Warcraft is", function()
        local kept = package.loaded["src.casc"]
        package.loaded["src.casc"], package.loaded["src.take"] =
            function(product)
                if product ~= "" then return nil, "nothing there" end
                return function(wanted, found)
                    for name, data in pairs(game()) do
                        if wanted[name] then found(name, data) end
                    end
                end
            end, nil
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        love.directorydropped("D:\\Games\\Diablo II Resurrected")
        love.draw()
        run(love, 0.1)
        package.loaded["src.casc"], package.loaded["src.take"] = kept, nil
        assert.is_true(love.says("Diablo ii"))
        assert.is_string(love.files["diablo2/data-global-sfx-item-gold.flac"])
        love.quit()
        assert.is_truthy(love.files["settings.txt"]:find("theme diablo2", 1, true))
    end)
end)

describe("the theme Age of Empires II", function()
    ---As it is kept after it was dragged onto the window: each file its own name.
    local function taken(settings)
        local files = { ["settings.txt"] = "theme aoe2\n" .. (settings or "") }
        for name in LISTS["aoe2.txt"]:gsub("#[^\n]*", ""):gmatch("%S+/%S+") do
            files["aoe2/" .. name:gsub("/", "-")] = name .. ("."):rep(262272 - #name)
        end
        return files
    end

    -- What makes a sound of the game playable says which it was.
    before_each(function()
        package.loaded["src.playable"] = function(data)
            return data:match("^[^.]+%.?[^.]*%.pck/%d+") or error("no sound"), "sound.wav"
        end
        package.loaded["src.aoe2"] = nil
    end)
    after_each(function()
        package.loaded["src.playable"], package.loaded["src.aoe2"] = nil, nil
    end)

    ---The numbers of a sound in the list.
    local function heard(love, sound)
        local line = LISTS["aoe2.txt"]:match("\nsound " .. sound .. " ([^\n]+)")
        for _, played in ipairs(love.played) do
            if line:find(played, 1, true) then return true end
        end
        return false
    end

    local function drew(love, pattern)
        for _, image in ipairs(love.images) do
            if type(image) == "string" and image:find(pattern, 1, true) then return true end
        end
        return false
    end

    it("is there without the game, painted", function()
        local love = start({ ["settings.txt"] = "theme aoe2" })
        run(love, 0.1)
        assert.is_true(love.says("Dark Age"))
        for _, name in ipairs({ "monk", "knight", "scout", "archer", "militia", "gold", "relic", "village" }) do
            assert.is_true(drew(love, "painted/aoe2/" .. name), name)
        end
    end)

    it("has the game's portraits in the colours of the players, its stone, sounds and music", function()
        local love = start(taken())
        run(love, 0.1)
        -- White becomes the player's colour, what is not his stays as it is.
        assert.is_true(drew(love, "portrait 0.98 0.38 1.00 0.62"))
        assert.is_true(drew(love, "portrait 1.00 0.20 0.15 0.62"))
        assert.is_false(drew(love, "painted"))
        assert.is_true(heard(love, "level"))
        assert.is_truthy(love.music.data:find("wwise/Base.1.pck", 1, true))
        -- The next one is made meanwhile.
        local first = love.music
        assert.are.equal(1, love.threads)
        first.playing = false
        run(love, 0.1)
        assert.is_true(love.music ~= first and love.music.data ~= first.data)
        assert.are.equal(2, love.threads)
    end)

    it("does without files that are damaged", function()
        local files = taken()
        for name in pairs(files) do
            if name:find("^aoe2/") then files[name] = "rubbish" end
        end
        files["packs/dungeoncrawl/level.wav"] = "borrowed"
        local love = start(files)
        run(love, 0.1)
        assert.are.same({ "borrowed" }, love.played)
        assert.is_true(drew(love, "painted/aoe2/monk"))
        assert.is_true(drew(love, "painted/aoe2/gold"))
    end)

    describe("by itself", function()
        local love, art, addon
        before_each(function()
            love = FakeLove({})
            addon = LoadAddon()
            addon.db = { profile = { board = "blackfathom", sounds = true } }
            art = require("src.aoe2")(love, LISTS["aoe2.txt"], function(name)
                return taken()["aoe2/" .. name:gsub("/", "-")]
            end, addon)
        end)

        it("lets the monk sing, and gives who hears it his colour", function()
            art.Play(1489)
            art.Play(417)
            assert.is_true(heard(love, "relic") and heard(love, "wololo"))
            assert.is_truthy(art.Icon("knight1").data:find("1.00 0.20 0.15", 1, true))
            assert.is_truthy(art.Icon("converted-knight1").data:find("0.98 0.38 1.00", 1, true))
            art.Play(art.voices.RACES.knight[1].death)
            assert.is_true(heard(love, "converted"))
            assert.is_nil(art.Icon("fleeing"))
            assert.is_nil(art.Icon("warrior"))
        end)

        it("lets everybody mock, and beasts growl", function()
            for _, sound in ipairs({ "laugh", "chicken", "rude" }) do
                art.Play(art.voices.RACES.archer[2][sound])
            end
            assert.is_true(heard(love, "laugh") and heard(love, "taunt") and heard(love, "rude"))
            art.Play(art.voices.CREATURES.mage.chicken)
            assert.is_true(heard(love, "bear"))
            art.Play(art.voices.RACES.scout[1].laugh)
            assert.is_true(heard(love, "horse"))
            assert.is_truthy(art.Icon("bear"))
        end)

        it("is quiet at a sound of the addon that it has none for", function()
            assert.is_nil(art.Play(414))
            assert.are.same({}, love.played)
        end)

        it("goes from age to age", function()
            local game = {
                State = function()
                    return "ready"
                end,
            }
            for level, age in pairs({ "Dark Age", "Feudal Age", "Castle Age", "Imperial Age", "Imperial Age" }) do
                game.level = level
                assert.are.equal(age, art.Message(game, "Mrglglgl!"))
            end
            game.paused = true
            assert.are.equal("Paused", art.Message(game, "Paused"))
        end)

        it("has a car for who converts all four with one relic", function()
            local game = {
                State = function()
                    return "playing"
                end,
            }
            local view = {
                Frame = function()
                    return 1, 0, 0, 400, 500
                end,
            }
            art.OnEvent("shield")
            for _ = 1, 3 do
                art.OnEvent("slay")
            end
            art.PaintOver(view)
            assert.are.equal("", art.Message(game, ""))
            assert.are.equal(0, #love.images)
            art.OnEvent("slay")
            art.PaintOver(view)
            assert.are.equal("How do you turn this on?", art.Message(game, ""))
            assert.are.equal(1, #love.images)
            -- It blows its horn while the engine starts, and then drives off.
            art.Watch()
            assert.are.equal("painted/aoe2/car-1.ogg", love.played[1])
            assert.is_true(heard(love, "engine"))
            assert.is_false(heard(love, "drive"))
            love.time = 2
            art.Watch()
            art.Watch()
            assert.is_true(heard(love, "drive"))
            assert.are.equal(3, #love.played)
            love.time = 10
            assert.are.equal("", art.Message(game, ""))
            art.OnEvent("over")
            assert.is_true(heard(love, "over"))
        end)

        it("has two more boards with the game, and the village for any other", function()
            assert.is_true(art.HasBoard("sunkentemple") and art.HasBoard("stranglethorn") and art.HasBoard("plain"))
            assert.is_false(art.HasBoard("wailingcaverns"))
            assert.is_truthy(art.Board("wailingcaverns", 1).data:find("g_rd1", 1, true))
            assert.is_nil(art.Board("plain", 1))
        end)
    end)

    it("is not taken while Steam is still downloading it", function()
        local kept = package.loaded["src.steam"]
        package.loaded["src.steam"], package.loaded["src.take"] =
            function()
                return nil, "busy"
            end, nil
        local love = start({ ["packs/reef/theme.txt"] = "name Coral Reef" })
        love.directorydropped("C:\\Steam\\steamapps\\common\\AoE2DE")
        love.draw()
        run(love, 0.1)
        package.loaded["src.steam"], package.loaded["src.take"] = kept, nil
        assert.is_true(love.says("still being downloaded"))
    end)
end)

describe("the letters of a theme", function()
    local LETTERS = { ["fonts/VT323-Regular.ttf"] = "terminal", ["fonts/NewRocker-Regular.ttf"] = "rocker" }

    ---@param files table<string, string>
    ---@param art? table<string, string>
    local function shown(files, art)
        for name, data in pairs(LETTERS) do
            files[name] = files[name] or data
        end
        local love = start(files, art)
        run(love, 0.1)
        return love
    end

    it("are those of the game, for the score and what is said, but not for the keys", function()
        local love = shown({
            ["settings.txt"] = "theme keeper",
        })
        assert.are.equal("rocker", love.fonts["Level 1"].data)
        assert.are.equal("rocker", love.fonts["The cellar is open."].data)
        assert.is_nil(love.fonts["pause"].data)
    end)

    it("are out of the player's own game when that has them", function()
        local id = LISTS["files.txt"]:match("\nfont title (%d+)")
        local files = { ["1"] = PLAIN, [id] = "friz" }
        for number in LISTS["files.txt"]:gmatch("\nicon %S+ (%d+)") do
            files[number] = PLAIN
        end
        assert.are.equal("friz", shown({}, files).fonts["Level 1"].data)
    end)

    it("are the free ones when those of the game are damaged, and the plain ones without any", function()
        local font = LISTS["diablo2.txt"]:match("\nfont title (%S+)"):gsub("/", "-")
        local files = { ["settings.txt"] = "theme diablo2", ["fonts/CinzelDecorative-Bold.ttf"] = "cinzel" }
        files["diablo2/" .. font] = "rubbish"
        assert.are.equal("cinzel", shown(files).fonts["Level 1"].data)
        files["fonts/CinzelDecorative-Bold.ttf"] = "rubbish"
        assert.is_nil(shown(files).fonts["Level 1"].data)
    end)

    it("of a pack are in its folder or of ours, as its theme.txt says", function()
        local files = { ["packs/reef/theme.txt"] = "name Coral Reef\nfont VT323-Regular.ttf" }
        assert.are.equal("terminal", shown(files).fonts["Level 1"].data)
        files["packs/reef/VT323-Regular.ttf"] = "coral"
        assert.are.equal("coral", shown(files).fonts["Level 1"].data)
    end)

    it("are each theme's own in the list, and get smaller rather than wrap", function()
        local love = shown({ ["settings.txt"] = "theme keeper" })
        love.keypressed("t")
        love.draw()
        assert.are.equal("rocker", love.fonts["Theme"].data)
        assert.are.equal("rocker", love.fonts["Dungeon Keeper 2"].data)
        assert.is_nil(love.fonts["Robot from the future"].data)
        local view = love.controller().view
        view.Text("short", 20, 0, 0, 100, "left", 1, view.art)
        view.Text("a somewhat longer text", 20, 0, 0, 100, "left", 1, view.art)
        assert.is_true(love.fonts["a somewhat longer text"].pixels < love.fonts["short"].pixels)
    end)

    ---Every time a text was put down, the last one on top.
    local function printed(love, text)
        local found = {}
        for _, one in ipairs(love.prints) do
            if one.text == text then found[#found + 1] = one end
        end
        return found
    end

    ---The window drawn once, from nothing.
    local function drawn(files, art)
        local love = shown(files, art)
        love.prints = {}
        love.draw()
        return love
    end

    it("have a black shadow and the theme's own colours, from light to dark", function()
        local love = drawn({ ["settings.txt"] = "theme keeper" })
        for text, colors in pairs({ ["The cellar is open."] = "said", ["Level 1"] = "score" }) do
            local prints = printed(love, text)
            local last = prints[#prints]
            assert.is_true(#prints > 1)
            assert.are.equal("0 0 0", prints[1].color)
            assert.is_true(prints[1].x > last.x and prints[1].y > last.y)
            assert.is_nil(prints[1].dark)
            assert.are.equal(love.controller().view.art.ink[colors][2], last.dark)
        end
        assert.is_nil(love.shader)
        local keys = printed(love, "pause")
        assert.are.equal(1, #keys)
    end)

    it("have a shadow in a pack too, in the colours of the window", function()
        local prints =
            printed(drawn({ ["packs/reef/theme.txt"] = "name Coral Reef\nfont VT323-Regular.ttf" }), "Level 1")
        assert.are.equal("0 0 0", prints[1].color)
        assert.are_not.equal("0 0 0", prints[#prints].color)
        assert.is_nil(prints[#prints].dark)
    end)

    it("are the plain ones for the whole of a text in letters the font lacks, not for a part of it", function()
        local love = shown({ ["settings.txt"] = "theme keeper" })
        local view = love.controller().view
        view.Text("Очки 0", 15, 0, 0, 100, "left", 1, view.art, "score")
        assert.is_nil(love.fonts["Очки 0"].data)
        assert.are.equal("0 0 0", printed(love, "Очки 0")[1].color)
    end)

    it("keep the colour of the row in the list, so the chosen one stands out", function()
        local love = shown({ ["settings.txt"] = "theme keeper" })
        love.keypressed("t")
        love.prints = {}
        love.draw()
        local prints = printed(love, "Dungeon Keeper 2")
        assert.are.equal("0 0 0", prints[1].color)
        assert.is_nil(prints[#prints].dark)
    end)

    it("are there for every theme, with their license", function()
        local fonts = {}
        for _, folder in ipairs({ "arcade", "dungeoncrawl", "kenney" }) do
            fonts[folder] = assert(io.open("packs/" .. folder .. "/theme.txt")):read("*a"):match("\nfont (%S+)")
        end
        for _, module in ipairs({
            "diablo",
            "warcraft3",
            "tibsun",
            "generals",
            "aoe2",
            "duke",
            "yuri",
            "keeper",
            "jungle",
            "robot",
            "stars",
            "elf",
            "plumber",
        }) do
            local text = assert(io.open("src/" .. module .. ".lua")):read("*a")
            fonts[module] = text:match('letters = "([^"]+)"')
        end
        local count = 0
        for theme, file in pairs(fonts) do
            count = count + 1
            assert(io.open("fonts/" .. file, "rb"), theme):close()
            local license = "fonts/" .. file:match("^%w+"):lower() .. "-OFL.txt"
            assert.is_truthy(assert(io.open(license), license):read("*a"):find("SIL OPEN FONT LICENSE", 1, true))
        end
        assert.are.equal(16, count)
    end)
end)

describe("a hunter that saves itself from the shield", function()
    ---@param settings string
    ---@param art? table<string, string>
    local function escape(settings, art)
        local files = { ["settings.txt"] = settings }
        for _, name in ipairs({ "murloc", "warrior", "rogue", "hunter", "mage" }) do
            files["packs/arcade/" .. name .. ".png"] = name
        end
        local love = start(files, art)
        run(love, 0.1)
        for _, hunter in ipairs(love.controller().game.hunters) do
            hunter.machine:Go("escape")
        end
        love.images, love.circles, love.escapes = {}, 0, 0
        love.draw()
        return love
    end

    it("has a ring of its own in a theme that is painted, and keeps its face", function()
        local love = start({ ["settings.txt"] = "theme robot" })
        run(love, 0.1)
        love.circles = 0
        love.draw()
        local before = love.circles
        love = escape("theme robot")
        assert.is_true(#love.images > 0)
        for _, image in ipairs(love.images) do
            assert.is_nil(tostring(image):find("1.05", 1, true))
        end
        assert.is_true(love.circles >= before)
        assert.are.equal(4, love.escapes)
    end)

    it("has a ring too in a pack, where nobody else has one", function()
        assert.are.equal(4, escape("theme arcade").escapes)
    end)
end)

describe("a power in the maze", function()
    -- By their number in the addon's Powers.ORDER.
    local HASTE, BLAST = 1, 3

    ---@param settings string
    local function begin(settings)
        local love = start({ ["settings.txt"] = settings, ["packs/arcade/murloc.png"] = "bus" })
        run(love, 0.1)
        love.images, love.played, love.circles = {}, {}, 0
        return love, love.controller().game
    end
    local function count(list, pattern)
        local found = 0
        for _, one in ipairs(list) do
            if type(one) == "string" and one:find(pattern, 1, true) then found = found + 1 end
        end
        return found
    end

    it("lies there with a picture of ours in a theme that has none, and blinks before it goes", function()
        for _, theme in ipairs({ "arcade", "robot" }) do
            local love, game = begin("theme " .. theme)
            game.power = { kind = "freeze", time = 9, cell = 20, progress = 0, dir = 1 }
            love.draw()
            assert.are.equal(1, count(love.images, "painted/powers/freeze"), theme)
            love.images = {}
            game.power.time = 0.05
            love.draw()
            assert.are.equal(0, count(love.images, "painted/powers/freeze"), theme)
        end
    end)

    it("is a disc in the look of plain discs", function()
        local love, game = begin("theme robot\nlook discs")
        love.draw()
        local before = love.circles
        love.circles, game.power = 0, { kind = "ward", time = 9, cell = 20, progress = 0, dir = 1 }
        love.draw()
        assert.is_true(love.circles > before)
        assert.are.equal(0, count(love.images, "painted/powers/"))
    end)

    it("is heard when it is taken, but not with the sounds off", function()
        for _, theme in ipairs({ "arcade", "robot" }) do
            for _, sounds in ipairs({ "true", "false" }) do
                local love, game = begin(("theme %s\nsounds %s"):format(theme, sounds))
                game:Tell("take", BLAST)
                game:Tell("ward", HASTE)
                local wanted = sounds == "true" and 1 or 0
                assert.are.equal(wanted, count(love.played, "painted/powers/blast.ogg"), theme)
                assert.are.equal(wanted, count(love.played, "painted/powers/broken.ogg"), theme)
            end
        end
    end)

    it("lends no other sound to a theme that lacks one", function()
        local love = begin("theme duke")
        for _, sound in ipairs({ "pig", "pig-death", 416 }) do
            love.controller().view.powers.Play(sound)
        end
        assert.are.equal(0, #love.played)
    end)

    it("shows in a pack what it does: a ring, and a bubble", function()
        local love, game = begin("theme arcade")
        love.draw()
        local before = love.circles
        for _, does in ipairs({ { "haste", 3, 1 }, { "freeze", 3, #game.hunters }, { "ward", true, 1 } }) do
            local was = game[does[1]]
            game[does[1]], love.circles = does[2], 0
            love.draw()
            assert.are.equal(before + does[3], love.circles, does[1])
            game[does[1]] = was
        end
    end)
end)

describe("the themes that are only pictures and sounds", function()
    local function catch(love, count)
        local view = love.controller().view
        view:OnEvent("shield")
        for _ = 1, count do
            view:OnEvent("slay", 1)
        end
        run(love, 0.5)
    end

    for theme, said in pairs({ arcade = "LEVEL 256", kenney = "Conga!", dungeoncrawl = "You are burdened." }) do
        it("have something for who catches all four with one: " .. theme, function()
            local files = { ["settings.txt"] = "theme " .. theme }
            for _, name in ipairs({ "arcade", "kenney", "dungeoncrawl" }) do
                for _, icon in ipairs({ "big", "murloc", "hunter", "mage", "rogue", "warrior" }) do
                    files["packs/" .. name .. "/" .. icon .. ".png"] = name .. icon
                end
            end
            local love = start(files)
            love.keypressed("right")
            run(love, 3)
            catch(love, 3)
            assert.is_false(love.says(said))
            catch(love, 4)
            assert.is_true(love.says(said))
            run(love, 4)
            assert.is_false(love.says(said))
        end)
    end

    it("have no hunter of a race that this World of Warcraft lacks", function()
        local files = WowFiles()
        files["8200220"] = nil
        local love = start({ ["settings.txt"] = "theme wow" }, files)
        love.keypressed("right")
        run(love, 0.1)
        local Voices, count = love.voices(), 0
        for _, races in pairs(Voices.CLASSES) do
            for _, race in ipairs(races) do
                assert.are_not.equal("skyborne", race)
                count = count + 1
            end
        end
        assert.are.equal(26, count)
    end)

    it("have only hunters that can be, in the versions of the game that are there", function()
        local files = WowFiles()
        files["8200220"] = blp(3, 8, 8, ("\10\20\30\255"):rep(520 * 520), 520)
        files["1343386"] = "1 1\n5 1\n95 1\n96 1\n11 1\n5 3\n2 5"
        local love = start({ ["settings.txt"] = "theme wow" }, files)
        love.keypressed("right")
        run(love, 0.1)
        local classes = love.voices().CLASSES
        assert.are.same({ "human", "undead", "skyborne" }, classes.warrior)
        assert.are.same({ "undead" }, classes.hunter)
        assert.are.equal(6, #classes.mage)
    end)

    it("have the face from another picture in a version of the game without the first one", function()
        local files = WowFiles()
        files["236447"] = nil
        local love = start({ ["settings.txt"] = "theme wow" }, files)
        assert.is_nil(love.controller().view.art.Icon("human2"))
        files["340851"] = blp(3, 8, 8, ("\10\20\30\255"):rep(256 * 256), 256)
        love = start({ ["settings.txt"] = "theme wow" }, files)
        assert.is_not_nil(love.controller().view.art.Icon("human2"))
    end)

    it("have it on a key that is on no list, once at a time and only in a game", function()
        local love = start({ ["settings.txt"] = "theme wow" })
        love.keypressed("c")
        run(love, 0.1)
        assert.is_false(love.says("chicken"))
        love.keypressed("right")
        run(love, 3)
        love.keypressed("p")
        love.keypressed("c")
        love.keypressed("p")
        run(love, 0.1)
        assert.is_false(love.says("chicken"))
        love.keypressed("c")
        run(love, 3)
        love.keypressed("c")
        run(love, 0.5)
        assert.is_true(love.says("chicken"))
        run(love, 1)
        assert.is_false(love.says("chicken"))
    end)

    it("have it in every theme", function()
        local love = start()
        local view, seen = love.controller().view, 0
        local first = view.art
        love.keypressed("t")
        repeat
            assert.is_function(view.art.Secret, view.art.title)
            seen = seen + 1
            love.keypressed("down")
        until view.art == first or seen > 30
        assert.is_true(seen > 8)
    end)

    it("have it in World of Warcraft too", function()
        local love = start({ ["settings.txt"] = "theme wow" })
        love.keypressed("right")
        run(love, 3)
        catch(love, 4)
        assert.is_true(love.says("At least I have chicken."))
    end)
end)

it("does not take the sounds of one theme along to the next", function()
    local love = start({ ["settings.txt"] = "theme duke" })
    run(love, 0.1)
    local line = love.sources[love.played[1]]
    assert.is_true(line.isPlaying())
    love.keypressed("t")
    love.keypressed("down")
    assert.is_false(line.isPlaying())
end)

describe("the themes with an old game", function()
    ---As they are kept after the game was dragged onto the window.
    local function taken(list, folder, settings)
        local files = { ["settings.txt"] = settings or "" }
        for name in LISTS[list]:gsub("#[^\n]*", ""):gmatch("%S+/%S+") do
            -- A picture: its sizes, and its colours.
            local data = name:find("/tile/") and "\64\0\64\0" .. ("rgba"):rep(64 * 64) or name
            files[folder .. "/" .. name:gsub("/", "-")] = data
        end
        return files
    end

    -- What makes a sound of the game playable says which it was.
    before_each(function()
        package.loaded["src.oldsound"] = function(data)
            if data == "rubbish" then error("no sound") end
            return data, "sound.wav"
        end
        package.loaded["src.duke"], package.loaded["src.yuri"] = nil, nil
        package.loaded["src.keeper"], package.loaded["src.tibsun"] = nil, nil
        package.loaded["src.shp"] = function(data, palette)
            assert(data ~= "rubbish" and palette)
            return 64, 48, ("rgba"):rep(64 * 48)
        end
    end)
    after_each(function()
        package.loaded["src.shp"] = nil
        package.loaded["src.oldsound"], package.loaded["src.duke"], package.loaded["src.yuri"] = nil, nil, nil
    end)

    local love
    ---@param list string
    ---@param sound string of the list
    ---@return number count of how often it was heard
    local function heard(list, sound)
        local line, count = LISTS[list]:match("\nsound " .. sound .. " ([^\n]+)") .. " ", 0
        for _, played in ipairs(love.played) do
            if line:find(played .. " ", 1, true) then count = count + 1 end
        end
        return count
    end
    local function drew(pattern)
        for _, image in ipairs(love.images) do
            if type(image) == "string" and image:find(pattern, 1, true) then return true end
        end
        return false
    end

    local function game(state, more)
        local one = {
            level = 1,
            shield = 0,
            hunters = {},
            player = {},
            machine = { time = 0 },
            State = function()
                return state
            end,
            Where = function()
                return 5, 5
            end,
        }
        for key, value in pairs(more or {}) do
            one[key] = value
        end
        return one
    end
    local screen = {
        Frame = function()
            return 1, 0, 0, 400, 500
        end,
        Text = function(text)
            love.texts[#love.texts + 1] = text
        end,
    }

    ---A theme by itself, with its game or without.
    local function theme(module, list, folder)
        love = FakeLove({})
        local addon = LoadAddon()
        addon.db = { profile = { board = "blackfathom", sounds = true } }
        local files = folder and taken(list, folder) or {}
        return require(module)(love, LISTS[list], function(name)
            return folder and files[folder .. "/" .. name:gsub("/", "-")]
        end, addon),
            addon
    end

    local function catch(art, count)
        art.OnEvent("shield")
        for _ = 1, count do
            art.OnEvent("slay")
        end
    end

    ---One of which there is no game.
    local function original(module)
        love = FakeLove({})
        local addon = LoadAddon()
        addon.db = { profile = { board = "blackfathom", sounds = true } }
        return require(module)(love, addon), addon
    end

    local OF_GAMES = {
        duke = "duke3d.txt",
        yuri = "ra2.txt",
        keeper = "dk2.txt",
        warcraft3 = "warcraft3.txt",
        tibsun = "tibsun.txt",
        generals = "generals.txt",
    }
    -- Who begins, for who has no hero.
    local FIRST = { warcraft3 = "peon", tibsun = "visceroid" }
    -- Whose first line is somebody else's.
    local SPEAKS = { warcraft3 = "peon-level", tibsun = "" }
    for name, says in pairs({
        duke = "Come get some!",
        yuri = "Your mind is open.",
        robot = "UNIT 01 ONLINE",
        keeper = "The cellar is open.",
        warcraft3 = "Me dig.",
        tibsun = "Blub.",
        generals = "New day. Old shoes.",
        jungle = "Ook ook!",
        stars = "To the stars!",
        elf = "The road is yours.",
        plumber = "Who called a plumber?",
    }) do
        it("are there without a game, painted, with lines of their own: " .. name, function()
            love = start({ ["settings.txt"] = "theme " .. name })
            run(love, 0.1)
            assert.is_true(love.says(says))
            assert.is_true(drew("painted/" .. name .. "/" .. (FIRST[name] or "hero")))
            assert.is_truthy(love.played[1]:find("painted/" .. name .. "/" .. (SPEAKS[name] or "level-"), 1, true))
        end)

        it("have every picture and sound that was made for them: " .. name, function()
            local art = OF_GAMES[name] and theme("src." .. name, OF_GAMES[name]) or original("src." .. name)
            -- Every one is a file, whichever of them comes.
            for _ = 1, 40 do
                for kit in pairs({
                    [416] = 1,
                    [417] = 1,
                    [414] = 1,
                    [420] = 1,
                    [1489] = 1,
                    [878] = 1,
                    [888] = 1,
                    [120] = 1,
                }) do
                    art.Play(kit)
                end
                art.OnEvent("over")
                catch(art, 4)
                for _, sound in ipairs({ "thunder", "idle", "chat", "damn" }) do
                    art.Play(sound)
                end
                if art.NextLevel then art.NextLevel() end
                for _, cast in ipairs({ art.voices.RACES, art.voices.CREATURES }) do
                    for _, voice in pairs(cast) do
                        voice = voice[1] or voice
                        for _, what in ipairs({ "laugh", "chicken", "rude", "death" }) do
                            art.Play(voice[what])
                        end
                    end
                end
            end
            local faces = { "murloc", "coin", "big" }
            for race in pairs(art.voices.RACES) do
                faces[#faces + 1] = race .. "1"
            end
            for _, creature in pairs(art.voices.CREATURES) do
                faces[#faces + 1] = creature.name
            end
            local files = {}
            for _, face in ipairs(faces) do
                files[assert(art.Icon(face), face).data] = true
            end
            for _, board in ipairs({ "blackfathom", "sunkentemple" }) do
                assert.is_true(art.HasBoard(board))
                files[art.Board(board, 1).data], files[art.Board(board, 2).data] = true, true
            end
            for _, played in ipairs(love.played) do
                files[played] = true
            end
            for file in pairs(files) do
                local there = io.open(file, "rb")
                assert.is_truthy(there, file)
                there:close()
            end
        end)
    end

    describe("Warcraft III", function()
        local WORKERS = { "peon", "peasant", "acolyte", "wisp" }
        local ARMIES = {
            human = { "footman", "knight", "rifleman", "sorceress" },
            orc = { "grunt", "raider", "headhunter", "shaman" },
            nightElf = { "druid", "huntress", "archer", "dryad" },
            undead = { "abomination", "ghoul", "cryptfiend", "necromancer" },
        }
        local OWN = { peon = "orc", peasant = "human", acolyte = "undead", wisp = "nightElf" }

        it("has another worker every level, and the army of another race behind it", function()
            local art = theme("src.warcraft3", "warcraft3.txt")
            for level = 1, 8 do
                art.NextLevel()
                local worker = WORKERS[(level - 1) % 4 + 1]
                assert.are.equal("painted/warcraft3/" .. worker .. ".png", art.Icon("murloc").data)
                local hunts = art.voices.CLASSES.warrior[1]
                local race
                for name, army in pairs(ARMIES) do
                    if army[1] == hunts then race = name end
                end
                assert.is_truthy(race)
                assert.are_not.equal(OWN[worker], race)
                for i, kind in ipairs({ "warrior", "rogue", "hunter", "mage" }) do
                    assert.are.same({ ARMIES[race][i] }, art.voices.CLASSES[kind])
                end
            end
        end)

        it("has the worker of the board and those who hunt it from one draw", function()
            love = start({ ["settings.txt"] = "theme warcraft3" })
            run(love, 0.1)
            local army = love.controller().view.art.voices.CLASSES
            for _, kind in ipairs({ "warrior", "rogue", "hunter", "mage" }) do
                assert.is_true(drew("painted/warcraft3/" .. army[kind][1]))
            end
        end)

        it("shows nobody among those who hunt with the face of the worker", function()
            local art = theme("src.warcraft3", "warcraft3.txt")
            for _, creature in pairs(art.voices.CREATURES) do
                assert.are.equal("painted/warcraft3/" .. creature.name .. ".png", art.Icon(creature.name).data)
            end
        end)

        it("has the game's faces, ground, voices and music", function()
            love = start(taken("warcraft3.txt", "warcraft3", "theme warcraft3"))
            run(love, 0.1)
            assert.is_true(drew("portrait"))
            assert.is_false(drew("painted/warcraft3/"))
            assert.are.equal(1, heard("warcraft3.txt", "peon%-level"))
            assert.is_truthy(love.music.data:find("mp3music", 1, true))
        end)

        it("answers a click, and gets annoyed when it goes on, until there is nothing left to say", function()
            local art, addon = theme("src.warcraft3", "warcraft3.txt", "warcraft3")
            art.NextLevel()
            local function click()
                for _, source in pairs(love.sources) do
                    source.stop()
                end
                art.Click()
                return love.played[#love.played]
            end
            for _ = 1, 3 do
                assert.is_truthy(click():find("peonwhat", 1, true))
            end
            for i = 1, 4 do
                assert.is_truthy(click():find("peonpissed" .. i, 1, true))
            end
            local count = #love.played
            click()
            assert.is_truthy(love.played[#love.played]:find("sheepwhat", 1, true))
            assert.are.equal(count + 1, #love.played)
            -- Without sounds there is nothing to answer.
            addon.db.profile.sounds = false
            count = #love.played
            click()
            assert.are.equal(count, #love.played)
        end)

        it("does not count a click while it talks, and forgets the clicks of a while ago", function()
            local art = theme("src.warcraft3", "warcraft3.txt", "warcraft3")
            art.NextLevel()
            art.Click()
            for _ = 1, 9 do
                art.Click()
            end
            assert.are.equal(1, #love.played)
            for _ = 1, 2 do
                love.audio.stop()
                art.Click()
            end
            love.audio.stop()
            love.time = 60
            art.Click()
            assert.is_truthy(love.played[4]:find("peonwhat", 1, true))
        end)

        it("does not answer through what somebody else says, and nobody talks through its answer", function()
            local art = theme("src.warcraft3", "warcraft3.txt", "warcraft3")
            art.NextLevel()
            for _, sound in ipairs({ "footman", "footman-death", "level", "death" }) do
                love.audio.stop()
                local count = #love.played
                art.Play(sound)
                assert.are.equal(count + 1, #love.played)
                art.Click()
                assert.are.equal(count + 1, #love.played)
            end
            love.audio.stop()
            local count = #love.played
            art.Click()
            art.Play("footman")
            assert.are.equal(count + 1, #love.played)
            -- Who is caught, and a coin, are heard all the same.
            art.Play("footman-death")
            art.Play("coin")
            assert.are.equal(count + 3, #love.played)
        end)

        it("answers wherever the mouse is, and to the key that is on no list", function()
            love = start(taken("warcraft3.txt", "warcraft3", "theme warcraft3"))
            run(love, 0.1)
            for _, press in ipairs({
                function()
                    love.mousepressed(3, 3)
                end,
                function()
                    love.keypressed("c")
                end,
            }) do
                love.controller().game.State = function()
                    return "playing"
                end
                love.audio.stop()
                local count = #love.played
                press()
                assert.are.equal(count + 1, #love.played)
            end
        end)

        it("sends a sheep over for who takes all four, and it goes off", function()
            local art = theme("src.warcraft3", "warcraft3.txt", "warcraft3")
            art.NextLevel()
            catch(art, 3)
            assert.are.equal(0, heard("warcraft3.txt", "sheep"))
            catch(art, 4)
            assert.are.equal(1, heard("warcraft3.txt", "sheep"))
            art.PaintOver(screen)
            local count = #love.images
            assert.are.equal("item", love.images[count])
            assert.are.equal(0, heard("warcraft3.txt", "boom"))
            love.time = 3.4
            art.Watch(game("playing"))
            art.Watch(game("playing"))
            assert.are.equal(1, heard("warcraft3.txt", "boom"))
            art.PaintOver(screen)
            assert.are.equal(count, #love.images)
            love.time = 10
            local circles = love.circles
            art.PaintOver(screen)
            assert.are.equal(circles, love.circles)
        end)
    end)

    describe("Tiberian Sun", function()
        local CREATURES = {
            visceroid = { "mammoth", "buggy", "gunship", "stealth" },
            harvester = { "blob", "fiend", "floater", "veinhole" },
        }

        it("has a visceroid and a harvester by turns, each with its own that hunts it", function()
            local art = theme("src.tibsun", "tibsun.txt")
            local armies = {}
            for level = 1, 60 do
                art.NextLevel()
                local hero = level % 2 == 1 and "visceroid" or "harvester"
                assert.are.equal("painted/tibsun/" .. hero .. ".png", art.Icon("murloc").data)
                armies[art.voices.CLASSES.warrior[1]] = true
                for i, kind in ipairs({ "warrior", "rogue", "hunter", "mage" }) do
                    local creature = art.voices.CREATURES[kind]
                    assert.are.equal(CREATURES[hero][i], creature.name)
                    assert.are.equal("painted/tibsun/" .. creature.name .. ".png", art.Icon(creature.name).data)
                end
            end
            assert.are.same({ disc = true, cyborg = true, ghost = true }, armies)
        end)

        it("has two small visceroids become a large one, as long as the shield lasts", function()
            local art = theme("src.tibsun", "tibsun.txt")
            art.NextLevel()
            assert.are.equal("painted/tibsun/visceroid.png", art.Icon("big").data)
            art.Watch(game("playing", { shield = 3 }))
            assert.are.equal("painted/tibsun/blob.png", art.Icon("murloc").data)
            art.Watch(game("playing"))
            assert.are.equal("painted/tibsun/visceroid.png", art.Icon("murloc").data)
            art.NextLevel()
            assert.are.equal("painted/tibsun/blue.png", art.Icon("big").data)
            art.Watch(game("playing", { shield = 3 }))
            assert.are.equal("painted/tibsun/harvester.png", art.Icon("murloc").data)
        end)

        it("has the computer of who hunts say something, and the driver of the harvester", function()
            local art = theme("src.tibsun", "tibsun.txt", "tibsun")
            for level = 1, 40 do
                art.NextLevel()
                local isNod = art.voices.CLASSES.warrior[1] == "cyborg"
                local side = isNod and "Speech02" or "Speech01"
                love.audio.stop()
                art.Play(416)
                local line = love.played[#love.played]
                assert.is_truthy(line:find(level % 2 == 1 and side or "/25-I", 1, true), line)
                love.audio.stop()
                art.Play("idle")
                line = love.played[#love.played]
                assert.is_truthy(line:find(level % 2 == 0 and "/25-I" or isNod and "/01-I" or "/00-I", 1, true), line)
            end
        end)

        it("has the game's faces, but paints who has none there", function()
            local art = theme("src.tibsun", "tibsun.txt", "tibsun")
            art.NextLevel()
            assert.is_truthy(art.Icon("disc1").data:find("portrait", 1, true))
            assert.are.equal("painted/tibsun/elder.png", art.Icon("elder1").data)
            assert.are.equal("painted/tibsun/visceroid.png", art.Icon("murloc").data)
            art.NextLevel()
            assert.is_truthy(art.Icon("murloc").data:find("portrait", 1, true))
        end)

        it("has the game's music", function()
            love = start(taken("tibsun.txt", "tibsun", "theme tibsun"))
            run(love, 0.1)
            assert.is_truthy(love.music.data:find("SCORES.MIX", 1, true))
        end)

        it("has an ion storm for who takes all four, with a bolt at a time", function()
            local art = theme("src.tibsun", "tibsun.txt", "tibsun")
            art.NextLevel()
            art.PaintOver(screen)
            catch(art, 4)
            assert.are.equal("Ion storm!", art.Message(game("playing"), ""))
            art.PaintOver(screen)
            for i = 1, 60 do
                love.time = i / 10
                art.Watch(game("playing"))
                art.PaintOver(screen)
            end
            assert.are.equal(6, heard("tibsun.txt", "thunder"))
            assert.are.equal("", art.Message(game("playing"), ""))
        end)
    end)

    describe("Generals", function()
        it("has another army every level, always one of a side", function()
            local art = theme("src.generals", "generals.txt")
            local seen = {}
            for _ = 1, 60 do
                art.NextLevel()
                seen[art.voices.CLASSES.warrior[1] .. " " .. art.voices.CLASSES.mage[1]] = true
            end
            assert.are.same(
                { ["ranger defender"] = true, ["redguard hacker"] = true, ["rebel rocketeer"] = true },
                seen
            )
        end)

        it("has the game's faces, voices and music", function()
            love = start(taken("generals.txt", "generals", "theme generals"))
            run(love, 0.1)
            assert.is_true(drew("portrait"))
            assert.is_false(drew("painted/generals/hero"))
            assert.are.equal(1, heard("generals.txt", "level"))
            assert.is_truthy(love.music.data:find("Music.big", 1, true))
        end)

        it("has shoes for everybody when he takes all four, and he is thankful", function()
            local art, addon = theme("src.generals", "generals.txt", "generals")
            art.PaintOver(screen)
            local count = #love.images
            catch(art, 4)
            assert.are.equal("Shoes for everybody!", art.Message(game("playing"), ""))
            assert.are.equal(1, heard("generals.txt", "thanks"))
            love.time = 3
            art.PaintOver(screen)
            assert.is_true(#love.images > count + 3)
            assert.are.equal("painted/generals/shoes.png", love.images[#love.images])
            -- Without sounds he does not say so.
            addon.db.profile.sounds = false
            love.time = 10
            catch(art, 4)
            assert.are.equal(1, heard("generals.txt", "thanks"))
        end)
    end)

    describe("Duke Nukem 3D", function()
        it("has the game's figures, stone, sounds and music", function()
            love = start(taken("duke3d.txt", "duke3d", "theme duke"))
            run(love, 0.1)
            assert.is_true(drew("portrait 1.00 0.50 0.25"))
            for _, name in ipairs({ "hero", "street", "pig", "atom" }) do
                assert.is_false(drew("painted/duke/" .. name), name)
            end
            assert.are.equal(1, heard("duke3d.txt", "level"))
            assert.is_truthy(love.music.data:find("^music/"))
        end)

        it("has powers of its own, and says something about them", function()
            love = start(taken("duke3d.txt", "duke3d", "theme duke"))
            run(love, 0.1)
            local one = love.controller().game
            love.played, love.images = {}, {}
            one.power = { kind = "ward", time = 9, cell = 20, progress = 0, dir = 1 }
            love.draw()
            assert.is_false(drew("painted/powers/"))
            one:Tell("take", 1)
            assert.are.equal(1, heard("duke3d.txt", "haste"))
            assert.are.equal(1, heard("duke3d.txt", "groovy"))
        end)

        it("has a toilet for the power that takes a hit: he uses it, and then feels better", function()
            local art = theme("src.duke", "duke3d.txt", "duke3d")
            love.played = {}
            art.OnEvent("take", 5)
            art.Watch(game("playing"))
            assert.are.equal(0, heard("duke3d.txt", "groovy") + heard("duke3d.txt", "relief"))
            love.time = love.time + 0.9
            art.Watch(game("playing"))
            assert.are.equal(0, heard("duke3d.txt", "flush"))
            love.time = love.time + 0.2
            art.Watch(game("playing"))
            art.Watch(game("playing"))
            assert.are.equal(1, heard("duke3d.txt", "flush"))
            assert.are.equal(1, heard("duke3d.txt", "relief"))
        end)

        it("says what a power is in the game, and has a line of ours without it", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            local taking = game("playing", { took = "vanish" })
            assert.are.equal("Holoduke!", art.Message(taking, addon.L.vanish))
            love = start({ ["settings.txt"] = "theme duke" })
            run(love, 0.1)
            love.played = {}
            love.controller().game:Tell("take", 1)
            assert.is_true(
                love.played[1]:find("painted/duke/get-", 1, true) ~= nil
                    or love.played[2]:find("painted/duke/get-", 1, true) ~= nil
            )
        end)

        it("does without files that are damaged", function()
            local files = taken("duke3d.txt", "duke3d", "theme duke")
            for name in pairs(files) do
                if name:find("^duke3d/") then files[name] = "rubbish" end
            end
            love = start(files)
            run(love, 0.1)
            assert.is_true(drew("painted/duke/hero"))
            assert.is_true(drew("painted/duke/street"))
            assert.is_truthy(love.played[1]:find("painted/duke/level-", 1, true))
        end)

        it("begins a level with the war far away, nearer the harder it is, under what he says", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            local wars = {}
            for i, difficulty in ipairs(addon.Levels.ORDER) do
                love.played = {}
                art.OnEvent("level")
                art.Watch(game("ready", { difficulty = difficulty }))
                art.Watch(game("ready", { difficulty = difficulty }))
                assert.are.equal(1, heard("duke3d.txt", "war%-" .. difficulty))
                assert.is_true(love.sources[love.played[1]]:getVolume() < 1)
                assert.is_nil(wars[love.played[1]])
                wars[love.played[1]] = i
            end
            addon.db.profile.sounds = false
            love.played = {}
            art.OnEvent("level")
            art.Watch(game("ready", { difficulty = "easy" }))
            assert.are.equal(0, #love.played)
        end)

        it("has him say something when a level is done", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            art.OnEvent("cleared")
            assert.are.equal(1, heard("duke3d.txt", "won"))
            addon.db.profile.sounds = false
            art.OnEvent("cleared")
            assert.are.equal(1, heard("duke3d.txt", "won"))
        end)

        it("lets an alien have its say when it catches him, and swears when that is over", function()
            local art = theme("src.duke", "duke3d.txt", "duke3d")
            for _, cast in ipairs({ art.voices.RACES, art.voices.CREATURES }) do
                for _, voice in pairs(cast) do
                    voice = voice[1] or voice
                    assert.are.equal(voice.rude, voice.cry)
                    assert.are_not.equal(voice.rude, voice.laugh)
                end
            end
            local his = art.Play(417)
            art.OnEvent("death")
            local line = art.Play("pig-rude")
            assert.are.equal(1, heard("duke3d.txt", "pig%-rude"))
            assert.is_false(his.isPlaying())
            love.time = 5
            art.Watch(game("dying"))
            assert.are.equal(0, heard("duke3d.txt", "damn"))
            line:stop()
            art.Watch(game("dying"))
            assert.are.equal(1, heard("duke3d.txt", "damn"))
        end)

        it("lets him say one thing at a time, and swear when he was caught", function()
            local art = theme("src.duke", "duke3d.txt", "duke3d")
            local first = art.Play(417)
            art.Play(1489)
            assert.is_true(first.isPlaying())
            art.Play(414)
            assert.is_false(first.isPlaying())
            art.OnEvent("death")
            art.Watch(game("dying"))
            assert.are.equal(0, heard("duke3d.txt", "damn"))
            love.time = 1.5
            art.Watch(game("dying"))
            art.Watch(game("dying"))
            assert.are.equal(1, heard("duke3d.txt", "damn"))
        end)

        it("has the light of the atom on who flees, of the game or painted", function()
            local art = theme("src.duke", "duke3d.txt", "duke3d")
            assert.is_truthy(art.Icon("converted-pig1").data:find("portrait", 1, true))
            assert.are_not.equal(art.Icon("pig1").data, art.Icon("converted-pig1").data)
            art = theme("src.duke", "duke3d.txt")
            assert.is_truthy(art.Icon("converted-ogre").data:find("painted/duke/ogre.png 0.58", 1, true))
        end)

        it("does not let him be quiet for long, unless nobody is there", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            love.time = 8
            art.Watch(game("playing"))
            assert.are.equal(0, #love.played)
            love.time = 10
            love.away = true
            art.Watch(game("playing"))
            assert.are.equal(0, #love.played)
            love.away = false
            addon.db.profile.sounds = false
            art.Watch(game("playing"))
            assert.are.equal(0, #love.played)
            addon.db.profile.sounds = true
            art.Watch(game("playing"))
            art.Watch(game("playing"))
            assert.are.equal(1, heard("duke3d.txt", "idle"))
            love.time = 30
            art.Watch(game("over"))
            assert.are.equal(1, #love.played)
        end)

        it("asks what he waits for only when he stands still", function()
            local art = theme("src.duke", "duke3d.txt", "duke3d")
            for time = 1, 10 do
                love.time = time
                art.Watch(game("playing", { player = { cell = time } }))
            end
            assert.are.equal(1, heard("duke3d.txt", "chat"))
            assert.are.equal(0, heard("duke3d.txt", "idle"))
            for _, source in pairs(love.sources) do
                source.stop()
            end
            love.time = 20
            art.Watch(game("playing", { player = { cell = 10 } }))
            assert.are.equal(1, heard("duke3d.txt", "idle"))
        end)

        it("has a nest of the aliens, with a glow, of the game or painted", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            local street = art.Board("blackfathom", 1).data
            art.PaintBoard(game("playing"), 20)
            assert.are.equal(0, love.circles)
            art.PaintBoard(game("playing"), 20)
            addon.db.profile.board = "sunkentemple"
            assert.are_not.equal(street, art.Board("sunkentemple", 1).data)
            art.PaintBoard(game("playing"), 20)
            assert.is_true(love.circles > 0)
            art = theme("src.duke", "duke3d.txt")
            assert.are.equal("painted/duke/hive-wall.jpg", art.Board("sunkentemple", 1).data)
        end)

        it("sets off one bomb after another when he catches all four with one atom", function()
            local art, addon = theme("src.duke", "duke3d.txt", "duke3d")
            catch(art, 3)
            assert.are.equal("", art.Message(game("playing"), ""))
            catch(art, 4)
            assert.are.equal(1, heard("duke3d.txt", "king"))
            assert.are.equal("What a mess!", art.Message(game("playing"), ""))
            -- The joke about the last one does not come through it.
            assert.is_nil(art.Play(414))
            for time = 1, 2 do
                love.time = time
                art.Watch(game("playing"))
            end
            local booms = heard("duke3d.txt", "boom")
            assert.are.equal(2, booms)
            local images = #love.images
            art.PaintOver(screen)
            assert.is_true(#love.images > images)
            addon.db.profile.sounds = false
            love.time = 3
            art.Watch(game("playing"))
            assert.are.equal(booms, heard("duke3d.txt", "boom"))
            addon.db.profile.sounds = true
            love.time = 9
            art.Watch(game("playing"))
            assert.are.equal(booms, heard("duke3d.txt", "boom"))
            images = #love.images
            art.PaintOver(screen)
            assert.are.equal(images, #love.images)
            assert.are.equal("", art.Message(game("playing"), ""))
        end)

        it("has a painted bomb without the game", function()
            local art = theme("src.duke", "duke3d.txt")
            catch(art, 4)
            love.time = 1
            art.PaintOver(screen)
            assert.is_true(drew("painted/duke/blast.png"))
        end)
    end)

    describe("Red Alert 2", function()
        it("has the game's voices and music", function()
            love = start(taken("ra2.txt", "ra2", "theme yuri"))
            run(love, 0.1)
            assert.is_true(drew("portrait"))
            -- Only what lies on the ground is painted.
            for _, image in ipairs(love.images) do
                assert.is_truthy(
                    not image:find("painted/yuri/%l+%.png")
                        or image:find("brain", 1, true)
                        or image:find("ore", 1, true)
                )
            end
            assert.are.equal(1, heard("ra2.txt", "level"))
            assert.is_truthy(love.music.data:lower():find("%.wav$"))
            assert.are.equal(1, love.threads)
        end)

        it("has him speak of being caught, and of who stands still or walks on", function()
            local art = theme("src.yuri", "ra2.txt", "ra2")
            art.OnEvent("death")
            love.time = 2
            art.Watch(game("playing"))
            assert.are.equal(1, heard("ra2.txt", "damn"))
            love.sources[love.played[#love.played]]:stop()
            love.time = 40
            art.Watch(game("playing"))
            assert.are.equal(1, heard("ra2.txt", "idle") + heard("ra2.txt", "chat"))
        end)

        it("has the computer of one of the three sides bring the news, before he speaks himself", function()
            local art = theme("src.yuri", "ra2.txt", "ra2")
            local seen = {}
            for _ = 1, 60 do
                art.NextLevel()
                love.audio.stop()
                art.Play("over")
                local line = love.played[#love.played]
                seen[line:match("(c%l+)%d+%.wav$") or line] = true
                assert.are.equal(0, heard("ra2.txt", "over"))
            end
            assert.are.same({ ceva = true, csof = true, cyur = true }, seen)
            love.audio.stop()
            art.Watch(game("over"))
            assert.are.equal(1, heard("ra2.txt", "over"))
            -- A crowd cheers through it.
            love.audio.stop()
            local count = #love.played
            art.Play("cleared")
            assert.are.equal(count + 2, #love.played)
            -- Without the game there is none.
            art = theme("src.yuri", "ra2.txt")
            art.Play("over")
            assert.are.same({ "painted/yuri/over-1.ogg" }, love.played)
        end)

        it("has one of those who run cry out, but not when the brain is spent", function()
            local art, Addon = theme("src.yuri", "ra2.txt", "ra2")
            Addon.Voices = { faces = { "tesla1", "commando2", "spider" } }
            art.OnEvent("shield")
            art.Watch(game("playing", { shield = 5 }))
            assert.are.equal(0, heard("ra2.txt", "tesla%-fear"))
            love.time = 3
            art.Watch(game("playing", { shield = 3 }))
            art.Watch(game("playing", { shield = 3 }))
            assert.are.equal(1, heard("ra2.txt", "tesla%-fear"))
            art.OnEvent("shield")
            love.time = 6
            art.Watch(game("playing"))
            assert.are.equal(1, heard("ra2.txt", "tesla%-fear"))
        end)

        it("gives who obeys his colour, and has a wave for who takes all four", function()
            local art = theme("src.yuri", "ra2.txt")
            assert.is_truthy(art.Icon("converted-tesla1").data:find("painted/yuri/tesla.png 1.05 0.62 1.30", 1, true))
            art = theme("src.yuri", "ra2.txt", "ra2")
            assert.is_truthy(art.Icon("converted-tesla1").data:find("portrait", 1, true))
            art.PaintBoard(game("playing"), 20)
            catch(art, 4)
            assert.are.equal(1, heard("ra2.txt", "prime"))
            assert.are.equal("Yuri is master!", art.Message(game("playing"), ""))
            love.time = 0.5
            art.PaintBoard(game("playing"), 20)
        end)
    end)

    describe("a power in the style of a game", function()
        local KINDS = { "haste", "freeze", "blast", "vanish", "ward" }
        local SOUNDS = { "haste", "freeze", "blast", "vanish", "ward", "broken" }
        -- What one is called there: the one with which they lose sight of you.
        local STYLED = {
            { name = "keeper", list = "dk2.txt", folder = "dk2", says = "Nobody here but us rocks." },
            { name = "warcraft3", list = "warcraft3.txt", folder = "warcraft3", says = "Wind Walk!" },
            {
                name = "diablo2",
                module = "diablo",
                list = "diablo2.txt",
                folder = "diablo2",
                says = "Cloak of Shadows!",
            },
            { name = "yuri", list = "ra2.txt", folder = "ra2", says = "Mirage!" },
            { name = "aoe2", list = "aoe2.txt", folder = "aoe2", says = "Garrisoned!" },
            { name = "tibsun", list = "tibsun.txt", folder = "tibsun", says = "Stealth generator!" },
            { name = "generals", list = "generals.txt", folder = "generals", says = "Camouflage!" },
        }

        before_each(function()
            package.loaded["src.playable"] = function(data)
                return data, "sound.wav"
            end
            package.loaded["src.aoe2"] = nil
        end)
        after_each(function()
            package.loaded["src.playable"], package.loaded["src.aoe2"] = nil, nil
        end)

        ---The game that is played tells of a power, the first or the second time that it is taken or used up.
        ---@param files table
        ---@param sound string
        local function tell(files, sound)
            love = start(files)
            run(love, 0.1)
            love.played = {}
            for number, kind in ipairs(KINDS) do
                if kind == sound then love.controller().game:Tell("take", number) end
            end
            if sound == "broken" then love.controller().game:Tell("ward", 1) end
        end

        for _, one in ipairs(STYLED) do
            local ours = "painted/" .. one.name .. "/"
            local module = "src." .. (one.module or one.name)

            it("is painted, and has a sound of its own without the game: " .. one.name, function()
                local art = theme(module, one.list)
                for _, kind in ipairs(KINDS) do
                    assert.are.equal(ours .. kind .. ".png", art.Icon(kind).data)
                end
                for _, sound in ipairs(SOUNDS) do
                    love.played = {}
                    assert.is_truthy(art.Play(sound))
                    assert.are.same({ ours .. sound .. "-1.ogg" }, love.played)
                    local file = io.open(ours .. sound .. "-1.ogg", "rb")
                    assert.is_truthy(file, one.name .. " " .. sound)
                    file:close()
                end
            end)

            it("sounds as in the game when it is there: " .. one.name, function()
                for _, sound in ipairs(SOUNDS) do
                    tell(taken(one.list, one.folder, "theme " .. one.name), sound)
                    if LISTS[one.list]:find("\nsound " .. sound .. " ") then
                        assert.are.equal(1, heard(one.list, sound), sound)
                        assert.are.equal(1, #love.played, sound)
                    else
                        assert.are.same({ ours .. sound .. "-1.ogg" }, love.played)
                    end
                end
            end)

            it("is ours for who took the game before the powers were asked of it: " .. one.name, function()
                local files = taken(one.list, one.folder, "theme " .. one.name)
                for _, sound in ipairs(SOUNDS) do
                    for line in LISTS[one.list]:gmatch("[^\n]+") do
                        for file in (line:match("^%l+ " .. sound .. " (.+)$") or ""):gmatch("%S+") do
                            files[one.folder .. "/" .. file:gsub("/", "-")] = nil
                        end
                    end
                end
                tell(files, "haste")
                assert.are.same({ ours .. "haste-1.ogg" }, love.played)
                assert.are.equal(ours .. "haste.png", love.controller().view.art.Icon("haste").data)
            end)

            it("is called by its name there, and only while that is said: " .. one.name, function()
                local art, addon = theme(module, one.list)
                local taking = game("playing", { took = "vanish" })
                assert.are.equal(one.says, art.Message(taking, addon.L.vanish))
                assert.are.equal("PAUSED", art.Message(taking, "PAUSED"))
            end)
        end

        it("has the icon of the game in Warcraft III", function()
            local art = theme("src.warcraft3", "warcraft3.txt", "warcraft3")
            for _, kind in ipairs(KINDS) do
                assert.is_nil(tostring(art.Icon(kind).data):find("painted", 1, true), kind)
            end
        end)
    end)

    describe("Dungeon Keeper 2", function()
        it("has the game's voices, sounds and music", function()
            love = start(taken("dk2.txt", "dk2", "theme keeper"))
            run(love, 0.1)
            assert.are.equal(1, heard("dk2.txt", "level"))
            assert.is_truthy(love.music.data:lower():find("%.mp2$"))
        end)

        it("wakes the reaper with the heart, and has an imp again after it", function()
            local art = theme("src.keeper", "dk2.txt", "dk2")
            art.Watch(game("playing"))
            assert.are.equal("painted/keeper/hero.png", art.Icon("murloc").data)
            art.Watch(game("playing", { shield = 3 }))
            assert.are.equal("painted/keeper/reaper.png", art.Icon("murloc").data)
            art.PaintBoard(game("playing", { shield = 3 }), 20)
            art.Watch(game("playing"))
            assert.are.equal("painted/keeper/hero.png", art.Icon("murloc").data)
        end)

        it("lets the adviser finish, and then has the last of what he had to say", function()
            local art, addon = theme("src.keeper", "dk2.txt", "dk2")
            local first = art.Play("cleared")
            art.Play("damn")
            art.Play("level")
            art.Watch(game("playing"))
            assert.is_true(first.isPlaying())
            assert.are.equal(1, #love.played)
            first:stop()
            art.Watch(game("playing"))
            assert.are.equal(2, #love.played)
            assert.are.equal(1, heard("dk2.txt", "level"))
            assert.are.equal(0, heard("dk2.txt", "damn"))
            -- What waits while the sounds go off does not come later.
            art.Play("damn")
            addon.db.profile.sounds = false
            art.Watch(game("playing"))
            addon.db.profile.sounds = true
            art.Watch(game("playing"))
            assert.are.equal(0, heard("dk2.txt", "damn"))
        end)

        it("makes fun of who does nothing", function()
            local art = theme("src.keeper", "dk2.txt", "dk2")
            love.time = 13
            art.Watch(game("ready"))
            assert.are.equal(1, heard("dk2.txt", "idle"))
        end)

        it("has a disco for who catches all four with one heart, in place of its music", function()
            local art = theme("src.keeper", "dk2.txt", "dk2")
            local music = art.Music()
            music:setVolume(0.4)
            catch(art, 4)
            art.Watch(game("playing"))
            assert.are.equal(1, heard("dk2.txt", "disco"))
            assert.are.equal(1, heard("dk2.txt", "king"))
            assert.are.equal(0, music:getVolume())
            assert.are.equal("Jackpot!", art.Message(game("playing"), ""))
            local moves = #love.moves
            art.PaintBoard(game("playing"), 20)
            art.PaintOver(screen)
            assert.is_true(#love.moves > moves)
            -- It dies away, and stops when it is over or when he is caught.
            local disco = love.sources[love.played[#love.played]]
            local loud = disco:getVolume()
            love.time = 13.5
            art.Watch(game("playing"))
            assert.is_true(disco:getVolume() < loud and disco:getVolume() > 0)
            love.time = 60
            art.Watch(game("playing"))
            assert.are.equal(0.4, music:getVolume())
            assert.are.equal("", art.Message(game("playing"), ""))
            catch(art, 4)
            art.Watch(game("playing"))
            assert.are.equal(0, music:getVolume())
            art.OnEvent("death")
            art.Watch(game("dying"))
            assert.are.equal(0.4, music:getVolume())
        end)

        it("ends the disco when a screen comes over the game", function()
            local art = theme("src.keeper", "dk2.txt", "dk2")
            local music = art.Music()
            music:setVolume(0.4)
            art.Stop()
            catch(art, 4)
            art.Watch(game("playing"))
            assert.are.equal(0, music:getVolume())
            art.Stop()
            assert.are.equal(0.4, music:getVolume())
        end)

        it("is quiet at the disco when the sounds are off, and while the game waits", function()
            local art, addon = theme("src.keeper", "dk2.txt", "dk2")
            local music = art.Music()
            music:setVolume(0.4)
            addon.db.profile.sounds = false
            catch(art, 4)
            art.Watch(game("playing"))
            assert.are.equal(0, #love.played)
            assert.are.equal(0.4, music:getVolume())
            addon.db.profile.sounds = true
            catch(art, 4)
            art.Watch(game("playing"))
            assert.are.equal(0, music:getVolume())
            art.Watch(game("playing", { paused = true }))
            assert.are.equal(0.4, music:getVolume())
        end)
    end)

    for name, own in pairs({
        stars = { said = "Light speed!", tune = "march.ogg" },
        elf = { said = "Treasure!", tune = "road.ogg" },
        plumber = { said = "Flush!", tune = "pipes.ogg" },
    }) do
        describe("the theme " .. name, function()
            it("has a surprise for who catches all four, and music", function()
                local art = original("src." .. name)
                assert.are.equal("painted/" .. name .. "/" .. own.tune, art.Music().data)
                local moves = #love.moves
                art.PaintOver(screen)
                assert.are.equal(moves, #love.moves)
                catch(art, 4)
                assert.are.equal(own.said, art.Message(game("playing"), ""))
                -- Just after it began, as in the middle nothing may be there yet.
                love.time = love.time + 0.5
                art.PaintOver(screen)
                assert.is_true(#love.moves > moves)
            end)

            it("has two boards, each with a light of its own, and the plain one without", function()
                local art, addon = original("src." .. name)
                local lights = {}
                for i, board in ipairs({ "blackfathom", "sunkentemple", "plain" }) do
                    addon.db.profile.board = board
                    local before = love.circles
                    art.PaintBoard(game("playing"), 20)
                    lights[i] = love.circles - before
                end
                assert.is_true(lights[1] > 0 and lights[2] > 0 and lights[3] == 0)
            end)
        end)
    end

    describe("the jungle", function()
        it("rains bananas on who catches all four with one barrel", function()
            local art = original("src.jungle")
            catch(art, 4)
            assert.are.equal("Bananas!", art.Message(game("playing"), ""))
            local moves = #love.moves
            art.PaintOver(screen)
            assert.is_true(#love.moves > moves)
        end)

        it("has sun in the forest, and a lamp in the mine", function()
            local art, addon = original("src.jungle")
            art.PaintBoard(game("playing"), 20)
            addon.db.profile.board = "sunkentemple"
            art.PaintBoard(game("playing"), 20)
            addon.db.profile.board = "plain"
            art.PaintBoard(game("playing"), 20)
        end)

        it("has its own music", function()
            assert.are.equal("painted/jungle/drums.ogg", original("src.jungle").Music().data)
        end)
    end)

    describe("the robot", function()
        local art
        before_each(function()
            art = original("src.robot")
        end)

        it("says it will be back, after it was caught", function()
            assert.are.equal("UNIT 01 ONLINE", art.Message(game("ready"), "Mrglglgl!"))
            art.OnEvent("death")
            assert.are.equal("I'll be back.", art.Message(game("ready"), "Mrglglgl!"))
            assert.are.equal("Paused", art.Message(game("ready", { paused = true }), "Paused"))
            art.OnEvent("level")
            assert.are.equal("UNIT 02 ONLINE", art.Message(game("ready", { level = 2 }), "Mrglglgl!"))
        end)

        it("sees as a machine while the cell works", function()
            local fleeing = { machine = { name = "fleeing" } }
            art.PaintOver(screen, game("playing"))
            assert.are.equal(0, #love.texts)
            local one = game("playing", { shield = 4.25, hunters = { fleeing, { machine = { name = "chasing" } } } })
            art.PaintBoard(one, 20)
            art.PaintOver(screen, one)
            assert.is_true(love.says("TARGETS 1") and love.says("POWER 04."))
        end)

        it("has its own music", function()
            assert.are.equal("painted/robot/night.ogg", art.Music().data)
        end)
    end)
end)
