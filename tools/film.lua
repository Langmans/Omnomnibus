-- Runs behind main.lua for tools/film.py: plays by itself, and hands over every picture and what was heard.
-- FILM is the theme, FOLDER where the sounds go, PORT who takes the pictures, FROM and SECONDS which part
-- of the game it is, SEED the chance in it. Without a PORT there is no film: only what happens, and when.

local RATE = 30
local frame, first = 0, FROM * RATE
local ends = first + SECONDS * RATE
local heard = assert(io.open(FOLDER .. "/heard.txt", "w"))
local happened = assert(io.open(FOLDER .. "/happened.txt", "w"))
local pipe = PORT > 0 and assert(require("socket").connect("127.0.0.1", PORT))

-- Time goes by pictures, not by the clock.
function love.timer.getTime()
    return frame / RATE
end
function love.window.hasFocus()
    return true
end
love.focus, love.quit = nil, nil
math.randomseed = function() end

-- A sound is noted instead of played: its number, and what is done with it.
local New, count, all = love.audio.newSource, 0, {}
function love.audio.newSource(data, kind)
    local real = New(data, kind)
    count = count + 1
    local id, volume, from = count, 1, nil
    local file = type(data) == "string" and data or data:getFilename()
    if type(data) ~= "string" then
        local name = ("%d-%s"):format(id, file:match("[^/\\]+$"))
        local out = assert(io.open(FOLDER .. "/" .. name, "wb"))
        out:write(data:getString())
        out:close()
        file = FOLDER .. "/" .. name
    end
    local length, loops = real:getDuration(), false
    local function Note(what)
        heard:write(("%d %d %s %.3f %s %s\n"):format(frame - first, id, what, volume, tostring(loops), file))
    end
    local source = {}
    all[id] = source
    function source:play()
        if not self:isPlaying() then from = frame / RATE end
        Note("play")
    end
    function source:stop()
        if from then Note("stop") end
        from = nil
    end
    source.pause = source.stop
    function source:isPlaying()
        return from ~= nil and (loops or frame / RATE - from < length)
    end
    function source:setVolume(to)
        if to ~= volume then
            volume = to
            if from then Note("volume") end
        end
    end
    function source:getVolume()
        return volume
    end
    function source:setLooping(to)
        loops = to
    end
    function source:getDuration()
        return length
    end
    return source
end

function love.audio.stop()
    for _, source in ipairs(all) do
        source:stop()
    end
end

local Update, OnEvent = love.update, nil
local slain = 0
local function Next()
    if frame == 0 then
        for _, art in ipairs(arts) do
            if art.name == FILM then themes.Choose(art) end
        end
        assert(view.art.name == FILM, "there is no theme " .. FILM)
        language.Set("en")
        themes.shown, welcome.shown, checklist.shown = false, false, false
        for _ = 1, SEED do
            math.random()
        end
        Addon.db.profile.board = "blackfathom"
        view:SetArt(view.art)
        controller:StartDemo()
        OnEvent = view.OnEvent
        function view:OnEvent(event, which)
            -- The surprise for all four stays one: the last of them is not told.
            if event == "shield" then slain = 0 end
            if event == "slay" then slain = slain + 1 end
            happened:write(("%.2f %s\n"):format(frame / RATE, event))
            if event ~= "slay" or slain < 4 then OnEvent(self, event, which) end
        end
    end
    -- Halfway the other board, for who has two.
    if frame == math.floor((first + ends) / 2) and view.art.HasBoard then Addon.db.profile.board = "sunkentemple" end
    Update(1 / RATE)
    frame = frame + 1
end

-- What comes before the film goes by unseen.
function love.update()
    repeat
        Next()
    until frame > (pipe and first or ends)
end

local function Close()
    heard:close()
    happened:close()
    love.event.quit()
end

local Draw = love.draw
function love.draw()
    if not pipe then return Close() end
    Draw()
    love.graphics.captureScreenshot(function(picture)
        if frame > ends then return end
        if frame == first + 1 then pipe:send(("%05d%05d"):format(picture:getDimensions())) end
        pipe:send(picture:getString())
        if frame == ends then
            pipe:close()
            Close()
        end
    end)
end
