-- Reads JSON (https://www.json.org), as GitHub answers in it.

local ESCAPES = { b = "\b", f = "\f", n = "\n", r = "\r", t = "\t" }
local WORDS = { { "true", true }, { "false", false }, { "null", nil } }

---A character by its number, in UTF-8. Those past 65535 come in two halves, which no text here is about.
---@param hex string
---@return string
local function Character(hex)
    local code = tonumber(hex, 16)
    if code < 0x80 then return string.char(code) end
    if code < 0x800 then return string.char(0xC0 + math.floor(code / 64), 0x80 + code % 64) end
    return string.char(0xE0 + math.floor(code / 4096), 0x80 + math.floor(code / 64) % 64, 0x80 + code % 64)
end

local Value

---What is between two brackets, with commas in between.
---@param text string
---@param at number after the first bracket
---@param last string the other bracket
---@param One fun(at: number): number reads one, and says where it ends
---@return number at
local function List(text, at, last, One)
    at = text:match("^%s*()", at)
    if text:sub(at, at) == last then return at + 1 end
    while true do
        at = text:match("^%s*()", One(at))
        local mark = text:sub(at, at)
        at = at + 1
        if mark == last then return at end
        if mark ~= "," then error("a comma was expected") end
    end
end

---@param text string
---@param at number
---@return string value
---@return number at after it
local function String(text, at)
    local first, stop = at + 1, at + 1
    while true do
        stop = assert(text:find('["\\]', stop))
        if text:sub(stop, stop) == '"' then break end
        stop = stop + 2
    end
    local value = text:sub(first, stop - 1):gsub("\\(.)(%x?%x?%x?%x?)", function(kind, hex)
        if kind == "u" then return Character(hex) end
        return (ESCAPES[kind] or kind) .. hex
    end)
    return value, stop + 1
end

---@param text string
---@param at number
---@return any value
---@return number at after it
function Value(text, at)
    at = text:match("^%s*()", at)
    local kind = text:sub(at, at)
    if kind == '"' then return String(text, at) end
    local value = {}
    if kind == "[" then
        return value,
            List(text, at + 1, "]", function(from)
                value[#value + 1], from = Value(text, from)
                return from
            end)
    elseif kind == "{" then
        return value,
            List(text, at + 1, "}", function(from)
                local key
                key, from = String(text, assert(text:match('^%s*()"', from)))
                value[key], from = Value(text, assert(text:match("^%s*:()", from)))
                return from
            end)
    end
    for _, word in ipairs(WORDS) do
        if text:sub(at, at + #word[1] - 1) == word[1] then return word[2], at + #word[1] end
    end
    local number, after = text:match("^(-?%d[%d.eE+-]*)()", at)
    return assert(tonumber(number)), after
end

---@param text string
---@return any value nil when it is no JSON
return function(text)
    local fine, value, at = pcall(Value, text, 1)
    if fine and not text:find("%S", at) then return value end
end
