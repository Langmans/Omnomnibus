-- Somebody who has something to say about everything, in the themes that have one: a line at a time, one after he was
-- caught, and one for who does nothing for long.

---@class DesktopSpeaker
---@field said table<string, boolean> which sounds are lines of his
---@field joke string? the line about whom he caught, which does not come through the surprise
---@field idle string the lines for who does nothing
---@field chat string those for in between, while he is on his way
---@field quiet number after how many seconds without a line there is one of those, and who stands still that long does nothing
---@field caught string the lines after he was caught
---@field after number how many seconds after that
---@field patient boolean? he finishes a line before the next; else that one cuts it off
---@field foe string? a pattern: the lines of the others, which he does not talk through

---@param love table
---@param art table of painted.lua
---@param own table
---@param Addon table
---@param speaker DesktopSpeaker
return function(love, art, own, Addon, speaker)
    local Now = love.timer.getTime
    -- His last line, when he began it, and when he has something to say about being caught.
    local line, lineAt, caughtAt = nil, 0, nil
    -- Where he was, and since when.
    local cell, cellAt = nil, 0
    -- What a patient one says next.
    local waiting
    -- The last line of another.
    local theirs

    local PlayAny = art.Play
    ---@param sound number|string
    ---@param volume number?
    ---@param which number?
    ---@return table? source
    local function Speak(sound, volume, which)
        local name = own.Named(sound)
        if speaker.foe and type(name) == "string" and name:find(speaker.foe) then
            if line then line:stop() end
            theirs = PlayAny(sound, volume, which)
            return theirs
        end
        if not speaker.said[name] then return PlayAny(sound, volume, which) end
        if name == speaker.joke and own.Part() then return end
        if line and line:isPlaying() then
            if speaker.patient then
                waiting = { name, volume }
                return line
            end
            line:stop()
        end
        line, lineAt = PlayAny(sound, volume), Now()
        return line
    end
    art.Play = Speak

    ---@param event string
    function own.OnEvent(event)
        if event == "over" and Addon.db.profile.sounds then art.Play("over") end
        if event == "death" then caughtAt = Now() + speaker.after end
        if event == "level" then caughtAt = nil end
    end

    ---Every frame.
    ---@param game table
    function art.Watch(game)
        if game.player.cell ~= cell then
            cell, cellAt = game.player.cell, Now()
        end
        if not Addon.db.profile.sounds then waiting = nil end
        if not Addon.db.profile.sounds or theirs and theirs:isPlaying() then return end
        if line and line:isPlaying() then
            lineAt = Now()
        elseif waiting then
            local name, volume = unpack(waiting)
            waiting = nil
            -- Not through what a theme puts before it: that was heard already.
            Speak(name, volume)
        end
        if caughtAt and Now() >= caughtAt then
            caughtAt = nil
            art.Play(speaker.caught)
        end
        -- Also while the game waits for the player, but not when he is in another window.
        if game:State() == "over" or Now() - lineAt < speaker.quiet or not love.window.hasFocus() then return end
        art.Play(Now() - cellAt < speaker.quiet and speaker.chat or speaker.idle)
    end
end
