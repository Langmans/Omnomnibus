local games = require("src.games")

---A table as the game has it: rows of a race and a class, each number in eight bits.
local function Table(rows, kind)
    local function Little(...)
        local all = {}
        for i, n in ipairs({ ... }) do
            all[i] = require("src.bytes").Write(n, 4)
        end
        return table.concat(all)
    end
    local at = 136 + 68 + 40 + 2 * 4 + 2 * 24
    local text = "WDC5" .. Little(5) .. ("b"):rep(128)
    text = text .. Little(#rows, 2, 2, 0, 0, 0, 1, 9, 0, 4, 2, 0, 0, 48, 0, 0, 1)
    text = text .. Little(0, 0, at, #rows, 0, 0, 0, 0, 0, 0) .. Little(0, 0)
    text = text .. Little(8 * 65536, 0, kind, 0, 0, 0) .. Little(8 * 65536 + 8, 0, kind, 0, 0, 0)
    for _, row in ipairs(rows) do
        text = text .. string.char(row[1], row[2])
    end
    return text
end

describe("a list of files", function()
    it("can say what a file is, after its numbers", function()
        local kind, name, files = games.Lines("# sound 1 2\nsound 5 20 30  # troll man, /lol: laugh01 40")()
        assert.are.same({ "sound", "5", { "20", "30" } }, { kind, name, files })
    end)
end)

describe("a table of the game", function()
    it("gives its rows", function()
        assert.are.same({ { 95, 1 }, { 2, 11 } }, require("src.db2")(Table({ { 95, 1 }, { 2, 11 } }, 5)))
    end)

    it("is refused when it is written in another way", function()
        assert.is_false(pcall(require("src.db2"), Table({ { 1, 1 } }, 3)))
        assert.is_false(pcall(require("src.db2"), "WDC9" .. ("."):rep(400)))
    end)
end)

describe("taking the files of World of Warcraft", function()
    local installed, kept
    before_each(function()
        kept = package.loaded["src.casc"]
        installed = {
            wowf = { [10] = "forever", [1343386] = Table({ { 95, 1 } }, 1) },
            wow_classic_era = { [10] = "era", [20] = "old", [1343386] = Table({ { 1, 1 }, { 2, 3 } }, 0) },
        }
        package.loaded["src.casc"] = function(product)
            if not installed[product] then return nil, "no installed " .. product end
            return function(wanted, found)
                for id, data in pairs(installed[product]) do
                    if wanted[id] then found(id, data) end
                end
            end
        end
    end)
    after_each(function()
        package.loaded["src.casc"] = kept
    end)

    local function take(client)
        local saved = {}
        local list = "icon a 10 1 2 3\nsound 5 20 30\ntable classes 1343386"
        local count, total = require("src.take")({}, games.list[1], list, "C:/none", client, nil, function(name, data)
            saved[name] = data
        end)
        return saved, count, total
    end

    it("takes them out of every version that is there, with who can be what in each", function()
        local saved, count, total = take()
        assert.are.same(
            { ["10"] = "forever", ["20"] = "old", ["1343386"] = "95 1\n1 1\n2 3", versions = "wowf\nwow_classic_era" },
            saved
        )
        assert.are.same({ 3, 4 }, { count, total })
    end)

    it("goes on when one of the versions cannot be read", function()
        local Casc = package.loaded["src.casc"]
        package.loaded["src.casc"] = function(product)
            if product == "wowf" then
                return function()
                    error("another kind of list")
                end
            end
            if product == "wow" then error("another kind of game") end
            return Casc(product)
        end
        local saved, count = take()
        assert.are.same({ "era", 3 }, { saved["10"], count })
    end)

    it("takes them out of one when that one's folder is meant", function()
        assert.are.same(
            { ["10"] = "era", ["20"] = "old", ["1343386"] = "1 1\n2 3", versions = "wow_classic_era" },
            (take("_classic_era_"))
        )
        local _, count, problem = take("_retail_")
        assert.is_nil(count)
        assert.are.equal("no installed wow", problem)
    end)
end)
