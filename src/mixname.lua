-- What a file is called in a package of Red Alert 2: a number, the CRC-32 of its name in capitals. A name of which
-- the length is no multiple of four is filled up: how much there is of its last part, and then the first of that part.

local Xor = require("src.xor")

---@param name string
---@return number
return function(name)
    name = name:upper()
    local last = #name % 4
    if last > 0 then
        local first = name:sub(#name - last + 1, #name - last + 1)
        name = name .. string.char(last) .. first:rep(3 - last)
    end
    local crc = 0xFFFFFFFF
    for i = 1, #name do
        crc = Xor(crc, name:byte(i))
        for _ = 1, 8 do
            local odd = crc % 2 == 1
            crc = math.floor(crc / 2)
            if odd then crc = Xor(crc, 0xEDB88320) end
        end
    end
    return Xor(crc, 0xFFFFFFFF)
end
