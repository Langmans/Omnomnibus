-- The screen with the updates: asks GitHub for a newer version, says so, and has its installer put it in place.

local Json = require("src.json")
local Release = require("src.release")

local TEXT, FAINT, STRONG = { 0.8, 0.85, 0.85 }, { 0.55, 0.62, 0.65 }, { 1, 0.85, 0.3 }
local CLOSE = { u = true, escape = true, space = true }
local ENTER = { ["return"] = true, kpenter = true }
-- The settings, by their key.
local SWITCHES = { ["1"] = "updates", ["2"] = "betas" }
-- Where an installer is kept until the next start.
local FOLDER = "update"

---@param love table
---@param view table
---@param L table<string, string>
---@param profile table the settings: `updates` whether it asks at the start, `betas` whether those are offered
---@param windows table
---@param Save fun() keeps the settings
---@return table screen
return function(love, view, L, profile, windows, Save)
    -- What tools/build.py calls it; without that it runs from the source.
    local version = love.filesystem.read("version.txt")
    ---@type "idle"|"asking"|"none"|"new"|"loading"|"ready"|"failed"
    local state = "idle"
    -- What GitHub answered, the newer version in it, and how much of that is here.
    local releases, found, part
    local answers
    local stop = love.thread.newChannel()
    local screen

    ---@param url string
    ---@param file string? where it is kept
    ---@param hash string?
    local function Fetch(url, file, hash)
        answers = love.thread.newChannel()
        love.thread.newThread("src/fetch.lua"):start(url, file or false, hash or false, answers, stop)
    end

    ---@param now string
    local function Become(now)
        state = now
        view.news = found and found.version
    end

    local function Ask()
        found = nil
        Become("asking")
        Fetch(Release.URL)
    end

    local function Choose()
        found = Release.Newest(releases, version, profile.betas)
        Become(found and "new" or "none")
    end

    local function Path()
        return FOLDER .. "/Omnomnibus-" .. found.version .. "-setup.exe"
    end

    ---@return boolean whether it can put itself in place: the installer left its other half next to the program
    local function CanInstall()
        return found.url ~= nil and windows.IsFile(love.filesystem.getSourceBaseDirectory() .. "/uninstall.exe")
    end

    ---The installer waits until this is closed, and starts the new one.
    local function Install()
        if windows.Run(love.filesystem.getSaveDirectory() .. "/" .. Path(), "/S /START") then
            love.event.quit()
        else
            Become("failed")
        end
    end

    local function Enter()
        if state == "ready" then
            Install()
        elseif state == "new" and CanInstall() then
            part = 0
            Become("loading")
            Fetch(found.url, Path(), found.hash)
        elseif state == "new" then
            love.system.openURL(found.page)
        elseif version and state ~= "asking" and state ~= "loading" then
            Ask()
        end
    end

    ---@return string? now how it stands
    ---@return string? next what Enter does
    local function Tell()
        if not version then return L.UPDATE_SOURCE end
        if state == "asking" then return L.MOMENT end
        if state == "loading" then return L.UPDATE_LOADING:format(math.floor(part * 100 + 0.5), found.version) end
        if found and state ~= "failed" then
            return L.UPDATE_NEW:format(found.version), CanInstall() and L.UPDATE_PUT or L.UPDATE_PAGE
        end
        return state == "none" and L.UPDATE_NONE or state == "failed" and L.UPDATE_FAILED or nil, L.UPDATE_LOOK
    end

    local function Switch(name)
        profile[name] = not profile[name]
        Save()
        if name == "betas" and releases and state ~= "loading" and state ~= "asking" then
            Choose()
        elseif name == "updates" and profile.updates and state == "idle" and version then
            Ask()
        end
    end

    screen = require("src.panel")(love, view, function()
        local now, next = Tell()
        local rows = { { text = L.UPDATES, size = 18, color = TEXT, gap = 12, art = view.art } }
        if version then rows[#rows + 1] = { text = L.UPDATE_THIS:format(version), size = 13, color = TEXT } end
        if now then rows[#rows + 1] = { text = now, size = 13, color = found and STRONG or TEXT } end
        if next then rows[#rows + 1] = { text = next, size = 13, color = STRONG, run = Enter } end
        rows[#rows].gap = 14
        for _, key in ipairs({ "1", "2" }) do
            local name = SWITCHES[key]
            rows[#rows + 1] = {
                text = key .. "  " .. (name == "betas" and L.UPDATE_BETAS or L.UPDATE_AT_START),
                size = 11,
                color = TEXT,
                mark = profile[name] and "all" or "none",
                run = function()
                    Switch(name)
                end,
            }
        end
        rows[#rows].gap = 14
        rows[#rows + 1] = { text = L.UPDATE_HELP, size = 10, color = FAINT }
        return rows
    end)

    ---At the start of the game.
    function screen.Begin()
        for _, name in ipairs(love.filesystem.getDirectoryItems(FOLDER)) do
            love.filesystem.remove(FOLDER .. "/" .. name)
        end
        if version and profile.updates then Ask() end
    end

    ---Looks whether an answer came.
    function screen.Update()
        local answer = answers and answers:pop()
        if not answer then return end
        if answer.part then
            part = answer.part
        elseif answer.text then
            releases = Json(answer.text)
            if type(releases) == "table" then
                Choose()
            else
                releases = nil
                Become("failed")
            end
        elseif answer.saved then
            Become("ready")
            -- Who went on playing is not thrown out of the game.
            if screen.shown then Install() end
        else
            Become("failed")
        end
    end

    ---The game stops, so what is still coming in need not.
    function screen.End()
        stop:push(true)
    end

    ---@param key string
    function screen.Key(key)
        if CLOSE[key] then screen.shown = false end
        if ENTER[key] then Enter() end
        if SWITCHES[key] then Switch(SWITCHES[key]) end
    end

    return screen
end
