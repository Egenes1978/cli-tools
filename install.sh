#!/usr/bin/env bash
set -e

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASHRC="$HOME/.bashrc"
MARKER="# >>> cli-tools >>>"

chmod +x "$REPO_DIR"/functions/*.sh 2>/dev/null || true
chmod +x "$REPO_DIR"/bin/* 2>/dev/null || true

if grep -Fq "$MARKER" "$BASHRC"; then
    echo "cli-tools is already configured in $BASHRC."
else
    printf '\n%s\nexport PATH="%s/bin:$PATH"\nfor f in "%s"/functions/*.sh; do\n    [ -r "$f" ] && source "$f"\ndone\n# <<< cli-tools <<<\n' "$MARKER" "$REPO_DIR" "$REPO_DIR" >> "$BASHRC"
    echo "Installation complete: updated $BASHRC."
fi
