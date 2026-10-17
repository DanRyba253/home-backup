if status is-interactive
    set -U fish_greeting
    fish_vi_key_bindings
    if test (tty) = "/dev/tty1"
        niri-session
    end
end

alias 'trash' 'gio trash'
function trash-restore
    for i in (seq (count $argv))
        set argv[$i] "trash:///"$argv[$i]
    end
    gio trash --restore $argv
end
alias 'trash-empty' 'gio trash --empty'
alias 'trash-list' 'gio trash --list'

function y
	set tmp (mktemp -t "yazi-cwd.XXXXXX")
	command yazi $argv --cwd-file="$tmp"
	if read -z cwd < "$tmp"; and [ "$cwd" != "$PWD" ]; and test -d "$cwd"
		builtin cd -- "$cwd"
	end
	rm -f -- "$tmp"
end

set -gx EDITOR nvim
set -gx MANPAGER 'nvim +Man!'
set -gx LIBVA_DRIVER_NAME nvidia
set -gx __NV_PRIME_RENDER_OFFLOAD 1
set -gx __GLX_VENDOR_LIBRARY_NAME nvidia /usr/bin/zen-browser
set -gx AQ_DRM_DEVICES /dev/dri/card1:/dev/dri/card0
set -gx QT_QPA_PLATFORMTHEME qt6ct

fish_add_path -a $HOME/.local/bin
fish_add_path -a $HOME/.local/share/zvm/bin
fish_add_path -a $HOME/.local/bin/odin
fish_add_path -a $HOME/.local/bin/ols

function umu
    begin
        set -lx PROTONPATH GE-Proton
        umu-run $argv
    end
end

alias 'heidi' 'GTK2_RC_FILES=/usr/share/themes/Breeze/gtk-2.0/gtkrc GTK_DATA_PREFIX= heidisql'

zoxide init --cmd cd fish | source
