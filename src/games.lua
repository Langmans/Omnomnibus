-- The installed games of which the player's own copy gives a theme.

---@class DesktopGame
---@field title string
---@field drop string the folder to drag
---@field products string[]? of Blizzard's: what .build.info calls it; "" when it leaves that open
---@field clients table<string, string>? of World of Warcraft: per folder in it, which product that is
---@field names table<string, string>? what the player calls such a product
---@field program string? of Steam's: a file that only this game has
---@field manifest string? of Steam's: what Steam keeps of it, from the game's folder
---@field roots string[]? where in its folder the game can be
---@field all string? the package that has the others in it, for who does not have those by themselves
---@field list string the file with what to take
---@field folder string where that is kept, next to the saved scores
---@field module string makes the theme

---@type DesktopGame[]
local games = {
    {
        title = "World of Warcraft",
        drop = "World of Warcraft",
        products = { "wowf", "wow_classic_era", "wow_anniversary", "wow_classic", "wow_classic_titan", "wow" },
        clients = {
            _forever_ = "wowf",
            _classic_era_ = "wow_classic_era",
            _anniversary_ = "wow_anniversary",
            _classic_ = "wow_classic",
            _classic_titan_ = "wow_classic_titan",
            _retail_ = "wow",
        },
        names = {
            wowf = "Forever",
            wow_classic_era = "Classic Era",
            wow_anniversary = "TBC",
            wow_classic = "Mists",
            wow_classic_titan = "Titan",
            wow = "Retail",
        },
        list = "files.txt",
        folder = "art",
        module = "src.art",
    },
    {
        title = "Diablo II: Resurrected",
        drop = "Diablo II Resurrected",
        products = { "osi", "" },
        list = "diablo2.txt",
        folder = "diablo2",
        module = "src.diablo",
    },
    {
        title = "Warcraft III",
        drop = "Warcraft III",
        products = { "w3" },
        list = "warcraft3.txt",
        folder = "warcraft3",
        module = "src.warcraft3",
    },
    {
        title = "Age of Empires II: DE",
        drop = "AoE2DE",
        program = "AoE2DE_s.exe",
        manifest = "../../appmanifest_813780.acf",
        list = "aoe2.txt",
        folder = "aoe2",
        module = "src.aoe2",
    },
    {
        title = "Duke Nukem 3D",
        drop = "Duke Nukem 3D",
        program = "duke3d.grp",
        manifest = "../../appmanifest_225140.acf",
        -- Steam's has it in a folder, others do not.
        roots = { "gameroot/", "" },
        list = "duke3d.txt",
        folder = "duke3d",
        module = "src.duke",
    },
    {
        title = "Red Alert 2: Yuri's Revenge",
        drop = "Command & Conquer Red Alert II",
        program = "gamemd.exe",
        manifest = "../../appmanifest_2229850.acf",
        list = "ra2.txt",
        folder = "ra2",
        module = "src.yuri",
    },
    {
        title = "Tiberian Sun",
        drop = "Command & Conquer Tiberian Sun",
        program = "TIBSUN.MIX",
        manifest = "../../appmanifest_2229880.acf",
        -- CnCNet's has its packages in a folder; in the others most are in one large package.
        roots = { "MIX/", "" },
        all = "TIBSUN.MIX",
        list = "tibsun.txt",
        folder = "tibsun",
        module = "src.tibsun",
    },
    {
        title = "Generals: Zero Hour",
        drop = "Command & Conquer Generals - Zero Hour",
        program = "AudioEnglish.big",
        manifest = "../../appmanifest_2732960.acf",
        -- Next to Zero Hour is the first game, of which all of this is.
        roots = { "ZH_Generals/", "" },
        list = "generals.txt",
        folder = "generals",
        module = "src.generals",
    },
    {
        title = "Dungeon Keeper 2",
        drop = "Dungeon Keeper 2",
        program = "DKII.EXE",
        manifest = "../../appmanifest_2616460.acf",
        list = "dk2.txt",
        folder = "dk2",
        module = "src.keeper",
    },
}

---The lines of such a list: what kind of thing, its name, and its files. What comes after a # is for people.
---@param list string
---@return fun(): string?, string, string[]
local function Lines(list)
    local next = list:gmatch("[^\r\n]+")
    return function()
        local line = next()
        while line and line:sub(1, 1) == "#" do
            line = next()
        end
        if not line then return end
        local kind, name, rest = line:gsub("%s+#.*", ""):match("^(%S+) (%S+) (.+)$")
        local files = {}
        for file in rest:gmatch("%S+") do
            files[#files + 1] = file
        end
        return kind, name, files
    end
end

---Every file of such a list, also one that is in it twice.
---@param list string
---@return fun(): string?, string, string kind, name, file
local function Files(list)
    return coroutine.wrap(function()
        for kind, name, files in Lines(list) do
            for _, file in ipairs(files) do
                coroutine.yield(kind, name, file)
                -- What follows an icon's file is which part of it.
                if kind == "icon" then break end
            end
        end
    end)
end

---What a file is kept as: a name in a game can have folders in it.
---@param file string
---@return string
local function Kept(file)
    return (file:gsub("/", "-"))
end

---What is made of a file of the game: it can be cut short, or be of another kind after an update.
---@param make function
---@param data any
---@return any made nil when nothing can be made of it, or there is no file
local function Try(make, data)
    if not data then return end
    local fine, made = pcall(make, data)
    return fine and made or nil
end

return { list = games, Lines = Lines, Files = Files, Kept = Kept, Try = Try, VERSIONS = "versions" }
