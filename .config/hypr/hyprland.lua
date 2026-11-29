-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --
-- CONFIGURACIÓN FUSIONADA DE HYPRLAND (LUA)              --
-- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- -- --

------------------
---- MONITORS ----
------------------

-- Configuración multimonitor optimizada
hl.monitor({ output = "eDP-1",     mode = "1920x1085@60",  position = "0x0",    scale = 1 })
hl.monitor({ output = "HDMI-A-1",  mode = "2560x1440@144", position = "1920x0", scale = 1 })
hl.monitor({ output = "",          mode = "preferred",     position = "auto",   scale = 1 })


---------------------
---- MY PROGRAMS ----
---------------------

local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "hyprlauncher"


-------------------
---- AUTOSTART ----
-------------------

-- Procesos de fondo esenciales heredados de tu config clásica
hl.on("hyprland.start", function ()
hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
hl.exec_cmd("udiskie &")
hl.exec_cmd("waybar &")
hl.exec_cmd("nm-applet --focused &")
hl.exec_cmd("blueman-applet &")
hl.exec_cmd("mako &")
hl.exec_cmd("sleep 1 && swaybg -i ~/Pictures/wallpaper.jpg -m fill")
end)


-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------

hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")


-----------------------
---- LOOK AND FEEL ----
-----------------------

hl.config({
    general = {
        -- Estilo visual: Mosaico Industrial Puro
        gaps_in     = 1,
        gaps_out    = 1,
        border_size = 3,

        col = {
            active_border   = "rgb(ff0000)", -- Rojo puro industrial
            inactive_border = "rgb(222222)",
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding       = 0, -- Bordes completamente rectos
        rounding_power = 2,

        active_opacity   = 1.0,
        inactive_opacity = 1.0,

        shadow = {
            enabled = false, -- Sin sombras para mantener el look limpio e industrial
        },

        blur = {
            enabled  = true,
          size     = 3,
          passes   = 1,
          vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
    },

    misc = {
        force_default_wallpaper  = 0,
            disable_hyprland_logo    = false,
          disable_watchdog_warning = true, -- Desactivar alertas molestas
    },
})

-- Curvas de animación (Mezcla de rendimiento fluido)
hl.curve("myBezier",     { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05}  } })
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("linear",       { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })

hl.animation({ leaf = "windows",    enabled = true, speed = 5,  bezier = "myBezier", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5,  bezier = "default",  style = "slide" })
hl.animation({ leaf = "border",     enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "fade",       enabled = true, speed = 5,  bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 4,  bezier = "default",  style = "slide" })


---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"

-- Aplicaciones y Sistema
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",      hl.dsp.window.close())
hl.bind(mainMod .. " + M",      hl.dsp.exit())
hl.bind(mainMod .. " + D",      hl.dsp.exec_cmd("fuzzel"))
hl.bind(mainMod .. " + F",      hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + B",      hl.dsp.exec_cmd("librewolf"))
hl.bind(mainMod .. " + K",      hl.dsp.exec_cmd("kate"))
hl.bind(mainMod .. " + H",      hl.dsp.exec_cmd("hyprlock"))

-- Gestión de Foco de Ventanas
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Movimiento de Ventanas Activas
hl.bind(mainMod .. " + SHIFT + left",  hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.move({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + up",    hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + down",  hl.dsp.window.move({ direction = "down" }))

-- Generación dinámica de escritorios (Workspaces 1 al 5 mapeados)
for i = 1, 5 do
    hl.bind(mainMod .. " + " .. i,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
    end

    -- Interacción con Ratón
    hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
    hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

    -- Controles Multimedia Avanzados (Volumen de 2% en 2% para tu equipo HiFi)
    hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-volume -l 1.00 @DEFAULT_AUDIO_SINK@ 2%+"), { locked = true, repeating = true })
    hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-"),      { locked = true, repeating = true })
    hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set +10%"),                         { locked = true, repeating = true })
    hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 10%-"),                         { locked = true, repeating = true })


    --------------------------------
    ---- WINDOWS AND WORKSPACES ----
    --------------------------------

    -- Regla universal para forzar comportamiento flotante, tamaño y centrado
    hl.window_rule({
        match  = { class = ".*" }, -- Coincide con cualquier clase de ventana
        float  = true,             -- Fuerza el comportamiento flotante
        size   = "950 525",        -- Define el tamaño inicial (puedes pasarlo como string "ancho alto")
    center = true,             -- Centra la ventana en el monitor
    })
