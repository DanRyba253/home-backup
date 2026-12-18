export PATH=$HOME/.local/share/zvm/bin:$HOME/.local/bin:/usr/local/bin:$PATH
export ZSH="$HOME/.oh-my-zsh"
zstyle ':omz:update' mode disabled
ZSH_THEME=""
DISABLE_MAGIC_FUNCTIONS="true"
ZOXIDE_CMD_OVERRIDE="cd"
ZSH_SYSTEM_CLIPBOARD_METHOD='wlc'
plugins=(zoxide zsh-autosuggestions starship zsh-syntax-highlighting zsh-system-clipboard)
typeset -A ZSH_HIGHLIGHT_STYLES
ZSH_HIGHLIGHT_STYLES[path]='fg=cyan,underline'
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=#cba6f7'
ZSH_HIGHLIGHT_STYLES[alias]='fg=white'
ZSH_HIGHLIGHT_STYLES[suffix-alias]='fg=white'
ZSH_HIGHLIGHT_STYLES[global-alias]='fg=white'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=white'
ZSH_HIGHLIGHT_STYLES[function]='fg=white'
ZSH_HIGHLIGHT_STYLES[command]='fg=white'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=white'
ZSH_HIGHLIGHT_STYLES[commandseparator]='fg=blue'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=cyan'
ZSH_HIGHLIGHT_STYLES[command-substitution-delimiter]='fg=blue'
ZSH_HIGHLIGHT_STYLES[process-substitution-delimiter]='fg=blue'
ZSH_HIGHLIGHT_STYLES[arithmetic-expansion]='fg=blue'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument-delimiter]='fg=blue'
ZSH_HIGHLIGHT_STYLES[redirection]='fg=blue'
ZSH_HIGHLIGHT_STYLES[arg0]='fg=white'
source $ZSH/oh-my-zsh.sh
export LANG=en_US.UTF-8
if [[ -n $SSH_CONNECTION ]]; then
    export EDITOR='vim'
else
    export EDITOR='nvim'
fi
export PAGER='nvim +Man!'
export LIBVA_DRIVER_NAME='nvidia'
export __NV_PRIME_RENDER_OFFLOAD=1
export AQ_DRM_DEVICES='/dev/dri/card1:/dev/dri/card0'
export QT_QPA_PLATFORMTHEME='qt6ct'
export VISUAL=nvim
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey -M vicmd 'vv' edit-command-line
bindkey -v
if [[ $(tty) == /dev/tty1 ]]; then
    niri-session
fi
alias trash='gio trash'
alias trash-empty='gio trash --empty'
alias trash-list='gio trash --list'
alias pkgs-diff='diff $HOME/.local/share/pacman-pkgs <(pkgs)'
alias pkgs-sync='pkgs > .local/share/pacman-pkgs'
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=* m:{a-zA-Z}={A-Za-z}'
trash-restore() {
    local i
    for (( i = 1; i <= $#; i++ )); do
        argv[i]="trash:///${argv[i]}"
    done
    gio trash --restore "${argv[@]}"
}
umu() {
    PROTONPATH=GE-Proton umu-run "$@"
}
heidi() {
    GTK2_RC_FILES=/usr/share/themes/Breeze/gtk-2.0/gtkrc GTK_DATA_PREFIX= heidisql "$@"
}
y() {
    local tmp cwd; tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    command yazi "$@" --cwd-file="$tmp"
    IFS= read -r -d '' cwd < "$tmp"
    [ "$cwd" != "$PWD" ] && [ -d "$cwd" ] && builtin cd -- "$cwd" || builtin true
    command rm -f -- "$tmp"
}

