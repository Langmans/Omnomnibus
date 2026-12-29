-- Takes the icons and sounds of files.txt out of the World of Warcraft on this computer and puts them in .art.
-- Started by play.ps1, or from the repository's root: lovec fetch "<the game's folder>"

package.path = "./?.lua;" .. package.path

function love.load(words)
    local folder = words[1]
    local list = assert(io.open("files.txt"))
    local count, total = require("src.take")(love, list:read("*a"), folder, function(path)
        local names = {}
        local pipe = assert(io.popen(('dir /b "%s"'):format((folder .. "/" .. path):gsub("/", "\\"))))
        for name in pipe:lines() do
            names[#names + 1] = name
        end
        pipe:close()
        return names
    end, function(id, data)
        local file = assert(io.open(".art/" .. id, "wb"))
        file:write(data)
        file:close()
    end)
    list:close()
    if count then
        print(("%d of %d icons and sounds, from %s"):format(count, total, folder))
    else
        print("No icons and sounds: " .. total)
    end
    love.event.quit()
end
