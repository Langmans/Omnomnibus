-- The lock on a package of Westwood's (.mix): its list of files is in blocks of eight bytes, locked with Blowfish. The key
-- lies in front of it in two halves, themselves locked with RSA, of which the half that opens them has been public since
-- Electronic Arts gave the code of Red Alert away. https://moddingwiki.shikadi.net/wiki/MIX_Format_(Westwood)

local Xor = require("src.xor")
local bytes = require("src.bytes")
local floor = math.floor
local lock = {}

local FULL = 2 ^ 32
local ROUNDS = 16

---@param key string
---@return fun(left: number, right: number): number, number encrypt
---@return fun(left: number, right: number): number, number decrypt
function lock.Blowfish(key)
    local keys, boxes = {}, { {}, {}, {}, {} }
    local at = 0
    for hex in require("src.pi"):gsub("%s", ""):gmatch("%x%x%x%x%x%x%x%x") do
        at = at + 1
        if at <= ROUNDS + 2 then
            keys[at] = tonumber(hex, 16)
        else
            local from = at - ROUNDS - 3
            boxes[floor(from / 256) + 1][from % 256] = tonumber(hex, 16)
        end
    end
    local function Mix(n)
        local a, b, c, d = floor(n / 16777216), floor(n / 65536) % 256, floor(n / 256) % 256, n % 256
        return (Xor((boxes[1][a] + boxes[2][b]) % FULL, boxes[3][c]) + boxes[4][d]) % FULL
    end
    local function Run(left, right, first, last, step)
        for i = first, last - 2 * step, step do
            left = Xor(left, keys[i])
            right = Xor(right, Mix(left))
            left, right = right, left
        end
        return Xor(right, keys[last]), Xor(left, keys[last - step])
    end
    local function Encrypt(left, right)
        return Run(left, right, 1, ROUNDS + 2, 1)
    end

    for i = 1, ROUNDS + 2 do
        local part = 0
        for j = 0, 3 do
            part = part * 256 + key:byte(((i - 1) * 4 + j) % #key + 1)
        end
        keys[i] = Xor(keys[i], part)
    end
    local left, right = 0, 0
    for i = 1, ROUNDS + 2, 2 do
        left, right = Encrypt(left, right)
        keys[i], keys[i + 1] = left, right
    end
    for _, box in ipairs(boxes) do
        for i = 0, 255, 2 do
            left, right = Encrypt(left, right)
            box[i], box[i + 1] = left, right
        end
    end
    return Encrypt, function(l, r)
        return Run(l, r, ROUNDS + 2, 1, -1)
    end
end

-- Large numbers here are in parts of 16 bits, the lowest first.
local PART, PARTS = 65536, 20
local HALF, KEPT, KEY = 40, 39, 56
-- The public half: the number everything is a remainder of, and how often a number is squared before it is taken once more.
local MODULUS = "51bcda086d39fce4565160d651713fa2e8aa54fa6682b04aabdd0e6af8b0c1e6d1fb4f3daa437f15"
local SQUARES = 16
local modulus = {}
for hex in MODULUS:gmatch("%x%x%x%x") do
    table.insert(modulus, 1, tonumber(hex, 16))
end

---The two together, as a remainder. Both are under the modulus, which leaves the highest bit free.
local function Add(a, b)
    local sum, over = {}, 0
    for i = 1, PARTS do
        local n = a[i] + b[i] + over
        sum[i], over = n % PART, floor(n / PART)
    end
    local less = {}
    over = 0
    for i = 1, PARTS do
        local n = sum[i] - modulus[i] + over
        less[i], over = n % PART, floor(n / PART)
    end
    return over < 0 and sum or less
end

local function Multiply(a, b)
    local result = {}
    for i = 1, PARTS do
        result[i] = 0
    end
    for i = PARTS, 1, -1 do
        local place = PART / 2
        while place >= 1 do
            result = Add(result, result)
            if floor(b[i] / place) % 2 == 1 then result = Add(result, a) end
            place = place / 2
        end
    end
    return result
end

---@param locked string both halves
---@return string key
function lock.Key(locked)
    local key = ""
    for half = 0, 1 do
        local number = {}
        for i = 1, PARTS do
            number[i] = bytes.Read(locked, half * HALF + 2 * i - 1, 2)
        end
        local result = number
        for _ = 1, SQUARES do
            result = Multiply(result, result)
        end
        result = Multiply(result, number)
        local text = ""
        for i = 1, PARTS do
            text = text .. bytes.Write(result[i], 2)
        end
        key = key .. text:sub(1, KEPT)
    end
    return key:sub(1, KEY)
end

return lock
