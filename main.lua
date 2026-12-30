-- The game in a window of its own, without World of Warcraft, in LÖVE: love . [easy|normal|hard] [demo]
-- The rules are the addon's, in murgulp/. Files are read through LÖVE, as they may be inside the program.

local Addon = love.filesystem.load("murgulp/tools/load.lua")()(function(file)
    return love.filesystem.load("murgulp/" .. file)
end)
Addon.NAME = "Omnomnibus"
Addon.db = {
    profile = {
        look = "races",
        board = "blackfathom",
        foes = "adventurers",
        sounds = true,
        music = true,
        fullscreen = false,
        welcomed = false,
        updates = true,
        betas = false,
    },
}

local SCORES, SETTINGS = "scores.txt", "settings.txt"
local DIFFICULTY_KEYS = { ["1"] = "easy", ["2"] = "normal", ["3"] = "nospells", ["4"] = "hard" }
local NEXT_BOARD = {
    blackfathom = "sunkentemple",
    sunkentemple = "stranglethorn",
    stranglethorn = "wailingcaverns",
    wailingcaverns = "plain",
    plain = "blackfathom",
}
local NEXT_FOES = { adventurers = "creatures", creatures = "adventurers" }
local NEXT_LOOK = { races = "classes", classes = "discs", discs = "races" }
-- The names the game client gives keys, which the controller goes by.
local KEYS = { up = "UP", left = "LEFT", down = "DOWN", right = "RIGHT", escape = "ESCAPE" }
for key in ("wasdp"):gmatch(".") do
    KEYS[key] = key:upper()
end

local games = require("src.games")
local view = require("src.view")(Addon, love)

local packs = require("src.packs")(love)
local Treat = require("src.treat")
-- The pack that lends its sounds to a theme without its game.
local lender
for _, pack in ipairs(packs) do
    if pack.name == "dungeoncrawl" then lender = pack end
    Treat(love, Addon, pack)
end

---The theme of an installed game. A file of it: fetch/ put it in .art, or it was taken from a folder that was
---dragged onto the window.
---@param game DesktopGame
---@return table art
local function MakeArt(game)
    local art = require(game.module)(love, love.filesystem.read(game.list), function(name)
        name = games.Kept(name)
        local file = io.open(".art/" .. name, "rb")
        if not file then return (love.filesystem.read(game.folder .. "/" .. name)) end
        local data = file:read("*a")
        file:close()
        return data
    end, Addon, lender)
    if not art.OnEvent then Treat(love, Addon, art) end
    return art
end

-- Where the pictures and sounds can come from: the packs, of which the first is the game's own face, the themes that are of
-- no game, and those of the games.
local arts, ofGames = {}, {}
for i, game in ipairs(games.list) do
    ofGames[i] = MakeArt(game)
end

-- The themes that are of no game.
local originals = {}
for i, name in ipairs({ "jungle", "robot", "stars", "elf", "plumber" }) do
    originals[i] = require("src." .. name)(love, Addon)
end

---@return boolean whether the files of any game are there
local function HasGame()
    for _, art in ipairs(ofGames) do
        if art.Taken() then return true end
    end
    return false
end

