#!/bin/bash

# 1. Crear las carpetas de usuario necesarias
echo "--- Creando estructura de carpetas ---"
mkdir -p ~/Pictures ~/.config/qtile ~/.config/picom

# 2. Asegurar que feh esté instalado para la función aleatoria
echo "--- Instalando paquetes ---"
sudo pacman -Syu --noconfirm \
    kate btop htop cmatrix rofi ranger nautilus nmap hydra aircrack-ng feh \
    qtile python-psutil xorg-server xorg-xinit picom alacritty \
    network-manager-applet ttf-dejavu ttf-liberation alsa-utils

# 3. Crear el archivo de arranque .xinitrc
echo "--- Configurando .xinitrc ---"
cat << 'EOF' > ~/.xinitrc
#!/bin/sh
localectl set-x11-keymap es

if [ -d /etc/X11/xinit/xinitrc.d ]; then
  for f in /etc/X11/xinit/xinitrc.d/?*.sh ; do
    [ -x "$f" ] && . "$f"
  done
  unset f
fi

exec qtile start
EOF
chmod +x ~/.xinitrc

# 4. Crear configuración de Picom (Opacidad para Alacritty)
echo "--- Configurando Picom ---"
cat << 'EOF' > ~/.config/picom/picom.conf
backend = "xrender";
vsync = true;
shadow = true;
fading = true;
fade-delta = 4;

opacity-rule = [
    "75:class_g = 'Alacritty'"
];
EOF

# 5. Crear script de autostart (MODIFICADO CON FEH ALEATORIO)
echo "--- Creando autostart.sh ---"
cat << 'EOF' > ~/.config/qtile/autostart.sh
#!/bin/bash
sleep 2
picom -b &
nm-applet &

# Selecciona una imagen al azar de la carpeta Pictures y la ajusta a la pantalla
feh --bg-fill --randomize ~/Pictures/* &
EOF
chmod +x ~/.config/qtile/autostart.sh

# 6. Crear configuración de Qtile (Grupos redondos centrados, sin wallpaper nativo)
echo "--- Configurando Qtile ---"
cat << 'EOF' > ~/.config/qtile/config.py
from libqtile import layout, bar, widget, hook
from libqtile.config import Key, Group, Screen
from libqtile.lazy import lazy
import subprocess
import os

mod = "mod4"

keys = [
    # Aplicaciones y sistema
    Key([mod], "Return", lazy.spawn("alacritty"), desc="Terminal"),
    Key([mod], "r", lazy.spawn("rofi -show drun"), desc="Lanzar Rofi"),
    Key([mod], "e", lazy.spawn("nautilus"), desc="Explorador"),
    Key([mod], "k", lazy.spawn("kate"), desc="Kate"),
    Key([mod], "w", lazy.window.kill(), desc="Cerrar ventana"),
    Key([mod, "control"], "r", lazy.reload_config(), desc="Recargar config"),
    Key([mod, "control"], "q", lazy.shutdown(), desc="Cerrar Qtile"),

    # Control de volumen universal (ALSA)
    Key([], "XF86AudioRaiseVolume", lazy.spawn("amixer set Master 5%+"), desc="Subir Volumen"),
    Key([], "XF86AudioLowerVolume", lazy.spawn("amixer set Master 5%-"), desc="Bajar Volumen"),
    Key([], "XF86AudioMute", lazy.spawn("amixer set Master toggle"), desc="Mutear Audio"),
]

# Grupos redondos universales
groups = [
    Group("1", label="●"),
    Group("2", label="○"),
    Group("3", label="○"),
    Group("4", label="○"),
    Group("5", label="○"),
    Group("6", label="○"),
    Group("7", label="○"),
    Group("8", label="○"),
    Group("9", label="○"),
]

for i in groups:
    keys.extend([
        Key([mod], i.name, lazy.group[i.name].toscreen(), desc=f"Ir al grupo {i.name}"),
        Key([mod, "shift"], i.name, lazy.window.togroup(i.name), desc=f"Mover ventana al grupo {i.name}"),
    ])

layouts = [
    layout.MonadTall(border_focus="#ffffff", border_normal="#222222", border_width=2, margin=8),
    layout.Max(),
]

# Barra superior con los grupos perfectamente centrados (Limpiado el wallpaper nativo)
screens = [
    Screen(
        top=bar.Bar(
            [
                # Bloque Izquierdo: Nombre de ventana activa
                widget.WindowName(foreground="#888888", font="sans", fontsize=11),
                
                # Primer espaciador dinámico
                widget.Spacer(),
                
                # Bloque Central: Los círculos de los Workspaces
                widget.GroupBox(
                    font="sans",
                    fontsize=12,
                    margin_y=3,
                    margin_x=2,
                    padding_y=4,
                    padding_x=6,
                    borderwidth=1,
                    active="#ffffff",          
                    inactive="#555555",        
                    rounded=False,
                    highlight_method="text",   
                    this_current_screen_border="#ffffff", 
                    disable_drag=True          
                ),
                
                # Segundo espaciador dinámico
                widget.Spacer(),
                
                # Bloque Derecho: Iconos del sistema y reloj
                widget.Systray(),
                widget.Spacer(length=15),
                widget.Clock(format='%Y-%m-%d %a %I:%M %p', foreground="#ffffff", font="sans bold", fontsize=11),
            ],
            26,
            background="#000000", 
        )
    )
]

# Hook de autostart
@hook.subscribe.startup_once
def autostart():
    script = os.path.expanduser('~/.config/qtile/autostart.sh')
    subprocess.Popen([script])
EOF

echo "--- Reconfiguración completada con éxito ---"
echo "Todo listo. Recuerda meter varias imágenes dentro de tu carpeta '~/Pictures' para que feh elija una al azar."
