
#!/usr/bin/env bash

set -e

script_dir="$(cd "$(dirname "$0")" && pwd)"
bashrc="$HOME/.bashrc"

install_dotfiles() {
    ln -sfT "$script_dir/.bash_aliases"   "$HOME/.bash_aliases"
    ln -sfT "$script_dir/.bash_exports"   "$HOME/.bash_exports"
    ln -sfT "$script_dir/.bash_functions" "$HOME/.bash_functions"
    ln -sfT "$script_dir/.bash_plugins"   "$HOME/.bash_plugins"
}

add_block() {
    local comment="$1"
    local block="$2"

    if ! grep -Fxq -- "# $comment" "$bashrc"; then
        printf '\n# %s\n%s\n' "$comment" "$block" >> "$bashrc"
        echo "Added: $comment"
    fi
}

setup_bashrc() {
    touch "$bashrc"

    add_block "Load user exports" \
        '[ -f ~/.bash_exports ] && source ~/.bash_exports'

    add_block "Load user functions" \
        '[ -f ~/.bash_functions ] && source ~/.bash_functions'

    add_block "Load plugins" \
        '[ -f ~/.bash_plugins ] && source ~/.bash_plugins'

    add_block "Disable command completion on empty prompt" \
        'shopt -s no_empty_cmd_completion'

    # WSL integration
    if grep -qi microsoft /proc/sys/kernel/osrelease 2>/dev/null; then
        add_block "WSL integration" \
            'PROMPT_COMMAND=${PROMPT_COMMAND:+"$PROMPT_COMMAND; "}'\''printf "\e]9;9;%s\e\\" "$(wslpath -w "$PWD")"'\'''
    fi

    # IMPORTANT: This block must always be the last block
    # in .bashrc, because tmux blocks further shell
    # initialization until it exits or detaches.
    # Do not use exec, so Bash remains available if tmux
    # exits or fails to start.
    add_block "Automatically start tmux" \
    'if [[ $- == *i* && -z "$TMUX" && -t 0 && -t 1 ]] &&
    command -v tmux >/dev/null 2>&1; then
    tmux new-session -A -s terminal
    printf "tmux exited with code: %s\n" "$?"
fi'
}

install_dotfiles
setup_bashrc

echo "Bash dotfiles installed."

