#!/usr/bin/env bash
# Install tunnelhost and its short name, th.
#
#   ./install.sh [folder]
#
# Links bin/tunnelhost into a folder on your PATH (default: ~/.local/bin,
# or ~/bin if only that one is on your PATH). The links point into this
# repository, so "git pull" updates the installed command.

set -euo pipefail

repo=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
src="$repo/bin/tunnelhost"

on_path() { case ":$PATH:" in *":$1:"*) return 0 ;; *) return 1 ;; esac; }

if [ $# -ge 1 ]; then
    dest=$1
elif on_path "$HOME/.local/bin"; then
    dest="$HOME/.local/bin"
elif on_path "$HOME/bin"; then
    dest="$HOME/bin"
else
    dest="$HOME/.local/bin"
fi

mkdir -p "$dest"
chmod +x "$src"

for name in tunnelhost th; do
    target="$dest/$name"
    if [ -e "$target" ] && [ ! -L "$target" ]; then
        echo "install: $target exists and is not a link. Remove it first." >&2
        exit 1
    fi
    ln -sfn "$src" "$target"
    echo "Linked $target -> $src"
done

if ! on_path "$dest"; then
    echo
    echo "$dest is not on your PATH. Add this line to your shell profile:"
    echo "  export PATH=\"$dest:\$PATH\""
fi

cat <<EOF

Done. Try: th --help

Optional, for zsh: complete server names after th, as for ssh.
Add this line to ~/.zshrc:
  compdef th=ssh tunnelhost=ssh
EOF
