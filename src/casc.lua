-- Reads files out of an installed game of Blizzard, out of the storage in its folder Data. In World of Warcraft
-- a file has a number, its FileDataID. From an id to its bytes: the root file knows the hash of its content, the
-- encoding file the key that content is stored under, and the .idx files where in the data files that key is.
-- In Diablo II: Resurrected it has a name, and the lists of names (tvfs.lua) know the keys at once.
-- The format: https://wowdev.wiki/CASC

local ENTRY, ENTRIES = 18, 40 -- of an .idx file: the size of an entry, and where they start
local STORED_HEADER = 30 -- in front of every stored file
local NO_NAMES, LOW_VIOLENCE = 0x10000000, 0x80 -- flags of the root file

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

---@param data string
---@param at number the first byte
---@return number
local function Little(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

local function Has(flags, flag)
    return math.floor(flags / flag) % 2 == 1
end

local function Bytes(hex)
    return (hex:gsub("%x%x", function(pair)
        return string.char(tonumber(pair, 16))
    end))
end

---Which of the sixteen .idx files has a key: its bytes and then their two halves, xor'ed.
---@param key string
---@return number
local function Bucket(key)
    local bucket = 0
    for bit = 0, 3 do
        local ones = 0
        for i = 1, 9 do
            local byte = key:byte(i)
            ones = ones + math.floor(byte / 2 ^ bit) % 2 + math.floor(byte / 2 ^ (bit + 4)) % 2
        end
        bucket = bucket + ones % 2 * 2 ^ bit
    end
    return bucket
end

---The value of a column in .build.info, for a product such as "wowf".
---@param info string
---@param product string
---@param column string
---@return string?
local function BuildInfo(info, product, column)
    local names
    for line in info:gmatch("[^\r\n]+") do
        local row = {}
        for value in (line .. "|"):gmatch("([^|]*)|") do
            row[#row + 1] = value
        end
        if not names then
            names = {}
            for i, name in ipairs(row) do
                names[name:match("^[^!]*")] = i
            end
        elseif row[names.Product] == product then
            return row[names[column]]
        end
    end
end

---@param product string such as "wowf"; "" for a game whose .build.info does not say
---@param read fun(path: string, offset: number?, size: number?): string? of a file in the game's folder
---@param list fun(path: string): string[] the names of the files in one of its folders
---@param inflate fun(data: string): string zlib
---@param md5 fun(data: string): string of sixteen bytes
---@return (fun(ids: table<number|string, boolean>, found: fun(id: number|string, data: string)))? extract
---@return string? problem
return function(product, read, list, inflate, md5)
    local info = read(".build.info")
    local build = info and BuildInfo(info, product, "Build Key")
    local config = build and read(("Data/config/%s/%s/%s"):format(build:sub(1, 2), build:sub(3, 4), build))
    if not config then return nil, "no installed " .. product .. " there" end

    -- The newest .idx file of each bucket: the version is in its name.
    local newest, indexes = {}, {}
    for _, name in ipairs(list("Data/data")) do
        local bucket = name:match("^(%x%x)%x+%.idx$")
        if bucket and name > (newest[tonumber(bucket, 16)] or "") then newest[tonumber(bucket, 16)] = name end
    end

    ---@param data string in blocks, each plain or compressed
    ---@param short string how its key begins: the checksum of all of it when it is a single block
    ---@return string? data nil when a block is encrypted, or is not what its checksum says
    local function Unpack(data, short)
        if data:sub(1, 4) ~= "BLTE" then return end
        local header = Big(data, 5, 4)
        if header == 0 and md5(data):sub(1, #short) ~= short then return end
        local parts, at = {}, math.max(header, 8) + 1
        for i = 1, header > 0 and Big(data, 10, 3) or 1 do
            local size = header > 0 and Big(data, 13 + (i - 1) * 24, 4) or #data - 8
            if header > 0 and md5(data:sub(at, at + size - 1)) ~= data:sub(21 + (i - 1) * 24, 36 + (i - 1) * 24) then
                return
            end
            local kind, body = data:sub(at, at), data:sub(at + 1, at + size - 1)
            if kind == "N" then
                parts[i] = body
            elseif kind == "Z" then
                parts[i] = inflate(body)
            else
                return
            end
            at = at + size
        end
        return table.concat(parts)
    end

    ---@param key string
    ---@return string? data nil when it is not on this computer
    local function Stored(key)
        local bucket = Bucket(key)
        if not newest[bucket] then return end
        indexes[bucket] = indexes[bucket] or read("Data/data/" .. newest[bucket])
        local index, short, at = indexes[bucket], key:sub(1, 9), ENTRIES + 1
        repeat
            at = index:find(short, at, true)
            if not at then return end
            local aligned = (at - 1 - ENTRIES) % ENTRY == 0
            at = at + 1
        until aligned
        at = at - 1
        -- Ten bits for which data file, thirty for where in it.
        local place, size = Big(index, at + 9, 5), Little(index, at + 14)
        local data = read(("Data/data/data.%03d"):format(math.floor(place / 2 ^ 30)), place % 2 ^ 30, size)
        return data and Unpack(data:sub(STORED_HEADER + 1), short)
    end

    local encoding = Stored(Bytes(config:match("\nencoding = %x+ (%x+)")))
    if not encoding then return nil, "its files cannot be read" end
    local pageSize, pages = Big(encoding, 6, 2) * 1024, Big(encoding, 10, 4)
    local firstKeys = 22 + Big(encoding, 19, 4)
    local firstPage = firstKeys + pages * 32

    ---The key a content is stored under.
    ---@param hash string
    ---@return string?
    local function Key(hash)
        -- The last page that begins at or before it.
        local low, high = 1, pages
        while low < high do
            local middle = math.ceil((low + high) / 2)
            local at = firstKeys + (middle - 1) * 32
            if encoding:sub(at + 1, at + 16) <= hash then
                low = middle
            else
                high = middle - 1
            end
        end
        local at = firstPage + (low - 1) * pageSize + 1
        local stop = at + pageSize
        while at + 38 <= stop do
            local keys = encoding:byte(at)
            if not keys or keys == 0 then return end
            if encoding:sub(at + 6, at + 21) == hash then return encoding:sub(at + 22, at + 37) end
            at = at + 22 + keys * 16
        end
    end

    ---@param hash string
    local function Content(hash)
        local key = Key(hash)
        return key and Stored(key)
    end

    local root = Content(Bytes(config:match("\nroot = (%x+)")))
    if not root or root:sub(1, 4) ~= "TSFM" then
        local lists = {}
        for key in config:gmatch("\nvfs%-%d+ = %x+ (%x+)") do
            lists[#lists + 1] = Bytes(key)
        end
        if #lists == 0 then return nil, "its list of files cannot be read" end
        ---Hands over the files that are on this computer, with all their parts.
        return function(names, found)
            local done = {}
            for _, key in ipairs(lists) do
                require("src.tvfs")(Stored(key) or "", names, function(name, keys)
                    if done[name] then return end
                    local parts = {}
                    for i, part in ipairs(keys) do
                        parts[i] = Stored(part)
                        if not parts[i] then return end
                    end
                    done[name] = true
                    found(name, table.concat(parts))
                end)
            end
        end
    end

    ---Hands over the files that are on this computer. A file can be there once per language: the one
    ---that is installed is taken.
    return function(ids, found)
        local done = {}
        local version, total, named = Little(root, 9), Little(root, 13), Little(root, 17)
        local at = Little(root, 5) + 1
        while at < #root do
            local count, flags, locale = Little(root, at), nil, nil
            if version >= 2 then
                locale, flags = Little(root, at + 4), Little(root, at + 8)
                -- The flags are spread over three numbers; the one sought here is in any of them.
                if Has(Little(root, at + 12), NO_NAMES) and not Has(flags, NO_NAMES) then flags = flags + NO_NAMES end
                at = at + 17
            else
                flags, locale = Little(root, at + 4), Little(root, at + 8)
                at = at + 12
            end
            local hashes = at + count * 4
            local id = -1
            for i = 0, count - 1 do
                id = id + Little(root, at + i * 4) + 1
                if ids[id] and not done[id] and locale > 0 and not Has(flags, LOW_VIOLENCE) then
                    local data = Content(root:sub(hashes + i * 16, hashes + i * 16 + 15))
                    if data then
                        done[id] = true
                        found(id, data)
                    end
                end
            end
            at = hashes + count * 16 + ((total ~= named and Has(flags, NO_NAMES)) and 0 or count * 8)
        end
    end
end
