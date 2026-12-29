describe("a folder that LÖVE does not open by itself", function()
    local Mount, called, ffi
    local function love(answer)
        local function same()
            return answer
        end
        return { filesystem = { mount = same, unmount = same } }
    end

    before_each(function()
        called, ffi = {}, package.loaded.ffi
        package.loaded.ffi = {
            cdef = function() end,
            load = function()
                return {
                    PHYSFS_mount = function(folder, at)
                        called[#called + 1] = folder .. " " .. at
                        return folder == "gone" and 0 or 1
                    end,
                    PHYSFS_unmount = function(folder)
                        called[#called + 1] = folder
                        return 1
                    end,
                }
            end,
        }
        package.loaded["src.mount"] = nil
        Mount = require("src.mount")
    end)
    after_each(function()
        package.loaded.ffi = ffi
    end)

    it("is opened and closed by what is under it", function()
        assert.is_true(Mount.On(love(false), "game", "dropped"))
        Mount.Off(love(false), "game")
        assert.are.same({ "game dropped", "game" }, called)
        assert.is_false(Mount.On(love(false), "gone", "dropped"))
    end)

    it("is left to LÖVE when that can do it", function()
        assert.is_true(Mount.On(love(true), "game", "dropped"))
        Mount.Off(love(true), "game")
        assert.are.same({}, called)
    end)
end)
