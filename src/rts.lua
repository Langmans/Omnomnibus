-- Reads the taunts of Duke Nukem 3D (.rts), which players sent each other: a package as Doom has them, with a list at its end
-- of where each file is, how long, and its name of eight letters. https://moddingwiki.shikadi.net/wiki/WAD_Format

local Number = require("src.bytes").Read

local MARK, HEADER, ENTRY = "IWAD", 12, 16

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per name what to call it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local head = Read(path, 0, HEADER)
    if not head or #head < HEADER or head:sub(1, #MARK) ~= MARK then return end
    local count = Number(head, 5, 4)
    local list = Read(path, Number(head, 9, 4), count * ENTRY)
    if not list or #list < count * ENTRY then return end
    for i = 1, #list, ENTRY do
        local name = wanted[list:sub(i + 8, i + 15):match("^%Z*")]
        local size = Number(list, i + 4, 4)
        local data = name and Read(path, Number(list, i, 4), size)
        if data and #data == size then Do(name, data) end
    end
end
