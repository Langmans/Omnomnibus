-- The folder of a game, for who drags its shortcut onto the window, or a file out of that folder.

local Number = require("src.bytes").Read
local Try = require("src.games").Try

-- In a shortcut of Windows: its first part, and what the numbers in there say.
-- https://learn.microsoft.com/openspecs/windows_protocols/ms-shllink
local HEADER, HAS_LIST, HAS_PLACE, IS_FOLDER = 76, 1, 2, 16
-- Its texts come after that, in this order: what it is, the path from here, the folder it starts in; and whether each letter
-- is two bytes.
local TEXTS, START, IS_WIDE = { 4, 8, 16 }, 16, 128
-- Where Steam is when its shortcut does not say.
local STEAM = "C:\\Program Files (x86)\\Steam"

---@param path string
---@return string?
local function Parent(path)
    return path:match("^(.+)[/\\][^/\\]+$")
end

---@param flags number
---@param flag number
---@return boolean
local function Has(flags, flag)
    return flags % (2 * flag) >= flag
end

---The folder a program starts in, which Blizzard's shortcuts have in place of where it is.
---@param data string of a .lnk
---@param at number where its texts begin
---@param flags number
---@return string?
local function Start(data, at, flags)
    local wide = Has(flags, IS_WIDE) and 2 or 1
    for _, flag in ipairs(TEXTS) do
        if Has(flags, flag) then
            local size = Number(data, at, 2) * wide
            if flag == START then return (data:sub(at + 2, at + 1 + size):gsub("%z", "")) end
            at = at + 2 + size
        end
    end
end

---@param data string of a .lnk
---@return string?
local function Target(data)
    assert(Number(data, 1, 4) == HEADER)
    local flags, at = Number(data, 21, 4), HEADER + 1
    if Has(flags, HAS_LIST) then at = at + 2 + Number(data, at, 2) end
    if not Has(flags, HAS_PLACE) then return Start(data, at, flags) end
    -- Nothing on this computer has none.
    assert(Number(data, at + 8, 4) % 2 == 1)
    local path = data:match("^%Z+", at + Number(data, at + 16, 4))
    return Has(Number(data, 25, 4), IS_FOLDER) and path or Parent(path)
end

---@param text string of a .url
---@param Read fun(path: string): string?
---@return string? folder
local function OfSteam(text, Read)
    local id = text:match("steam://rungameid/(%d+)")
    if not id then return end
    local steam = text:match("IconFile=([^\r\n]+)[/\\]steam[/\\]games[/\\]") or STEAM
    local libraries = Read(steam .. "/steamapps/libraryfolders.vdf") or ""
    for library in libraries:gmatch('"path"%s+"([^"]+)"') do
        library = library:gsub("\\\\", "\\")
        local manifest = Read(("%s/steamapps/appmanifest_%s.acf"):format(library, id))
        local name = manifest and manifest:match('"installdir"%s+"([^"]+)"')
        if name then return library .. "/steamapps/common/" .. name end
    end
end

---@param name string of the file, with its folder
---@param Content fun(): string? what is in it
---@param Read fun(path: string): string? of another file
---@return string? folder nil when it leads nowhere
return function(name, Content, Read)
    local kind = name:match("%.(%a+)$")
    kind = kind and kind:lower()
    if kind == "lnk" then return Try(Target, Content()) end
    if kind == "url" then return OfSteam(Content() or "", Read) end
    return Parent(name)
end
