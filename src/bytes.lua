-- Numbers in the files of games, the lowest byte first; and the .wav that LÖVE plays.

local floor = math.floor
local bytes = {}

---@param data string
---@param at number
---@param size number of bytes
---@return number
function bytes.Read(data, at, size)
    local n = 0
    for i = size - 1, 0, -1 do
        n = n * 256 + data:byte(at + i)
    end
    return n
end

---@param n number
---@param size number of bytes
---@return string
function bytes.Write(n, size)
    local all = {}
    for i = 1, size do
        all[i], n = string.char(n % 256), floor(n / 256)
    end
    return table.concat(all)
end

---@param form { kind: number?, channels: number, rate: number, align: number, bits: number, pace: number? } its kind is 1 when it is
---not squeezed, and pace is the bytes per second when that is not each sample
---@param data string
---@return string wav
function bytes.Wav(form, data)
    local Write = bytes.Write
    local pace = form.pace or form.rate * form.align
    return table.concat({
        "RIFF",
        Write(36 + #data, 4),
        "WAVEfmt ",
        Write(16, 4),
        Write(form.kind or 1, 2),
        Write(form.channels, 2),
        Write(form.rate, 4),
        Write(pace, 4),
        Write(form.align, 2),
        Write(form.bits, 2),
        "data",
        Write(#data, 4),
        data,
    })
end

return bytes
