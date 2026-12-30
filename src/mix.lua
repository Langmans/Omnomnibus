-- Reads files out of a package of Red Alert 2 or Tiberian Sun (.mix): a list of numbers (mixname.lua), each with its place
-- and size, perhaps with a lock on it (lock.lua). A package can be in another. In that with the sounds of Red Alert 2 those
-- are one long file, with a list of names next to it. https://moddingwiki.shikadi.net/wiki/MIX_Format_(Westwood)

local bytes = require("src.bytes")
local Name = require("src.mixname")
local Number = bytes.Read

local ENTRY, LOCKED = 12, 0x20000
-- The start of the list, and of a locked one the key in front of it, and its blocks.
local HEAD, KEY, BLOCK = 6, 80, 8
local LIST, SOUNDS = "audio.idx", "audio.bag"
-- Of the list of sounds: what comes before it, and how long the lines are.
local HEADER, LINE = 12, 36
-- What such a line says of the sound: two sides, and squeezed to 4 bits.
local STEREO, SQUEEZED = 1, 8

---The start of a list with a lock on it.
---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param at number where it begins, behind the key
---@param size number of what is asked
---@param Decrypt fun(left: number, right: number): number, number
---@return string
local function Unlocked(Read, path, at, size, Decrypt)
    local data, blocks = Read(path, at, size), {}
    for i = 1, #data - 7, BLOCK do
        -- Here the highest byte is first.
        local left, right =
            Decrypt(Number(data:sub(i, i + 3):reverse(), 1, 4), Number(data:sub(i + 4, i + 7):reverse(), 1, 4))
        blocks[#blocks + 1] = bytes.Write(left, 4):reverse() .. bytes.Write(right, 4):reverse()
    end
    return table.concat(blocks)
end

---Where each file is.
---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param at number where the package begins
---@return table<number, table> places
local function Places(Read, path, at)
    local places = {}
    local head = Read(path, at, 4)
    if not head or #head < 4 then return places end
    local isLocked = false
    -- The later kind begins with two empty bytes, and what is done to it.
    if Number(head, 1, 2) == 0 then
        isLocked = Number(head, 1, 4) % (2 * LOCKED) >= LOCKED
        at = at + 4
    end
    local list, first
    if isLocked then
        local key = Read(path, at, KEY)
        if not key or #key < KEY then return places end
        local lock = require("src.lock")
        local _, Decrypt = lock.Blowfish(lock.Key(key))
        at = at + KEY
        local start = Unlocked(Read, path, at, BLOCK, Decrypt)
        if start == "" then return places end
        local count = Number(start, 1, 2)
        local size = math.ceil((HEAD + count * ENTRY) / BLOCK) * BLOCK
        list = Unlocked(Read, path, at, size, Decrypt):sub(HEAD + 1, HEAD + count * ENTRY)
        first = at + size
    else
        local count = Number(Read(path, at, 2), 1, 2)
        list, first = Read(path, at + HEAD, count * ENTRY), at + HEAD + count * ENTRY
    end
    for i = 1, #list, ENTRY do
        places[Number(list, i, 4)] = { at = first + Number(list, i + 4, 4), size = Number(list, i + 8, 4) }
    end
    return places
end

---@param Read fun(path: string, offset: number?, size: number?): string?
---@param path string
---@param wanted table<string, string> per name what to call it; what is in a package in there has that before it
---@param Do fun(name: string, data: string)
return function(Read, path, wanted, Do)
    local places = Places(Read, path, 0)

    local function Part(place, size)
        local data = place and Read(path, place.at, size or place.size)
        return data and #data == (size or place.size) and data or nil
    end

    local inside = {}
    for name, called in pairs(wanted) do
        local package, sound = name:match("^(.+)/(.+)$")
        if package then
            inside[package] = inside[package] or {}
            inside[package][sound] = called
        else
            local data = Part(places[Name(name)])
            if data then Do(called, data) end
        end
    end
    for package, sounds in pairs(inside) do
        local outer = places[Name(package)]
        local files = outer and Places(Read, path, outer.at) or {}
        for name, called in pairs(sounds) do
            local data = Part(files[Name(name)])
            if data then Do(called, data) end
        end
        local list, all = Part(files[Name(LIST)]), files[Name(SOUNDS)]
        for i = HEADER + 1, list and all and #list or 0, LINE do
            local called = sounds[list:sub(i, i + 15):match("^%Z+")]
            local place = { at = all.at + Number(list, i + 16, 4), size = Number(list, i + 20, 4) }
            local data = called and Part(place)
            if data then
                local rate, kind = Number(list, i + 24, 4), Number(list, i + 28, 4)
                local channels = kind % (2 * STEREO) >= STEREO and 2 or 1
                local form = { channels = channels, rate = rate, align = 2 * channels, bits = 16 }
                if kind >= SQUEEZED then
                    form.kind, form.align, form.bits = 0x11, Number(list, i + 32, 4), 4
                    form.pace = math.floor(rate * channels / 2)
                end
                Do(called, bytes.Wav(form, data))
            end
        end
    end
end
