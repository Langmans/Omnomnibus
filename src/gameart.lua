-- What the themes of other games than World of Warcraft share: pictures painted for Omnomnibus, and the voices, sounds
-- and music out of the player's own game, or a pack's sounds without that game. A theme answers what art.lua answers.

local games = require("src.games")

---@class DesktopTheme what differs per game
---@field name string also of its folder in painted/
---@field title string
---@field credits table[]
---@field heroes table<string, string[]> per kind of hunter, who it can be
---@field foes table<string, string> per kind of hunter, who it is when the player wants creatures
---@field hunter string who stands for the four on the welcome
---@field colors table<string, number[]> in place of the addon's
---@field kits table<number, string> what the addon's Voices calls a sound, by its kit there, and what it is here
---@field standIn table<string, string> what a pack calls it; a hunter's death is any "-death" that is not here
---@field made table<string, number> the sounds made for Omnomnibus, in painted/ too, and how many there are of each
---@field ink Ink the colours of those letters
---@field letters string? the font in fonts/, for who does not have the game's
---@field powers table<string, string>? what is said across the board when a power of the addon is taken
---@field tune string? music made for Omnomnibus, for who does not have the game
---@field Voice fun(who: string, what: string): string the sound of somebody
---@field Playable fun(data: string): string, string a sound of the game as LÖVE reads it, and a name for it
---@field unpack string? the thread that does the same for the next track, when it takes long

