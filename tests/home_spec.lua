local Home = require("src.home")

---Folders by name, as os.rename sees them.
local function disk(folders, refuses)
    return function(from, to)
        if not folders[from] or folders[to] and from ~= to or refuses and from ~= to then return nil, "no" end
        local what = folders[from]
        folders[from] = nil
        folders[to] = what
        return true
    end
end

describe("the folder with the scores", function()
    it("is the one of the old name, moved, with all that is in it", function()
        local folders = { ["C:/Roaming/Murgulp"] = "scores" }
        assert.are.equal("Omnomnibus", Home("C:/Roaming/", disk(folders)))
        assert.are.same({ ["C:/Roaming/Omnomnibus"] = "scores" }, folders)
    end)

    it("stays as it is when there is one already, or none", function()
        local folders = { ["/Murgulp"] = "old", ["/Omnomnibus"] = "new" }
        assert.are.equal("Omnomnibus", Home("/", disk(folders)))
        assert.are.same({ ["/Murgulp"] = "old", ["/Omnomnibus"] = "new" }, folders)
        folders = {}
        assert.are.equal("Omnomnibus", Home("/", disk(folders)))
        assert.are.same({}, folders)
    end)

    it("keeps its old name when it cannot be moved, as it is open somewhere", function()
        local folders = { ["/Murgulp"] = "scores" }
        assert.are.equal("Murgulp", Home("/", disk(folders, true)))
        assert.are.same({ ["/Murgulp"] = "scores" }, folders)
    end)
end)
