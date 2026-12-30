-- What Windows knows, through LuaJIT; elsewhere there is nothing to know.

local windows = {}
local isThere, ffi = pcall(require, "ffi")
isThere = isThere and ffi.os == "Windows"
if isThere then
    ffi.cdef([[
        unsigned short GetUserDefaultUILanguage(void);
        int MultiByteToWideChar(unsigned int, unsigned long, const char *, int, wchar_t *, int);
        unsigned long GetFileAttributesW(const wchar_t *);
        void *ShellExecuteW(void *, const wchar_t *, const wchar_t *, const wchar_t *, const wchar_t *, int);
    ]])
end
-- CP_UTF8, INVALID_FILE_ATTRIBUTES and SW_SHOWNORMAL; ShellExecute gives more than this when it went well.
local UTF8, NOT_THERE, SHOWN, REFUSED = 65001, 0xFFFFFFFF, 1, 32

---A text as Windows has them, so that a name with any letter in it will do.
---@param text string in UTF-8
local function Wide(text)
    local room = #text + 1
    local out = ffi.new("wchar_t[?]", room)
    ffi.load("kernel32").MultiByteToWideChar(UTF8, 0, text, -1, out, room)
    return out
end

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

---@param path string
---@return boolean
function windows.IsFile(path)
    return isThere and ffi.load("kernel32").GetFileAttributesW(Wide(path)) ~= NOT_THERE
end

---Starts a program, which goes on when this one stops.
---@param path string
---@param words string its command line
---@return boolean started
function windows.Run(path, words)
    if not isThere then return false end
    local shell = ffi.load("shell32")
    local answer = shell.ShellExecuteW(nil, Wide("open"), Wide((path:gsub("/", "\\"))), Wide(words), nil, SHOWN)
    return tonumber(ffi.cast("intptr_t", answer)) > REFUSED
end

return windows
