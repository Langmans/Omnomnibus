-- Takes the icons, stones, sounds and music that files.txt names out of an installed WoW: Forever.

local PRODUCT = "wowf"

---@param love table
---@param wanted string of files.txt
---@param folder string with all of World of Warcraft, not the one of a client
---@param List fun(path: string): string[] the names in one of its folders
---@param Save fun(id: number, data: string)
---@return number? count nil when there is nothing to take
---@return number|string total or what is wrong
return function(love, wanted, folder, List, Save)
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

    local extract, problem = require("src.casc")(PRODUCT, Read, List, Inflate)
    if not extract then return nil, problem end

    local ids, total, count = {}, 0, 0
    for kind, rest in wanted:gmatch("(%l+) %w+ ([%d ]+)") do
        for id in rest:gmatch("%d+") do
            if not ids[tonumber(id)] then total = total + 1 end
            ids[tonumber(id)] = true
            -- What follows an icon's file is which part of it.
            if kind == "icon" then break end
        end
    end
    extract(ids, function(id, data)
        Save(id, data)
        count = count + 1
    end)
    return count, total
end
