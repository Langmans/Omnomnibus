-- Unpacks a sound of an old game, next to the game: a track takes a second. Started as a thread of LÖVE.

local data, channel = ...
channel:push((require("src.oldsound")(data)))
