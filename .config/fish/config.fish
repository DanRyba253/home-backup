if status is-interactive
    # Commands to run in interactive sessions can go here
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

set -q GHCUP_INSTALL_BASE_PREFIX[1]; or set GHCUP_INSTALL_BASE_PREFIX $HOME ; set -gx PATH $HOME/.local/bin $HOME/.cabal/bin /home/$USER/.ghcup/bin $PATH # ghcup-env

fish_add_path -a $HOME/.local/share/zvm/bin

set -gx LANG en_US.utf-8

set -gx LIBVA_DRIVER_NAME nvidia
set -gx __GLX_VENDOR_LIBRARY_NAME nvidia
set -gx AQ_DRM_DEVICES /dev/dri/card1:/dev/dri/card0
set -gx QT_QPA_PLATFORMTHEME qt6ct

zoxide init --cmd cd fish | source
