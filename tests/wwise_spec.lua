-- Making the sounds of Wwise playable (src/wwise.lua), on small ones made here.

local function little(n, size)
    local bytes = ""
    for _ = 1, size do
        bytes, n = bytes .. string.char(n % 256), math.floor(n / 256)
    end
    return bytes
end

local function xor(a, b)
    local n, place = 0, 1
    while a > 0 or b > 0 do
        if a % 2 ~= b % 2 then n = n + place end
        a, b, place = math.floor(a / 2), math.floor(b / 2), place * 2
    end
    return n
end

---Numbers of so many bits after each other: { number, count }...
local function bits(list)
    local bytes, byte, place = "", 0, 1
    local function add(bit)
        byte, place = byte + bit * place, place * 2
        if place == 256 then
            bytes, byte, place = bytes .. string.char(byte), 0, 1
        end
    end
    for _, one in ipairs(list) do
        local n = one[1]
        for _ = 1, one[2] do
            add(n % 2)
            n = math.floor(n / 2)
        end
    end
    return place > 1 and bytes .. string.char(byte) or bytes
end

---@param parts string[] name and data in turn
local function riff(parts)
    local data = "WAVE"
    for i = 1, #parts, 2 do
        data = data .. parts[i] .. little(#parts[i + 1], 4) .. parts[i + 1] .. ("\0"):rep(#parts[i + 1] % 2)
    end
    return "RIFF" .. little(#data, 4) .. data
end

local function format(kind, channels, rate, more)
    return little(kind, 2) .. little(channels, 2) .. little(rate, 4) .. ("\0"):rep(10) .. (more or "")
end

describe("a sound of Wwise", function()
    local Load = require("src.wwise")

    it("is a .wav when it is plain", function()
        local wav = Load("", xor)(riff({ "fmt ", format(0xFFFE, 2, 44100), "data", "samples!" }))
        assert.are.equal("RIFF" .. little(44, 4) .. "WAVEfmt ", wav:sub(1, 16))
        assert.are.equal(little(16, 4) .. little(1, 2) .. little(2, 2) .. little(44100, 4), wav:sub(17, 28))
        assert.are.equal("data" .. little(8, 4) .. "samples!", wav:sub(37))
    end)

    it("is unpacked by Windows when it is Opus, a packet at a time", function()
        local seen, count
        local wav = Load("", xor, function(packets, channels)
            seen, count = packets, channels
            return "unpacked"
        end)(riff({ "fmt ", format(0x3041, 1, 48000), "seek", little(3, 2) .. little(2, 2), "data", "onetw" }))
        assert.are.same({ "one", "tw" }, seen)
        assert.are.equal(1, count)
        assert.are.equal("unpacked", wav:sub(-8))
    end)

    describe("of the kind Vorbis", function()
        -- One codebook: 1 dimension, 2 entries of a bit each, and no values.
        local BOOK = bits({ { 1, 4 }, { 2, 14 }, { 0, 1 }, { 1, 3 }, { 0, 1 }, { 0, 1 }, { 0, 1 }, { 0, 1 } })
        local BOOKS = BOOK .. little(0, 4) .. little(#BOOK, 4) .. little(#BOOK, 4)

        ---What tells how to unpack it: a codebook, a floor without parts, a residue, a mapping, and a mode for short
        ---and one for long blocks.
        local function setup(book)
            local list = { { 0, 8 }, { book or 0, 10 } }
            for _, one in ipairs({
                { 0, 6 }, -- one floor
                { 0, 5 },
                { 0, 2 },
                { 7, 4 },
                { 0, 6 }, -- one residue
                { 1, 2 },
                { 0, 72 },
                { 0, 6 },
                { 0, 8 },
                { 1, 3 },
                { 0, 1 },
                { 0, 8 },
                { 0, 6 }, -- one mapping
                { 0, 1 },
                { 0, 1 },
                { 0, 2 },
                { 0, 24 },
                { 1, 6 }, -- two modes
                { 0, 1 },
                { 0, 8 },
                { 1, 1 },
                { 0, 8 },
            }) do
                list[#list + 1] = one
            end
            return bits(list)
        end

        ---@param packets string[]
        local function wem(packets, book)
            local head = setup(book)
            local data = little(#head, 2) .. head
            local from = #data
            for _, packet in ipairs(packets) do
                data = data .. little(#packet, 2) .. packet
            end
            local more = ("\0"):rep(6) .. little(900, 4) .. ("\0"):rep(12) .. little(0, 4) .. little(from, 4)
            more = more .. ("\0"):rep(16) .. string.char(8, 11)
            return riff({ "fmt ", format(0xFFFF, 1, 22050, more), "data", data })
        end

        ---The pages of an Ogg file: what kind each is, the samples until its end, and what is in it.
        local function pages(ogg)
            local list, at = {}, 1
            while at <= #ogg do
                assert.are.equal("OggS", ogg:sub(at, at + 3))
                local count, size = ogg:byte(at + 26), 0
                for i = 1, count do
                    size = size + ogg:byte(at + 26 + i)
                end
                local samples = ogg:byte(at + 6) + ogg:byte(at + 7) * 256
                local body = ogg:sub(at + 27 + count, at + 26 + count + size)
                list[#list + 1] = { kind = ogg:byte(at + 5), samples = samples, body = body, pieces = count }
                at = at + 27 + count + size
            end
            return list
        end

        it("is an Ogg file with all that was left out", function()
            -- A short block, a long one, and a short one. The lowest bit says which, the rest is sound.
            local list = pages(Load(BOOKS, xor)(wem({ "\2a", "\3b", "\4c" })))
            assert.are.equal(3, #list)
            assert.are.equal("\1vorbis" .. little(0, 4) .. "\1" .. little(22050, 4), list[1].body:sub(1, 16))
            assert.are.equal(string.char(8 + 11 * 16) .. "\1", list[1].body:sub(-2))
            assert.is_truthy(
                list[2].body:find("\3vorbis", 1, true) and list[2].body:find("\5vorbis\0BCV\1\0\2", 1, true)
            )
            assert.are.same({ 2, 0, 4 }, { list[1].kind, list[2].kind, list[3].kind })
            -- Half of each block and half of the next, but no more than there are.
            assert.are.equal(900, list[3].samples)
            -- Sound, mode 0; sound, mode 1 with short ones on either side.
            local expected = bits({ { 0, 2 }, { 1, 7 }, { 97, 8 } })
                .. bits({ { 2, 2 }, { 0, 2 }, { 1, 7 }, { 98, 8 } })
            assert.are.equal(expected, list[3].body:sub(1, #expected))
        end)

        it("has as many pages as it takes, with the checksum Ogg asks for", function()
            local list = pages(Load(BOOKS, xor)(wem({ "\2" .. ("x"):rep(65100), "\2y" })))
            assert.are.equal(4, #list)
            assert.are.same({ 0, 255 }, { list[3].kind, list[3].pieces })
            assert.are.equal(5, list[4].kind)
            -- The checksum of the page of a known file: the first of an empty Vorbis one.
            local ogg = Load(BOOKS, xor)(wem({ "\2a" }))
            local n = 0
            local first = ogg:sub(1, 22) .. "\0\0\0\0" .. ogg:sub(27, 58)
            for i = 1, #first do
                n = xor(n, first:byte(i) * 2 ^ 24)
                for _ = 1, 8 do
                    n = n >= 2 ^ 31 and xor(n * 2 % 2 ^ 32, 0x04C11DB7) or n * 2
                end
            end
            assert.are.equal(little(n, 4), ogg:sub(23, 26))
        end)

        it("stops at what cannot be", function()
            local Make = Load(BOOKS, xor)
            assert.is_false(pcall(Make, wem({ "\2a" }, 5)))
            assert.is_false(pcall(Make, wem({ "\2a" }):sub(1, -3)))
            assert.is_false(pcall(Make, wem({ "", "\2a" })))
            assert.is_false(pcall(Make, "rubbish"))
            assert.is_false(pcall(Make, riff({ "fmt ", format(7, 1, 8000), "data", "" })))
        end)
    end)
end)
