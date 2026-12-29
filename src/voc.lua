-- Makes a .wav of a sound of Creative's (.voc), which games of the nineties have. It is made of blocks, that can each
-- be played at another pace; the .wav has that of the first. https://moddingwiki.shikadi.net/wiki/VOC_Format

local bytes = require("src.bytes")
local Number = bytes.Read

local MARK = "Creative Voice File\26"
local END, SOUND, MORE, SILENCE, WIDE = 0, 1, 2, 3, 9
-- A pace is this over what 256 is more than its number.
local PACE = 1000000

---@param data string
---@return string wav
return function(data)
    assert(data:sub(1, #MARK) == MARK, "not a .voc")
    local at = Number(data, 21, 2) + 1
    local rate, size, now
    local parts = {}

    ---@param sound string at the pace of now
    local function Add(sound)
        if now == rate then
            parts[#parts + 1] = sound
            return
        end
        local all = {}
        local count = math.floor(#sound / size * rate / now + 0.5)
        for i = 0, count - 1 do
            local from = math.floor(i * now / rate) * size
            all[i + 1] = sound:sub(from + 1, from + size)
        end
        parts[#parts + 1] = table.concat(all)
    end

    ---@param pace number
    ---@param bits number
    ---@param kind number how it was squeezed
    local function Begin(pace, bits, kind)
        assert(kind == 0 or kind == 4, "a squeezed .voc")
        now = pace
        rate, size = rate or pace, size or bits / 8
        assert(size == bits / 8, "a .voc of two sizes")
    end

    while at + 3 <= #data and data:byte(at) ~= END do
        local kind, length = data:byte(at), Number(data, at + 1, 3)
        local from, to = at + 4, at + 3 + length
        if kind == SOUND then
            Begin(PACE / (256 - data:byte(from)), 8, data:byte(from + 1))
            Add(data:sub(from + 2, to))
        elseif kind == WIDE then
            assert(data:byte(from + 5) == 1, "a .voc with two sides")
            Begin(Number(data, from, 4), data:byte(from + 4), Number(data, from + 6, 2))
            Add(data:sub(from + 12, to))
        elseif kind == MORE then
            Add(data:sub(from, to))
        elseif kind == SILENCE and size then
            now = PACE / (256 - data:byte(from + 2))
            Add((size == 1 and "\128" or "\0\0"):rep(Number(data, from, 2) + 1))
        end
        at = to + 1
    end
    assert(rate, "an empty .voc")
    return bytes.Wav(
        { channels = 1, rate = math.floor(rate + 0.5), align = size, bits = size * 8 },
        table.concat(parts)
    )
end
