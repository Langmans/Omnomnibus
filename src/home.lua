-- The name of the folder the scores, the settings and what was taken from other games are kept in. The game was called
-- Murgulp before: a folder of that name is moved, once.

local NAME, BEFORE = "Omnomnibus", "Murgulp"

---@param base string the folder it is in, with a slash
---@param Rename fun(from: string, to: string): boolean? as os.rename
---@return string name
return function(base, Rename)
    -- To the name it has: that only goes when it is there.
    local function IsThere(name)
        return Rename(base .. name, base .. name)
    end
    if not IsThere(BEFORE) or IsThere(NAME) or Rename(base .. BEFORE, base .. NAME) then return NAME end
    return BEFORE
end
