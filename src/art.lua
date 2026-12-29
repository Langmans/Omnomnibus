-- The game's own icons and sounds, when fetch/ has put them in .art. What each is called and
-- which file it is, is in files.txt.

local Read = require("src.blp")
local Try = require("src.games").Try

-- The icons are cut round, without their own border, this many pixels wide.
local SIZE, INSET = 128, 0.08
-- The sound kit of a murloc's wet feet.
local STEPS = 2550

---@param love table
---@param list string of files.txt
---@param open fun(id: string): string? the data of a file
return function(love, list, open)
    local icons, sounds, boards, tracks, font = {}, {}, {}, {}, nil
    for kind, name, rest in list:gmatch("(%l+) (%w+) ([%d ]+)") do
        local numbers = {}
        for number in rest:gmatch("%d+") do
            numbers[#numbers + 1] = number
        end
        if kind == "icon" then icons[name] = numbers end
        if kind == "board" then boards[name] = numbers end
        if kind == "music" then tracks = numbers end
        if kind == "font" then font = numbers[1] end
        if kind == "sound" then sounds[tonumber(name)] = numbers end
    end

    ---@param picture table
    ---@param left number the part of the picture
    ---@param top number
    ---@param size number
    ---@param grey boolean
    local function Round(picture, left, top, size, grey)
        local data = love.image.newImageData(SIZE, SIZE)
        for y = 0, SIZE - 1 do
            for x = 0, SIZE - 1 do
                local across, down = (x + 0.5) / SIZE, (y + 0.5) / SIZE
                local edge = (0.5 - math.sqrt((across - 0.5) ^ 2 + (down - 0.5) ^ 2)) * SIZE
                if edge > 0 then
                    -- Between four pixels, so it does not get blocky.
                    local px = (INSET + across * (1 - 2 * INSET)) * size - 0.5
                    local py = (INSET + down * (1 - 2 * INSET)) * size - 0.5
                    local x0, y0 = math.max(math.floor(px), 0), math.max(math.floor(py), 0)
                    local x1, y1 = math.min(x0 + 1, size - 1), math.min(y0 + 1, size - 1)
                    local fx, fy = px - x0, py - y0
                    local r, g, b = 0, 0, 0
                    local function Add(atX, atY, share)
                        local pr, pg, pb = picture.at(left + atX, top + atY)
                        r, g, b = r + pr * share, g + pg * share, b + pb * share
                    end
                    Add(x0, y0, (1 - fx) * (1 - fy))
                    Add(x1, y0, fx * (1 - fy))
                    Add(x0, y1, (1 - fx) * fy)
                    Add(x1, y1, fx * fy)
                    if grey then
                        r = 0.3 * r + 0.59 * g + 0.11 * b
                        g, b = r, r
                    end
                    data:setPixel(x, y, r, g, b, math.min(edge, 1))
                end
            end
        end
        local image = love.graphics.newImage(data, { mipmaps = true })
        image:setFilter("linear", "linear")
        return image
    end

    local art = {
        name = "wow",
        title = "World of Warcraft",
        -- The yellow of the game's own texts.
        ink = { said = { { 1, 0.9, 0.35 }, { 1, 0.72, 0 } }, score = { { 1, 0.9, 0.35 }, { 1, 0.72, 0 } } },
        credits = {
            {
                what = "Icons, stones, sounds and music",
                by = "Blizzard Entertainment",
                license = "out of your own game",
                link = "https://worldofwarcraft.blizzard.com",
            },
        },
        Letters = require("src.letters")(love, function()
            return font and open(font)
        end),
    }
    local images, sources = {}, {}

    ---Whether the game's files are there.
    ---@return boolean
    function art.Ready()
        return art.Icon("murloc") ~= nil
    end

    art.Taken = art.Ready

    ---What was taken for an older version can lack an icon of this one.
    ---@return boolean
    function art.Complete()
        return art.Icon("big") ~= nil
    end

    ---An icon cut round; made when it is first asked for.
    ---@param name string
    ---@param grey boolean
    ---@return table? image nil when it is not there
    function art.Icon(name, grey)
        local key = name .. (grey and "-" or "")
        if images[key] == nil then
            local numbers = icons[name]
            local picture = numbers and Try(Read, open(numbers[1]))
            local left, top = tonumber(numbers[2]) or 0, tonumber(numbers[3]) or 0
            local size = tonumber(numbers[4]) or picture and picture.width
            local fits = picture and left + size <= picture.width and top + size <= picture.height
            images[key] = fits and Round(picture, left, top, size, grey) or false
        end
        return images[key] or nil
    end

    ---The stone of a board, to repeat.
    ---@param name string
    ---@param part number 1 for the walls, 2 for the floor
    ---@return table? image nil when it is not there
    function art.Board(name, part)
        local id = boards[name] and boards[name][part]
        if not id then return end
        if images[id] == nil then
            local picture = Try(Read, open(id))
            images[id] = false
            if picture then
                local pixels = love.image.newImageData(picture.width, picture.height)
                for y = 0, picture.height - 1 do
                    for x = 0, picture.width - 1 do
                        local r, g, b = picture.at(x, y)
                        pixels:setPixel(x, y, r, g, b, 1)
                    end
                end
                images[id] = love.graphics.newImage(pixels, { mipmaps = true })
                images[id]:setFilter("linear", "linear")
                images[id]:setWrap("repeat", "repeat")
            end
        end
        return images[id] or nil
    end

    ---@param id string
    ---@param ending string of the kind of file it is
    ---@param kind string "static" for a short one, "stream" for music
    ---@return table? source
    local function Sound(id, ending, kind)
        return Try(function(data)
            return love.audio.newSource(love.filesystem.newFileData(data, id .. ending), kind)
        end, open(id))
    end

    ---Plays one of the files of a sound kit.
    ---@param kit number
    ---@param volume number?
    function art.Play(kit, volume)
        local numbers = sounds[kit]
        local id = numbers and numbers[math.random(#numbers)]
        if not id then return end
        if sources[id] == nil then sources[id] = Sound(id, ".ogg", "static") or false end
        if not sources[id] then return end
        sources[id]:stop()
        sources[id]:setVolume(volume or 1)
        sources[id]:play()
    end

    ---One step of the murloc.
    ---@param volume number
    function art.Step(volume)
        art.Play(STEPS, volume)
    end

    ---The next track, by chance and never the same twice in a row.
    ---@return table? source nil when there is none
    function art.Music()
        if #tracks < 2 then return end
        -- The one that was played last waits at the end of the list.
        local id = table.remove(tracks, math.random(#tracks - 1))
        tracks[#tracks + 1] = id
        return Sound(id, ".mp3", "stream")
    end

    return art
end
