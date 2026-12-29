-- Counts who is caught with one big potion, and begins the surprise of a theme for whoever catches all four.

-- That many are all.
local ALL = 4

---@param love table
---@param seconds number how long the surprise lasts
---@param Surprise fun() as it begins
---@return fun(event: string) Tell what happened (Game:Tell)
---@return fun(): number? Part how far the surprise is, from 0 to 1; nil when there is none
---@return fun() Begin the surprise, also for whoever caught nobody
return function(love, seconds, Surprise)
    local caught, from = 0, nil

    local function Part()
        local part = from and (love.timer.getTime() - from) / seconds
        return part and part < 1 and part or nil
    end

    local function Begin()
        if Part() then return end
        from = love.timer.getTime()
        Surprise()
    end

    return function(event)
        if event == "shield" then caught = 0 end
        if event == "level" or event == "death" then from = nil end
        if event ~= "slay" then return end
        caught = caught + 1
        if caught == ALL then Begin() end
    end,
        Part,
        Begin
end
