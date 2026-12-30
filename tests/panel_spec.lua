describe("a screen over the board", function()
    ---@param height number of its only row
    ---@return number top of the panel, in a picture 600 high
    ---@return number bottom
    ---@return number solid how little of the board is seen through it: 1 is nothing
    local function paint(height)
        local top, bottom, solid, alpha
        local graphics = setmetatable({
            setColor = function(_, _, _, a)
                alpha = a
            end,
            rectangle = function(_, _, y, _, tall)
                top, bottom, solid = y, y + tall, alpha
            end,
        }, {
            __index = function()
                return function() end
            end,
        })
        local view = {
            Frame = function()
                return 1, 0, 0, 500, 600
            end,
            TextHeight = function()
                return height
            end,
            Text = function() end,
        }
        local panel = require("src.panel")({ graphics = graphics }, view, function()
            return { { text = "words", size = 13, color = {} } }
        end)
        panel.Paint()
        return top, bottom, solid
    end

    it("leaves the line with the score alone, or covers all of it", function()
        assert.is_true(paint(200) > 40)
        assert.are.equal(0, (paint(480)))
        local _, bottom = paint(480)
        assert.is_true(bottom <= 600 - 52)
    end)

    it("lets no words of the board through", function()
        local _, _, solid = paint(200)
        assert.are.equal(1, solid)
    end)
end)
