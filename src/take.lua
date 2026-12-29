-- Takes the files of a theme (games.lua) out of an installed game.

local games = require("src.games")

---@param love table
---@param game DesktopGame
---@param wanted string of the game's list
---@param folder string with all of the game
---@param List fun(path: string): string[] the names in one of its folders
---@param Save fun(name: string, data: string)
---@return number? count nil when there is nothing to take
---@return number|string total or what is wrong: "busy" when the game is still being downloaded
return function(love, game, wanted, folder, List, Save)
    local function Read(path, offset, size)
        local file = io.open(folder .. "/" .. path, "rb")
        if not file then return end
        if offset then file:seek("set", offset) end
        local data = file:read(size or "*a")
        file:close()
        return data
    end
    local function Inflate(data)
        return love.data.decompress("string", "zlib", data)
    end

    local function Md5(data)
        return love.data.hash("md5", data)
    end

    local extract, problem
    if game.program then
        extract, problem = require("src.steam")(game.program, game.manifest, Read, List, game.roots)
    end
    for _, product in ipairs(game.products or {}) do
        extract, problem = require("src.casc")(product, Read, List, Inflate, Md5)
        if extract then break end
    end
    if not extract then return nil, problem end

    local files, total, count = {}, 0, 0
    for kind, _, names in games.Lines(wanted) do
        for _, name in ipairs(names) do
            -- World of Warcraft's files are numbers.
            local id = tonumber(name) or name
            if not files[id] then total = total + 1 end
            files[id] = true
            -- What follows an icon's file is which part of it.
            if kind == "icon" then break end
        end
    end
    extract(files, function(id, data)
        Save(games.Kept(tostring(id)), data)
        count = count + 1
    end)
    -- Another game that does not say what it is either.
    if count == 0 then return nil, "none of its files are there" end
    return count, total
end
