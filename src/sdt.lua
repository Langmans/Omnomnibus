-- Reads sounds out of a package of Dungeon Keeper 2 (.sdt): how many there are, where each begins, and then per sound a
-- head with its size and its name, and the sound itself as MPEG audio, which LÖVE plays. Names are cut at 15 letters.

local Number = require("src.bytes").Read

-- Of a head: how long it says it is itself, the size of the sound, and the name.
local NAMED, NAME_AT = 24, 9
-- More sounds than any package has: then it is something else.
local MOST = 65536

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per name what to call it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local head = Read(path, 0, 4)
    if not head or #head < 4 then return end
    local count = Number(head, 1, 4)
    if count > MOST then return end
    local places = Read(path, 4, count * 4)
    if not places or #places < count * 4 then return end
    local had = {}
    for i = 1, count do
        local at = Number(places, i * 4 - 3, 4)
        local about = Read(path, at, NAMED)
        if about and #about == NAMED then
            local own, size = Number(about, 1, 4), Number(about, 5, 4)
            local name = about:sub(NAME_AT):match("^%Z*")
            if wanted[name] and size > 0 and not had[name] then
                local data = Read(path, at + own, size)
                if data and #data == size then
                    had[name] = true
                    Do(wanted[name], data)
                end
            end
        end
    end
end
