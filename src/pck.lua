-- Reads sounds out of a package of Wwise (.pck): a list of what is in it, and then banks with short sounds, and long
-- ones by themselves. What is wanted is their number.

---@param data string
---@param at number
---@return number
local function Number(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

local HEADER, ENTRY, SOUND = 28, 20, 12

---Where each wanted sound of a package is. A bank can have only the start of a sound that is there in full as well,
---so the longest is the one.
---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<number, string>
---@return table<number, table> places
local function Find(Read, path, wanted)
    local places = {}
    local function Add(id, at, size)
        if wanted[id] and (not places[id] or places[id].size < size) then places[id] = { at = at, size = size } end
    end
    local head = Read(path, 0, HEADER)
    if not head or head:sub(1, 4) ~= "AKPK" then return places end
    local languages, banks, sounds = Number(head, 13), Number(head, 17), Number(head, 21)
    local lists = Read(path, HEADER, languages + banks + sounds)
    ---@param from number where the list begins
    ---@param Do fun(id: number, at: number, size: number)
    local function Each(from, Do)
        for i = 0, Number(lists, from + 1) - 1 do
            local entry = from + 5 + i * ENTRY
            Do(Number(lists, entry), Number(lists, entry + 12) * Number(lists, entry + 4), Number(lists, entry + 8))
        end
    end
    Each(languages + banks, Add)
    Each(languages, function(_, at, size)
        -- A bank is parts, each with its name and size: DIDX says what is in DATA.
        local last, index = at + size, nil
        while at + 8 <= last do
            local part = Read(path, at, 8)
            local length = Number(part, 5)
            if part:sub(1, 4) == "DIDX" then index = Read(path, at + 8, length) end
            if part:sub(1, 4) == "DATA" and index then
                for i = 1, #index, SOUND do
                    Add(Number(index, i), at + 8 + Number(index, i + 4), Number(index, i + 8))
                end
            end
            at = at + 8 + length
        end
    end)
    return places
end

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per number what to call it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local numbers = {}
    for id, name in pairs(wanted) do
        numbers[tonumber(id)] = name
    end
    for id, place in pairs(Find(Read, path, numbers)) do
        local data = Read(path, place.at, place.size)
        if data and #data == place.size then Do(numbers[id], data) end
    end
end
