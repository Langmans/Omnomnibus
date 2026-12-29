-- Reads a table out of the files of World of Warcraft (.db2): only its numbers, of the kinds that are written in
-- the row itself. The format: https://wowdev.wiki/DB2#WDC5

local Read = require("src.bytes").Read

local MAGIC, HEADER = "WDC5", 137 -- where the header goes on after the name of the build
local SECTION, FIELD, STORED = 40, 4, 24 -- the size of what is told of a section, and of a column in two places
-- How a column can be written: as it is, or in as few bits as fit, without and with a sign.
local PLAIN, BITS, SIGNED = 0, 1, 5

---@param data string
---@param first number the bit where it begins
---@param size number of bits
---@return number
local function Bits(data, first, size)
    local value = 0
    for i = 0, size - 1 do
        local bit = first + i
        value = value + math.floor(data:byte(math.floor(bit / 8) + 1) / 2 ^ (bit % 8)) % 2 * 2 ^ i
    end
    return value
end

---@param data string
---@return number[][] rows without their number, which is not in the row
return function(data)
    assert(data:sub(1, #MAGIC) == MAGIC, "another kind of table")
    local function Header(i)
        return Read(data, HEADER + i, 4)
    end
    local columns, rowSize, sections = Header(4), Header(8), Header(64)
    local fields = HEADER + 68 + sections * SECTION + columns * FIELD
    local rows = {}
    for section = 0, sections - 1 do
        local at = HEADER + 68 + section * SECTION
        -- A locked part begins with which key it takes.
        local isLocked = data:sub(at, at + 7) ~= ("\0"):rep(8)
        local from, count = Read(data, at + 8, 4), isLocked and 0 or Read(data, at + 12, 4)
        for i = 0, count - 1 do
            local row = {}
            for column = 1, columns do
                local field = fields + (column - 1) * STORED
                local kind = Read(data, field + 8, 4)
                assert(kind == PLAIN or kind == BITS or kind == SIGNED, "a column of another kind")
                row[column] = Bits(data, (from + i * rowSize) * 8 + Read(data, field, 2), Read(data, field + 2, 2))
            end
            rows[#rows + 1] = row
        end
    end
    return rows
end
