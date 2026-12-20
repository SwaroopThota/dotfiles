#!/usr/bin/env bash
# One-shot setup script for the Fedora 45 + Ghostty + Zsh setup documented in setup.md.
#
# Usage:
#   ./setup.sh                 # installs dnf packages (sudo) + user-space tools + configs
#   ./setup.sh --no-sudo       # skips dnf/chsh; user-space tools + configs only
#   INSTALL_OLLAMA=1 ./setup.sh   # also installs Ollama (official script) + qwen2.5-coder:3b
#
# Notes:
#   - Targets x86_64 Fedora Linux (tested on Fedora 45 with Ghostty 1.4).
#   - Existing config files are backed up to
#     ~/.config/backups-terminal-setup/<timestamp>/ before being overwritten.
#   - Re-running is safe; already-installed user-space binaries are skipped.
set -euo pipefail

NO_SUDO=0
case "${1:-}" in
  --no-sudo) NO_SUDO=1 ;;
  -h|--help) sed -n '2,15p' "$0"; exit 0 ;;
  "") ;;
  *) echo "Unknown option: $1" >&2; exit 2 ;;
esac

if [ "$(uname -s)" != "Linux" ] || [ "$(uname -m)" != "x86_64" ]; then
  echo "This script targets x86_64 Linux (detected: $(uname -s) $(uname -m))." >&2
  exit 1
fi

if [ "${INSTALL_OLLAMA:-0}" = "1" ] && [ "$NO_SUDO" -eq 1 ]; then
  echo "INSTALL_OLLAMA=1 needs sudo (remove --no-sudo)." >&2
  exit 1
fi

HOME_DIR="${HOME:?HOME is not set}"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"
BACKUP_DIR="$HOME_DIR/.config/backups-terminal-setup/$STAMP"
export PATH="$HOME_DIR/.local/bin:$HOME_DIR/.cargo/bin:$PATH"

# Pinned user-space versions (bump these to upgrade)
FZF_VERSION="0.76.0"
ZELLIJ_VERSION="0.46.1"
NVIM_VERSION="0.13.0"
NERD_FONT_VERSION="3.5.1"

log() { printf '\n==> %s\n' "$*"; }

backup_path() {
  local target="$1"
  [ -e "$target" ] || return 0
  if [ -f "$target" ] && [ ! -s "$target" ]; then return 0; fi
  local rel="${target#"$HOME_DIR"/}"
  mkdir -p "$BACKUP_DIR/$(dirname "$rel")"
  cp -a "$target" "$BACKUP_DIR/$rel"
}

write_file() {
  local target="$1"
  backup_path "$target"
  mkdir -p "$(dirname "$target")"
  cat > "$target"
  echo "  wrote $target"
}

mkdir -p "$HOME_DIR/.local/bin" "$HOME_DIR/.config" "$HOME_DIR/.cache/zsh"

TMP_DIR="$(mktemp -d "${TMPDIR:-/tmp}/terminal-setup.XXXXXX")"
trap 'rm -rf "$TMP_DIR"' EXIT

download() { curl -fsSL --retry 2 -o "$2" "$1"; }

# ---------------------------------------------------------------------------
# 1. System packages (dnf)
# ---------------------------------------------------------------------------
DNF_PACKAGES=(
  zsh eza zoxide atuin lazygit git-delta direnv fd-find ripgrep btop
  git curl unzip gcc make wl-clipboard zstd
)

if [ "$NO_SUDO" -eq 0 ]; then
  log "Installing system packages with dnf"
  if command -v dnf >/dev/null 2>&1; then
    sudo dnf install -y "${DNF_PACKAGES[@]}"
  else
    echo "  dnf not found; install manually: ${DNF_PACKAGES[*]}" >&2
  fi
else
  echo "  [--no-sudo] skipping: sudo dnf install -y ${DNF_PACKAGES[*]}"
fi

# ---------------------------------------------------------------------------
# 2. User-space tools in ~/.local/bin
# ---------------------------------------------------------------------------
log "Installing user-space tools into $HOME_DIR/.local/bin"

if [ ! -x "$HOME_DIR/.local/bin/fzf" ]; then
  download "https://github.com/junegunn/fzf/releases/download/v${FZF_VERSION}/fzf-${FZF_VERSION}-linux_amd64.tar.gz" "$TMP_DIR/fzf.tar.gz"
  tar -xzf "$TMP_DIR/fzf.tar.gz" -C "$HOME_DIR/.local/bin" fzf
  chmod +x "$HOME_DIR/.local/bin/fzf"
  echo "  installed fzf ${FZF_VERSION}"
