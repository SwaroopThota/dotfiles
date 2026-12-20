#!/usr/bin/env bash
# Roll back the terminal setup created by setup.sh (see setup.md).
#
# Usage:
#   ./uninstall.sh          # asks for confirmation
#   ./uninstall.sh --yes    # no prompt
#
# What it does:
#   - archives current configs with backup.sh into ~/config-backups/
#   - sets your login shell back to /bin/bash
#   - unsets the git/delta settings we added (keeps your git identity)
#   - removes the config files and user-space tools created by setup.sh
# What it leaves alone:
#   - dnf packages (removal command printed at the end)
#   - Ollama binaries/models (commands in setup.md)
#   - shell history, atuin/zoxide/mise data, backups
set -euo pipefail

ASSUME_YES=0
for arg in "$@"; do
  case "$arg" in
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help) sed -n '2,20p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HOME_DIR="${HOME:?HOME is not set}"
USER_NAME="$(id -un)"

echo "This will:"
echo "  - archive current configs into $HOME_DIR/config-backups/"
echo "  - set login shell back to /bin/bash"
echo "  - remove configs and user-space tools created by setup.sh"
echo "  - keep dnf packages, Ollama data, shell history and backups"
if [ "$ASSUME_YES" -ne 1 ]; then
  read -r -p "Continue? [y/N] " reply
  case "$reply" in
    y|Y|yes|YES) ;;
    *) echo "Aborted."; exit 0 ;;
  esac
fi

# 1. Archive current state first
if [ -f "$SCRIPT_DIR/backup.sh" ]; then
  bash "$SCRIPT_DIR/backup.sh" || echo "WARN: backup failed; continuing anyway" >&2
fi

# 2. Login shell back to bash
CURRENT_SHELL="$(getent passwd "$USER_NAME" | cut -d: -f7 || true)"
if [ "$CURRENT_SHELL" != "/bin/bash" ]; then
  if command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    sudo chsh -s /bin/bash "$USER_NAME" || true
    echo "Login shell set back to /bin/bash."
  else
    echo "Restore bash as your login shell with:"
    echo "  chsh -s /bin/bash      # or: sudo chsh -s /bin/bash $USER_NAME"
  fi
fi

# 3. Remove only the git/delta settings we added (keep user identity etc.)
if command -v git >/dev/null 2>&1; then
  for key in core.pager interactive.diffFilter \
             delta.navigate delta.light delta.side-by-side delta.line-numbers \
             merge.conflictstyle diff.colorMoved alias.st alias.lg; do
    git config --global --unset-all "$key" 2>/dev/null || true
  done
fi

remove_if_ours() {
  local target="$1" marker="$2"
  [ -e "$target" ] || return 0
  if [ -z "$marker" ] || grep -qF -- "$marker" "$target" 2>/dev/null; then
    rm -rf -- "$target"
    echo "removed $target"
  else
    echo "kept $target (marker not found; looks customized)"
  fi
}

remove_if_ours "$HOME_DIR/.zshrc" "# ~/.zshrc — Zsh configuration"
remove_if_ours "$HOME_DIR/.config/ghostty/config.ghostty" "# Ghostty config — ~/.config/ghostty/config.ghostty"
remove_if_ours "$HOME_DIR/.config/tmux/tmux.conf" "# ~/.config/tmux/tmux.conf — tmux 3.x"
remove_if_ours "$HOME_DIR/.config/zellij/config.kdl" "// ~/.config/zellij/config.kdl"
remove_if_ours "$HOME_DIR/.config/starship.toml" ""
remove_if_ours "$HOME_DIR/.config/direnv/direnv.toml" "[global]"
remove_if_ours "$HOME_DIR/.config/opencode/opencode.jsonc" "Local Ollama integration"
remove_if_ours "$HOME_DIR/.config/herdr-core/config.toml" "# Default shell for new Herdr terminals and recovery shells."

# Remove empty config dirs left behind (rmdir only succeeds when empty)
rmdir "$HOME_DIR/.config/ghostty" \
      "$HOME_DIR/.config/tmux" \
      "$HOME_DIR/.config/zellij" \
      "$HOME_DIR/.config/direnv" \
      "$HOME_DIR/.config/herdr-core" \
      "$HOME_DIR/.config/opencode" 2>/dev/null || true

# 4. Zsh config dir (only the subdirs created by setup.sh)
rm -rf -- "$HOME_DIR/.config/zsh/conf.d" \
          "$HOME_DIR/.config/zsh/functions" \
          "$HOME_DIR/.config/zsh/completions" \
          "$HOME_DIR/.config/zsh/plugins"
rmdir "$HOME_DIR/.config/zsh" 2>/dev/null || true

# 5. Neovim kickstart config + plugin data
rm -rf -- "$HOME_DIR/.config/nvim" \
          "$HOME_DIR/.local/share/nvim" \
          "$HOME_DIR/.local/state/nvim" \
          "$HOME_DIR/.cache/nvim"

# 6. User-space binaries, fonts, caches
rm -f -- "$HOME_DIR/.local/bin/starship" \
         "$HOME_DIR/.local/bin/mise" \
         "$HOME_DIR/.local/bin/fzf" \
         "$HOME_DIR/.local/bin/zellij" \
         "$HOME_DIR/.local/bin/nvim"
rm -rf -- "$HOME_DIR/.local/opt/nvim-linux-x86_64" \
          "$HOME_DIR/.local/share/fonts/CascadiaCodeNF" \
          "$HOME_DIR/.cache/zsh"
if command -v fc-cache >/dev/null 2>&1; then
  fc-cache -f >/dev/null 2>&1 || true
fi

# 7. Session env back to bash
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user set-environment SHELL=/bin/bash >/dev/null 2>&1 || true
fi

cat <<'EOF'

Uninstall done.

Optional manual cleanup:
  sudo dnf remove eza zoxide atuin lazygit git-delta direnv fd-find ripgrep btop zsh
  (Ollama removal steps are in ~/dev/terminal/setup.md -> Local Ollama -> How to remove)

Kept on purpose:
  ~/.zsh_history, ~/.ollama (models), atuin/zoxide/mise data, ~/config-backups/
EOF
