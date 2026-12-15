function love.conf(t)
    t.identity = "LuckyCurrent"
    t.version = "11.5"
    -- Display.open creates the menu window once the desktop size is known.
    t.window = nil
    t.modules.physics, t.modules.video = false, false
    t.modules.joystick = false
    t.audio.mixwithsystem = true
end
