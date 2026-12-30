-- Which bits only one of two numbers of 32 bits has. LÖVE has a quick way to do this, plain Lua has none.

local FULL = 2 ^ 32
local hasBit, bit = pcall(require, "bit")

---@param a number
---@param b number
---@return number
return hasBit and function(a, b)
    return bit.bxor(a, b) % FULL
end or function(a, b)
    local both, place = 0, 1
    while a > 0 or b > 0 do
        if a % 2 ~= b % 2 then both = both + place end
        a, b, place = math.floor(a / 2), math.floor(b / 2), place * 2
    end
    return both
end
