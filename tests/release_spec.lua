local Json = require("src.json")
local Release = require("src.release")

local DOWNLOADS = "https://github.com/Langmans/Omnomnibus/releases/download/"

---A release as GitHub tells of it.
local function release(version, more)
    local one = {
        tag_name = "v" .. version,
        draft = false,
        prerelease = version:find("-", 1, true) ~= nil,
        html_url = "https://github.com/Langmans/Omnomnibus/releases/tag/v" .. version,
        assets = {
            { name = "Omnomnibus-" .. version .. ".love", browser_download_url = DOWNLOADS .. "x.love" },
            {
                name = "Omnomnibus-" .. version .. "-setup.exe",
                browser_download_url = DOWNLOADS .. "v" .. version .. "/Omnomnibus-" .. version .. "-setup.exe",
                digest = "sha256:" .. ("ab"):rep(32),
            },
        },
    }
    for key, value in pairs(more or {}) do
        one[key] = value
    end
    return one
end

describe("JSON", function()
    it("is read, whatever is in it", function()
        assert.are.same(
            { a = { 1, -2.5, 3e2 }, b = { c = true, d = false }, e = "" },
            Json(' {"a": [1, -2.5,3e2], "b":{"c":true,"d":false} , "e":"","f":null}')
        )
        assert.are.same({ {}, {} }, Json("[{},[]]"))
        assert.are.equal('say "v1" \\ / \n é', Json('"say \\"v1\\" \\\\ \\/ \\n \\u00e9"'))
    end)

    it("is nothing when it is something else, or cut off", function()
        for _, text in ipairs({ "", "<html>", '{"a":1', '{"a" 1}', "[1 2]", '"a', "[1] x", "[1,]", "nul" }) do
            assert.is_nil(Json(text), text)
        end
    end)
end)

describe("a version", function()
    it("is newer by its numbers, and a beta comes before the version itself", function()
        local order = { "0.9.0", "0.13.0", "1.0.0-beta.1", "1.0.0-beta.2", "1.0.0-beta.10", "1.0.0", "1.0.1-beta.1" }
        for i, one in ipairs(order) do
            for j, other in ipairs(order) do
                assert.are.equal(i > j, Release.IsNewer(one, other), one .. " and " .. other)
            end
        end
    end)

    it("is not newer when it is none", function()
        assert.is_false(Release.IsNewer("nightly", "1.0.0"))
        assert.is_false(Release.IsNewer("1.0", "0.9.0"))
    end)
end)

describe("the newest release", function()
    it("is the highest, with its page and its installer", function()
        local found = Release.Newest({ release("1.0.0"), release("1.2.0"), release("1.1.0") }, "1.0.0", false)
        assert.are.same({
            version = "1.2.0",
            page = "https://github.com/Langmans/Omnomnibus/releases/tag/v1.2.0",
            url = DOWNLOADS .. "v1.2.0/Omnomnibus-1.2.0-setup.exe",
            hash = ("ab"):rep(32),
        }, found)
    end)

    it("is a beta only for who wants those", function()
        local all = { release("1.1.0-beta.1"), release("1.0.0") }
        assert.is_nil(Release.Newest(all, "1.0.0", false))
        assert.are.equal("1.1.0-beta.1", Release.Newest(all, "1.0.0", true).version)
        -- One that GitHub was not told of, but that says so itself.
        all[1].prerelease = false
        assert.is_nil(Release.Newest(all, "1.0.0", false))
    end)

    it("is none when this is the newest, or when it is a draft", function()
        assert.is_nil(Release.Newest({ release("1.0.0") }, "1.0.0", true))
        assert.is_nil(Release.Newest({ release("1.0.0") }, "1.1.0-beta.1", true))
        assert.is_nil(Release.Newest({ release("2.0.0", { draft = true }) }, "1.0.0", true))
        assert.is_nil(Release.Newest({ message = "rate limit exceeded" }, "1.0.0", true))
        assert.is_nil(Release.Newest({ "odd", {} }, "1.0.0", true))
    end)

    it("has no installer when that is from elsewhere, or cannot be checked", function()
        local function url(change)
            local one = release("2.0.0")
            for key, value in pairs(change) do
                one.assets[2][key] = value
            end
            return Release.Newest({ one }, "1.0.0", false).url
        end
        assert.is_nil(url({ browser_download_url = "https://example.com/Omnomnibus-2.0.0-setup.exe" }))
        assert.is_nil(url({ digest = "md5:12" }))
        assert.is_nil(url({ digest = false }))
        assert.is_nil(url({ name = "other.exe" }))
        local page = Release.Newest({ release("2.0.0", { html_url = "https://example.com" }) }, "1.0.0", false).page
        assert.are.equal("https://github.com/Langmans/Omnomnibus/releases", page)
    end)
end)
