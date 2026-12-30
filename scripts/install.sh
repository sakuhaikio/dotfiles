#!/usr/bin/env bash

set -e

script_dir="$(cd "$(dirname "$0")" && pwd)"
bin_dir="$HOME/.local/bin"

mkdir -p "$bin_dir"

for script in "$script_dir"/bin/*; do
    [[ -f "$script" && -x "$script" ]] || continue

    ln -sfT "$script" "$bin_dir/$(basename "$script")"

    echo "Installed: $(basename "$script")"
done

echo "Scripts installed."
