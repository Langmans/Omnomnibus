-- Reads files out of a package of Generals (.big): a list of places, sizes and names, all numbers with the highest byte
-- first, and then the files. https://moddingwiki.shikadi.net/wiki/BIG_Format

local Number = require("src.bytes").Read

local MARK, HEAD, ENTRY = "BIG", 16, 8

---@param data string
---@param at number
---@return number
local function High(data, at)
    return Number(data:sub(at, at + 3):reverse(), 1, 4)
end

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per name, without its folders and in small letters, what to call it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local head = Read(path, 0, HEAD)
    if not head or #head < HEAD or head:sub(1, #MARK) ~= MARK then return end
    local list, at = Read(path, HEAD, High(head, 13) - HEAD), 1
    for _ = 1, High(head, 9) do
        local place, size = High(list, at), High(list, at + 4)
        local name = list:match("^%Z*", at + ENTRY)
        at = at + ENTRY + #name + 1
        local called = wanted[name:match("[^\\/]*$"):lower()]
        local data = called and Read(path, place, size)
        if data and #data == size then Do(called, data) end
    end
end