---Fills the list of themes anew.
local function ListArts()
    for i = #arts, 1, -1 do
        arts[i] = nil
    end
    for _, pack in ipairs(packs) do
        arts[#arts + 1] = pack
    end
    -- Without any, the first of the games does, with discs when its files are not there.
    local first = #arts == 0 and ofGames[1]
    if first then
        arts[1] = first.Taken() and first or setmetatable({ title = "Plain discs", credits = {} }, { __index = first })
    end
    for _, art in ipairs(originals) do
        arts[#arts + 1] = art
    end
    for _, art in ipairs(ofGames) do
        if art ~= arts[1] and (art.Taken() or art.Ready()) then arts[#arts + 1] = art end
    end
end
ListArts()
view.art = arts[1]

local windows = require("src.windows")
local language = require("src.language")(Addon, love, windows.Font, windows.Language())
view.fonts = language.fonts
local checklist = require("src.checklist")(love, view, Addon.L, function(game, name)
    if love.filesystem.getInfo(game.folder .. "/" .. name) then return true end
    local file = io.open(".art/" .. name, "rb")
    if file then file:close() end
    return file ~= nil
end)
-- The theme is kept by its name, once one is chosen.
local themes
themes = require("src.themes")(love, view, Addon.L, arts, function(chosen)
    Addon.db.profile.theme = chosen.name
    view:SetArt(chosen)
end, function()
    themes.shown, checklist.shown = false, true
end)

-- The welcome asks for a folder when there is none yet, or when one was taken for an older version.
local welcome = require("src.welcome")(love, view, Addon.L, language, function()
    if not HasGame() or checklist.Again() > 0 then return checklist.Missing() end
end, function()
    view:Title()
end)

---Takes what a theme needs out of a folder that was dragged onto the window, whichever game that is.
---@param folder string
local function Take(folder)
    -- One version of World of Warcraft: the files are in the folder that is around it.
    local parent, client = folder:match("^(.+)[/\\](_[%l_]+_)[/\\]?$")
    if parent then folder = parent end
    local Mount = require("src.mount")
    local mounted, taken, busy = Mount.On(love, folder, "dropped"), nil, false
    for i, game in ipairs(games.list) do
        local count, problem
        local saved = {}
        if mounted and not taken then
            count, problem = require("src.take")(
                love,
                game,
                love.filesystem.read(game.list),
                folder,
                client,
                function(path)
                    return love.filesystem.getDirectoryItems("dropped/" .. path)
                end,
                function(name, data)
                    love.filesystem.createDirectory(game.folder)
                    love.filesystem.write(game.folder .. "/" .. name, data)
                    saved[name] = true
                end
            )
        end
        busy = busy or problem == "busy"
        if count then checklist.Took(i, saved) end
        local art = count and MakeArt(game)
        if art and art.Taken() then
            ofGames[i], taken = art, art
        end
    end
    if mounted then Mount.Off(love, folder) end
    if not taken then
        themes.message = busy and Addon.L.BUSY or Addon.L.NOT_FOUND
        return
    end
    ListArts()
    themes.message = nil
    themes.Choose(taken)
end
-- The folder to take from, once the window has said so.
local dropped

-- The name is part of a recorded game: with another one the saved games come out differently.
local store = { name = "Murgulp", bestScores = { easy = 0, normal = 0, nospells = 0, hard = 0 }, records = {} }
local controller

-- What UI/Voices.lua asks of the game client.
local timers = {}
local VOLUMES = { [120] = 0.35 } -- the coins, under the voices
_G.PlaySound = function(kit)
    -- A sound that was planned can come after another theme was chosen; a pack has none of these.
    if view.art.Play and not view.art.Play(kit, VOLUMES[kit]) then view.powers.Play(kit, VOLUMES[kit]) end
end
_G.GetTime = love.timer.getTime
_G.C_Timer = {
    After = function(seconds, run)
        timers[#timers + 1] = { at = love.timer.getTime() + seconds, run = run }
    end,
}

---The best scores as text, a line per difficulty: the score, and its game when there is one.
local function Save()
    local lines = {}
    for _, difficulty in ipairs(Addon.Levels.ORDER) do
        local record = store.records[difficulty] or { score = 0, level = 0, rules = 0, replay = "-" }
        lines[#lines + 1] = ("%s %d %d %d %d %s"):format(
            difficulty,
            store.bestScores[difficulty],
            record.score,
            record.level,
            record.rules,
            record.replay
        )
    end
    love.filesystem.write(SCORES, table.concat(lines, "\n"))
end

local function Load()
    for line in (love.filesystem.read(SCORES) or ""):gmatch("[^\n]+") do
        local difficulty, best, score, level, rules, replay = line:match("^(%l+) (%d+) (%d+) (%d+) (%d+) (%S+)$")
        if difficulty and Addon.Levels.IsDifficulty(difficulty) then
            store.bestScores[difficulty] = tonumber(best)
            if replay ~= "-" then
                store.records[difficulty] =
                    { score = tonumber(score), level = tonumber(level), rules = tonumber(rules), replay = replay }
            end
        end
    end
end

-- What each setting can be, and in which order they are saved.
local ON_OFF = { ["true"] = true, ["false"] = true }
local CHOICES = {
    look = NEXT_LOOK,
    board = NEXT_BOARD,
    foes = NEXT_FOES,
    sounds = ON_OFF,
    music = ON_OFF,
    fullscreen = ON_OFF,
    -- Whether the welcome has been read.
    welcomed = ON_OFF,
    updates = ON_OFF,
    betas = ON_OFF,
}
local SETTING_ORDER = { "look", "board", "foes", "sounds", "music", "fullscreen", "welcomed", "updates", "betas" }

local function SaveSettings()
    local lines = {}
    for i, name in ipairs(SETTING_ORDER) do
        lines[i] = name .. " " .. tostring(Addon.db.profile[name])
    end
    if Addon.db.profile.theme then lines[#lines + 1] = "theme " .. Addon.db.profile.theme end
    lines[#lines + 1] = "asked " .. (Addon.db.profile.asked or 0)
    lines[#lines + 1] = "language " .. language.current.code
    love.filesystem.write(SETTINGS, table.concat(lines, "\n"))
end

local updates = require("src.updates")(love, view, Addon.L, Addon.db.profile, windows, SaveSettings)

---@return boolean whether a screen is over the board, while the game waits
local function IsCovered()
    return themes.shown or welcome.shown or checklist.shown or updates.shown
end

local function LoadSettings()
    local text = love.filesystem.read(SETTINGS) or ""
    Addon.db.profile.theme = text:match("theme ([^\r\n]+)")
    for _, one in ipairs(arts) do
        if one.name == Addon.db.profile.theme then view.art = one end
    end
    language.Set(text:match("language (%l+)"))
    Addon.db.profile.asked = tonumber(text:match("asked (%d+)"))
    for name, value in text:gmatch("(%l+) (%l+)") do
        if CHOICES[name] and CHOICES[name][value] then
            if CHOICES[name] == ON_OFF then
                Addon.db.profile[name] = value == "true"
            else
                Addon.db.profile[name] = value
            end
        end
    end
end

---@param words string[] of the command line
function love.load(words)
    math.randomseed(os.time())
    Load()
    LoadSettings()
    local difficulty, demo = "normal", false
    for _, word in ipairs(words) do
        if Addon.Levels.IsDifficulty(word) then difficulty = word end
        if word == "demo" then demo = true end
    end
    controller = Addon.Controller.New(view, store, math.random, difficulty)
    controller.OnRecord = Save
    Addon.controller = controller
    if Addon.db.profile.fullscreen then love.window.setFullscreen(true) end
    welcome.shown = not demo and not Addon.db.profile.welcomed
    -- A new version can ask for more of a game than was taken: that is said once.
    local again = checklist.Again()
    checklist.shown = not demo and not welcome.shown and again > (Addon.db.profile.asked or 0)
    Addon.db.profile.asked = again
    updates.Begin()
    if demo then
        controller:StartDemo()
    else
        controller:Open()
    end
end

---A file was: the shortcut of a game, or something out of its folder.
---@param file table
function love.filedropped(file)
    local folder = require("src.shortcut")(file:getFilename(), function()
        local text = file:open("r") and file:read() or nil
        file:close()
        return text
    end, function(path)
        local other = io.open(path, "rb")
        local text = other and other:read("*a")
        if other then other:close() end
        return text
    end)
    love.directorydropped(folder or file:getFilename())
end

---A folder was dragged onto the window.
---@param folder string
function love.directorydropped(folder)
    -- Whoever drags it on has read what it is for.
    Addon.db.profile.welcomed = true
    dropped = { folder = folder }
    welcome.shown, checklist.shown, updates.shown = false, false, false
    themes.shown, themes.message = true, Addon.L.MOMENT
end

function love.update(elapsed)
    if dropped and dropped.said then
        Take(dropped.folder)
        dropped = nil
    end
    updates.Update()
    if IsCovered() then
        if view.art.Stop then view.art.Stop() end
        view:PlayMusic(Addon.db.profile.music)
    else
        controller:Tick(elapsed)
    end
    for i = #timers, 1, -1 do
        if timers[i].at <= love.timer.getTime() then table.remove(timers, i).run() end
    end
end

function love.draw()
    view:Paint(IsCovered())
    if themes.shown then themes.Paint() end
    if welcome.shown then welcome.Paint() end
    if checklist.shown then checklist.Paint() end
    if updates.shown then updates.Paint() end
    if dropped then dropped.said = true end
end

---After a key or a click on the welcome: once read, it does not come again by itself.
local function AfterWelcome()
    if welcome.shown then return end
    Addon.db.profile.welcomed, controller.game.paused = true, false
    SaveSettings()
end

function love.mousepressed(x, y)
    if themes.shown then
        themes.Click(x, y)
    elseif welcome.shown then
        welcome.Click(x, y)
        AfterWelcome()
    elseif updates.shown then
        updates.Click(x, y)
    elseif not checklist.shown and view.art.Click then
        view.art.Click()
    end
end

function love.keypressed(key)
    local profile = Addon.db.profile
    if key == "f11" or key == "return" and love.keyboard.isDown("lalt", "ralt") then
        profile.fullscreen = not profile.fullscreen
        love.window.setFullscreen(profile.fullscreen)
    elseif welcome.shown and key == "t" then
        welcome.shown, themes.shown = false, true
        profile.welcomed = true
    elseif welcome.shown then
        welcome.Key(key)
        AfterWelcome()
    elseif checklist.shown then
        checklist.Key(key)
        if not checklist.shown then controller.game.paused = false end
    elseif updates.shown then
        updates.Key(key)
        if not updates.shown then controller.game.paused = false end
    elseif themes.shown and key ~= "g" then
        themes.Key(key)
        if not themes.shown then controller.game.paused = false end
    elseif DIFFICULTY_KEYS[key] then
        controller:SetDifficulty(DIFFICULTY_KEYS[key])
        -- Here the keys are the game's already, so it need not wait.
        controller.game.paused = false
    elseif key == "l" then
        profile.look = NEXT_LOOK[profile.look]
        -- An art with its own hunters has no icons of classes.
        if view.art.voices and profile.look == "classes" then profile.look = NEXT_LOOK.classes end
    elseif key == "b" then
        repeat
            profile.board = NEXT_BOARD[profile.board]
        until not view.art.HasBoard or view.art.HasBoard(profile.board)
    elseif key == "t" then
        themes.shown = true
    elseif key == "c" then
        -- On no list of keys: whoever finds it, finds it.
        if controller.game:State() == "playing" and not controller.game.paused then view.art.Secret() end
    elseif key == "g" then
        themes.shown, themes.message, checklist.shown = false, nil, true
    elseif key == "h" then
        welcome.shown = true
    elseif key == "u" then
        updates.shown = true
    elseif key == "f" then
        profile.foes = NEXT_FOES[profile.foes]
        view.Cast()
    elseif key == "m" then
        profile.sounds = not profile.sounds
    elseif key == "n" then
        profile.music = not profile.music
    elseif key == "tab" and controller.demo then
        controller:EndDemo()
        controller:Open()
        view:ShowLevel(controller.game)
    elseif key == "tab" then
        controller:StartDemo()
    elseif KEYS[key] then
        controller:Key(KEYS[key])
    end
end

---Another window has the keys: the game waits. A demo needs none.
function love.focus(focused)
    if not focused and not controller.demo then controller.game.paused = true end
end

function love.quit()
    updates.End()
    controller:KeepBest()
    Save()
    SaveSettings()
end
