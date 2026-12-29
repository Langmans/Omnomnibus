-- Takes the icons and sounds of files.txt out of the World of Warcraft on this computer and
-- puts them in .art. Started by play.ps1, or from the repository's root: lovec fetch "<the game's folder>"

package.path = "./?.lua;" .. package.path

local PRODUCT = "wowf"

---@param folder string
local function Fetch(folder)
    local function Read(path, offset, size)
        local file = io.open(folder .. "/" .. path, "rb")
        if not file then return end
        if offset then file:seek("set", offset) end
        local data = file:read(size or "*a")
        file:close()
        return data
    end
    local function List(path)
        local names = {}
        local pipe = assert(io.popen(('dir /b "%s"'):format((folder .. "/" .. path):gsub("/", "\\"))))
        for name in pipe:lines() do
            names[#names + 1] = name
        end
        pipe:close()
        return names
    end
    local function Inflate(data)
        return love.data.decompress("string", "zlib", data)
    end

    local extract, problem = require("src.casc")(PRODUCT, Read, List, Inflate)
    if not extract then return print("No icons and sounds: " .. problem) end

    local ids, wanted, count = {}, 0, 0
    for line in io.lines("files.txt") do
        local kind, rest = line:match("^(%l+) %S+ (.+)$")
        for id in (rest or ""):gmatch("%d+") do
            if not ids[tonumber(id)] then wanted = wanted + 1 end
            ids[tonumber(id)] = true
            -- What follows an icon's file is which part of it.
            if kind == "icon" then break end
        end
    end
    extract(ids, function(id, data)
        local file = assert(io.open(".art/" .. id, "wb"))
        file:write(data)
        file:close()
        count = count + 1
    end)
    print(("%d of %d icons and sounds, from %s"):format(count, wanted, folder))
end

function love.load(words)
    Fetch(words[1])
    love.event.quit()
end
