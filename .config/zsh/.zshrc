# Ruta de instalación de tu Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"

# Tema requerido como base de la estructura
ZSH_THEME="robbyrussell"

# Lista de plugins habilitados oficialmente en Oh My Zsh
plugins=(
    git
    zsh-autosuggestions
    zsh-syntax-highlighting
)

# Cargar el núcleo de Oh My Zsh
source "$ZSH/oh-my-zsh.sh"

PROMPT='%F{cyan} %f%F{white}┌─%f%F{blue}%n%f%F{white}@%f%F{red}Red-Hood%f %F{white}%~%f
%F{white}  └─%f%F{196}❯%f '

# ==========================================
# CONFIGURACIÓN SIN RASTRO (MÁXIMA PRIVACIDAD)
# ==========================================
# No guarda nada en el disco al cerrar la terminal
export HISTFILE=/dev/null
export HISTSIZE=100
export SAVEHIST=0

# No escribe duplicados ni comandos con espacio antes
setopt HIST_IGNORE_SPACE
setopt HIST_IGNORE_ALL_DUPS
