-- Reading files out of a game of Steam's (src/steam.lua), on a tiny one made here.

local function int(...)
    local bytes = ""
    for _, n in ipairs({ ... }) do
        bytes = bytes .. string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, 0)
    end
    return bytes
end

---A package with a bank of two sounds, 7 and the start of 8, and then 8 and 9 by themselves.
local function Package()
    local index = int(7, 0, 3) .. int(8, 3, 2)
    local bank = "BKHD" .. int(4) .. "head" .. "DIDX" .. int(#index) .. index .. "DATA" .. int(5) .. "seven"
    -- Banks and sounds begin at so many blocks.
    local BLOCK, start = 16, 10
    local function entry(id, size, at)
        return int(id, BLOCK, size, at, 0)
    end
    local banks = int(1) .. entry(1, #bank, start)
    local sounds = int(2) .. entry(8, 5, start + 6) .. entry(9, 4, start + 7)
    local languages = int(0)
    local data = "AKPK" .. int(0, 1, #languages, #banks, #sounds, 4) .. languages .. banks .. sounds .. int(0)
    data = data .. ("\0"):rep(start * BLOCK - #data) .. bank
    data = data .. ("\0"):rep((start + 6) * BLOCK - #data) .. "eight"
    return data .. ("\0"):rep((start + 7) * BLOCK - #data) .. "nine"
end

describe("a game of Steam", function()
    local files
    before_each(function()
        files = {
            ["game.exe"] = "MZ",
            ["../../app.acf"] = '"AppState" { "StateFlags"\t\t"4" }',
            ["pictures/monk.dds"] = "monk",
            ["wwise/Base.pck"] = Package(),
            ["wwise/nl/Base.pck"] = Package(),
        }
    end)

    local function open()
        return require("src.steam")("game.exe", "../../app.acf", function(path, offset, size)
            local data = files[path]
            return data and data:sub((offset or 0) + 1, size and (offset + size) or -1)
        end, function(path)
            assert.are.equal("wwise", path)
            return { "Base.pck", "nl" }
        end)
    end

    local function take(...)
        local wanted, found = {}, {}
        for _, name in ipairs({ ... }) do
            wanted[name] = true
        end
        assert(open())(wanted, function(name, data)
            found[name] = data
        end)
        return found
    end

    it("gives files as they are, and sounds out of a package", function()
        assert.are.same(
            {
                ["pictures/monk.dds"] = "monk",
                ["wwise/Base.pck/7"] = "sev",
                ["wwise/Base.pck/8"] = "eight",
                ["wwise/voice/Base.pck/9"] = "nine",
            },
            take(
                "pictures/monk.dds",
                "wwise/Base.pck/7",
                "wwise/Base.pck/8",
                "wwise/voice/Base.pck/9",
                "wwise/Base.pck/5"
            )
        )
    end)

    it("does without what is not there, or is cut short", function()
        files["wwise/Base.pck"] = files["wwise/Base.pck"]:sub(1, -3)
        files["wwise/nl/Base.pck"] = "something else"
        files["pictures/monk.dds"] = nil
        local found = take("pictures/monk.dds", "wwise/Base.pck/8", "wwise/Base.pck/9", "wwise/voice/Base.pck/9")
        assert.are.same({ ["wwise/Base.pck/8"] = "eight" }, found)
        files["wwise/Base.pck"] = files["wwise/Base.pck"]:sub(1, 60)
        assert.are.same({}, take("wwise/Base.pck/8"))
    end)

    it("is not another game, nor one that Steam is still at work on", function()
        files["../../app.acf"] = '"StateFlags" "1044"'
        assert.are.equal("busy", (select(2, open())))
        -- Something newer is there, but this one is whole.
        files["../../app.acf"] = '"StateFlags" "6"'
        assert.is_function(open())
        -- It is being played.
        files["../../app.acf"] = '"StateFlags" "68"'
        assert.is_function(open())
        files["../../app.acf"] = nil
        assert.is_function(open())
        files["game.exe"] = nil
        assert.is_nil((open()))
    end)

    it("has its packages by themselves in one edition, and all in one package in another", function()
        local Name = require("src.mixname")
        local function mix(name, data)
            local id = Name(name)
            local list = int(id):sub(1, 3) .. string.char(math.floor(id / 16777216)) .. int(0, #data)
            return int(0) .. "\1\0" .. int(#data) .. list .. data
        end
        local sounds = mix("yes.aud", "yes")
        local function yes(kept)
            local result
            local Extract = assert(require("src.steam")("ALL.MIX", "none", function(path, offset, size)
                local data = kept[path]
                return data and data:sub((offset or 0) + 1, size and (offset + size) or -1)
            end, function() end, { "MIX/", "" }, "ALL.MIX"))
            Extract({ ["Sounds.mix/yes.aud"] = true }, function(name, data)
                assert.are.equal("Sounds.mix/yes.aud", name)
                result = data
            end)
            return result
        end
        assert.are.equal("yes", yes({ ["MIX/ALL.MIX"] = "", ["MIX/Sounds.mix"] = sounds }))
        assert.are.equal("yes", yes({ ["ALL.MIX"] = mix("Sounds.mix", sounds) }))
        assert.is_nil(yes({ ["ALL.MIX"] = mix("Other.mix", sounds) }))
    end)
end)

---A file with only what is asked of it.
local function reader(data)
    return function(_, offset, size)
        return data:sub((offset or 0) + 1, size and (offset + size) or -1)
    end
end

---@param module string
---@param data string the package
---@param wanted table<string, string>
local function found(module, data, wanted)
    local all = {}
    require(module)(reader(data), "a package", wanted, function(name, file)
        all[name] = file
    end)
    return all
end

describe("the package of Duke Nukem 3D", function()
    local function entry(name, size)
        return name .. ("\0"):rep(12 - #name) .. int(size)
    end
    local grp = "KenSilverman"
        .. int(3)
        .. entry("A.VOC", 2)
        .. entry("TWELVE12.VOC", 5)
        .. entry("B.VOC", 1)
        .. "aaTWELVb"

    it("has its files one after another", function()
        assert.are.same(
            { one = "TWELV", two = "b" },
            found("src.grp", grp, { ["TWELVE12.VOC"] = "one", ["B.VOC"] = "two" })
        )
    end)

    it("has pictures, column by column, in the colours of the game", function()
        local function two(n)
            return string.char(n, 0)
        end
        -- Two pictures, 256 of one pixel and 257 of two wide and three high; its last pixel is not there.
        local art = int(1, 2, 256, 257) .. two(1) .. two(2) .. two(1) .. two(3) .. int(0, 0) .. "\1" .. "\0\1\0\1\0\255"
        local palette = "\63\0\0" .. "\0\0\10" .. ("\0"):rep(762)
        local package = "KenSilverman" .. int(2) .. entry("PALETTE.DAT", #palette) .. entry("TILES001.ART", #art)
        package = package .. palette .. art
        local red, blue = "\252\0\0\255", "\0\0\40\255"
        assert.are.same({
            small = two(1) .. two(1) .. blue,
            large = two(2) .. two(3) .. red .. blue .. blue .. red .. red .. "\0\0\0\0",
        }, found("src.grp", package, { ["tile/256"] = "small", ["tile/257"] = "large", ["tile/300"] = "none" }))
    end)

    it("has nothing that is cut short, nor when it is something else", function()
        assert.are.same({}, found("src.grp", grp:sub(1, -2), { ["B.VOC"] = "two" }))
        assert.are.same({}, found("src.grp", "PK" .. grp, { ["B.VOC"] = "two" }))
    end)
end)

describe("the package of Red Alert 2", function()
    -- What the game makes of these names.
    local AUDIO = 0xfe9df3be
    local Name = require("src.mixname")
    local BAG, INDEX = Name("audio.bag"), Name("audio.idx")

    local function long(n)
        return string.char(n % 256, math.floor(n / 256) % 256, math.floor(n / 65536) % 256, math.floor(n / 16777216))
    end
    local function mix(files, flags)
        local list, body = "", ""
        for _, file in ipairs(files) do
            list = list .. long(file[1]) .. long(#body) .. long(#file[2])
            body = body .. file[2]
        end
        return (flags or long(0)) .. string.char(#files, 0) .. long(#body) .. list .. body
    end
    local function sound(name, at, size, flags, block)
        return name .. ("\0"):rep(16 - #name) .. long(at) .. long(size) .. long(22050) .. long(flags) .. long(block)
    end
    local function audio()
        return mix({
            { BAG, "squeezedplain!!!" },
            { INDEX, "GABA" .. long(2) .. long(2) .. sound("yes", 0, 8, 12, 512) .. sound("no", 8, 8, 6, 0) },
        })
    end

    it("calls its files by a number made of their name", function()
        assert.are.equal(AUDIO, Name("audiomd.mix"))
        assert.are.equal(0xefe650bc, Name("drok.wav"))
    end)

    it("has files, and sounds in a package in there, which get the start of a .wav", function()
        local data = mix({ { AUDIO, audio() }, { Name("drok.wav"), "music" } })
        local all = found("src.mix", data, {
            ["drok.wav"] = "tune",
            ["audiomd.mix/yes"] = "yes",
            ["audiomd.mix/no"] = "no",
            ["audiomd.mix/none"] = "none",
            ["none.wav"] = "nothing",
        })
        assert.are.equal("music", all.tune)
        assert.are.equal("squeezed", all.yes:sub(-8))
        assert.are.equal("plain!!!", all.no:sub(-8))
        assert.are.equal("RIFF", all.yes:sub(1, 4))
        assert.are.equal(0x11, all.yes:byte(21))
        assert.are.equal(1, all.no:byte(21))
        assert.is_nil(all.none or all.nothing)
        -- Without the four empty bytes that later ones begin with.
        assert.are.equal("music", found("src.mix", data:sub(5), { ["drok.wav"] = "tune" }).tune)
    end)

    it("has files in a package in there by their name too", function()
        local data = mix({ { AUDIO, mix({ { Name("eva.aud"), "hello" } }) } })
        assert.are.same(
            { hi = "hello" },
            found("src.mix", data, {
                ["audiomd.mix/eva.aud"] = "hi",
                ["audiomd.mix/none.aud"] = "none",
            })
        )
    end)

    it("can have a lock on its list, of which the key lies in front of it", function()
        local lock = require("src.lock")
        local block = ""
        for i = 1, 80 do
            block = block .. string.char(i % 40 == 0 and 0 or i <= 40 and i or i + 60)
        end
        -- As Python has it.
        local key = lock.Key(block)
        assert.are.equal(
            "a6066fe37e61899a3ff3e87ceed79bf725bd71653bdd5df1a2c59aee"
                .. "7543ebefdbac6345af4a81c5bbc4f68573919880808d19f08c151f25",
            (key:gsub(".", function(one)
                return ("%02x"):format(one:byte())
            end))
        )
        -- A vector of who made the lock: https://www.schneier.com/wp-content/uploads/2015/12/vectors-2.txt
        local Encrypt, Decrypt = lock.Blowfish(("\0"):rep(8))
        assert.are.same({ 0x4EF99745, 0x6198DD78 }, { Encrypt(0, 0) })
        assert.are.same({ 0, 0 }, { Decrypt(0x4EF99745, 0x6198DD78) })

        local open = mix({ { Name("drok.wav"), "music" }, { AUDIO, "more" } })
        -- The list and what is before it, filled up to blocks of eight.
        local list, body = open:sub(5, 34) .. "\0\0", open:sub(35)
        Encrypt = lock.Blowfish(key)
        local locked = list:gsub("(....)(....)", function(left, right)
            local function number(text)
                local a, b, c, d = text:byte(1, 4)
                return ((a * 256 + b) * 256 + c) * 256 + d
            end
            left, right = Encrypt(number(left), number(right))
            return long(left):reverse() .. long(right):reverse()
        end)
        local data = "\0\0\3\0" .. block .. locked .. body
        assert.are.same({ tune = "music" }, found("src.mix", data, { ["drok.wav"] = "tune" }))
        assert.are.same({}, found("src.mix", data:sub(1, 90), { ["drok.wav"] = "tune" }))
    end)

    it("has nothing when it is cut short", function()
        local data = mix({ { Name("drok.wav"), "music" } })
        assert.are.same({}, found("src.mix", data:sub(1, -2), { ["drok.wav"] = "tune" }))
    end)
end)

describe("the package of Generals", function()
    local function big(files)
        local function long(n)
            return string.char(0, 0, math.floor(n / 256), n % 256)
        end
        local size, list, body = 16, "", ""
        for _, file in ipairs(files) do
            size = size + 9 + #file[1]
        end
        for _, file in ipairs(files) do
            list = list .. long(size + #body) .. long(#file[2]) .. file[1] .. "\0"
            body = body .. file[2]
        end
        return "BIGF" .. long(0) .. long(#files) .. long(size) .. list .. body
    end

    it("has files by the last part of their name, however that is written", function()
        local data = big({ { "Data\\Audio\\IWorSea.wav", "yes" }, { "Art\\coin.tga", "coin" } })
        assert.are.same(
            { yes = "yes", coin = "coin" },
            found("src.big", data, {
                ["iworsea.wav"] = "yes",
                ["coin.tga"] = "coin",
                ["none.tga"] = "none",
            })
        )
    end)

    it("has nothing that is cut short, nor when it is something else", function()
        local data = big({ { "a.wav", "yes" } })
        assert.are.same({}, found("src.big", data:sub(1, -2), { ["a.wav"] = "yes" }))
        assert.are.same({}, found("src.big", "something else altogether", { ["a.wav"] = "yes" }))
    end)
end)

describe("a picture of Tiberian Sun", function()
    local Read = require("src.shp")
    local function short(...)
        local all = ""
        for _, n in ipairs({ ... }) do
            all = all .. string.char(n % 256, math.floor(n / 256))
        end
        return all
    end
    local palette = "\0\0\0\63\0\0\0\32\0" .. ("\0"):rep(759)
    local function picture(squeezed, data)
        -- Of 3 by 2, with something on it of 2 by 2 from the second column.
        return short(0, 3, 2, 1) .. short(1, 0, 2, 2) .. int(squeezed and 3 or 1, 0, 0, 32) .. data
    end
    local EMPTY, RED, GREEN = "\0\0\0\0", "\252\0\0\255", "\0\128\0\255"

    it("has a colour per dot, in a part of it", function()
        local width, height, pixels = Read(picture(false, "\1\2\0\1"), palette)
        assert.are.same({ 3, 2 }, { width, height })
        assert.are.equal(EMPTY .. RED .. GREEN .. EMPTY .. EMPTY .. RED, pixels)
    end)

    it("can have its empty dots counted", function()
        local _, _, pixels = Read(picture(true, short(4) .. "\1\2" .. short(5) .. "\0\1\1"), palette)
        assert.are.equal(EMPTY .. RED .. GREEN .. EMPTY .. EMPTY .. RED, pixels)
    end)

    it("is none when it is cut short", function()
        assert.has_error(function()
            Read(picture(false, "\1"), palette)
        end)
        assert.has_error(function()
            Read("something else altogether, of a side that is no side", palette)
        end, "not a picture")
    end)
end)

describe("a sound of an old game", function()
    ---The samples of a .wav of 16 bits, or of 8.
    local function samples(wav, bytes)
        local all = {}
        for i = 45, #wav, bytes do
            local low, high = wav:byte(i, i + bytes - 1)
            local value = bytes == 1 and low or low + high * 256
            all[#all + 1] = bytes == 2 and value >= 32768 and value - 65536 or value
        end
        return all
    end
    local function short(n)
        return string.char(n % 256, math.floor(n / 256))
    end

    describe("of Creative's", function()
        local Convert = require("src.voc")
        local HEAD = "Creative Voice File\26" .. short(26) .. short(0x010a) .. short(0x1129)
        local function block(kind, data)
            return string.char(kind) .. int(#data):sub(1, 3) .. data
        end

        it("becomes a .wav, all blocks at the pace of the first", function()
            -- 256 - 1000000 / 8000 = 131; twice as slow is 6.
            local wav = Convert(
                HEAD .. block(1, "\131\0ab") .. block(5, "text\0") .. block(2, "c") .. block(1, "\6\0de") .. "\0"
            )
            assert.are.equal("RIFF", wav:sub(1, 4))
            assert.are.equal(8000, wav:byte(25) + wav:byte(26) * 256)
            assert.are.equal("abcddee", wav:sub(45))
        end)

        it("can be of 16 bits, and have silence", function()
            local wide = int(11025) .. "\16\1" .. short(4) .. "\0\0\0\0" .. short(300) .. short(65535)
            local wav = Convert(HEAD .. block(9, wide) .. "\0")
            assert.are.same({ 300, -1 }, samples(wav, 2))
            wav = Convert(HEAD .. block(1, "\131\0a") .. block(3, short(1) .. "\131") .. "\0")
            assert.are.same({ 97, 128, 128 }, samples(wav, 1))
        end)

        it("is not one when it is something else, or squeezed", function()
            assert.has_error(function()
                Convert("rubbish")
            end)
            assert.has_error(function()
                Convert(HEAD .. block(1, "\131\1ab") .. "\0")
            end)
        end)
    end)

    describe("squeezed to 4 bits", function()
        local Convert = require("src.ima")
        local function wav(kind, channels, align, data)
            local bits = kind == 1 and 16 or 4
            local form = short(kind) .. short(channels) .. int(22050) .. int(11025) .. short(align) .. short(bits)
            local rest = "fmt " .. int(#form) .. form .. "fact" .. int(4) .. int(0) .. "data" .. int(#data) .. data
            return "RIFF" .. int(4 + #rest) .. "WAVE" .. rest
        end

        it("gets its 16 bits back", function()
            -- Starts at 100 with the smallest step, then 7 (up 11, and larger steps) and 8 (down).
            local out = Convert(wav(0x11, 1, 8, short(100) .. "\0\0" .. "\135\0\0\0"))
            local all = samples(out, 2)
            assert.are.equal(9, #all)
            assert.are.same({ 100, 111, 109 }, { all[1], all[2], all[3] })
        end)

        it("has the left and right by turns of eight", function()
            local out =
                Convert(wav(0x11, 2, 16, short(100) .. "\0\0" .. short(200) .. "\0\0" .. "\7\0\0\0" .. "\0\0\0\0"))
            local all = samples(out, 2)
            assert.are.equal(18, #all)
            assert.are.same({ 100, 200, 111, 200 }, { all[1], all[2], all[3], all[4] })
        end)

        it("can be of Westwood's, in blocks that go on where the last one ended", function()
            local function aud(kind, ...)
                local data = ""
                for _, block in ipairs({ ... }) do
                    data = data .. short(#block) .. short(4 * #block) .. "\175\222\0\0" .. block
                end
                return short(22050) .. int(#data) .. int(16) .. "\2" .. string.char(kind) .. data
            end
            local Convert = require("src.oldsound")
            local whole, name = Convert(aud(99, "\119\120\1\2"))
            assert.are.equal("sound.wav", name)
            assert.are.equal(22050, whole:byte(25) + whole:byte(26) * 256)
            assert.are.same({ 11, 41, 37, 93 }, { unpack(samples(whole, 2), 1, 4) })
            assert.are.equal(8, #samples(whole, 2))
            assert.are.equal(whole, (Convert(aud(99, "\119\120", "\1\2"))))
            -- Squeezed in another way.
            assert.has_error(function()
                Convert(aud(1, "\1\2"))
            end)
        end)

        it("is left as it is when it was not squeezed", function()
            local plain = wav(1, 1, 2, "abcd")
            assert.are.equal(plain, Convert(plain))
            assert.has_error(function()
                Convert("rubbish")
            end)
        end)
    end)
end)

describe("the package of Dungeon Keeper 2", function()
    local function sound(name, data)
        return int(40, #data) .. name .. ("\0"):rep(16 - #name) .. ("\0"):rep(16) .. data
    end
    local first, blank, second = sound("ip_die_1.mp2", "dies"), sound("Blank", ""), sound("ip_picked_up_2.", "up")
    local START = 4 + 4 * 4
    local sdt = int(4, START, START + #first, START + #first + #blank, START + #first + #blank)
        .. first
        .. blank
        .. second

    it("has its sounds by a name of fifteen letters", function()
        assert.are.same(
            { one = "dies", two = "up" },
            found("src.sdt", sdt, { ["ip_die_1.mp2"] = "one", ["ip_picked_up_2."] = "two", ["Blank"] = "three" })
        )
    end)

    it("gives the first of two with the same name", function()
        local twice = int(2, 12, 12 + #first) .. first .. sound("ip_die_1.mp2", "again")
        assert.are.same({ one = "dies" }, found("src.sdt", twice, { ["ip_die_1.mp2"] = "one" }))
    end)

    it("has nothing that is cut short, nor when it is something else", function()
        assert.are.same({}, found("src.sdt", sdt:sub(1, -2), { ["ip_picked_up_2."] = "two" }))
        assert.are.same({}, found("src.sdt", sdt:sub(1, START + 10), { ["ip_die_1.mp2"] = "one" }))
        assert.are.same({}, found("src.sdt", "PK\3\4" .. sdt, { ["ip_die_1.mp2"] = "one" }))
        assert.are.same({}, found("src.sdt", "", { ["ip_die_1.mp2"] = "one" }))
    end)
end)

describe("the taunts of Duke Nukem 3D", function()
    local function entry(at, size, name)
        return int(at, size) .. name .. ("\0"):rep(8 - #name)
    end
    local rts = "IWAD"
        .. int(3, 15)
        .. "one"
        .. entry(12, 0, "REMOSTRT")
        .. entry(12, 2, "UGLY01")
        .. entry(14, 1, "BCNTRL01")

    it("are by their name in a list at the end", function()
        assert.are.same({ a = "on", b = "e" }, found("src.rts", rts, { UGLY01 = "a", BCNTRL01 = "b", NONE = "c" }))
    end)

    it("are nothing when the file is cut short, or is something else", function()
        assert.are.same({}, found("src.rts", rts:sub(1, 13), { UGLY01 = "a" }))
        assert.are.same({}, found("src.rts", "PK" .. rts, { UGLY01 = "a" }))
    end)
end)
