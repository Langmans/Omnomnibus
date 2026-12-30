describe("fetching", function()
    it("says that it cannot, where there is no Windows to do it", function()
        local before = package.loaded.ffi
        package.loaded["love.data"], package.loaded["love.filesystem"] = {}, {}
        package.loaded.ffi = {
            cdef = function() end,
            load = function()
                error("no such library")
            end,
        }
        local said
        local answers = {
            push = function(_, answer)
                said = answer
            end,
        }
        assert(loadfile("src/fetch.lua"))("https://example.com/", false, false, answers, {})
        package.loaded["love.data"], package.loaded["love.filesystem"], package.loaded.ffi = nil, nil, before
        assert.are.same({ problem = true }, said)
    end)
end)
