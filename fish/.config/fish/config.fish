source /usr/share/cachyos-fish-config/cachyos-config.fish
alias btop="btop --force-utf"
alias cd="z"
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
zoxide init fish | source
starship init fish | source
thefuck --alias | source
fish_config theme choose Matugen
