function love.conf(t)
    t.window.title = "Spray And Pray"
    t.window.width = 1920
    t.window.height = 1080

    -- Carga el icono desde un archivo PNG
    t.window.icon = "assets/player.png"

    -- Limitar FPS usando VSync
    t.window.vsync = true -- Set to true to cap FPS to monitor's refresh rate
end