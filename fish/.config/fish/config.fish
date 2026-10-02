source /usr/share/cachyos-fish-config/cachyos-config.fish
alias btop="btop --force-utf"
alias cd="z"
# alias docker="podman"
alias ls="lsd"
alias fastfetch="fastfetch --logo ~/.config/fastfetch/logo.txt --logo-type auto"
alias redis-cli=redis.cli
# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

string match -q "$TERM_PROGRAM" kiro and . (kiro --locate-shell-integration-path fish)
fish_add_path ~/Android/sdk
fish_add_path ~/Android/sdk/cmdline-tools/latest/bin
fish_add_path ~/Android/sdk/platform-tools
fish_add_path ~/Android/sdk/emulator

set -x TERM xterm-256color
# zoxide init fish | source
starship init fish | source
thefuck --alias | source
fish_config theme choose Matugen

function __zoxide_cd_internal --description 'Internal cd for zoxide (fish 4 embedded-functions workaround)'
    set -l MAX_DIR_HIST 25
    if status is-command-substitution
        builtin cd $argv
        return $status
    end
    set -l previous $PWD
    if test "$argv" = -
        if test "$__fish_cd_direction" = next
            nextd
        else
            prevd
        end
        return $status
    end
    builtin cd $argv
    set -l cd_status $status
    if test $cd_status -eq 0 -a "$PWD" != "$previous"
        set -q dirprev; or set -l dirprev
        set -q dirprev[$MAX_DIR_HIST]; and set -e dirprev[1]
        set -U -q dirprev; and set -U -a dirprev $previous; or set -g -a dirprev $previous
        set -U -q dirnext; and set -U -e dirnext; or set -e dirnext
        set -U -q __fish_cd_direction; and set -U __fish_cd_direction prev; or set -g __fish_cd_direction prev
    end
    return $cd_status
end

zoxide init fish | source

# opencode
fish_add_path /home/nokia3310/.opencode/bin


# >>> grok installer >>>
fish_add_path $HOME/.grok/bin
# <<< grok installer <<<
