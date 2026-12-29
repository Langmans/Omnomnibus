-- The first thing a new player sees: what the game is, and how to give it the art of an installed
-- game. Later on H.

local NEXT = { right = 1, down = 1, d = 1, s = 1, left = -1, up = -1, a = -1, w = -1 }
local CLOSE = { h = true, escape = true, ["return"] = true, kpenter = true, space = true }
local TEXT, STRONG, FAINT = { 0.8, 0.85, 0.85 }, { 1, 0.85, 0.3 }, { 0.55, 0.62, 0.65 }
local IN_A_ROW = 4

---@param love table
---@param view table
---@param L table<string, string>
---@param language table
---@param Missing fun(): string? the games that can still be dragged on, when that is worth saying here
---@param Changed fun() the texts are in another language
---@return table screen
return function(love, view, L, language, Missing, Changed)
    local screen
    screen = require("src.panel")(love, view, function()
        local rows = {
            { text = L.WELCOME, size = 20, color = STRONG, gap = 10, art = view.art },
            { text = L.STORY, size = 13, color = TEXT, gap = 12, picture = "murloc", disc = "murloc" },
            { text = L.COINS, size = 11, color = TEXT, picture = "coin", disc = "potion" },
            { text = L.POTION, size = 11, color = TEXT, picture = "big", disc = "big" },
            {
                text = L.HUNTERS,
                size = 11,
                color = TEXT,
                gap = 12,
                picture = view.art.hunter or "warrior",
                disc = "warrior",
            },
            { text = L.CONTROLS, size = 11, color = TEXT, gap = 14 },
        }
        local missing = Missing()
        if missing then rows[#rows + 1] = { text = L.DROP:format(missing), size = 13, color = STRONG, gap = 14 } end
        local cells
        for i, one in ipairs(language.list) do
            if (i - 1) % IN_A_ROW == 0 then
                cells = {}
                rows[#rows + 1] = { cells = cells }
            end
            cells[#cells + 1] = {
                text = one.name,
                size = 11,
                color = one == language.current and STRONG or FAINT,
                run = function()
                    language.Set(one.code)
                    Changed()
                end,
            }
        end
        -- As many places in the last row, so the names are under each other.
        while #cells < IN_A_ROW do
            cells[#cells + 1] = { text = "", size = 11, color = FAINT }
        end
        rows[#rows + 1] = { text = L.AGAIN, size = 10, color = FAINT, gap = 12 }
        rows[#rows + 1] = {
            text = L.START,
            size = 15,
            art = view.art,
            color = STRONG,
            run = function()
                screen.Key("return")
            end,
        }
        return rows
    end)

    ---@param key string
    function screen.Key(key)
        if CLOSE[key] then screen.shown = false end
        if NEXT[key] then
            language.Next(NEXT[key])
            Changed()
        end
    end

    return screen
end
