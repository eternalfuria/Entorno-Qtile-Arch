#!/usr/bin/env bash
# ==========================================================
# RED-HOOD SETUP - bspwm para Arch Linux, Debian y Kali Linux
# Estilo industrial: negro / rojo / blanco
# Uso: bash Setup-bspwm.sh (como usuario normal, no root)
# ==========================================================
set -euo pipefail

if [[ ${EUID} -eq 0 ]]; then
    echo "No ejecutes este script como root; usa tu usuario normal (usa sudo internamente)." >&2
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    echo "Se necesita sudo para instalar paquetes." >&2
    exit 1
fi

CFG="$HOME/.config"
STAMP="$(date +%Y%m%d-%H%M%S)"

backup() {
    if [[ -e "$1" ]]; then
        cp -a -- "$1" "$1.bak.$STAMP"
        echo "Backup: $1.bak.$STAMP"
    fi
}

install_packages() {
    if command -v pacman >/dev/null 2>&1; then
        echo "==> Arch Linux: instalando paquetes"
        sudo pacman -Syu --needed --noconfirm \
            bspwm sxhkd xorg-server xorg-xinit xorg-xrandr \
            picom polybar rofi kitty feh dunst \
            networkmanager network-manager-applet \
            pipewire pipewire-pulse wireplumber pavucontrol \
            brightnessctl maim xclip bluez bluez-utils blueman \
            thunar git curl zsh
        if command -v systemctl >/dev/null 2>&1; then
            sudo systemctl enable NetworkManager.service || true
            sudo systemctl enable bluetooth.service || true
        fi
    elif command -v apt-get >/dev/null 2>&1; then
        echo "==> Debian/Kali: instalando paquetes"
        sudo apt-get update
        sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
            bspwm sxhkd xserver-xorg xinit x11-xserver-utils \
            picom polybar rofi kitty feh dunst \
            network-manager network-manager-gnome \
            pipewire pipewire-pulse wireplumber pavucontrol \
            brightnessctl maim xclip bluez blueman \
            thunar git curl zsh dbus-x11
        if command -v systemctl >/dev/null 2>&1; then
            sudo systemctl enable NetworkManager.service || true
            sudo systemctl enable bluetooth.service || true
        fi
    else
        echo "No se detectó pacman ni apt-get. Distribución no compatible." >&2
        exit 1
    fi
}

install_packages

mkdir -p "$CFG/bspwm" "$CFG/sxhkd" "$CFG/picom" "$CFG/polybar" \
    "$CFG/rofi" "$HOME/Pictures" "$HOME/.local/bin"

# X inicia bspwm; no se reemplaza ningún archivo del sistema.
echo "==> Configurando .xinitrc"
backup "$HOME/.xinitrc"
cat > "$HOME/.xinitrc" <<'EOF'
#!/bin/sh
if [ -d /etc/X11/xinit/xinitrc.d ]; then
    for f in /etc/X11/xinit/xinitrc.d/?*.sh; do
        [ -x "$f" ] && . "$f"
    done
    unset f
fi
exec dbus-launch --exit-with-session bspwm
EOF
chmod +x "$HOME/.xinitrc"

# Configuración principal de bspwm.
echo "==> Configurando bspwm"
backup "$CFG/bspwm/bspwmrc"
cat > "$CFG/bspwm/bspwmrc" <<'EOF'
#!/usr/bin/env sh
bspc monitor -d I II III IV V

bspc config border_width         3
bspc config window_gap           8
bspc config split_ratio          0.52
bspc config borderless_monocle   true
bspc config gapless_monocle      true
bspc config focus_follows_pointer true
bspc config pointer_modifier     mod4
bspc config pointer_action1      move
bspc config pointer_action2      resize_corner

bspc config focused_border_color   '#ff0000'
bspc config active_border_color    '#661111'
bspc config normal_border_color    '#222222'
bspc config presel_feedback_color  '#ff0000'

bspc rule -a Pavucontrol state=floating center=true
bspc rule -a Blueman-manager state=floating center=true
bspc rule -a Nm-connection-editor state=floating center=true

# Servicios de sesión
pgrep -x picom >/dev/null || picom --config "$HOME/.config/picom/picom.conf" &
pgrep -x dunst >/dev/null || dunst &
pgrep -x nm-applet >/dev/null || nm-applet --indicator &
pgrep -x blueman-applet >/dev/null || blueman-applet &

# Fondo opcional: coloca wallpaper.jpg en ~/Pictures
if [ -f "$HOME/Pictures/wallpaper.jpg" ]; then
    feh --bg-fill "$HOME/Pictures/wallpaper.jpg" &
fi

# Barra Polybar
"$HOME/.config/polybar/launch.sh" &
EOF
chmod +x "$CFG/bspwm/bspwmrc"

# Atajos de teclado.
echo "==> Configurando sxhkd"
backup "$CFG/sxhkd/sxhkdrc"
cat > "$CFG/sxhkd/sxhkdrc" <<'EOF'
# Super = tecla Windows
super + Return
    kitty
super + @space
    rofi -show drun
super + {e, f}
    {thunar, firefox}
super + {q, shift + q}
    {bspc node -c, bspc quit}
super + r
    bspc wm -r
super + m
    bspc node -t monocle
