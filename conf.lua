-- LÖVE's settings; the size is the window's at first.
function love.conf(t)
    -- Where LÖVE keeps it: in a folder of its own unless the game is a program by itself.
    local files = love.filesystem
    local folder = files.isFused() and "/" or love._os == "Linux" and "/love/" or "/LOVE/"
    t.identity = require("src.home")(files.getAppdataDirectory() .. folder, os.rename)
    t.version = "11.5"
    t.window.title = "Omnomnibus"
    t.window.icon = "painted/icon.png"
    t.window.width, t.window.height = 690, 870
    t.window.minwidth, t.window.minheight = 360, 430
    t.window.resizable = true
    t.window.msaa = 4
    t.modules.joystick, t.modules.physics, t.modules.video = false, false, false
end
