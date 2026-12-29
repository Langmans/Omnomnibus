-- Makes a sound of Wwise's playable, next to the game: a track takes half a second. Started as a thread of LÖVE.

local data, channel = ...
channel:push(require("src.playable")(data))
