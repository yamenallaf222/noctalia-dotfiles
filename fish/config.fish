source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting: animated CachyOS logo (any key skips)
function fish_greeting
    ~/.local/bin/cachyfetch
end


# Added by Antigravity CLI installer
set -gx PATH "/home/yamen/.local/bin" $PATH
