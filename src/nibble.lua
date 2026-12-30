-- One sample of a sound that was squeezed to 4 bits each (IMA ADPCM): those say how far it is from the last one, in steps
-- that grow and shrink. https://wiki.multimedia.cx/index.php/IMA_ADPCM

local floor = math.floor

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

---@param value number the last sample
---@param index number of its step, from 0
---@param code number the 4 bits
---@return number value
---@return number index
return function(value, index, code)
    local step, far = STEPS[index + 1], code % 8
    local away = floor(step / 8)
    if far >= 4 then away = away + step end
    if far % 4 >= 2 then away = away + floor(step / 2) end
    if far % 2 == 1 then away = away + floor(step / 4) end
    value = code >= 8 and value - away or value + away
    index = index + LARGER[far]
    return value > 32767 and 32767 or value < -32768 and -32768 or value, index < 0 and 0 or index > 88 and 88 or index
end
