-- Reading files out of a game of Steam's (src/pck.lua), on a tiny one made here.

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
        return require("src.pck")("game.exe", "../../app.acf", function(path, offset, size)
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
end)
