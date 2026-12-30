#!/usr/bin/env bash

set -e

script_dir="$(cd "$(dirname "$0")" && pwd)"

components=(
    git
    bash
    readline
    tmux
    scripts
)

for component in "${components[@]}"; do
    echo
    echo "=== Installing $component ==="

    bash "$script_dir/$component/install.sh"
done

echo
echo "All dotfiles installed successfully."
