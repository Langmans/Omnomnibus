-- Lets LÖVE list a folder that is not its own. By itself it does so only for one that was dragged onto the window, not
-- for one a shortcut leads to; what it is built on, PhysicsFS (https://icculus.org/physfs/docs/html/), does.

local Mount = {}

---@param name string
---@param ... any
---@return boolean
local function Physfs(name, ...)
    local fine, done = pcall(function(...)
        local ffi = require("ffi")
        ffi.cdef("int PHYSFS_mount(const char*, const char*, int); int PHYSFS_unmount(const char*);")
        return ffi.load("love")[name](...)
    end, ...)
    return fine and done ~= 0
end

---@param love table
---@param folder string
---@param at string what it is called in LÖVE
---@return boolean
function Mount.On(love, folder, at)
    return love.filesystem.mount(folder, at) or Physfs("PHYSFS_mount", folder, at, 1)
end

---@param love table
---@param folder string
function Mount.Off(love, folder)
    if not love.filesystem.unmount(folder) then Physfs("PHYSFS_unmount", folder) end
end

return Mount
