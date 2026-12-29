-- A program without a window: main.lua does its work and stops.
function love.conf(t)
    t.identity = "Omnomnibus"
    t.version = "11.5"
    for _, name in ipairs({ "audio", "font", "graphics", "image", "joystick", "physics", "sound", "video", "window" }) do
        t.modules[name] = false
    end
end
