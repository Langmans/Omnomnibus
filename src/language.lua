-- The language of the texts: the player's choice, else that of Windows. The words of the game are the
-- addon's (murgulp/Locales), those of the window are in locales/.

-- `id` is the language's number in Windows, `font` the one of Windows' own that has its letters.
local LANGUAGES = {
    { code = "en", name = "English", id = 9, locale = "enUS" },
    { code = "nl", name = "Nederlands", id = 19 },
    { code = "de", name = "Deutsch", id = 7, locale = "deDE" },
    { code = "es", name = "Español", id = 10, locale = "esES" },
    { code = "fr", name = "Français", id = 12, locale = "frFR" },
    { code = "ru", name = "Русский", id = 25, locale = "ruRU", font = "arial.ttf" },
    { code = "ko", name = "한국어", id = 18, locale = "koKR", font = "malgun.ttf" },
}

---@param Addon table
---@param love table
---@param ReadFont fun(file: string): string? a font of Windows
---@param id number the language of Windows
---@return table language
return function(Addon, love, ReadFont, id)
    -- `list` is what can be chosen here; `fonts` have the letters LÖVE's own lacks.
    local language = { list = {}, fonts = {}, current = nil }

    ---@param code string
    ---@return boolean known
    function language.Set(code)
        for _, one in ipairs(language.list) do
            if one.code == code then
                language.current = one
                Addon.SetLocale(one.locale or "enUS")
                for _, file in ipairs({ "en", code }) do
                    for key, text in pairs(love.filesystem.load("locales/" .. file .. ".lua")()) do
                        Addon.L[key] = text
                    end
                end
                return true
            end
        end
        return false
    end

    ---@param step number 1 for the next, -1 for the one before
    function language.Next(step)
        for i, one in ipairs(language.list) do
            if one == language.current then
                language.Set(language.list[(i - 1 + step) % #language.list + 1].code)
                return
            end
        end
    end

    local system = "en"
    for _, one in ipairs(LANGUAGES) do
        local font = one.font and ReadFont(one.font)
        if font then language.fonts[#language.fonts + 1] = love.filesystem.newFileData(font, one.font) end
        if font or not one.font then
            language.list[#language.list + 1] = one
            if one.id == id then system = one.code end
        end
    end
    language.Set(system)
    return language
end