else
  echo "  fzf already installed"
fi

if [ ! -x "$HOME_DIR/.local/bin/zellij" ]; then
  download "https://github.com/zellij-org/zellij/releases/download/v${ZELLIJ_VERSION}/zellij-no-web-x86_64-unknown-linux-musl.tar.gz" "$TMP_DIR/zellij.tar.gz"
  tar -xzf "$TMP_DIR/zellij.tar.gz" -C "$HOME_DIR/.local/bin" zellij
  chmod +x "$HOME_DIR/.local/bin/zellij"
  echo "  installed zellij ${ZELLIJ_VERSION}"
else
  echo "  zellij already installed"
fi

if [ ! -x "$HOME_DIR/.local/bin/nvim" ]; then
  download "https://github.com/neovim/neovim/releases/download/v${NVIM_VERSION}/nvim-linux-x86_64.tar.gz" "$TMP_DIR/nvim.tar.gz"
  rm -rf "$HOME_DIR/.local/opt/nvim-linux-x86_64"
  mkdir -p "$HOME_DIR/.local/opt"
  tar -xzf "$TMP_DIR/nvim.tar.gz" -C "$HOME_DIR/.local/opt"
  ln -sfn "$HOME_DIR/.local/opt/nvim-linux-x86_64/bin/nvim" "$HOME_DIR/.local/bin/nvim"
  echo "  installed neovim ${NVIM_VERSION}"
else
  echo "  neovim already installed"
fi

if [ ! -d "$HOME_DIR/.local/share/fonts/CascadiaCodeNF" ]; then
  download "https://github.com/ryanoasis/nerd-fonts/releases/download/v${NERD_FONT_VERSION}/CascadiaCode.zip" "$TMP_DIR/cascadia.zip"
  mkdir -p "$HOME_DIR/.local/share/fonts/CascadiaCodeNF"
  unzip -oq "$TMP_DIR/cascadia.zip" -d "$HOME_DIR/.local/share/fonts/CascadiaCodeNF"
  command -v fc-cache >/dev/null 2>&1 && fc-cache -f "$HOME_DIR/.local/share/fonts/CascadiaCodeNF" >/dev/null 2>&1 || true
  echo "  installed Cascadia Code Nerd Font ${NERD_FONT_VERSION}"
else
  echo "  Cascadia Code Nerd Font already installed"
fi

if [ ! -x "$HOME_DIR/.local/bin/starship" ]; then
  download "https://starship.rs/install.sh" "$TMP_DIR/install-starship.sh"
  sh "$TMP_DIR/install-starship.sh" -y --bin-dir "$HOME_DIR/.local/bin" >/dev/null
  echo "  installed starship"
else
  echo "  starship already installed"
fi

if [ ! -x "$HOME_DIR/.local/bin/mise" ]; then
  curl -fsSL https://mise.run | sh >/dev/null
  echo "  installed mise"
else
  echo "  mise already installed"
fi

# ---------------------------------------------------------------------------
# 3. Zsh plugins + kickstart.nvim
# ---------------------------------------------------------------------------
log "Cloning zsh plugins"
PLUGIN_DIR="$HOME_DIR/.config/zsh/plugins"
mkdir -p "$PLUGIN_DIR"
clone_repo() {
  local url="$1" dest="$2"
  if [ -d "$dest/.git" ]; then
    echo "  already cloned: $(basename "$dest")"
  elif [ ! -e "$dest" ]; then
    if git clone --depth=1 -q "$url" "$dest"; then
      echo "  cloned $(basename "$dest")"
    else
      echo "  WARN: failed to clone $url" >&2
    fi
  fi
}
clone_repo https://github.com/Aloxaf/fzf-tab "$PLUGIN_DIR/fzf-tab"
clone_repo https://github.com/zsh-users/zsh-autosuggestions "$PLUGIN_DIR/zsh-autosuggestions"
clone_repo https://github.com/zsh-users/zsh-syntax-highlighting "$PLUGIN_DIR/zsh-syntax-highlighting"

log "Cloning kickstart.nvim"
if [ ! -e "$HOME_DIR/.config/nvim" ]; then
  git clone --depth=1 -q https://github.com/nvim-lua/kickstart.nvim.git "$HOME_DIR/.config/nvim" \
    && echo "  cloned kickstart.nvim" \
    || echo "  WARN: failed to clone kickstart.nvim" >&2
else
  echo "  ~/.config/nvim exists; leaving it untouched"
fi

# ---------------------------------------------------------------------------
# 4. Config files
# ---------------------------------------------------------------------------
log "Writing shell configs"

