source /usr/share/cachyos-fish-config/cachyos-config.fish

# Load our clipboard function over the copy function defined by CachyOS.
source "$__fish_config_dir/functions/copy.fish"

# no greeting: go straight to the prompt (overrides the CachyOS fastfetch one)
function fish_greeting
end

## --- Custom tools (guarded so a missing binary never breaks the shell) ---
set -gx EDITOR nvim
set -gx VISUAL nvim

# bat as cat
if type -q bat
    alias cat='bat --paging=never'
    alias catp='bat'
    set -gx BAT_THEME ansi
end

# eza: ls family and tree
if type -q eza
    set -l e 'eza --color=always --group-directories-first --icons=always'
    alias ls="$e"
    alias la="$e -a"
    alias ll="$e -l --git"
    alias lla="$e -la --git"
    alias lt="$e -T --level=2"
    alias tree="$e -T"
end

alias v='nvim'
alias vi='nvim'
alias vim='nvim'

type -q mise;     and mise activate fish | source
type -q zoxide;   and zoxide init fish | source             # z, zi
type -q zoxide;   and zoxide init fish --cmd cd | source     # cd, cdi (smart cd)
type -q starship; and starship init fish | source

# bun
set --export BUN_INSTALL "$HOME/.bun"
set --export PATH $BUN_INSTALL/bin $PATH

# Go install executables
fish_add_path --path "$HOME/.go/bin"
