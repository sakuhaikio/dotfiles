# =============================================================================
# Navigation
# =============================================================================

cdf() {
    local dir
    dir=$($FIND --type d "$@" | fzf) || return
    cd "$dir"
}


# =============================================================================
# Vim
# =============================================================================

vimf() {
    local file
    file=$($FIND --type f --hidden --exclude build --exclude .git "$@" | fzf) || return
    vim "$file"
}

# =============================================================================
# Search
# =============================================================================

fdf() {
    ($FIND --type f "$@" | fzf) || return
}

#################

rmzone() {
    $FIND 'Zone.Identifier' -x rm
}

# =============================================================================
# Build & Run
# =============================================================================

# Execute and save project-specific commands.
# Use 'run --help' for usage information.
RUN_HELP=$(cat <<'EOF'
Usage: run [OPTION]

Execute a saved project-specific command.
Use --edit to create or modify the command.

Commands are saved separately for each Git repository.
Outside Git repositories, the current directory is used.

Options:
  -h, --help     Show this help message
  --show         Show the saved command
  --clear        Remove the saved command
  -e, --edit     Edit or create the saved command
EOF
)

run() {
    local project file id
    local storage="$HOME/.local/state/run"

    project=$(git rev-parse --show-toplevel 2>/dev/null) || project="$PWD"

    id=$(printf '%s' "$project" | sha256sum)
    id=${id%% *}

    file="$storage/$id"

    case "$1" in
        --show)
            if [[ ! -s "$file" ]]; then
                echo "run: no saved command for $project" >&2
                return 1
            fi

            cat "$file"
            return
            ;;

        --clear)
            if [[ ! -f "$file" ]]; then
                echo "run: no saved command for $project" >&2
                return 1
            fi

            rm -- "$file"
            return
            ;;

        -h|--help)
            printf '%s\n' "$RUN_HELP"
            return 0
            ;;

        -e|--edit)
            mkdir -p "$storage" || return 1

            vim "$file"
            local status=$?

            if [[ -f "$file" && ! -s "$file" ]]; then
                rm -- "$file" || return 1
            fi

            return "$status"
            ;;

        --*)
            echo "run: unknown option: $1" >&2
            return 1
            ;;
    esac

    # Any non-flag arguments are not allowed
    if (( $# > 0 )); then
        echo "run: unexpected arguments: $1" >&2
        echo "run: use --edit to set or edit the command" >&2
        return 1
    fi

    if [[ ! -s "$file" ]]; then
        echo "run: no saved command for $project" >&2
        return 1
    fi

    (
        cd "$project" || exit 1
        bash "$file"
    )
}


tsf() {
    if [[ -n "$TMUX" ]]; then
        tmux display-popup -E -w 100% -h 35% -y 100% \
            "tmux list-sessions -F '#{session_name}' |
             fzf --layout=default --border=none --info=inline |
             xargs -r tmux switch-client -t"
    else
        local session

        session=$(tmux list-sessions -F '#{session_name}' |
                  fzf --layout=default) || return

        [[ -n "$session" ]] &&
            tmux attach-session -t "$session"
    fi
}

tnew() {
    local args=(-c "$HOME")

    if [[ -n "$1" ]]; then
        args+=(-s "$1")
    fi

    if [[ -z "$TMUX" ]]; then
        tmux new-session -A "${args[@]}"
    else
        local session

        session=$(tmux new-session -d -P -F '#{session_id}' "${args[@]}") &&
            tmux switch-client -t "$session"
    fi
}

troot() {
    if [[ -z "$TMUX" ]]; then
        echo "Error: Not inside tmux" >&2
        return 1
    fi

    tmux set-option @project_root "$PWD"
}
