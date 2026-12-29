-- The installed games of which the player's own copy gives a theme.

---@class DesktopGame
---@field title string
---@field products string[]? of Blizzard's: what .build.info calls it; "" when it leaves that open
---@field program string? of Steam's: a file that only this game has
---@field manifest string? of Steam's: what Steam keeps of it, from the game's folder
---@field roots string[]? where in its folder the game can be
---@field list string the file with what to take
---@field folder string where that is kept, next to the saved scores
---@field module string makes the theme

---@type DesktopGame[]
local games = {
    { title = "WoW: Forever", products = { "wowf" }, list = "files.txt", folder = "art", module = "src.art" },
    {
        title = "Diablo II: Resurrected",
        products = { "osi", "" },
        list = "diablo2.txt",
        folder = "diablo2",
        module = "src.diablo",
    },
    {
        title = "Age of Empires II: DE",
        program = "AoE2DE_s.exe",
        manifest = "../../appmanifest_813780.acf",
        list = "aoe2.txt",
        folder = "aoe2",
        module = "src.aoe2",
    },
    {
        title = "Duke Nukem 3D",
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
        program = "gamemd.exe",
        manifest = "../../appmanifest_2229850.acf",
        list = "ra2.txt",
        folder = "ra2",
        module = "src.yuri",
    },
    {
        title = "Dungeon Keeper 2",
        program = "DKII.EXE",
        manifest = "../../appmanifest_2616460.acf",
        list = "dk2.txt",
        folder = "dk2",
        module = "src.keeper",
    },
}

---The lines of such a list: what kind of thing, its name, and its files.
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
        local kind, name, rest = line:match("^(%S+) (%S+) (.+)$")
        local files = {}
        for file in rest:gmatch("%S+") do
            files[#files + 1] = file
        end
        return kind, name, files
    end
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

return { list = games, Lines = Lines, Kept = Kept, Try = Try }
