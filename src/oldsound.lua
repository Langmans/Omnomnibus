-- A sound of an old game, as LÖVE plays it.

---@param data string
---@return string data
---@return string name
return function(data)
    local start = data:sub(1, 4)
    if start == "OggS" then return data, "sound.ogg" end
    local aud = require("src.aud")
    if aud.Is(data) then return aud.Convert(data), "sound.wav" end
    return require(start == "Crea" and "src.voc" or "src.ima")(data), "sound.wav"
end
