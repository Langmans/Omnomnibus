-- A sound as Wwise keeps it, as LÖVE plays it: src/wwise.lua with all it needs.

local Convert

---@param data string
---@return string data
---@return string name
return function(data)
    Convert = Convert
        or require("src.wwise")(
            require("love.filesystem").read("vorbis/codebooks.bin"),
            require("bit").bxor,
            require("src.opus")
        )
    local made = Convert(data)
    return made, made:sub(1, 4) == "OggS" and "sound.ogg" or "sound.wav"
end
