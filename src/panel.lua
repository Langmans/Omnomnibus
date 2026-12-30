-- A screen over the board, made of rows from top to bottom. The game waits while one is shown.

local WIDTH, GAP, PICTURE = 400, 6, 34
-- A box to tick, and the room it has.
local BOX, BOX_ROOM = 12, 24
local TICKED, HALF, EMPTY = { 0.45, 0.85, 0.45 }, { 1, 0.85, 0.3 }, { 0.45, 0.52, 0.55 }
-- Round the rows: above them and below. What it leaves free at the bottom, for the keys, and least at the top.
local ABOVE, BELOW, KEYS, TOP = 16, 10, 52, 4
-- Where the line with the score ends.
local STATS = 40

---@class PanelRow
---@field text? string
---@field size? number of its letters
---@field color? number[]
---@field gap? number under it
---@field art? table the theme of which it has the letters
---@field run? function for a click on it
---@field picture? string an icon before the text
---@field disc? string the colour of the disc when there is no such icon
---@field mark? "all"|"again"|"none"|"" a box before the text: ticked, with a line in it, or empty; "" is only its room
---@field cells? PanelRow[] several beside each other, instead of a text

---@param love table
---@param view table
---@param Rows fun(): PanelRow[] what it shows now
---@return table panel
return function(love, view, Rows)
    local g = love.graphics
    local panel = { shown = false }
    -- What can be clicked, in the measures of the view.
    local places = {}

    ---@param x number in the window
    ---@param y number
    function panel.Click(x, y)
        local scale, left, top = view:Frame()
        x, y = (x - left) / scale, (y - top) / scale
        for _, place in ipairs(places) do
            if x >= place.x and x <= place.x + place.width and y >= place.y and y <= place.y + place.height then
                place.run()
                return
            end
        end
    end

    ---How much lower the next row begins.

    local function Height(row, scale)
        if row.cells then return Height(row.cells[1], scale) end
        local indent = row.picture and PICTURE or row.mark and BOX_ROOM or 0
        local height = view.TextHeight(row.text, row.size, WIDTH - indent, scale)
        return math.max(height, row.picture and PICTURE - GAP or 0) + (row.gap or GAP)
    end

    local function Box(mark, x, y)
        g.setColor(mark == "all" and TICKED or mark == "again" and HALF or EMPTY)
        g.setLineWidth(1.5)
        g.rectangle("line", x, y, BOX, BOX, 2)
        g.setLineWidth(2.2)
        if mark == "all" then g.line(x + 2.5, y + 6.5, x + 5, y + 9, x + 10, y + 3) end
        if mark == "again" then g.line(x + 3, y + BOX / 2, x + BOX - 3, y + BOX / 2) end
    end

    local function Draw(row, x, y, width, scale)
        if row.cells then
            for i, cell in ipairs(row.cells) do
                Draw(cell, x + (i - 1) * width / #row.cells, y, width / #row.cells, scale)
            end
            return
        end
        if row.picture then
            view.Picture(row.picture, row.disc, x + PICTURE / 2 - GAP, y + PICTURE / 2 - GAP / 2)
            x, width = x + PICTURE, width - PICTURE
        end
        if row.mark then
            if row.mark ~= "" then Box(row.mark, x + 1, y + 2) end
            x, width = x + BOX_ROOM, width - BOX_ROOM
        end
        local height = view.TextHeight(row.text, row.size, width, scale)
        g.setColor(row.color)
        -- Beside a picture the text is in its middle.
        local down = row.picture and math.max((PICTURE - GAP - height) / 2, 0) or 0
        view.Text(row.text, row.size, x, y + down, width, "left", scale, row.art)
        if row.run then places[#places + 1] = { x = x, y = y, width = width, height = height, run = row.run } end
    end

    function panel.Paint()
        local scale, left, top, fullWidth, fullHeight = view:Frame()
        local rows, height = Rows(), 0
        for _, row in ipairs(rows) do
            height = height + Height(row, scale)
        end
        local x, y = (fullWidth - WIDTH) / 2, (fullHeight - height) / 2
        -- In the middle, or higher when it would lie over the keys.
        y = math.max(math.min(y, fullHeight - KEYS - BELOW - height), TOP + ABOVE)
        -- The line with the score is seen whole, or not at all.
        local from, bottom = y - ABOVE, y + height + BELOW
        if from < STATS then from = 0 end
        places = {}
        g.push()
        g.translate(left, top)
        g.scale(scale)
        -- Nothing of the board shines through: its words would run through these.
        g.setColor(0.02, 0.05, 0.08, 1)
        g.rectangle("fill", x - 20, from, WIDTH + 40, bottom - from, 8)
        for _, row in ipairs(rows) do
            Draw(row, x, y, WIDTH, scale)
            y = y + Height(row, scale)
        end
        g.pop()
    end

    return panel
end
