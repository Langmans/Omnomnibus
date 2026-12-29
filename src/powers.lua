-- The powers of murgulp/Game/Powers.lua in a theme that has no picture or sound of its own for one: those in
-- painted/powers, made by tools/powers.py.

local FOLDER = "painted/powers/"
-- What the addon's Voices calls their sounds, by its kit there; the last is the ward that takes a hit.
local KITS =
    { [3339] = "haste", [3076] = "freeze", [3077] = "blast", [3324] = "vanish", [2562] = "ward", [39] = "broken" }

---@param love table
---@param Addon table the addon's namespace
---@return table powers
return function(love, Addon)
    local powers, images, sources = {}, {}, {}
    -- Every other sound is a theme's, and not here.
    local isSound, isPower = {}, {}
    for _, name in pairs(KITS) do
        isSound[name] = true
    end
    for _, kind in ipairs(Addon.Powers.ORDER) do
        isPower[kind] = true
    end

    ---@param name string?
    ---@return table? image nil when it is not a power
    function powers.Icon(name)
        if not isPower[name] then return end
        images[name] = images[name] or love.graphics.newImage(FOLDER .. name .. ".png", { mipmaps = true })
        return images[name]
    end

    ---@param sound number|string a sound kit of World of Warcraft, or the name of a sound here
    ---@param volume number?
    function powers.Play(sound, volume)
        local name = KITS[sound] or sound
        if not isSound[name] then return end
        sources[name] = sources[name] or love.audio.newSource(FOLDER .. name .. ".ogg", "static")
        sources[name]:stop()
        sources[name]:setVolume(volume or 1)
        sources[name]:play()
    end

    ---What happened, in a pack, which has sounds per event only.
    ---@param event string
    ---@param which number?
    function powers.Event(event, which)
        if event == "take" then powers.Play(Addon.Powers.ORDER[which]) end
        if event == "ward" then powers.Play("broken") end
    end

    return powers
end
