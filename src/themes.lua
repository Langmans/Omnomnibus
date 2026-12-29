-- The screen on which a theme is chosen, over the board, which shows the chosen one at once. It names who made
-- the theme, with links to where it came from.

local NEXT = { down = 1, s = 1, up = -1, w = -1 }
local CLOSE = { t = true, escape = true, ["return"] = true, kpenter = true, space = true }
local TEXT, CHOSEN, LINK = { 0.8, 0.85, 0.85 }, { 1, 0.85, 0.3 }, { 0.45, 0.75, 1 }

---@param love table
---@param view table
---@param L table<string, string>
---@param arts table[] everything to choose from: art.lua or packs.lua
---@param Choose fun(art: table)
---@param ShowGames fun() goes to the screen with the games
---@return table screen
return function(love, view, L, arts, Choose, ShowGames)
    local screen
    screen = require("src.panel")(love, view, function()
        local rows = { { text = L.THEME, size = 18, color = TEXT, gap = 10, art = view.art } }
        local function Row(row)
            rows[#rows + 1] = row
        end
        for _, art in ipairs(arts) do
            Row({
                text = art.title,
                size = 12,
                art = art,
                color = art == view.art and CHOSEN or TEXT,
                run = function()
                    Choose(art)
                end,
            })
        end
        rows[#rows].gap = 14
        for _, credit in ipairs(view.art.credits) do
            local who = ("%s: %s (%s)"):format(credit.what, credit.by, credit.license)
            Row({ text = who, size = 10, color = TEXT, gap = 2 })
            Row({
                text = credit.link,
                size = 10,
                color = LINK,
                gap = 10,
                run = function()
                    love.system.openURL(credit.link)
                end,
            })
        end
        if screen.message then Row({ text = screen.message, size = 10, color = CHOSEN, gap = 10 }) end
        Row({ text = L.GAMES_HINT, size = 10, color = CHOSEN, gap = 10, run = ShowGames })
        Row({ text = L.THEME_HELP, size = 9, color = TEXT })
        return rows
    end)
    -- `message` is said until the screen closes.
    screen.message, screen.Choose = nil, Choose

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

    return screen
end
