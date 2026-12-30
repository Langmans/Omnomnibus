describe("a screen over the board", function()
    ---@param height number of its only row
    ---@return number top of the panel, in a picture 600 high
    ---@return number bottom
    local function paint(height)
        local top, bottom
        local graphics = setmetatable({
            rectangle = function(_, _, y, _, tall)
                top, bottom = y, y + tall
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
        return top, bottom
    end

    it("leaves the line with the score alone, or covers all of it", function()
        assert.is_true(paint(200) > 40)
        assert.are.equal(0, (paint(480)))
        local _, bottom = paint(480)
        assert.is_true(bottom <= 600 - 52)
    end)
end)
