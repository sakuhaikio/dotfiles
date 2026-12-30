#!/usr/bin/env bash

bashrc="$HOME/.bashrc"

touch "$bashrc"

add_block() {
    local comment="$1"
    local block="$2"

    if ! grep -Fxq -- "# $comment" "$bashrc"; then
        printf '\n# %s\n%s\n' "$comment" "$block" >> "$bashrc"
        echo "Added: $comment"
    fi
}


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

# IMPORTANT: Keep this block last so that all shell
# initialization is completed before starting tmux.
# Do not use exec, so Bash remains available if tmux
# exits or fails to start.
add_block "Automatically start tmux" \
    'if [[ $- == *i* && -z "$TMUX" && -t 0 && -t 1 ]] &&
    command -v tmux >/dev/null 2>&1; then
    tmux new-session -A -s terminal
    printf "tmux exited with code: %s\n" "$?"
fi'
