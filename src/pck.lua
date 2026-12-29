-- Reads files out of an installed game of which most lie in folders as they are, and the sounds in packages of Wwise
-- (.pck): a list of what is in it, and then banks with short sounds, and long ones by themselves. Steam's games.
-- What is wanted has the path of its file, or of the package with a number behind it.

local Try = require("src.games").Try

---@param data string
---@param at number
---@return number
local function Number(data, at)
    local a, b, c, d = data:byte(at, at + 3)
    return a + b * 256 + c * 65536 + d * 16777216
end

local HEADER, ENTRY, SOUND = 28, 20, 12
local RUNNING = 64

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

---@param program string a file that only this game has
---@param manifest string what Steam keeps of it, from the game's folder
---@param Read fun(path: string, offset: number?, size: number?): string? a file in the game's folder, or a part of it
---@param List fun(path: string): string[] the names in one of its folders
---@return function? extract nil when this is not that game
---@return string? problem "busy" when Steam is still at work on it
return function(program, manifest, Read, List)
    if not Read(program, 0, 1) then return nil, "there is no " .. program end
    -- 4 is all of it, 2 that there is something newer, 64 that it is being played; the rest is Steam at work.
    local state = tonumber((Read(manifest) or ""):match('"StateFlags"%s+"(%d+)"')) or 0
    if state % 128 >= RUNNING then state = state - RUNNING end
    if state >= 8 then return nil, "busy" end
    local voice

    ---@param path string of which the folder "voice" is that of a language
    local function Real(path)
        if not path:find("/voice/", 1, true) then return path end
        if not voice then
            for _, name in ipairs(List(path:match("^(.-)/voice/"))) do
                if not name:find(".", 1, true) then voice = name end
            end
        end
        return (path:gsub("/voice/", "/" .. (voice or "en") .. "/"))
    end

    ---@param files table<string, boolean>
    ---@param Do fun(name: string, data: string)
    return function(files, Do)
        local packages = {}
        for name in pairs(files) do
            local package, id = name:match("^(.+%.pck)/(%d+)$")
            if package then
                packages[package] = packages[package] or {}
                packages[package][tonumber(id)] = name
            else
                local data = Read(Real(name))
                if data then Do(name, data) end
            end
        end
        for package, wanted in pairs(packages) do
            local path = Real(package)
            -- One that is cut short, or of another kind after an update, has nothing.
            local places = Try(function()
                return Find(Read, path, wanted)
            end, true)
            for id, place in pairs(places or {}) do
                local data = Read(path, place.at, place.size)
                if data and #data == place.size then Do(wanted[id], data) end
            end
        end
    end
end
