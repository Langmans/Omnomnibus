-- The list of files of Diablo II: Resurrected: their names as a tree, each with the keys its parts are stored
-- under. All numbers in it are big-endian. The format: https://wowdev.wiki/TVFS

local SPAN = 8 -- of a part: where in the file it comes, and its size

---@param data string
---@param at number the first byte
---@param size number
---@return number
local function Big(data, at, size)
    local value = 0
    for i = at, at + size - 1 do
        value = value * 256 + data:byte(i)
    end
    return value
end

---@param data string the list, unpacked
---@param wanted table<string, boolean> the names to look for
---@param found fun(name: string, keys: string[])
return function(data, wanted, found)
    if data:sub(1, 4) ~= "TVFS" then return end
    local keySize = data:byte(7)
    local paths, pathsSize, files = Big(data, 13, 4), Big(data, 17, 4), Big(data, 21, 4)
    local keys, keysSize = Big(data, 29, 4), Big(data, 33, 4)
    -- Where a key is takes as many bytes as the size of their table needs.
    local placeSize = keysSize > 0xFFFFFF and 4 or keysSize > 0xFFFF and 3 or keysSize > 0xFF and 2 or 1

    local function Tell(name, at)
        local parts = {}
        for i = 0, data:byte(at) - 1 do
            local key = keys + Big(data, at + 1 + i * (SPAN + placeSize) + SPAN, placeSize) + 1
            parts[i + 1] = data:sub(key, key + keySize - 1)
        end
        found(name, parts)
    end

    ---@param at number the first byte of a folder's names
    ---@param stop number the first byte after them
    ---@param folder string
    local function Walk(at, stop, folder)
        local name = folder
        while at < stop do
            if data:byte(at) == 0 then
                name, at = name .. "/", at + 1
            end
            local length = data:byte(at)
            if length ~= 0xFF then
                name, at = name .. data:sub(at + 1, at + length), at + 1 + length
            end
            local slash = data:byte(at) == 0
            if slash then at = at + 1 end
            if at < stop and data:byte(at) == 0xFF then
                if slash then name = name .. "/" end
                local value = Big(data, at + 1, 4)
                at = at + 5
                if value >= 0x80000000 then
                    -- A folder; its size counts the four bytes that say so.
                    local last = at - 4 + value - 0x80000000
                    if last < at then return end
                    Walk(at, last, name)
                    at = last
                elseif wanted[name] then
                    Tell(name, files + value + 1)
                end
                name = folder
            else
                -- Only a part of a name: more of it follows.
                name = name .. "/"
            end
        end
    end
    Walk(paths + 1, paths + pathsSize + 1, "")
end
