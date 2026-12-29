-- Takes the files of a theme out of a game on this computer, World of Warcraft or Diablo II: Resurrected, and
-- puts them in .art.
-- Started by play.ps1, or from the repository's root: lovec fetch "<the game's folder>"

package.path = "./?.lua;" .. package.path

function love.load(words)
    local folder = words[1]
    local games = require("src.games")
    local count, total
    local function List(path)
        local names = {}
        local pipe = assert(io.popen(('dir /b "%s"'):format((folder .. "/" .. path):gsub("/", "\\"))))
        for name in pipe:lines() do
            names[#names + 1] = name
        end
        pipe:close()
        return names
    end
    for _, game in ipairs(games.list) do
        if not count then
            local list = assert(io.open(game.list))
            count, total = require("src.take")(love, game, list:read("*a"), folder, nil, List, function(name, data)
                local file = assert(io.open(".art/" .. name, "wb"))
                file:write(data)
                file:close()
            end)
            list:close()
        end
    end
    if count then
        print(("%d of %d icons and sounds, from %s"):format(count, total, folder))
    else
        print("No icons and sounds: " .. total)
    end
    love.event.quit()
end