---@param love table
---@param list string of the files of that game
---@param open fun(name: string): string? the data of a file
---@param pack? table of packs.lua, whose sounds are used without the game's files
---@param theme DesktopTheme
---@return table art
---@return table own what the theme builds on
return function(love, list, open, pack, theme)
    -- Of the list: a file per picture, and the files of each board, each sound and all music.
    -- Of an icon also where it is in its file.
    local own = { pictures = {}, places = {}, boards = {}, sounds = {}, tracks = {} }
    for kind, name, files in games.Lines(list) do
        if kind == "picture" or kind == "icon" then own.pictures[name] = files[1] end
        if kind == "icon" then own.places[name] = { tonumber(files[2]), tonumber(files[3]) } end
        if kind == "board" then own.boards[name] = files end
        if kind == "sound" then own.sounds[name] = files end
        if kind == "music" then own.tracks = files end
        if kind == "font" then own.font = files[1] end
    end

    local art = {
        name = theme.name,
        title = theme.title,
        credits = theme.credits,
        hunter = theme.hunter,
        colors = theme.colors,
        ink = theme.ink,
        -- Who the addon's Voices draws from, in place of the races of World of Warcraft.
        voices = { CLASSES = theme.heroes, RACES = {}, CREATURES = {} },
        Letters = require("src.letters")(love, own.font and function()
            return open(own.font)
        end, theme.letters),
    }

    ---@param who string
    ---@return table voice as the addon has them
    local function Voice(who)
        local voice = { name = who }
        for _, what in ipairs({ "laugh", "chicken", "rude", "death" }) do
            voice[what] = theme.Voice(who, what)
        end
        return voice
    end
    own.Voice = Voice
    for kind, foe in pairs(theme.foes) do
        art.voices.CREATURES[kind] = Voice(foe)
    end
    for _, heroes in pairs(theme.heroes) do
        for _, hero in ipairs(heroes) do
            -- The addon has a man and a woman of each; here they are the same.
            local voice = Voice(hero)
            art.voices.RACES[hero] = { voice, voice }
        end
    end

    ---Who has this face: a hero has 1 or 2 behind it.
    ---@param face string
    ---@return string? name nil when it is nobody's
    function own.Who(face)
        local hero = face:match("^(%l+)[12]$")
        if art.voices.RACES[hero] then return hero end
        for _, creature in pairs(art.voices.CREATURES) do
            if creature.name == face then return face end
        end
        return face == theme.hunter and face or nil
    end

    ---What is said across the board, but for the name of a power: that is what it is called here.
    ---@param game table
    ---@param L table<string, string>
    ---@param text string
    ---@return string
    function own.Say(game, L, text)
        return theme.powers and game.took and text == L[game.took] and theme.powers[game.took] or text
    end

    ---Whether the game's own files are there.
    ---@return boolean
    function art.Taken()
        return own.sounds.coin ~= nil and open(own.sounds.coin[1]) ~= nil
    end

    ---@return boolean always, as the pictures come along
    function art.Ready()
        return true
    end

    local images, sources = {}, {}
    local folder = "painted/" .. theme.name .. "/"

    ---@param file string
    ---@param wrap string
    function own.Painted(file, wrap)
        if not images[file] then
            images[file] = love.graphics.newImage(folder .. file, { mipmaps = true })
            images[file]:setWrap(wrap, wrap)
        end
        return images[file]
    end

    ---A picture cut round, each pixel changed.
    ---@param pixels table
    ---@param Change fun(r: number, g: number, b: number, a: number): number, number, number
    ---@return table image
    function own.Round(pixels, Change)
        local middle = pixels:getWidth() / 2
        pixels:mapPixel(function(x, y, r, green, b, a)
            local away = math.sqrt((x + 0.5 - middle) ^ 2 + (y + 0.5 - middle) ^ 2)
            r, green, b = Change(r, green, b, a)
            return r, green, b, math.max(0, math.min(1, middle - away))
        end)
        return love.graphics.newImage(pixels, { mipmaps = true })
    end

    ---A colour with another over it, as light as it was.
    ---@param color number[]
    ---@param share number how much of it, from 0 to 1
    ---@return number r
    ---@return number g
    ---@return number b
    function own.Over(r, green, b, color, share)
        local light = (r + green + b) / 3 * 1.5
        return r + (light * color[1] - r) * share,
            green + (light * color[2] - green) * share,
            b + (light * color[3] - b) * share
    end

    ---A painted picture with a colour over it.
    ---@param file string
    ---@param color number[]
    ---@param share number how much of it, from 0 to 1
    ---@return table image
    function own.Tinted(file, color, share)
        local pixels = love.image.newImageData(folder .. file)
        pixels:mapPixel(function(_, _, r, green, b, a)
            r, green, b = own.Over(r, green, b, color, share)
            return r, green, b, a
        end)
        return love.graphics.newImage(pixels, { mipmaps = true })
    end

    ---@param data string?
    ---@param kind string "static" for a short one, "stream" for music
    ---@param Playable (fun(data: string): string, string)?
    ---@return table? source
    local function Source(data, kind, Playable)
        return games.Try(function(bytes)
            return love.audio.newSource(love.filesystem.newFileData((Playable or theme.Playable)(bytes)), kind)
        end, data)
    end

    ---What a sound is called here.
    ---@param sound number|string a sound kit of World of Warcraft, or a name in the list
    ---@return number|string name a number when there is none here
    function own.Named(sound)
        return theme.kits[sound] or sound
    end

    ---Plays one of the files of a sound.
    ---@param sound number|string a sound kit of World of Warcraft, or a name in the list
    ---@param volume number?
    ---@param which number? of its files; without it any
    ---@return table? source
    function art.Play(sound, volume, which)
        sound = own.Named(sound)
        if own.Sound then sound = own.Sound(sound) end
        -- Not every sound of the addon has one here.
        if type(sound) ~= "string" then return end
        local files = own.sounds[sound]
        local file = files and files[which or math.random(#files)]
        if file and sources[file] == nil then sources[file] = Source(open(file), "static") or false end
        local source = file and sources[file]
        if not source then
            -- One that was made for Omnomnibus, or else the pack's.
            local count = theme.made[sound]
            local mine = count and ("%s%s-%d.ogg"):format(folder, sound, which or math.random(count))
            if mine and not sources[mine] then sources[mine] = love.audio.newSource(mine, "static") end
            source = mine and sources[mine]
        end
        if not source then
            local event = theme.standIn[sound] or sound:find("-death$") and "slay"
            if event and pack then pack.Event(event, volume) end
            return
        end
        source:stop()
        source:setVolume(volume or 1)
        source:play()
        return source
    end

    ---@param volume number
    function art.Step(volume)
        art.Play("step", volume)
    end

    ---Draws a track, never the same twice in a row.
    ---@return string? data
    local function Track()
        -- The one that was played last waits at the end of the list.
        local tracks = own.tracks
        if not tracks[1] then return end
        local file = table.remove(tracks, math.random(#tracks - 1))
        tracks[#tracks + 1] = file
        return open(file)
    end

    -- Where the track after this one comes when it is ready.
    local ahead

    ---The next track.
    ---@return table? source
    function art.Music()
        local ready = ahead and ahead:pop()
        local source = ready
                and Source(ready, "stream", function(data)
                    return data, "sound.wav"
                end)
            or Source(Track(), "stream")
        local data = theme.unpack and source and Track()
        if data then
            ahead = love.thread.newChannel()
            love.thread.newThread(theme.unpack):start(data, ahead)
        end
        if source or not theme.tune then return source or pack and pack.Music() end
        return love.audio.newSource(folder .. theme.tune, "stream")
    end

    return art, own
end