write_file "$HOME_DIR/.zshrc" <<'EOF'
# ~/.zshrc — Zsh configuration
# Bash files (~/.bashrc, ~/.bash_profile) are untouched; revert with: chsh -s /bin/bash

# Path (user-space binaries first, then cargo)
typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/bin" "$HOME/.opencode/bin" "$HOME/.cargo/bin" $path)
export PATH
rehash 2>/dev/null

# Load modular config snippets in order
for _conf in "$HOME/.config/zsh/conf.d"/*.zsh(N); do
  source "$_conf"
done
unset _conf
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/10-history.zsh" <<'EOF'
# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt append_history
setopt extended_history
setopt hist_expire_dups_first
setopt hist_ignore_all_dups
setopt hist_ignore_space
setopt hist_reduce_blanks
setopt hist_verify
setopt share_history
setopt inc_append_history

# Quality-of-life
setopt auto_cd
setopt auto_pushd
setopt pushd_ignore_dups
setopt interactive_comments
setopt glob_dots
setopt no_beep
setopt correct
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/20-completion.zsh" <<'EOF'
# Completion system
mkdir -p "$HOME/.cache/zsh"
fpath=("$HOME/.config/zsh/completions" $fpath)

autoload -Uz compinit
compinit -d "$HOME/.cache/zsh/zcompdump-$ZSH_VERSION"

zmodload zsh/complist 2>/dev/null

zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' menu select
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format '%F{yellow}-- %d --%f'

# fzf-tab (Tab menu powered by fzf)
if [[ -r "$HOME/.config/zsh/plugins/fzf-tab/fzf-tab.zsh" ]]; then
  source "$HOME/.config/zsh/plugins/fzf-tab/fzf-tab.zsh"
  zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
  zstyle ':fzf-tab:*' fzf-flags --height=60% --border
fi
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/30-tools.zsh" <<'EOF'
# fzf — key bindings (Ctrl+T files, Alt+C cd) & completion
if (( $+commands[fzf] )); then
  source <(fzf --zsh)
fi

# zoxide — smart cd: z <dir>, zi (interactive with fzf)
if (( $+commands[zoxide] )); then
  eval "$(zoxide init zsh)"
fi

# atuin — searchable shell history (takes over Ctrl+R)
if (( $+commands[atuin] )); then
  eval "$(atuin init zsh)"
fi

# direnv — per-directory environments (.envrc)
if (( $+commands[direnv] )); then
  eval "$(direnv hook zsh)"
fi

# mise — per-project runtime versions (mise.toml)
if (( $+commands[mise] )); then
  eval "$(mise activate zsh)"
fi

# opencode AI helper functions
[[ -r "$HOME/.config/zsh/functions/ai.zsh" ]] && source "$HOME/.config/zsh/functions/ai.zsh"
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/35-aliases.zsh" <<'EOF'
# Aliases (all guarded so missing tools never break the shell)

# eza — colourful ls with icons & git status
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lah --icons=auto --group-directories-first --git --time-style=long-iso'
  alias la='eza -A --icons=auto --group-directories-first'
  alias lt='eza -T --icons=auto --level=2'
  alias tree='eza -T --icons=auto'
fi

# bat — cat with syntax highlighting (keeps pipes clean)
if (( $+commands[bat] )); then
  alias cat='bat --paging=never --style=plain'
fi

# lazygit
if (( $+commands[lazygit] )); then
  alias lg='lazygit'
fi

alias g='git'
alias reload='exec zsh'
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/40-prompt.zsh" <<'EOF'
# Starship prompt (Tokyo Night preset — edit ~/.config/starship.toml to tweak)
export STARSHIP_CONFIG="$HOME/.config/starship.toml"
if (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi
EOF

write_file "$HOME_DIR/.config/zsh/conf.d/90-plugins.zsh" <<'EOF'
# zsh-autosuggestions — inline suggestions from history
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#565f89'
ZSH_AUTOSUGGEST_STRATEGY=(history completion)
if [[ -r "$HOME/.config/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  source "$HOME/.config/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

# zsh-syntax-highlighting — must be sourced last
if [[ -r "$HOME/.config/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$HOME/.config/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi
EOF

write_file "$HOME_DIR/.config/zsh/functions/ai.zsh" <<'EOF'
# AI helpers backed by opencode
# Future: swap these wrappers to a local Ollama-backed command without touching anything else.

ai() {
  if (( $# == 0 )); then
    print -u2 "usage: ai <question...>"
    return 1
  fi
  opencode run "$*"
}

chat() {
  opencode "$@"
}

# ?? describe what you want -> print a single zsh command
function '??' {
  if (( $# == 0 )); then
    print -u2 "usage: ?? <describe what you want to do>"
    return 1
  fi
  opencode run "Give ONLY a single zsh command, no explanation and no markdown fences, for: $*"
}

explain() {
  if (( $# == 0 )); then
    print -u2 "usage: explain <command or error text>"
    return 1
  fi
  opencode run "Explain this concisely, do not edit files or run commands: $*"
}

# --- Local Ollama helpers (server: http://127.0.0.1:11434) ---
# Install Ollama first: see the Ollama section of ~/dev/terminal/setup.md
OLLAMA_LOCAL_MODEL="${OLLAMA_LOCAL_MODEL:-qwen2.5-coder:3b}"

_ollama_require() {
  if ! command -v ollama >/dev/null 2>&1; then
    print -u2 "ollama is not installed yet. See ~/dev/terminal/setup.md (Ollama section)."
    return 127
  fi
}

local-ai() {
  if (( $# == 0 )); then
    print -u2 "usage: local-ai <question...>"
    return 1
  fi
  _ollama_require || return $?
  ollama run "$OLLAMA_LOCAL_MODEL" "$*"
}

# local-?? describe what you want -> print a single zsh command from the local model
function 'local-??' {
  if (( $# == 0 )); then
    print -u2 "usage: local-?? <describe what you want to do>"
    return 1
  fi
  _ollama_require || return $?
  ollama run "$OLLAMA_LOCAL_MODEL" "Give ONLY a single zsh command, no explanation and no markdown fences, for: $*"
}

local-explain() {
  if (( $# == 0 )); then
    print -u2 "usage: local-explain <command or error text>"
    return 1
  fi
  _ollama_require || return $?
  ollama run "$OLLAMA_LOCAL_MODEL" "Explain this concisely, do not edit files or run commands: $*"
}
EOF

log "Writing app configs"

write_file "$HOME_DIR/.config/ghostty/config.ghostty" <<'EOF'
# Ghostty config — ~/.config/ghostty/config.ghostty
# Reload with Ctrl+Shift+, (or Cmd+, on macOS-style setups)
# Browse themes: ghostty +list-themes

font-family = CaskaydiaCove Nerd Font Mono
font-size = 12

# Always launch zsh (Ghostty defaults to $SHELL, which can be stale after chsh)
command = /usr/bin/zsh

theme = TokyoNight
background-opacity = 0.95
background-blur = true
background-blur-radius = 20
window-padding-x = 14
window-padding-y = 10
cursor-style = block
cursor-style-blink = false
mouse-hide-while-typing = true

# Splits
keybind = ctrl+shift+enter=new_split:right
keybind = ctrl+shift+right=new_split:right
keybind = ctrl+shift+left=new_split:left
keybind = ctrl+shift+down=new_split:down
EOF

write_file "$HOME_DIR/.config/tmux/tmux.conf" <<'EOF'
# ~/.config/tmux/tmux.conf — tmux 3.x

# True color
set -g default-terminal "tmux-256color"
set -ag terminal-overrides ",xterm-ghostty:RGB"
set -as terminal-features ",xterm-ghostty:RGB"

# Prefix: Ctrl+a (Ctrl+b still works for sending prefix to nested tmux)
set -g prefix C-a
bind C-b send-prefix
bind C-a send-prefix

# Mouse & clipboard
set -g mouse on
set -s set-clipboard on
bind -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "wl-copy 2>/dev/null || xclip -selection clipboard 2>/dev/null"

# Reload config
bind r source-file ~/.config/tmux/tmux.conf \; display "Reloaded!"

# Splits open in the current directory
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"

# Vim-style pane navigation (prefix + h/j/k/l)
bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R

# Numbering & history
set -g base-index 1
set -gw pane-base-index 1
set -g renumber-windows on
set -g history-limit 50000
set -sg escape-time 10

# Status bar — Tokyo Night palette
set -g status-style "bg=#1a1b26,fg=#c0caf5"
set -g status-left "#[fg=#1a1b26,bg=#7aa2f7,bold] #S #[fg=#7aa2f7,bg=#1a1b26,nobold] "
set -g status-left-length 40
set -g status-right "#[fg=#7aa2f7]#{?client_prefix,#[fg=#f7768e] PREFIX ,} #[fg=#c0caf5] %H:%M "
set -g window-status-current-style "fg=#1a1b26,bg=#7aa2f7,bold"
set -g window-status-current-format " #I:#W "
set -g window-status-format " #I:#W "
set -g pane-border-style "fg=#3b4261"
set -g pane-active-border-style "fg=#7aa2f7"
set -g message-style "bg=#1a1b26,fg=#c0caf5"
EOF

write_file "$HOME_DIR/.config/zellij/config.kdl" <<'EOF'
// ~/.config/zellij/config.kdl
// Zellij built-in theme matching the Ghostty/Starship Tokyo Night look
theme "tokyo-night"
simplified_ui false
pane_frames true
show_startup_tips false
show_release_notes false
mouse_mode true
scroll_buffer_size 10000
copy_command "wl-copy"
copy_clipboard "system"
default_shell "/usr/bin/zsh"
EOF

write_file "$HOME_DIR/.config/direnv/direnv.toml" <<'EOF'
[global]
quiet = true
warn_timeout = "5s"
EOF

write_file "$HOME_DIR/.config/herdr-core/config.toml" <<'EOF'
# Default shell for new Herdr terminals and recovery shells.
shell = ["/usr/bin/zsh"]
EOF

log "Configuring git (delta pager + aliases)"
backup_path "$HOME_DIR/.gitconfig"
if command -v git >/dev/null 2>&1; then
  git config --global core.pager delta
  git config --global interactive.diffFilter 'delta --color-only'
  git config --global delta.navigate true
  git config --global delta.light false
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
  git config --global merge.conflictstyle diff3
  git config --global diff.colorMoved default
  git config --global alias.st 'status -sb'
  git config --global alias.lg 'log --graph --oneline --decorate --all'
fi

log "Writing Starship Tokyo Night preset"
backup_path "$HOME_DIR/.config/starship.toml"
if [ -x "$HOME_DIR/.local/bin/starship" ]; then
  "$HOME_DIR/.local/bin/starship" preset tokyo-night -o "$HOME_DIR/.config/starship.toml" >/dev/null
  echo "  wrote $HOME_DIR/.config/starship.toml"
fi

log "Configuring opencode (completions + Ollama provider)"
mkdir -p "$HOME_DIR/.config/zsh/completions" "$HOME_DIR/.config/opencode"
if command -v opencode >/dev/null 2>&1; then
  opencode --completions zsh > "$HOME_DIR/.config/zsh/completions/_opencode" 2>/dev/null || true
fi
OPENCODE_CFG="$HOME_DIR/.config/opencode/opencode.jsonc"
if [ ! -e "$OPENCODE_CFG" ]; then
  write_file "$OPENCODE_CFG" <<'EOF'
{
  // Local Ollama integration. Start Ollama + pull a model, then opencode
  // discovers it automatically (choose it with /models or -m ollama/<model>).
  "$schema": "https://opencode.ai/config.json",
  "providers": {
    "ollama": {
      "settings": {
        "baseURL": "http://127.0.0.1:11434/v1"
      }
    }
  }
}
EOF
elif grep -q '"ollama"' "$OPENCODE_CFG"; then
  echo "  $OPENCODE_CFG already has ollama provider; leaving it untouched"
else
  backup_path "$OPENCODE_CFG"
  echo "  $OPENCODE_CFG exists; merge the providers.ollama block from setup.md manually"
fi

# ---------------------------------------------------------------------------
# 5. Session env + login shell
# ---------------------------------------------------------------------------
log "Setting session SHELL and login shell to zsh"
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user set-environment SHELL=/usr/bin/zsh >/dev/null 2>&1 || true
fi
CURRENT_SHELL="$(getent passwd "$(id -un)" | cut -d: -f7 || true)"
if [ "$CURRENT_SHELL" != "/usr/bin/zsh" ]; then
  if [ "$NO_SUDO" -eq 0 ] && [ -x /usr/bin/zsh ]; then
    sudo chsh -s /usr/bin/zsh "$(id -un)" || true
  else
    echo "  Run: chsh -s /usr/bin/zsh   (or: sudo chsh -s /usr/bin/zsh $(id -un))"
  fi
else
  echo "  login shell already /usr/bin/zsh"
fi

# ---------------------------------------------------------------------------
# 6. Optional: Ollama
# ---------------------------------------------------------------------------
if [ "${INSTALL_OLLAMA:-0}" = "1" ]; then
  log "Installing Ollama (official script) and pulling qwen2.5-coder:3b"
  curl -fsSL https://ollama.com/install.sh | sh
  ollama --version || true
  ollama pull qwen2.5-coder:3b
fi

log "Done"
cat <<EOF
Installed/updated. Next steps:
  - Open a new Ghostty window (or press Ctrl+Shift+, to reload config).
  - If zsh is not active yet, log out/in or reboot.
  - Verify: starship --version; zsh --version; eza --version; lg --version; nvim --version
  - Backup configs later with: $SCRIPT_DIR/backup.sh
EOF
