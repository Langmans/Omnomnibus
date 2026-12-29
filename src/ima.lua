-- Unpacks a .wav that was squeezed to 4 bits per sample (IMA ADPCM), as LÖVE does not play those: each says how far
-- the next sample is from the last one, in steps that grow and shrink.
-- https://wiki.multimedia.cx/index.php/IMA_ADPCM and, for how a .wav has them,
-- https://wiki.multimedia.cx/index.php/Microsoft_IMA_ADPCM

local bytes = require("src.bytes")
local Number = bytes.Read
local floor, char, byte = math.floor, string.char, string.byte

local SQUEEZED = 0x11
local LARGER = { [0] = -1, -1, -1, -1, 2, 4, 6, 8 }
-- As the format has them: each about a tenth more than the one before.
local STEPS = {}
for step in
    ([[7 8 9 10 11 12 13 14 16 17 19 21 23 25 28 31 34 37 41 45 50 55 60 66 73 80 88 97 107 118 130 143 157 173 190 209
    230 253 279 307 337 371 408 449 494 544 598 658 724 796 876 963 1060 1166 1282 1411 1552 1707 1878 2066 2272 2499
    2749 3024 3327 3660 4026 4428 4871 5358 5894 6484 7132 7845 8630 9493 10442 11487 12635 13899 15289 16818 18500
    20350 22385 24623 27086 29794 32767]]):gmatch("%d+")
do
    STEPS[#STEPS + 1] = tonumber(step)
end
-- So many bytes at once become text.
local MANY = 2000

---What is in the parts of a .wav.
---@param data string
---@return table<string, string>
local function Parts(data)
    assert(data:sub(1, 4) == "RIFF" and data:sub(9, 12) == "WAVE", "not a .wav")
    local parts, at = {}, 13
    while at + 7 <= #data do
        local size = Number(data, at + 4, 4)
        parts[data:sub(at, at + 3)] = data:sub(at + 8, at + 7 + size)
        at = at + 8 + size + size % 2
    end
    return parts
end

---@param data string
---@return string wav of 16 bits
return function(data)
    local parts = Parts(data)
    local form, sound = parts["fmt "], parts.data
    if Number(form, 1, 2) ~= SQUEEZED then return data end
    local channels, rate, align = Number(form, 3, 2), Number(form, 5, 4), Number(form, 13, 2)
    local made, out = {}, {}

    for block = 1, #sound - 4 * channels, align do
        local size = math.min(align, #sound - block + 1)
        -- Each side begins with a sample as it is; then come eight of one side, and eight of the other.
        local groups = floor((size / channels - 4) / 4)
        local count = (1 + 8 * groups) * channels * 2
        for channel = 0, channels - 1 do
            local start = block + 4 * channel
            local low, high, index = byte(sound, start, start + 2)
            local value = low + high * 256
            out[channel * 2 + 1], out[channel * 2 + 2] = low, high
            if value >= 32768 then value = value - 65536 end
            local to = (channels + channel) * 2 + 1
            for group = 0, groups - 1 do
                local from = block + 4 * channels + (group * channels + channel) * 4
                for i = from, from + 3 do
                    local two = byte(sound, i)
                    for half = 1, 2 do
                        local code = half == 1 and two % 16 or floor(two / 16)
                        local step, far = STEPS[index + 1], code % 8
                        local away = floor(step / 8)
                        if far >= 4 then away = away + step end
                        if far % 4 >= 2 then away = away + floor(step / 2) end
                        if far % 2 == 1 then away = away + floor(step / 4) end
                        value = code >= 8 and value - away or value + away
                        value = value > 32767 and 32767 or value < -32768 and -32768 or value
                        index = index + LARGER[far]
                        index = index < 0 and 0 or index > 88 and 88 or index
                        local whole = value % 65536
                        out[to], out[to + 1] = whole % 256, floor(whole / 256)
                        to = to + channels * 2
                    end
                end
            end
        end
        for from = 1, count, MANY do
            made[#made + 1] = char(unpack(out, from, math.min(count, from + MANY - 1)))
        end
    end
    return bytes.Wav({ channels = channels, rate = rate, align = 2 * channels, bits = 16 }, table.concat(made))
end
