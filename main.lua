-- The game in a window of its own, without World of Warcraft, in LÖVE: love . [easy|normal|hard] [demo]
-- The rules are the addon's, in murgulp/. Files are read through LÖVE, as they may be inside the program.

local Addon = love.filesystem.load("murgulp/tools/load.lua")()(function(file)
    return love.filesystem.load("murgulp/" .. file)
end)
Addon.NAME = "Murgulp"
Addon.db = { profile = { look = "races", board = "blackfathom", foes = "adventurers", sounds = true, music = true } }

local SCORES, SETTINGS = "scores.txt", "settings.txt"
local DIFFICULTY_KEYS = { ["1"] = "easy", ["2"] = "normal", ["3"] = "hard" }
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

-- Where the files of World of Warcraft are that were taken from a folder dragged onto the window.
local TAKEN = "art"

---A file of World of Warcraft: fetch/ put it in .art, or it was taken by the game itself.
---@param id string
---@return string?
local function Open(id)
    local file = io.open(".art/" .. id, "rb")
    if not file then return (love.filesystem.read(TAKEN .. "/" .. id)) end
    local data = file:read("*a")
    file:close()
    return data
end

local FILES = love.filesystem.read("files.txt")
local art = require("src.art")(love, FILES, Open)
local view = require("src.view")(Addon, love)

-- Where the pictures and sounds can come from, the game's own files first when they are there.
local arts = require("src.packs")(love)
local hasGame = art.Icon("murloc") ~= nil
if hasGame then
    table.insert(arts, 1, art)
elseif #arts == 0 then
    art.title, art.credits = "Plain discs", {}
    arts[1] = art
end
view.art = arts[1]
-- The theme is kept by its name, once one is chosen.
local themes = require("src.themes")(love, view, arts, function(chosen)
    Addon.db.profile.theme = chosen.name
    view:SetArt(chosen)
end)
themes.hasGame = hasGame

---Takes what the game needs out of a folder that was dragged onto the window.
---@param folder string
local function Take(folder)
    -- Only through a mount can LÖVE list a folder that is not its own.
    local count = love.filesystem.mount(folder, "dropped")
        and require("src.take")(love, FILES, folder, function(path)
            return love.filesystem.getDirectoryItems("dropped/" .. path)
        end, function(id, data)
            love.filesystem.createDirectory(TAKEN)
            love.filesystem.write(TAKEN .. "/" .. id, data)
        end)
    love.filesystem.unmount(folder)
    local taken = require("src.art")(love, FILES, Open)
    if not count or not taken.Icon("murloc") then
        themes.message = "WoW: Forever was not found in that folder. It is the one called World of Warcraft."
        return
    end
    -- In the place of the discs, or of what was taken before.
    if arts[1] == art then table.remove(arts, 1) end
    art = taken
    table.insert(arts, 1, art)
    themes.hasGame, themes.message = true, nil
    themes.Choose(art)
end
-- The folder to take from, once the window has said so.
local dropped

local store = { name = Addon.NAME, bestScores = { easy = 0, normal = 0, hard = 0 }, records = {} }
local controller

-- What UI/Voices.lua asks of the game client.
local timers = {}
local VOLUMES = { [120] = 0.35 } -- the coins, under the voices
_G.PlaySound = function(kit)
    art.Play(kit, VOLUMES[kit])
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
local CHOICES = { look = NEXT_LOOK, board = NEXT_BOARD, foes = NEXT_FOES, sounds = ON_OFF, music = ON_OFF }
local SETTING_ORDER = { "look", "board", "foes", "sounds", "music" }

local function SaveSettings()
    local lines = {}
    for i, name in ipairs(SETTING_ORDER) do
        lines[i] = name .. " " .. tostring(Addon.db.profile[name])
    end
    if Addon.db.profile.theme then lines[#lines + 1] = "theme " .. Addon.db.profile.theme end
    love.filesystem.write(SETTINGS, table.concat(lines, "\n"))
end

local function LoadSettings()
    local text = love.filesystem.read(SETTINGS) or ""
    Addon.db.profile.theme = text:match("theme ([^\r\n]+)")
    for _, one in ipairs(arts) do
        if one.name == Addon.db.profile.theme then view.art = one end
    end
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
    if demo then
        controller:StartDemo()
    else
        controller:Open()
    end
end

---A folder was dragged onto the window.
---@param folder string
function love.directorydropped(folder)
    dropped = { folder = folder }
    themes.shown, themes.message = true, "One moment..."
end

function love.update(elapsed)
    if dropped and dropped.said then
        Take(dropped.folder)
        dropped = nil
    end
    if themes.shown then
        view:PlayMusic(Addon.db.profile.music)
    else
        controller:Tick(elapsed)
    end
    for i = #timers, 1, -1 do
        if timers[i].at <= love.timer.getTime() then table.remove(timers, i).run() end
    end
end

function love.draw()
    view:Paint()
    if themes.shown then themes.Paint() end
    if dropped then dropped.said = true end
end

function love.mousepressed(x, y)
    if themes.shown then themes.Click(x, y) end
end

function love.keypressed(key)
    local profile = Addon.db.profile
    if themes.shown then
        themes.Key(key)
        if not themes.shown then controller.game.paused = false end
    elseif DIFFICULTY_KEYS[key] then
        controller:SetDifficulty(DIFFICULTY_KEYS[key])
        -- Here the keys are the game's already, so it need not wait.
        controller.game.paused = false
    elseif key == "l" then
        profile.look = NEXT_LOOK[profile.look]
    elseif key == "b" then
        profile.board = NEXT_BOARD[profile.board]
    elseif key == "t" then
        themes.shown = true
    elseif key == "f" then
        profile.foes = NEXT_FOES[profile.foes]
        Addon.Voices.Cast(math.random)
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
    controller:KeepBest()
    Save()
    SaveSettings()
end
