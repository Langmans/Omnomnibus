-- Which release of the game is newer than this one, out of what GitHub tells:
-- https://docs.github.com/en/rest/releases/releases#list-releases

local HOME = "https://github.com/Langmans/Omnomnibus/releases"
-- Of a version that is no beta: it comes after all of its betas.
local NO_BETA = math.huge

local Release = { URL = "https://api.github.com/repos/Langmans/Omnomnibus/releases?per_page=30" }

---@class DesktopRelease
---@field version string
---@field page string
---@field url string? of its installer, when that is ours and can be checked
---@field hash string? the SHA-256 of that

---@param version string 1.0.0 or 1.0.0-beta.1
---@return number[]? parts nil when it is something else
local function Parts(version)
    local major, minor, patch, rest = version:match("^(%d+)%.(%d+)%.(%d+)(.*)$")
    local beta = rest == "" and NO_BETA or tonumber((rest or ""):match("^%-beta%.(%d+)$"))
    return beta and { tonumber(major), tonumber(minor), tonumber(patch), beta } or nil
end

---@param version string
---@param than string
---@return boolean
function Release.IsNewer(version, than)
    local one, other = Parts(version), Parts(than)
    if not one or not other then return false end
    for i, part in ipairs(one) do
        if part ~= other[i] then return part > other[i] end
    end
    return false
end

---@param text any
---@param start string
---@return boolean
local function StartsWith(text, start)
    return type(text) == "string" and text:sub(1, #start) == start
end

---@param release table
---@param version string
---@return DesktopRelease
local function Describe(release, version)
    local found = { version = version, page = StartsWith(release.html_url, HOME .. "/") and release.html_url or HOME }
    for _, asset in ipairs(release.assets or {}) do
        local hash = type(asset.digest) == "string" and asset.digest:match("^sha256:(%x+)$")
        local url = asset.browser_download_url
        local isSetup = asset.name == "Omnomnibus-" .. version .. "-setup.exe"
        if isSetup and hash and #hash == 64 and StartsWith(url, HOME .. "/download/") then
            found.url, found.hash = url, hash:lower()
        end
    end
    return found
end

---@param releases table what GitHub answered
---@param current string the version that is here
---@param betas boolean whether those are wanted
---@return DesktopRelease? found nil when there is nothing newer
function Release.Newest(releases, current, betas)
    local newest, version = nil, current
    for _, release in ipairs(releases) do
        local tag = type(release) == "table" and release.tag_name
        local own = type(tag) == "string" and tag:match("^v(.+)$")
        local isBeta = own and (release.prerelease or own:find("-", 1, true) ~= nil)
        if own and not release.draft and (betas or not isBeta) and Release.IsNewer(own, version) then
            newest, version = release, own
        end
    end
    return newest and Describe(newest, version)
end

return Release
