-- What Windows knows, through LuaJIT; elsewhere there is nothing to know.

local windows = {}
local isThere, ffi = pcall(require, "ffi")
isThere = isThere and ffi.os == "Windows"
if isThere then ffi.cdef("unsigned short GetUserDefaultUILanguage(void);") end

---The language Windows itself is in, by its number without the country.
---https://learn.microsoft.com/en-us/windows/win32/intl/language-identifiers
---@return number
function windows.Language()
    return isThere and ffi.load("kernel32").GetUserDefaultUILanguage() % 1024 or 0
end

---@param file string
---@return string?
function windows.Font(file)
    local font = io.open((os.getenv("WINDIR") or "") .. "/Fonts/" .. file, "rb")
    if not font then return end
    local data = font:read("*a")
    font:close()
    return data
end

return windows
