-- Fetches something from the internet, in a thread of its own so that the game goes on. LÖVE itself does no https; the
-- Windows it runs on does: https://learn.microsoft.com/en-us/windows/win32/winhttp/about-winhttp
-- It sends the question and the name Omnomnibus, and nothing of the computer or the player. It keeps no cookies.

require("love.data")
require("love.filesystem")

---@type string, string|false, string|false, table, table
local url, file, hash, answers, stop = ...
local AGENT = "Omnomnibus"
-- WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, INTERNET_DEFAULT_HTTPS_PORT and WINHTTP_FLAG_SECURE.
local AUTOMATIC, HTTPS, SECURE = 4, 443, 0x00800000
-- WINHTTP_QUERY_STATUS_CODE and WINHTTP_QUERY_CONTENT_LENGTH, each as a number.
local STATUS, LENGTH = 0x20000013, 0x20000005
-- In thousandths of a second: finding the address, the connection, sending and each part that comes in.
local PATIENCE = { 5000, 5000, 5000, 10000 }
local PIECE, MOST = 65536, 300 * 1024 * 1024

-- There on Windows only.
local ffi, http
local FUNCTIONS = [[
    void *WinHttpOpen(const uint16_t *, uint32_t, const uint16_t *, const uint16_t *, uint32_t);
    int WinHttpSetTimeouts(void *, int, int, int, int);
    void *WinHttpConnect(void *, const uint16_t *, uint16_t, uint32_t);
    void *WinHttpOpenRequest(void *, const uint16_t *, const uint16_t *, const uint16_t *, const uint16_t *, const uint16_t **, uint32_t);
    int WinHttpSendRequest(void *, const uint16_t *, uint32_t, void *, uint32_t, uint32_t, uintptr_t);
    int WinHttpReceiveResponse(void *, void *);
    int WinHttpQueryHeaders(void *, uint32_t, const uint16_t *, void *, uint32_t *, uint32_t *);
    int WinHttpReadData(void *, void *, uint32_t, uint32_t *);
    int WinHttpCloseHandle(void *);
]]

---Plain letters, as Windows wants them; an address has no others.
---@param text string
local function Wide(text)
    local out = ffi.new("uint16_t[?]", #text + 1)
    for i = 1, #text do
        out[i - 1] = text:byte(i)
    end
    return out
end

-- What was opened, to close it in the other order.
local handles = {}

local function Open(handle)
    if handle == nil then error("not opened") end
    handles[#handles + 1] = handle
    return handle
end

local function Fine(done)
    if done == 0 then error("refused") end
end

---@param request any
---@param which number
---@return number? value
local function Header(request, which)
    local value, size = ffi.new("uint32_t[1]"), ffi.new("uint32_t[1]", 4)
    if http.WinHttpQueryHeaders(request, which, nil, value, size, nil) ~= 0 then return tonumber(value[0]) end
end

---@return string? data nil when the game stops
local function Get()
    ffi = require("ffi")
    ffi.cdef(FUNCTIONS)
    http = ffi.load("winhttp")
    local host, path = url:match("^https://([^/]+)(/.*)$")
    local session = Open(http.WinHttpOpen(Wide(AGENT), AUTOMATIC, nil, nil, 0))
    Fine(http.WinHttpSetTimeouts(session, unpack(PATIENCE)))
    local server = Open(http.WinHttpConnect(session, Wide(host), HTTPS, 0))
    local request = Open(http.WinHttpOpenRequest(server, Wide("GET"), Wide(path), nil, nil, nil, SECURE))
    Fine(http.WinHttpSendRequest(request, nil, 0, nil, 0, 0, 0))
    Fine(http.WinHttpReceiveResponse(request, nil))
    if Header(request, STATUS) ~= 200 then error("no such thing") end
    local length = Header(request, LENGTH)
    local parts, size, told = {}, 0, 0
    local piece, count = ffi.new("uint8_t[?]", PIECE), ffi.new("uint32_t[1]")
    repeat
        if stop:peek() then return end
        Fine(http.WinHttpReadData(request, piece, PIECE, count))
        parts[#parts + 1] = ffi.string(piece, count[0])
        size = size + count[0]
        if size > MOST then error("too much") end
        local part = length and math.floor(size / length * 100) / 100 or 0
        if part > told then
            told = part
            answers:push({ part = part })
        end
    until count[0] == 0
    if length and size ~= length then error("cut off") end
    return table.concat(parts)
end

local fine, data = pcall(Get)
for i = #handles, 1, -1 do
    http.WinHttpCloseHandle(handles[i])
end
if not fine then
    answers:push({ problem = true })
elseif data and not file then
    answers:push({ text = data })
elseif data then
    -- Only what is as GitHub says it is comes on the disk.
    local isRight = love.data.encode("string", "hex", love.data.hash("sha256", data)) == hash
    love.filesystem.createDirectory(file:match("^(.+)/"))
    local isSaved = isRight and love.filesystem.write(file, data)
    answers:push(isSaved and { saved = true } or { problem = true })
end
