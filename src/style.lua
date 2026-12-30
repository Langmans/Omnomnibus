-- The powers of murgulp/Game/Powers.lua in the style of a theme: a picture and a sound of its own for each, in
-- painted/<theme>, and what is said when one is taken. The game's own files go before them, by the same names in its list.

local style = {}

-- What the addon's Voices calls their sounds, by its kit there; the last is the ward that takes a hit.
style.KITS =
    { [3339] = "haste", [3076] = "freeze", [3077] = "blast", [3324] = "vanish", [2562] = "ward", [39] = "broken" }

---@param theme DesktopTheme
---@param says table<string, string> what is said, by the power
function style.Give(theme, says)
    theme.powers = says
    for kit, name in pairs(style.KITS) do
        theme.kits[kit], theme.made[name] = name, 1
    end
end

return style
