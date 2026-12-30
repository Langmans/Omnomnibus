-- Reads files out of an installed game of Steam's: those that lie in its folders as they are, and those in a package,
-- which have the path of the package with their name in it behind that.

local Try = require("src.games").Try

local RUNNING = 64
-- What reads each kind of package.
local PACKAGES =
    { pck = "src.pck", grp = "src.grp", rts = "src.rts", mix = "src.mix", big = "src.big", sdt = "src.sdt" }

---@param name string
---@return string? package
---@return string? id what it is called in there
local function Split(name)
    local package, kind, id = name:match("^(.-%.(%a%a%a))/(.+)$")
    if package and PACKAGES[kind:lower()] then return package, id end
end

---@param program string a file that only this game has
---@param manifest string what Steam keeps of it, from the game's folder
---@param Read fun(path: string, offset: number?, size: number?): string? a file in the game's folder, or a part of it
---@param List fun(path: string): string[] the names in one of its folders
---@param roots string[]? where in the folder the game itself can be, each with a / behind it; else it is that folder
---@param all string? the package that has the others in it, when they are not there by themselves
---@return function? extract nil when this is not that game
---@return string? problem "busy" when Steam is still at work on it
return function(program, manifest, Read, List, roots, all)
    local root
    for _, one in ipairs(roots or { "" }) do
        if not root and Read(one .. program, 0, 1) then root = one end
    end
    if not root then return nil, "there is no " .. program end
    -- 4 is all of it, 2 that there is something newer, 64 that it is being played; the rest is Steam at work.
    local state = tonumber((Read(manifest) or ""):match('"StateFlags"%s+"(%d+)"')) or 0
    if state % 128 >= RUNNING then state = state - RUNNING end
    if state >= 8 then return nil, "busy" end
    local voice

    ---@param path string of which the folder "voice" is that of a language
    local function Real(path)
        path = root .. path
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
            local package, id = Split(name)
            if package then
                packages[package] = packages[package] or {}
                packages[package][id] = name
            else
                local data = Read(Real(name))
                if data then Do(name, data) end
            end
        end
        for package, wanted in pairs(packages) do
            if all and not Read(Real(package), 0, 1) then
                local inside = {}
                for id, name in pairs(wanted) do
                    inside[package .. "/" .. id] = name
                end
                package, wanted = all, inside
            end
            -- One that is cut short, or of another kind after an update, has nothing.
            Try(function()
                require(PACKAGES[package:match("%a+$"):lower()])(Read, Real(package), wanted, Do)
            end, true)
        end
    end
end
