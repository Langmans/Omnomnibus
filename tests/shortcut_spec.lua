local Folder = require("src.shortcut")

local function int(n)
    return require("src.bytes").Write(n, 4)
end

---A shortcut of Windows to something on this computer.
local function lnk(target, isFolder, list)
    local text = int(76) .. ("g"):rep(16) .. int(list and 3 or 2) .. int(isFolder and 16 or 32) .. ("\0"):rep(48)
    if list then text = text .. string.char(#list, 0) .. list end
    return text
        .. int(28 + #target + 1)
        .. int(28)
        .. int(1)
        .. int(28)
        .. int(28)
        .. int(0)
        .. int(0)
        .. target
        .. "\0"
end

describe("what is dragged onto the window in place of a folder", function()
    local files
    local function folder(name, content)
        return Folder(name, function()
            return content
        end, function(path)
            return files[path]
        end)
    end

    before_each(function()
        files = {}
    end)

    it("can be a shortcut to the program of a game, or to its folder", function()
        local game = "C:\\Games\\World of Warcraft"
        assert.are.equal(game, folder("D:\\Desk\\WoW.lnk", lnk(game .. "\\World of Warcraft Launcher.exe")))
        assert.are.equal(game, folder("D:\\Desk\\WoW.LNK", lnk(game .. "\\Wow.exe", false, "a list")))
        assert.are.equal(game, folder("D:\\Desk\\WoW.lnk", lnk(game, true)))
    end)

    it("can be one of Blizzard's, which says only where the program starts", function()
        local function wide(text)
            return require("src.bytes").Write(#text, 2) .. text:gsub(".", "%0\0")
        end
        local head = int(76) .. ("g"):rep(16) .. int(1 + 4 + 8 + 16 + 32 + 128) .. int(0) .. ("\0"):rep(48) .. "\3\0abc"
        local data = head .. wide("Click here") .. wide("..\\WoW.exe") .. wide("C:\\Games\\WoW") .. wide("--product")
        assert.are.equal("C:\\Games\\WoW", folder("D:\\Desk\\WoW.lnk", data))
        assert.is_nil(
            folder("a.lnk", int(76) .. ("g"):rep(16) .. int(4 + 128) .. int(0) .. ("\0"):rep(48) .. wide("Hi"))
        )
    end)

    it("can be Steam's shortcut, in any of its libraries", function()
        local url = "[InternetShortcut]\r\nURL=steam://rungameid/813780\r\nIconFile=E:\\Steam\\steam\\games\\ab.ico\r\n"
        assert.is_nil(folder("a.url", url))
        files["E:\\Steam/steamapps/libraryfolders.vdf"] = '"0" { "path"\t\t"E:\\\\Steam" } "1" { "path" "F:\\\\More" }'
        assert.is_nil(folder("a.url", url))
        files["F:\\More/steamapps/appmanifest_813780.acf"] = '"installdir"\t\t"AoE2DE"'
        assert.are.equal("F:\\More/steamapps/common/AoE2DE", folder("a.url", url))
    end)

    it("can be a file of the game itself", function()
        assert.are.equal("C:\\Steam\\Dungeon Keeper 2", folder("C:\\Steam\\Dungeon Keeper 2\\DKII.EXE"))
    end)

    it("can be something else altogether", function()
        assert.is_nil(folder("a.lnk", "nothing"))
        assert.is_nil(folder("a.lnk", ""))
        assert.is_nil(folder("a.url", "URL=https://example.com"))
        assert.is_nil(folder("name"))
    end)
end)