super + {t, shift + t, s, f}
    {bspc node -t tiled, bspc node -t pseudo_tiled, bspc node -t floating, bspc node -t fullscreen}
super + {h,j,k,l}
    bspc node -{ south, west, north, east} -focus
super + shift + {h,j,k,l}
    bspc node -{ south, west, north, east} -swap
super + {1-5}
    bspc desktop -f '^{1-5}'
super + shift + {1-5}
    bspc node -d '^{1-5}'
super + {equal, minus}
    bspc node -z {right 20 0, left 20 0}
super + button{1,3}
    bspc pointer -g {move,resize_corner}
Print
    maim "$HOME/Pictures/screenshot-$(date +%Y%m%d-%H%M%S).png"
XF86AudioRaiseVolume
    wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+
XF86AudioLowerVolume
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-
XF86AudioMute
    wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle
XF86MonBrightnessUp
    brightnessctl set 10%+
XF86MonBrightnessDown
    brightnessctl set 10%-
EOF

# Picom: sombras ligeras y opacidad para terminal.
echo "==> Configurando Picom"
backup "$CFG/picom/picom.conf"
cat > "$CFG/picom/picom.conf" <<'EOF'
backend = "xrender";
vsync = true;
shadow = true;
shadow-radius = 8;
shadow-offset-x = -5;
shadow-offset-y = -5;
shadow-color = "#000000";
fading = true;
fade-delta = 4;
active-opacity = 1.0;
inactive-opacity = 1.0;
frame-opacity = 1.0;
opacity-rule = [ "92:class_g = 'kitty'" ];
EOF

# Polybar minimalista rojo/negro.
echo "==> Configurando Polybar"
backup "$CFG/polybar/config.ini"
cat > "$CFG/polybar/config.ini" <<'EOF'
[colors]
bg = #0a0a0a
fg = #f2f2f2
red = #ff0000
muted = #777777

[bar/main]
width = 100%
height = 26
background = ${colors.bg}
foreground = ${colors.fg}
line-size = 2
line-color = ${colors.red}
border-size = 0
padding-left = 1
padding-right = 1
module-margin = 1
font-0 = monospace:size=10;2
modules-left = bspwm
modules-center = xwindow
modules-right = pulseaudio memory cpu date

[module/bspwm]
type = internal/bspwm
label-focused = %name%
label-focused-foreground = ${colors.red}
label-focused-padding = 1
label-occupied = %name%
label-occupied-foreground = ${colors.fg}
label-occupied-padding = 1
label-empty = %name%
label-empty-foreground = ${colors.muted}
label-empty-padding = 1
label-urgent = %name%
label-urgent-foreground = ${colors.bg}
label-urgent-background = ${colors.red}
label-urgent-padding = 1

[module/xwindow]
type = internal/xwindow
label = %title:0:50:...%
label-empty = Red-Hood
label-foreground = ${colors.fg}

[module/pulseaudio]
type = internal/pulseaudio
format-volume = <label-volume>
label-volume = VOL %percentage%%
label-muted = VOL mute
label-muted-foreground = ${colors.muted}

[module/memory]
type = internal/memory
interval = 3
label = RAM %percentage_used%%

[module/cpu]
type = internal/cpu
interval = 3
label = CPU %percentage%%

[module/date]
type = internal/date
interval = 60
date = %Y-%m-%d
 time = %H:%M
label = %date% %time%
EOF
cat > "$CFG/polybar/launch.sh" <<'EOF'
#!/usr/bin/env bash
pkill -x polybar 2>/dev/null || true
while pgrep -x polybar >/dev/null; do sleep 0.2; done
polybar main -c "$HOME/.config/polybar/config.ini" &
EOF
chmod +x "$CFG/polybar/launch.sh"

# Rofi: paleta industrial.
echo "==> Configurando Rofi"
backup "$CFG/rofi/config.rasi"
cat > "$CFG/rofi/config.rasi" <<'EOF'
configuration {
    modi: "drun,run,window";
    show-icons: true;
    font: "monospace 11";
    display-drun: "APPS";
    display-run: "RUN";
    display-window: "WINDOWS";
}
* {
    background: #0a0a0aee;
    foreground: #f2f2f2;
    selected: #ff0000;
    active: #661111;
    urgent: #ff0000;
}
window {
    width: 40%;
    border: 3px;
    border-color: @selected;
    background-color: @background;
}
mainbox { padding: 12px; }
inputbar { padding: 8px; border: 1px; border-color: @selected; }
listview { lines: 8; columns: 1; padding: 8px 0; }
element { padding: 8px; }
element selected { background-color: @selected; text-color: #0a0a0a; }
EOF

echo "==> Configurando inicio automático de sxhkd"
mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/start-bspwm-session" <<'EOF'
#!/usr/bin/env sh
pgrep -x sxhkd >/dev/null || sxhkd &
exec bspwm
EOF
chmod +x "$HOME/.local/bin/start-bspwm-session"

echo
echo "Instalación y configuración listas."
echo "Inicia bspwm desde tu gestor de sesiones o ejecuta startx."
echo "Fondo opcional: guarda una imagen como ~/Pictures/wallpaper.jpg."
echo "Se conservaron copias de seguridad con el sufijo .bak.$STAMP."
