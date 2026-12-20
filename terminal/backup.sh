#!/usr/bin/env bash
# Timestamped backup of the terminal/editor configs created in this setup.
#
# Usage:
#   ./backup.sh
#   BACKUP_DIR=/path/to/backups ./backup.sh
#
# Restore everything:
#   tar -xzf ~/config-backups/terminal-setup-<stamp>.tar.gz -C "$HOME"
set -euo pipefail

HOME_DIR="${HOME:?HOME is not set}"
DEST_DIR="${BACKUP_DIR:-$HOME_DIR/config-backups}"
STAMP="$(date +%Y%m%d-%H%M%S)"
ARCHIVE="$DEST_DIR/terminal-setup-$STAMP.tar.gz"

ITEMS=(
  ".zshrc"
  ".config/zsh/conf.d"
  ".config/zsh/functions"
  ".config/zsh/completions"
  ".config/starship.toml"
  ".config/ghostty/config.ghostty"
  ".config/tmux/tmux.conf"
  ".config/zellij/config.kdl"
  ".gitconfig"
  ".config/direnv/direnv.toml"
  ".config/herdr-core/config.toml"
  ".config/nvim"
  ".config/opencode/opencode.jsonc"
)

EXISTING=()
for rel in "${ITEMS[@]}"; do
  if [ -e "$HOME_DIR/$rel" ]; then
    EXISTING+=("$rel")
  fi
done

if [ "${#EXISTING[@]}" -eq 0 ]; then
  echo "Nothing to back up under $HOME_DIR." >&2
  exit 1
fi

mkdir -p "$DEST_DIR"
tar -czf "$ARCHIVE" \
  --exclude='.git' \
  --exclude='node_modules' \
  -C "$HOME_DIR" \
  "${EXISTING[@]}"

echo "Backup created: $ARCHIVE"
echo "Included:"
tar -tzf "$ARCHIVE" | sed 's/^/  /'
echo
echo "Restore with:"
echo "  tar -xzf \"$ARCHIVE\" -C \"$HOME\""
