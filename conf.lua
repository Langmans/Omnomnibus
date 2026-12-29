-- LÖVE's settings; the size is the window's at first.
function love.conf(t)
    t.identity = "Murgulp"
    t.version = "11.5"
    t.window.title = "Murgulp"
    t.window.icon = "painted/icon.png"
    t.window.width, t.window.height = 690, 870
    t.window.minwidth, t.window.minheight = 360, 430
    t.window.resizable = true
    t.window.msaa = 4
    t.modules.joystick, t.modules.physics, t.modules.video = false, false, false
end
