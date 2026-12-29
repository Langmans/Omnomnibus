-- The screen on which a theme is chosen, over the board, which shows the chosen one at once. It names who made
-- the theme, with links to where it came from. The game waits meanwhile.

local WIDTH, LINE, CREDIT = 400, 24, 34
local NEXT = { down = 1, s = 1, up = -1, w = -1 }
local CLOSE = { t = true, escape = true, ["return"] = true, kpenter = true, space = true }
local TEXT, CHOSEN, LINK = { 0.8, 0.85, 0.85 }, { 1, 0.85, 0.3 }, { 0.45, 0.75, 1 }

---@param love table
---@param view table
---@param arts table[] everything to choose from: art.lua or packs.lua
---@param Choose fun(art: table)
---@return table screen
return function(love, view, arts, Choose)
    local g = love.graphics
    -- `message` is said until the screen closes; `hasGame` is whether World of Warcraft is among the themes.
    local screen = { shown = false, hasGame = false, message = nil, Choose = Choose }
    -- What can be clicked, in the measures of the view.
    local places = {}

    ---@param key string
    function screen.Key(key)
        if CLOSE[key] then
            screen.shown, screen.message = false, nil
        end
        if not NEXT[key] then return end
        for i, art in ipairs(arts) do
            if art == view.art then
                Choose(arts[(i - 1 + NEXT[key]) % #arts + 1])
                return
            end
        end
    end

    ---@param x number in the window
    ---@param y number
    function screen.Click(x, y)
        local scale, left, top = view:Frame()
        x, y = (x - left) / scale, (y - top) / scale
        for _, place in ipairs(places) do
            if x >= place.x and x <= place.x + WIDTH and y >= place.y and y <= place.y + place.height then
                place.run()
                return
            end
        end
    end

    function screen.Paint()
        local scale, left, top, fullWidth, fullHeight = view:Frame()
        local credits = view.art.credits
        local height = (#arts + 1) * LINE + #credits * CREDIT + 90
        local message = screen.message
        if not message and not screen.hasGame then
            message =
                "Have WoW: Forever? For its own icons and sounds, drag its folder World of Warcraft onto this window."
        end
        if message then height = height + LINE end
        local x, y = (fullWidth - WIDTH) / 2, (fullHeight - height) / 2
        places = {}

        local function Line(text, size, color, run)
            g.setColor(color)
            view.Text(text, size, x, y, WIDTH, "left", scale)
            if run then places[#places + 1] = { x = x, y = y, height = size * 1.4, run = run } end
        end

        g.push()
        g.translate(left, top)
        g.scale(scale)
        g.setColor(0.02, 0.05, 0.08, 0.92)
        g.rectangle("fill", x - 20, y - 16, WIDTH + 40, height + 24, 8)
        Line("Theme", 18, TEXT)
        y = y + LINE + 6
        for _, art in ipairs(arts) do
            Line(art.title, 15, art == view.art and CHOSEN or TEXT, function()
                Choose(art)
            end)
            y = y + LINE
        end
        y = y + 8
        for _, credit in ipairs(credits) do
            Line(("%s: %s (%s)"):format(credit.what, credit.by, credit.license), 10, TEXT)
            y = y + 14
            Line(credit.link, 10, LINK, function()
                love.system.openURL(credit.link)
            end)
            y = y + CREDIT - 14
        end
        y = y + 8
        if message then
            Line(message, 9, CHOSEN)
            y = y + LINE
        end
        Line("Up and down to choose, Enter to swim on. Links open in your browser.", 9, TEXT)
        g.pop()
    end

    return screen
end
