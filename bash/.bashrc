#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Enable bash completion
if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
fi

alias grep='grep --color=auto'
alias chafa-ascii='chafa --format symbols --symbols ascii --colors none -s 60x20'
alias chafa-block='chafa --format symbols --symbols block -s 60x20'

# Image preview with fzf and chafa
alias fimg='fd -e png -e jpg -e jpeg -e gif -e webp -e bmp | fzf --preview "chafa {}"'

# Pro tip aliases - chain commands together
alias fcpp='fd -e cpp -e hpp | fzf | xargs bat'           # Find and view C++ files
alias ftodo='rg -l "TODO" | fzf | xargs nvim'              # Find and edit TODOs
alias fmd='fd -e md | fzf'                                 # Find markdown files
alias screenoff='hyprctl dispatch dpms off'
alias ffunc='rg "^function" | fzf | cut -d: -f1 | xargs bat'  # Find function definitions

# eza aliases (modern ls replacement)
alias ls='eza --icons -I "CLAUDE.md|.claude*"'
alias ll='eza -la --icons --git -I "CLAUDE.md|.claude*"'
alias lt='eza -T --icons --git-ignore'
alias la='eza -a --icons'
PS1='[\u@\h \W]\$ '
eval "$(starship init bash)"

# SSH agent
if [ -z "$SSH_AUTH_SOCK" ]; then
    eval "$(ssh-agent -s)" > /dev/null
fi
if [ -f ~/.ssh/id_ed25519 ]; then
    ssh-add ~/.ssh/id_ed25519 2>/dev/null
fi

# Terminal greeting
fastfetch

# fzf - fuzzy finder
eval "$(fzf --bash)"

# fzf Nord theme
export FZF_DEFAULT_OPTS="--color=bg+:#3B4252,bg:#2E3440,spinner:#81A1C1,hl:#A3BE8C \
--color=fg:#D8DEE9,header:#A3BE8C,info:#EBCB8B,pointer:#88C0D0 \
--color=marker:#88C0D0,fg+:#ECEFF4,prompt:#88C0D0,hl+:#A3BE8C \
--color=border:#4C566A"

# zoxide - smarter cd (replaces cd command)
eval "$(zoxide init bash --cmd cd)"

#export PATH="$HOME/.local/bin:$PATH"
. "$HOME/.cargo/env"
export PATH="$HOME/.cargo/bin:$PATH"
# STM32CubeCLI (cube), where installed
[ -d "$HOME/.local/stm32cube/bin" ] && export PATH="$HOME/.local/stm32cube/bin:$PATH"

# t [name] -- tmux session named after the current folder (or "name"): create it,
# or go back to it if it's running. Bash port of t() in zsh/.zshrc.
t() {
    command -v tmux >/dev/null 2>&1 || { echo "t: tmux is not installed" >&2; return 1; }
    local name="${1:-${PWD##*/}}"
    name="${name//[.:]/_}"
    if [ -n "$TMUX" ]; then
        tmux has-session -t "=$name" 2>/dev/null || tmux new-session -d -s "$name" -c "$PWD"
        tmux switch-client -t "=$name"
    else
        tmux new-session -A -s "$name" -c "$PWD"
    fi
}
# Tab-complete existing session names.
_t() { mapfile -t COMPREPLY < <(compgen -W "$(tmux list-sessions -F '#S' 2>/dev/null)" -- "${COMP_WORDS[COMP_CWORD]}"); }
complete -F _t t
