-- Takes the files of a theme (games.lua) out of an installed game.

local games = require("src.games")

---@param love table
---@param game DesktopGame
---@param wanted string of the game's list
---@param folder string with all of the game
---@param client string? the folder of the one version to take from, such as "_retail_"; else all that are there
---@param List fun(path: string): string[] the names in one of its folders
---@param Save fun(name: string, data: string)
---@return number? count nil when there is nothing to take
---@return number|string total or what is wrong: "busy" when the game is still being downloaded
return function(love, game, wanted, folder, client, List, Save)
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

    local extracts, products, problem = {}, {}, nil
    if game.program then
        extracts[1], problem = require("src.steam")(game.program, game.manifest, Read, List, game.roots, game.all)
    end
    for _, product in ipairs(game.products or {}) do
        if not client or (game.clients or {})[client] == product then
            -- One version that is put together in another way does not stand in the way of the others.
            local fine, extract, why = pcall(require("src.casc"), product, Read, List, Inflate, Md5)
            if fine and extract then
                extracts[#extracts + 1], products[#products + 1] = extract, product
            else
                problem = fine and why or "its files cannot be read"
            end
            -- Of World of Warcraft more than one version can be there; what one lacks, another may have.
            if extracts[1] and not game.clients then break end
        end
    end
    if not extracts[1] then return nil, problem end

    local files, tables, total, count = {}, {}, 0, 0
    for kind, _, name in games.Files(wanted) do
        -- World of Warcraft's files are numbers.
        local id = tonumber(name) or name
        if not files[id] then total = total + 1 end
        files[id] = true
        if kind == "table" then tables[id] = {} end
    end
    local from = {}
    for i, Extract in ipairs(extracts) do
        pcall(Extract, files, function(id, data)
            if tables[id] then
                -- The rows of every version together.
                local more = games.Try(require("src.db2"), data) or {}
                if more[1] then from[#from + 1] = products[i] end
                for _, row in ipairs(more) do
                    table.insert(tables[id], table.concat(row, " "))
                end
            else
                Save(games.Kept(tostring(id)), data)
                files[id], count = nil, count + 1
            end
        end)
    end
    for id, rows in pairs(tables) do
        if rows[1] then
            Save(tostring(id), table.concat(rows, "\n"))
            count = count + 1
        end
    end
    if game.clients and count > 0 then Save(games.VERSIONS, table.concat(from, "\n")) end
    -- Another game that does not say what it is either.
    if count == 0 then return nil, "none of its files are there" end
    return count, total
end
