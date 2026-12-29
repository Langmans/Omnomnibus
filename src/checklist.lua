-- The screen with the games that lend a theme: which are here, what is missing of them, and what to drag for it.

local games = require("src.games")

local TEXT, FAINT, STRONG = { 0.8, 0.85, 0.85 }, { 0.55, 0.62, 0.65 }, { 1, 0.85, 0.3 }
local CLOSE = { g = true, escape = true, ["return"] = true, kpenter = true, space = true }
-- What a player's own copy of a game did not have when it was taken: a list next to its files.
local LACKING = "lacking.txt"
-- That many of the missing are named.
local NAMED = 3

---@class DesktopGameState
---@field total number of its files
---@field here number of those that are there
---@field again string[] what is missing and can be had by dragging it once more, by the names in its list
---@field lacks string[] what the player's own copy does not have

---@param love table
---@param view table
---@param L table<string, string>
---@param Has fun(game: DesktopGame, name: string): boolean whether a file is there
---@return table screen
return function(love, view, L, Has)
    local states = {}

    ---@param game DesktopGame
    ---@return DesktopGameState
    local function Look(game)
        local lacking, seen = {}, {}
        for name in (love.filesystem.read(game.folder .. "/" .. LACKING) or ""):gmatch("[^\n]+") do
            lacking[name] = true
        end
        local state = { total = 0, here = 0, again = {}, lacks = {}, versions = {} }
        for product in (love.filesystem.read(game.folder .. "/" .. games.VERSIONS) or ""):gmatch("%S+") do
            table.insert(state.versions, game.names and game.names[product])
        end
        for _, name, file in games.Files(love.filesystem.read(game.list)) do
            if not seen[file] then
                seen[file], state.total = true, state.total + 1
                local kept = games.Kept(file)
                local list = lacking[kept] and state.lacks or state.again
                if Has(game, kept) then
                    state.here = state.here + 1
                elseif list[#list] ~= name then
                    list[#list + 1] = name
                end
            end
        end
        return state
    end

    ---@param names string[]
    ---@return string
    local function Some(names)
        local text = table.concat(names, ", ", 1, math.min(#names, NAMED))
        return #names > NAMED and text .. " " .. L.MORE:format(#names - NAMED) or text
    end

    ---@param game DesktopGame
    ---@param state DesktopGameState
    ---@return "all"|"again"|"none" mark
    ---@return string text
    local function Tell(game, state)
        if state.here == 0 then return "none", L.GAME_NONE:format(game.drop) end
        if #state.again > 0 then
            return "again", L.GAME_AGAIN:format(state.here, state.total, Some(state.again), game.drop)
        end
        if #state.lacks > 0 then return "all", L.GAME_LACKS:format(state.here, state.total, Some(state.lacks)) end
        return "all", L.GAME_ALL:format(state.total)
    end

    local screen
    screen = require("src.panel")(love, view, function()
        local rows = { { text = L.GAMES, size = 18, color = TEXT, gap = 12, art = view.art } }
        for i, game in ipairs(games.list) do
            local mark, text = Tell(game, screen.State(i))
            rows[#rows + 1] =
                { text = game.title, size = 13, color = mark == "none" and FAINT or TEXT, gap = 1, mark = mark }
            local versions = screen.State(i).versions
            local more = mark ~= "none" and versions[1]
            rows[#rows + 1] = {
                text = text,
                size = 10,
                color = mark == "again" and STRONG or FAINT,
                gap = more and 1 or 11,
                mark = "",
            }
            if more then
                local which = L.GAME_VERSIONS:format(table.concat(versions, ", "))
                rows[#rows + 1] = { text = which, size = 10, color = FAINT, gap = 11, mark = "" }
            end
        end
        rows[#rows + 1] = { text = L.GAMES_HELP, size = 10, color = TEXT }
        return rows
    end)

    ---@param i number of the game
    ---@return DesktopGameState
    function screen.State(i)
        states[i] = states[i] or Look(games.list[i])
        return states[i]
    end

    ---A game was taken just now: what is not there, its copy does not have.
    ---@param i number of the game
    ---@param saved table<string, boolean> what was in it
    function screen.Took(i, saved)
        local names, game = {}, games.list[i]
        for _, _, file in games.Files(love.filesystem.read(game.list)) do
            local kept = games.Kept(file)
            if not saved[kept] then names[#names + 1] = kept end
        end
        love.filesystem.write(game.folder .. "/" .. LACKING, table.concat(names, "\n"))
        states[i] = nil
    end

    ---How many files another drag would bring, of the games that are here.
    ---@return number
    function screen.Again()
        local count = 0
        for i in ipairs(games.list) do
            local state = screen.State(i)
            if state.here > 0 then count = count + #state.again end
        end
        return count
    end

    ---The games that are not there, or not all of what they have.
    ---@return string? titles nil when there are none
    function screen.Missing()
        local titles = {}
        for i, game in ipairs(games.list) do
            local state = screen.State(i)
            if state.here == 0 or #state.again > 0 then titles[#titles + 1] = game.title end
        end
        return titles[1] and table.concat(titles, " / ")
    end

    ---@param key string
    function screen.Key(key)
        if CLOSE[key] then screen.shown = false end
    end

    return screen
end
