-- Unpacks a sound of Westwood's (.aud), squeezed to 4 bits per sample, in blocks that go on where the last one ended.
-- https://moddingwiki.shikadi.net/wiki/AUD_Format_(Westwood)

local bytes = require("src.bytes")
local Next = require("src.nibble")
local Number = bytes.Read
local floor, char, byte = math.floor, string.char, string.byte

local aud = {}

local HEAD, BLOCK_HEAD, MARK = 12, 8, "\175\222\0\0"
-- One side of 16 bits, and that way to squeeze.
local FLAGS, KIND = 2, 99
-- So many samples at once become text.
local MANY = 1000

---Whether this is one.
---@param data string
---@return boolean
function aud.Is(data)
    return data:sub(HEAD + 5, HEAD + BLOCK_HEAD) == MARK
end

---@param data string
---@return string wav of 16 bits
function aud.Convert(data)
    assert(byte(data, 11) == FLAGS and byte(data, 12) == KIND, "squeezed in another way")
    local made, out, count = {}, {}, 0
    local value, index = 0, 0
    local at = HEAD + 1
    while data:sub(at + 4, at + BLOCK_HEAD - 1) == MARK do
        local size = Number(data, at, 2)
        at = at + BLOCK_HEAD
        for i = at, math.min(at + size - 1, #data) do
            local two = byte(data, i)
            for half = 1, 2 do
                value, index = Next(value, index, half == 1 and two % 16 or floor(two / 16))
                local whole = value % 65536
                out[count + 1], out[count + 2] = whole % 256, floor(whole / 256)
                count = count + 2
            end
            if count >= 2 * MANY then
                made[#made + 1], count = char(unpack(out, 1, count)), 0
            end
        end
        at = at + size
    end
    if count > 0 then made[#made + 1] = char(unpack(out, 1, count)) end
    return bytes.Wav({ channels = 1, rate = Number(data, 1, 2), align = 2, bits = 16 }, table.concat(made))
end

return aud
