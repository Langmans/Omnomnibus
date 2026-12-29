-- Reading files out of an installed game (src/casc.lua), on a tiny one made here.

local function little(n)
    return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216) % 256)
end

local function big(n, size)
    local bytes = ""
    for i = size - 1, 0, -1 do
        bytes = bytes .. string.char(math.floor(n / 256 ^ i) % 256)
    end
    return bytes
end

local function hex(bytes)
    return (bytes:gsub(".", function(c)
        return ("%02x"):format(c:byte())
    end))
end

---Something of sixteen bytes that differs per number and is in order. All in bucket 0: the byte twice.
local function hash(n)
    return string.char(n, n) .. ("\0"):rep(14)
end

---@param rootVersion number
---@return table<string, string> files
local function Install(rootVersion)
    local data, index, pages = "", "", {}
    ---Stores a content under the number: its hash and its key are alike.
    local function store(n, blte)
        local stored = ("h"):rep(30) .. blte
        index = index .. hash(n):sub(1, 9) .. big(#data, 5) .. little(#stored)
        data = data .. stored
        pages[#pages + 1] = "\1" .. big(0, 5) .. hash(n) .. hash(n)
    end
    local function plain(text)
        return "BLTE" .. big(0, 4) .. "N" .. text
    end

    store(3, plain("three"))
    -- Two parts, the second compressed: here that is backwards.
    local chunks = "BLTE" .. big(12 + 48, 4) .. "\15" .. big(2, 3)
    chunks = chunks .. big(3, 4) .. big(2, 4) .. hash(0) .. big(3, 4) .. big(2, 4) .. hash(0) .. "Nfi" .. "Zev"
    store(5, chunks)
    store(6, "BLTE" .. big(0, 4) .. "Esecret")
    store(9, plain("other language"))

    -- The files 100, 103 and 104, and 100 once more in a language that is not installed.
    local function block(locale, violence, ids, hashes)
        local flags = violence and 0x80 or 0
        local text = little(#ids)
        if rootVersion == 2 then
            text = text .. little(locale) .. little(flags) .. little(0x10000000) .. "\0"
        else
            text = text .. little(flags + 0x10000000) .. little(locale)
        end
        local last = -1
        for _, id in ipairs(ids) do
            text = text .. little(id - last - 1)
            last = id
        end
        for _, n in ipairs(hashes) do
            text = text .. hash(n)
        end
        return text
    end
    local root = "TSFM" .. little(24) .. little(rootVersion) .. little(9) .. little(0) .. little(0)
    root = root .. block(2, true, { 100 }, { 9 }) .. block(16, false, { 100 }, { 8 })
    root = root .. block(2, false, { 100, 103, 104, 200 }, { 3, 5, 6, 3 })
    store(20, plain(root))

    local page = table.concat(pages)
    page = page .. ("\0"):rep(1024 - #page)
    -- A first page that holds nothing sought.
    local first = "\1" .. big(0, 5) .. hash(1) .. hash(1)
    first = first .. ("\0"):rep(1024 - #first)
    local encoding = "EN\1\16\16" .. big(1, 2) .. big(1, 2) .. big(2, 4) .. big(0, 4) .. "\0" .. big(4, 4) .. "spec"
    encoding = encoding .. hash(1) .. hash(0) .. hash(3) .. hash(0) .. first .. page
    store(30, plain(encoding))

    return {
        [".build.info"] = "Active!DEC:1|Build Key!HEX:16|Product!STRING:0\n1|ffff|wow\n1|abcd|wowf\n",
        ["Data/config/ab/cd/abcd"] = ("# Build\n\nroot = %s\nencoding = %s %s\n"):format(
            hex(hash(20)),
            hex(hash(7)),
            hex(hash(30))
        ),
        ["Data/data/0000000001.idx"] = "old",
        ["Data/data/0000000002.idx"] = ("i"):rep(40) .. index,
        ["Data/data/data.000"] = data,
    }
end

local function open(files, product)
    return require("src.casc")(product or "wowf", function(path, offset, size)
        local text = files[path]
        return text and offset and text:sub(offset + 1, offset + size) or text
    end, function(folder)
        local names = {}
        for path in pairs(files) do
            names[#names + 1] = path:match("^" .. folder .. "/(.+)$")
        end
        return names
    end, string.reverse)
end

describe("an installed game", function()
    for version = 1, 2 do
        it("gives the files that are there, by their number (list version " .. version .. ")", function()
            local found = {}
            open(Install(version))({ [100] = true, [103] = true, [104] = true, [999] = true }, function(id, data)
                found[id] = data
            end)
            assert.are.same({ [100] = "three", [103] = "five" }, found)
        end)
    end

    it("says so when it is not there or cannot be read", function()
        local extract, problem = open({})
        assert.is_nil(extract)
        assert.is_string(problem)
        extract, problem = open(Install(2), "wow_classic")
        assert.is_nil(extract)
        assert.is_string(problem)
        local files = Install(2)
        files["Data/data/0000000002.idx"] = nil
        extract, problem = open(files)
        assert.is_nil(extract)
        assert.is_string(problem)
    end)
end)
