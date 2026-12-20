# Terminal Setup — Fedora 45 + Ghostty + Zsh

Last updated: 2026-12-20
Machine: Fedora Linux 45 (Budgie), Ghostty 1.4.0, NVIDIA GTX 1050 Mobile (4 GB VRAM), 7.6 GB RAM, x86_64.

This document covers everything installed or changed in the terminal customization session:
Zsh, Starship, Ghostty, zsh plugins, fzf/zoxide/atuin/eza, lazygit/delta, direnv/mise,
tmux/zellij, Neovim (kickstart.nvim), Nerd Font, opencode AI helpers, and local Ollama (planned setup).

---

## Contents

- [Quick reference / cheatsheet](#cheatsheet)
- [What was installed & where](#what-was-installed--where)
- [Scripts in this folder](#scripts-in-this-folder)
- [Zsh](#zsh)
- [Starship prompt (Tokyo Night)](#starship-prompt-tokyo-night)
- [Starship tweak guide](#starship-tweak-guide)
- [Ghostty terminal](#ghostty-terminal)
- [Herdr terminal shell](#herdr-terminal-shell)
- [Nerd Font (Cascadia Code NF)](#nerd-font-cascadia-code-nf)
- [fzf](#fzf)
- [fzf-tab](#fzf-tab)
- [zsh-autosuggestions](#zsh-autosuggestions)
- [zsh-syntax-highlighting](#zsh-syntax-highlighting)
- [zoxide](#zoxide)
- [eza](#eza)
- [atuin](#atuin)
- [bat](#bat)
- [ripgrep (rg)](#ripgrep-rg)
- [fd](#fd)
- [lazygit](#lazygit)
- [git-delta (delta)](#git-delta-delta)
- [direnv](#direnv)
- [mise](#mise)
- [tmux](#tmux)
- [zellij](#zellij)
- [Neovim + kickstart.nvim](#neovim--kickstartnvim)
- [opencode AI helpers & completions](#opencode-ai-helpers--completions)
- [Local Ollama (and opencode/zsh wiring)](#local-ollama-and-opencodezsh-wiring)
- [Git identity (not set yet)](#git-identity-not-set-yet)
- [References](#references)

---

## Cheatsheet

| What                             | Keys / command                                                         |
| -------------------------------- | ---------------------------------------------------------------------- | ----------------------------------------------------- |
| Accept autosuggestion            | `→` (Right arrow) or `End` / `Ctrl+E`                                  |
| Autocomplete menu                | `Tab` (fzf-tab menu)                                                   |
| Search history (atuin)           | `Ctrl+R`                                                               |
| Find files (fzf)                 | `Ctrl+T`                                                               |
| cd into dir (fzf)                | `Alt+C`                                                                |
| Smart cd (zoxide)                | `z dev`, `zi` (interactive)                                            |
| List files (eza)                 | `ls`, `ll`, `la`, `lt`, `tree`                                         |
| View file (bat)                  | `bat file` or `cat file` (aliased to bat, plain style)                 |
| Search text / find files         | `rg pattern`, `fd name`                                                |
| Git TUI / diff                   | `lg` (lazygit), `git diff` (delta side-by-side), `git st`, `git lg`    |
| Per-dir env                      | create `.envrc`, then `direnv allow`                                   |
| Per-project runtimes             | create `mise.toml`, then `mise install`                                |
| Reload zsh                       | `reload` or `exec zsh`                                                 |
| AI (opencode)                    | `ai "question"`, `chat`, `?? describe task`, `explain "cmd/error"`     |
| AI (local Ollama, after install) | `local-ai "question"`, `local-?? describe task`, `local-explain "cmd"` |
| Ghostty reload config            | `Ctrl+Shift+,`                                                         |
| Ghostty splits                   | `Ctrl+Shift+Enter` (right), `Ctrl+Shift+←/→/↓`                         |
| tmux prefix                      | `Ctrl+A` (then `                                                       | `or`-`to split,`h/j/k/l`to move,`r`reload,`d` detach) |
| tmux attach                      | `tmux attach` / `tmux a`                                               |
| zellij                           | `zellij`, then `Ctrl+G` unlocks/opens pane menu                        |
| Neovim                           | `nvim`; `:Tutor`, `:checkhealth`, `Space` is leader                    |
| Edit Starship prompt             | `starship config` or edit `~/.config/starship.toml`                    |
| Backup configs                   | `~/dev/terminal/backup.sh`                                             |

---

## What was installed & where

### System packages (`sudo dnf install`)

`zsh`, `eza`, `zoxide`, `atuin`, `lazygit`, `git-delta` (provides `delta`), `direnv`, `fd-find` (provides `fd`),
`ripgrep` (provides `rg`), `btop`, `git`, `curl`, `unzip`, `gcc`, `make`, `wl-clipboard`, `zstd` (plus pre-existing `bat`, `fastfetch`, `tmux`, `ghostty`, `opencode`).

### User-space tools (`~/.local/bin`)

| Tool             | Version          | Location                                                                      |
| ---------------- | ---------------- | ----------------------------------------------------------------------------- |
| starship         | 1.28.0           | `~/.local/bin/starship`                                                       |
| mise             | 2026.12.11       | `~/.local/bin/mise`                                                           |
| fzf              | 0.76.0           | `~/.local/bin/fzf`                                                            |
| zellij           | 0.46.1           | `~/.local/bin/zellij`                                                         |
| neovim           | 0.13.0           | `~/.local/bin/nvim` → `~/.local/opt/nvim-linux-x86_64/bin/nvim`               |
| Cascadia Code NF | Nerd Fonts 3.5.1 | `~/.local/share/fonts/CascadiaCodeNF/`                                        |
| zsh plugins      | git clones       | `~/.config/zsh/plugins/{fzf-tab,zsh-autosuggestions,zsh-syntax-highlighting}` |
| kickstart.nvim   | latest clone     | `~/.config/nvim/`                                                             |

### Config files touched

| File                                     | Purpose                                                                |
| ---------------------------------------- | ---------------------------------------------------------------------- |
| `~/.zshrc`                               | loads `~/.config/zsh/conf.d/*.zsh`                                     |
| `~/.config/zsh/conf.d/10-history.zsh`    | history + zsh options                                                  |
| `~/.config/zsh/conf.d/20-completion.zsh` | compinit, completion styles, fzf-tab                                   |
| `~/.config/zsh/conf.d/30-tools.zsh`      | hooks for fzf, zoxide, atuin, direnv, mise, AI functions               |
| `~/.config/zsh/conf.d/35-aliases.zsh`    | eza/bat/lazygit aliases                                                |
| `~/.config/zsh/conf.d/40-prompt.zsh`     | Starship init                                                          |
| `~/.config/zsh/conf.d/90-plugins.zsh`    | autosuggestions + syntax highlighting                                  |
| `~/.config/zsh/functions/ai.zsh`         | `ai`, `chat`, `??`, `explain`, `local-ai`, `local-??`, `local-explain` |
| `~/.config/zsh/completions/_opencode`    | opencode zsh completions                                               |
| `~/.config/starship.toml`                | Tokyo Night preset                                                     |
| `~/.config/ghostty/config.ghostty`       | theme, font, opacity/blur, padding, splits, `command = /usr/bin/zsh`   |
| `~/.config/tmux/tmux.conf`               | tmux polish                                                            |
| `~/.config/zellij/config.kdl`            | zellij polish                                                          |
| `~/.gitconfig`                           | delta pager + git aliases (`st`, `lg`)                                 |
| `~/.config/direnv/direnv.toml`           | quiet direnv                                                           |
| `~/.config/opencode/opencode.jsonc`      | Ollama provider block                                                  |
| `~/.config/herdr-core/config.toml`       | forces zsh for Herdr terminals and recovery shells                     |
| `~/.config/nvim/`                        | kickstart.nvim (uses Neovim's built-in `vim.pack`)                     |

Backups of overwritten non-empty files: `~/.config/backups-terminal-setup/` (the original Ghostty config was 0 bytes, so nothing to back up). Bash files (`~/.bashrc`, `~/.bash_profile`) were never modified.

---

## Scripts in this folder

### `setup.sh` — one-shot install

Reproduces the whole setup on Fedora x86_64. Backs up configs before overwriting.

```bash
~/dev/terminal/setup.sh              # dnf packages (sudo) + user-space tools + configs + chsh
~/dev/terminal/setup.sh --no-sudo    # user-space tools + configs only (prints dnf/chsh commands)
INSTALL_OLLAMA=1 ~/dev/terminal/setup.sh   # also installs Ollama + pulls qwen2.5-coder:3b
```

- **If it fails:** read the failing step; user-space installs are safe to re-run. Check network/GitHub access.
- **Remove:** the script itself installs files; use `uninstall.sh` below.

### `backup.sh` — timestamped config archive

Captures `.zshrc`, zsh conf/functions/completions (not the re-clonable `plugins/`), starship, ghostty, tmux, zellij, `.gitconfig`, direnv, herdr-core `config.toml`, `~/.config/nvim` (minus `.git`), and `opencode.jsonc` into `~/config-backups/terminal-setup-<stamp>.tar.gz`.

```bash
~/dev/terminal/backup.sh
tar -xzf ~/config-backups/terminal-setup-<stamp>.tar.gz -C "$HOME"   # restore
```

- **Customize:** edit the `ITEMS` array or set `BACKUP_DIR=/path ./backup.sh`.

### `uninstall.sh` — rollback

Archives current configs first, restores `/bin/bash` as login shell, unsets the git/delta keys we added (keeps your git identity), and removes the configs + user-space tools created by `setup.sh`. It keeps shell history, Ollama data, and backups, and prints optional `dnf remove` / Ollama cleanup commands.

```bash
~/dev/terminal/uninstall.sh          # asks confirmation
~/dev/terminal/uninstall.sh --yes
```

---

## Zsh

- **Why:** requested switch from bash; modular config is easy to maintain.
- **What:** default login shell is now `/usr/bin/zsh`; `~/.zshrc` adds `~/.local/bin`, `~/bin`, `~/.opencode/bin`, and `~/.cargo/bin` to PATH and sources `~/.config/zsh/conf.d/*.zsh` in order.
- **How to use:** open a new terminal → prompt is zsh. `reload` (alias) or `exec zsh` applies changes. Add a new module file in `~/.config/zsh/conf.d/` (e.g. `50-work.zsh`) — it loads automatically in alphabetical order.
- **Where:** `~/.zshrc`, `~/.config/zsh/conf.d/`, `~/.zsh_history`.
- **Customize:** add snippets to `~/.config/zsh/conf.d/*.zsh`, aliases to `35-aliases.zsh`, history/options to `10-history.zsh`. Remove `setopt correct` from `10-history.zsh` if autocorrect annoys you.
- **Troubleshooting:** syntax-check with `zsh -n ~/.zshrc ~/.config/zsh/conf.d/*.zsh`; start clean with `zsh -f`; temporarily disable a module by renaming it to `*.zsh.off`; test without plugins with `zsh -i -d` (skip global rc files? `-d` = NO_GLOBAL_RCS; use `zsh -f` for no user rc). If zsh won't start, switch back with `chsh -s /bin/bash`.
- **Remove:** `chsh -s /bin/bash`, then delete `~/.zshrc` and `~/.config/zsh/` (or run `~/dev/terminal/uninstall.sh`).

## Starship prompt (Tokyo Night)

- **Why:** fast, cross-shell, cool powerline prompt with git/language/duration segments; Tokyo Night chosen to match Ghostty.
- **What:** Starship renders the prompt using the preset in `~/.config/starship.toml`; initialized from `40-prompt.zsh`.
- **How to use:** automatic. `starship preset --list` shows presets; `starship prompt` previews; `starship explain` shows which modules are active and why (great for debugging).
- **Where:** binary `~/.local/bin/starship`; config `~/.config/starship.toml`; env `STARSHIP_CONFIG` set in `~/.config/zsh/conf.d/40-prompt.zsh`.
- **Customize:** see the [Starship tweak guide](#starship-tweak-guide) below.
- **Troubleshooting:** if icons look like boxes → font not selected in Ghostty (see [Nerd Font](#nerd-font-cascadia-code-nf)); if prompt errors, run `STARSHIP_LOG=trace starship prompt`; restore preset with `starship preset tokyo-night -o ~/.config/starship.toml`; temporarily disable Starship by commenting the `eval` line in `40-prompt.zsh`.
- **Remove:** `rm ~/.local/bin/starship ~/.config/starship.toml`, delete `~/.config/zsh/conf.d/40-prompt.zsh`; reinstall with `curl -sS https://starship.rs/install.sh | sh` (or `cargo install --locked starship`).

## Starship tweak guide

**Switch preset:**

```bash
starship preset --list
starship preset pure-preset -o ~/.config/starship.toml   # examples: catppuccin-powerline, gruvbox-rainbow, jetpack
```

The new prompt appears immediately on the next command (or `reload`).

**Edit visually:**

```bash
starship config          # opens ~/.config/starship.toml in $EDITOR (set EDITOR if needed)
```

Useful TOML snippets (append to `~/.config/starship.toml`):

```toml
# Add a blank line before each prompt
add_newline = true

# Change the command duration threshold (default shows >= 500ms)
[command_timeout]
command_timeout = 1000

# Hide a module
[git_status]
disabled = true

# Hide all language versions
[rust]
disabled = true
[python]
disabled = true

# Shorten the directory to 3 levels
[directory]
truncation_length = 3
truncate_to_repo = true

# Show only the current directory name
# [directory]
# format = "[$path]($style) "
# [directory.substitutions]
# "Documents" = "󰈙 "
# "Downloads" = " "
# "Music" = "󰝚 "
# "Pictures" = " "
```

**Add a custom command segment:**

```toml
[custom.fedora]
command = "echo 'fedora'"
when = "true"
format = "[$output]($style) "
style = "bold blue"
```

**Transient prompt:** Starship 1.28 has built-in transience for fish, PowerShell, Cmd and Bash (via ble.sh), **not zsh**. For zsh, leave the prompt as is or use a zsh `zle-line-finish` hook / third-party plugin; it is not enabled by default here.

**Test without committing:** `STARSHIP_CONFIG=/tmp/test-starship.toml starship preset jetpack -o /tmp/test-starship.toml; STARSHIP_CONFIG=/tmp/test-starship.toml starship prompt`

## Ghostty terminal

- **Why:** give the terminal a matching Tokyo Night look, readable Nerd Font icons, transparency/blur, padding, split shortcuts, and force zsh even when the session `$SHELL` is stale.
- **What:** config sets `theme = TokyoNight`, `font-family = CaskaydiaCove Nerd Font Mono`, 95% opacity + blur, padding, block cursor, split keybinds, and `command = /usr/bin/zsh`.
- **How to use:** open Ghostty; new windows/tabs launch zsh. Reload config with `Ctrl+Shift+,`. `ghostty +list-themes` lists themes; `ghostty +validate-config` checks your file.
- **Where:** `~/.config/ghostty/config.ghostty`. Ghostty binary is the system/Fedora package (`/usr/sbin/ghostty`, v1.4.0).
- **Customize:** edit the file. Common options: `font-size = 12`, `background-opacity = 0.9` (set `1.0` to disable transparency), `background-blur = false` to disable blur, `theme = Catppuccin Mocha` / `Gruvbox Dark` / `TokyoNight Day`, `window-padding-x/y`, `cursor-style = bar`, more `keybind = ...` lines. Run `ghostty +show-config --default --docs` to see all options.
- **Troubleshooting:** config error on reload → run `ghostty +validate-config --config-file=$HOME/.config/ghostty/config.ghostty`; if Ghostty still opens bash → press `Ctrl+Shift+,` or fully quit/reopen Ghostty; verify with `SHELL=/bin/bash ghostty +show-config | grep '^command'` → should be `/usr/bin/zsh`. If a new shell lacks updated `$SHELL`, log out/in or reboot. Remove `command = /usr/bin/zsh` to let Ghostty follow `$SHELL` again.
- **Remove:** delete/restore `~/.config/ghostty/config.ghostty`, or remove the Fedora package (`sudo dnf remove ghostty`; keep the repo config if added via COPR: see `dnf repolist` → `copr:...:ghostty`).

## Herdr terminal shell

- **Why:** Herdr's core was started while the session still had `SHELL=/bin/bash`; its new terminals need to use zsh explicitly.
- **What:** `~/.config/herdr-core/config.toml` sets `shell = ["/usr/bin/zsh"]`. Verified a new Herdr terminal runs `/usr/bin/zsh` (zsh 5.9.2) and loads the Starship prompt from `~/.zshrc`.
- **How to use:** new Herdr spaces/tabs/splits start zsh automatically. Config changes apply on the next core launch; `herdr-core server restart` keeps running terminals alive. Herdr's app settings (look, alerts, fonts, etc.) are separate in `~/.config/herdr-app/settings.json`.
- **Where:** `~/.config/herdr-core/config.toml` (terminal core); `~/.config/herdr-app/` (app settings, keybindings, mods, docs). CLI help: `hc --help`, `hc --skill`, `herdr-app commands`.
- **Troubleshooting:** check the core with `hc server status --json`, open a test shell with `hc run --bg --name zsh-check`, inspect it with `hc read zsh-check`, then clean up with `hc kill zsh-check && hc rm zsh-check`. If `$SHELL` inside a terminal still shows `/bin/bash`, that is the inherited environment variable from the older desktop session; zsh is still the actual running shell (`echo $ZSH_VERSION`). Log out/in to refresh the desktop session's `$SHELL`. A config error is logged in `~/.local/state/herdr-core/default/core.log`.
- **Remove:** delete `~/.config/herdr-core/config.toml`, then restart the core (`hc server restart`) to fall back to the core's default shell.

## Nerd Font (Cascadia Code NF)

- **Why:** prompt segments, eza icons, lazygit, zellij arrows and Neovim need Nerd Font glyphs; otherwise you see boxes/tofu.
- **What:** Cascadia Code Nerd Font family installed per-user.
- **How to use:** selected in Ghostty via `font-family = CaskaydiaCove Nerd Font Mono`; other apps can pick "CaskaydiaCove Nerd Font"/"...Mono" from font menus.
- **Where:** `~/.local/share/fonts/CascadiaCodeNF/` (36 TTF files); fontconfig cache refreshed with `fc-cache -f`.
- **Customize:** use another Nerd Font (e.g. JetBrainsMono NF): download a release zip from https://github.com/ryanoasis/nerd-fonts/releases into `~/.local/share/fonts/<name>/`, run `fc-cache -f`, update `font-family` in Ghostty (`fc-list | grep -i nerd` to find the family name). Fedora also has `cascadia-code-nf-fonts` in dnf.
- **Troubleshooting:** `fc-list | grep -i 'Caskaydia'`; if missing run `fc-cache -f ~/.local/share/fonts/CascadiaCodeNF`; restart Ghostty. If icons render as boxes, check the exact `font-family` matches `fc-list` output.
- **Remove:** `rm -rf ~/.local/share/fonts/CascadiaCodeNF && fc-cache -f`; restore `font-family` in Ghostty.

## fzf

- **Why:** fuzzy finder powering `Ctrl+T`, `Alt+C`, fzf-tab menus, zoxide's `zi`.
- **What:** interactive fuzzy search for files, dirs, history, and completion candidates.
- **How to use:** `Ctrl+T` insert file paths; `Alt+C` cd into a directory; `fzf` in pipelines (`ls | fzf`, `vim $(fzf)`). `Ctrl+R` is owned by atuin here. Keybindings loaded by `source <(fzf --zsh)` in `30-tools.zsh`.
- **Where:** `~/.local/bin/fzf` (v0.76.0); config via env vars `FZF_DEFAULT_OPTS`, `FZF_DEFAULT_COMMAND`.
- **Customize:** add to `30-tools.zsh`:
    ```zsh
    export FZF_DEFAULT_OPTS='--height 60% --layout=reverse --border --preview "bat --style=numbers --color=always {}"'
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
    ```
    or set them before `source <(fzf --zsh)`.
- **Troubleshooting:** bindings not working → `whence -w fzf-file-widget`; ensure `fzf --version` works; check `source <(fzf --zsh)` appears in `30-tools.zsh`; after changing fzf binary version, restart zsh.
- **Remove:** `rm ~/.local/bin/fzf`, remove the fzf block from `30-tools.zsh` and (if desired) the fzf-tab section from `20-completion.zsh`; `sudo dnf remove fzf` if installed via dnf.

## fzf-tab

- **Why:** turns Tab completion into a fuzzy fzf picker with previews.
- **What:** zsh plugin replacing the completion menu.
- **How to use:** type `cd ` + `Tab` (preview directory contents), `git checkout ` + `Tab`, `ssh ` + `Tab`, etc. Use arrows/typing to filter, Enter to accept, Esc to cancel.
- **Where:** `~/.config/zsh/plugins/fzf-tab/`, sourced in `~/.config/zsh/conf.d/20-completion.zsh`.
- **Customize:** in `20-completion.zsh`:
    ```zsh
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always $realpath'
    zstyle ':fzf-tab:*' fzf-flags --height=80% --border
    zstyle ':fzf-tab:*' switch-group ',' '.'
    ```
- **Troubleshooting:** Tab shows normal menu → confirm `compinit` runs before sourcing fzf-tab and that the plugin file exists; restart zsh. If previews show errors, simplify the `fzf-preview` command.
- **Remove:** delete the `# fzf-tab` block from `20-completion.zsh` and remove `~/.config/zsh/plugins/fzf-tab` (update with `git -C ~/.config/zsh/plugins/fzf-tab pull`).

## zsh-autosuggestions

- **Why:** inline grey suggestions from history/completion speed up typing.
- **What:** suggests a command as you type; accept with `→`.
- **How to use:** type a few chars and press `→`/`End` to accept all or `Alt+→`/`Ctrl+→` to accept one word.
- **Where:** plugin clone at `~/.config/zsh/plugins/zsh-autosuggestions/`; config/sourcing in `~/.config/zsh/conf.d/90-plugins.zsh`.
- **Customize:** in `90-plugins.zsh`: change `ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE` (currently `fg=#565f89`) or `ZSH_AUTOSUGGEST_STRATEGY=(history completion)` → e.g. `(completion history)`.
- **Troubleshooting:** no suggestions → ensure sourced after compinit (normally true via conf.d order) and that `90-plugins.zsh` loads; test `bindkey '^[[C'` / `typeset -p ZSH_AUTOSUGGEST_STRATEGY`. Update with `git -C ~/.config/zsh/plugins/zsh-autosuggestions pull`.
- **Remove:** remove the autosuggestions block from `90-plugins.zsh` and delete `~/.config/zsh/plugins/zsh-autosuggestions`.

## zsh-syntax-highlighting

- **Why:** colored commands show syntax validity and improve readability.
- **What:** highlights command names, strings, flags; red for unknown commands.
- **How to use:** automatic while typing. Must be sourced last (in `90-plugins.zsh`) so it wraps all widgets.
- **Where:** `~/.config/zsh/plugins/zsh-syntax-highlighting/`, sourced in `90-plugins.zsh`.
- **Customize:** create `~/.config/zsh/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh` theme via styles, e.g. before sourcing set `ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'`; see plugin docs `highlighters/main/main-highlighter.zsh` for style keys.
- **Troubleshooting:** highlighting but autosuggestions missing or weird widget behavior → ensure syntax-highlighting is sourced after autosuggestions (it is last in `90-plugins.zsh`). Update with `git -C ~/.config/zsh/plugins/zsh-syntax-highlighting pull`.
- **Remove:** remove its block from `90-plugins.zsh` and delete `~/.config/zsh/plugins/zsh-syntax-highlighting`.

## zoxide

- **Why:** faster directory jumping than typing long `cd` paths.
- **What:** learns visited dirs and ranks by frequency/recency.
- **How to use:** `z rust` → jumps to best match; `z dev rust`; `zi` → interactive fzf picker; `z -` previous dir. Data file: `~/.local/share/zoxide/db.zo`.
- **Where:** binary `/usr/sbin/zoxide` (Fedora package), init in `30-tools.zsh`.
- **Customize:** `zoxide init zsh --cmd cd` to override `cd` itself; `export _ZO_DATA_DIR=...`, `export _ZO_EXCLUDE_DIRS="$HOME/tmp/*"`, `export _ZO_FZF_OPTS='...'`; edit `30-tools.zsh` to pass flags (`zoxide init zsh --cmd j`).
- **Troubleshooting:** `z` says no match → visit dirs with `cd` again to rebuild DB; check `zoxide query -l | head`; reset with `rm ~/.local/share/zoxide/db.zo`.
- **Remove:** remove its block from `30-tools.zsh`; `sudo dnf remove zoxide`; delete `~/.local/share/zoxide`.

## eza

- **Why:** colorful, icon-rich directory listing with git status; better `ls`.
- **What:** modern `ls` replacement; aliases in `35-aliases.zsh`: `ls`, `ll` (long + git), `la` (all), `lt` (tree depth 2), `tree`.
- **How to use:** `ls`, `ll`, `la`, `lt ~/dev`, `eza -lh --git --icons=auto --sort=size`.
- **Where:** binary `/usr/sbin/eza` (Fedora package); aliases in `~/.config/zsh/conf.d/35-aliases.zsh`.
- **Customize:** edit aliases; persistent options can go in `~/.config/eza/config.toml` (e.g. `icons = "auto"`, `git = true`, `group-directories-first = true`). See `eza --help`.
- **Troubleshooting:** icons show boxes → Nerd Font not active; if alias missing, check `alias ls` in zsh (`/etc/zshrc` sets a default `ls='ls --color=auto'`, our alias overrides it only if eza is on PATH — check `command -v eza`). `command ls` bypasses the alias.
- **Remove:** remove the eza block in `35-aliases.zsh`; `sudo dnf remove eza`.

## atuin

- **Why:** searchable shell history with stats and optional sync/encryption; better `Ctrl+R`.
- **What:** replaces `Ctrl+R` with a TUI history search; stores history in SQLite (`~/.local/share/atuin/history.db`).
- **How to use:** `Ctrl+R` opens search (type to filter, Enter to insert); `atuin search <term>`; `atuin stats`; `atuin history list`; optional `atuin sync` (configure sync first).
- **Where:** binary `/usr/sbin/atuin` (v18.12.1 Fedora package); init in `30-tools.zsh`; config `~/.config/atuin/config.toml` (created on demand).
- **Customize:** create `~/.config/atuin/config.toml`, e.g.:
    ```toml
    [search]
    mode = "fuzzy"        # "prefix" (default) or "fuzzy"
    [ui]
    inline_height = 20
    ```
    Optional sync/encryption: `atuin register -u <user> -e <email> -p <pass>` (self-hosted or default server), then `atuin key` stores an encryption key and `atuin sync`; for self-hosted set `sync_address = "https://..."` in config. Skip sync if you want purely local history.
- **Troubleshooting:** `Ctrl+R` not opening atuin → check `bindkey '^R'` shows `atuin-search`; ensure atuin block is before plugins in `30-tools.zsh` (it is); run `atuin doctor`; corrupt DB → back up/remove `~/.local/share/atuin/history.db` (history lost).
- **Remove:** remove atuin block in `30-tools.zsh`; `sudo dnf remove atuin`; delete `~/.config/atuin` and `~/.local/share/atuin`.

## bat

- **Why:** syntax-highlighted paging/`cat` replacement (pre-installed, kept).
- **What:** `bat` displays files with syntax highlighting, line numbers (when non-plain), git diff markers. We alias `cat` to `bat --paging=never --style=plain` so pipes and scripts stay clean.
- **How to use:** `bat file.rs`, `bat README.md`, `command cat file` for pure cat, `bat --diff`, `bat -pp file` (plain, no numbers).
- **Where:** `/usr/sbin/bat` (v0.26.1 Fedora package); alias in `35-aliases.zsh`.
- **Customize:** `export BAT_THEME="TwoDark"` (or `catppuccin-mocha` if available in your version; list with `bat --list-themes`), `BAT_STYLE="numbers,changes,header"`, alias flags in `35-aliases.zsh`. Config file `~/.config/bat/config` with lines like `--theme="TwoDark"`.
- **Troubleshooting:** `cat` alias breaks a script expecting raw output → use `command cat` or remove the alias line; colors missing → check `echo $BAT_THEME`/`--list-themes`.
- **Remove:** remove the bat alias block from `35-aliases.zsh`; `sudo dnf remove bat` (only if nothing else depends on it).

## ripgrep (rg)

- **Why:** fast recursive search through code, respects `.gitignore`.
- **What:** grep replacement used by Neovim telescope and daily searches.
- **How to use:** `rg pattern`, `rg -i foo ~/dev`, `rg -t rust fn `, `rg -l pattern`, `rg --files`, `rg -C 3 pattern`.
- **Where:** binary `/usr/sbin/rg` (v15.2.0 Fedora package); no config file needed.
- **Customize:** config `~/.config/ripgrep/config` (or `RIPGREP_CONFIG_PATH=~/.ripgreprc` in env): lines like `--smart-case`, `--hidden`, `--glob=!.git`, `--max-columns=150`.
- **Troubleshooting:** ignored files not searched → use `rg --no-ignore --hidden`; config not applied → export `RIPGREP_CONFIG_PATH`; check `rg --version`.
- **Remove:** `sudo dnf remove ripgrep` (removes telescope dependency for Neovim; reinstall if using kickstart).

## fd

- **Why:** fast, intuitive `find` replacement used by fzf/telescope and manual searches.
- **What:** finds files/dirs by name/pattern with smart case and gitignore awareness; executable is `fd` (package `fd-find`).
- **How to use:** `fd name`, `fd -e md`, `fd -t d src`, `fd -H hidden`, `fd -x command {}`, `fd -t f | fzf`.
- **Where:** binary `/usr/sbin/fd` (v10.5.2 Fedora package).
- **Customize:** `~/.config/fd/ignore` (extra ignore patterns); env `FD_OPTIONS` not standard—pass flags or add shell alias e.g. `alias fda='fd -H'` in `35-aliases.zsh`.
- **Troubleshooting:** `fd` not found → ensure `fd-find` installed (`rpm -q fd-find`); hidden files excluded by default → use `-H`; check ignore files `.gitignore`, `.fdignore`.
- **Remove:** `sudo dnf remove fd-find`.

## lazygit

- **Why:** TUI git client makes staging, committing, rebasing, branches and diffs fast.
- **What:** full-screen terminal Git UI; launched via alias `lg`.
- **How to use:** run `lg` inside a git repo. Navigate with arrows/`hjkl`; `Space` stage/unstage; `a` stage all; `c` commit; `P` push; `p` pull; `?` help; `q` quit. (Default keybindings; see `?` inside.)
- **Where:** binary `/usr/sbin/lazygit` (v0.67.0 Fedora package); alias `lg` in `35-aliases.zsh`.
- **Customize:** user config `~/.config/lazygit/config.yml` (e.g. `gui.theme.preset: catppuccin-mocha`, keybindings, `git.pagers` — delta can be configured inside; list themes/options in `lazygit` docs: https://github.com/jesseduffield/lazygit/blob/master/docs/Config.md).
- **Troubleshooting:** run `lazygit --debug` or `lazygit --logs`; bad config → move `~/.config/lazygit/config.yml` aside; delta not used in lazygit diffs → add pager config in lazygit config.
- **Remove:** `sudo dnf remove lazygit`; remove alias `lg` from `35-aliases.zsh`; delete `~/.config/lazygit`.

## git-delta (delta)

- **Why:** much nicer git diffs (side-by-side, line numbers, syntax highlighting, navigation).
- **What:** git pager configured in `~/.gitconfig` (`core.pager = delta`, `interactive.diffFilter = delta --color-only`, `delta.side-by-side = true`, `delta.line-numbers = true`, `delta.navigate = true`).
- **How to use:** `git diff`, `git show`, `git log -p` automatically use delta. Inside diff: `n`/`N` jump files, `←/→` hunk navigation in side-by-side, `q` quits (via less). `git --no-pager diff` bypasses pager.
- **Where:** binary `/usr/sbin/delta` (v0.23.0); settings in `~/.gitconfig`; optional `~/.config/delta/themes.gitconfig` for themes.
- **Customize:** edit `~/.gitconfig [delta]`: `side-by-side = false`, `line-numbers = false`, `syntax-theme = TwoDark` (or `delta --show-syntax-themes` to preview), `features = decorations`, `diff-so-fancy` etc. Or create `~/.config/delta/themes.gitconfig` with `[delta "my-theme"]` and add `features = my-theme` under `[delta]` in gitconfig.
- **Troubleshooting:** raw uncolored diff → check `git config --global core.pager` = `delta` and `delta --version` works; if paging breaks in a tiny terminal use `git --no-pager diff` or set `delta.paging = never` in gitconfig; list themes `delta --show-syntax-themes`.
- **Remove:** `git config --global --unset core.pager` (and the `[delta]`/`[interactive]` entries), or delete those lines from `~/.gitconfig`; `sudo dnf remove git-delta`; delete `~/.config/delta`.

## direnv

- **Why:** automatic per-project environment variables without polluting your shell.
- **What:** loads/unloads `.envrc` on `cd`; hook in `30-tools.zsh`; `direnv.toml` sets quiet mode.
- **How to use:** in a project: `echo 'export API_KEY=123' > .envrc`, then `direnv allow`. `cd` in/out loads/unloads automatically; `direnv reload` reloads; `direnv deny` revokes; `direnv status` shows state.
- **Where:** binary `/usr/sbin/direnv` (v2.37.1); hook `~/.config/zsh/conf.d/30-tools.zsh`; config `~/.config/direnv/direnv.toml` (`quiet = true`, `warn_timeout = "5s"`).
- **Customize:** `direnv.toml` supports `[global] quiet`, `warn_timeout`, `strict_env`, and `[whitelist] prefix = true`; add `layout python`/`use node` helpers in `.envrc` (direnv stdlib).
- **Troubleshooting:** `direnv: error .envrc is blocked` → run `direnv allow`; hook not firing → check `whence -w _direnv_hook` and that `30-tools.zsh` has `eval "$(direnv hook zsh)"`; `direnv status` for details. Be careful not to commit `.envrc` with secrets.
- **Remove:** remove direnv block from `30-tools.zsh`; delete `~/.config/direnv/direnv.toml`; `sudo dnf remove direnv`; remove `.envrc` files from projects as desired.

## mise

- **Why:** per-project runtime/tool versions (Rust, Node, Python, etc.) without global conflicts; alternative to asdf.
- **What:** activates in zsh (`eval "$(mise activate zsh)"`) and switches tools based on `mise.toml`/`.tool-versions`.
- **How to use:**
    ```bash
    mise use -g node@lts          # install + set global default
    mise use --path . python@3.12 # per-project (creates mise.toml)
    mise install                  # install from mise.toml
    mise ls                       # list active/installed tools
    mise outdated / mise upgrade  # maintain
    mise doctor                   # check setup
    ```
    Data lives in `~/.local/share/mise`; config in `~/.config/mise/config.toml`.
- **Where:** binary `~/.local/bin/mise` (v2026.12.11); activation in `30-tools.zsh`.
- **Customize:** `~/.config/mise/config.toml` for global tools/settings (`[settings] experimental = true`, `auto_install = true`), per-project `mise.toml` for tasks/env/tools; `mise settings` lists options. Update mise via `mise self-update`.
- **Troubleshooting:** tool not found in new shell → `mise ls`, `mise install`, ensure you're in a trusted directory (`mise trust`); `mise doctor`; activation missing → check `30-tools.zsh`; if PATH conflicts, `mise which <tool>`.
- **Remove:** remove mise block from `30-tools.zsh`; `rm ~/.local/bin/mise`; delete `~/.config/mise` and `~/.local/share/mise`.

## tmux

- **Why:** terminal multiplexer polish already installed — persistent sessions, splits, Tokyo Night status bar.
- **What:** config sets `Ctrl+A` prefix (and keeps `Ctrl+B` send-prefix), mouse on, true color for Ghostty, clipboard copy (`wl-copy`), splits `|`/`-` in current dir, vim pane nav `h/j/k/l`, windows numbered from 1, 50k history, reload on `prefix r`, styled status bar.
- **How to use:** `tmux` starts a session; `tmux new -s work`; `tmux attach -t work` / `tmux a`; `Ctrl+A` then `|` or `-` split, `h/j/k/l` move, `c` new window, `n/p` next/prev window, `d` detach, `r` reload config. `prefix + [` enters copy mode (`y` copies with `wl-copy`). In Ghostty, `Ctrl+Shift+C/V` also works for terminal copy/paste.
- **Where:** `~/.config/tmux/tmux.conf`; binary `/usr/sbin/tmux` (3.8).
- **Customize:** edit `~/.config/tmux/tmux.conf`; change prefix line `set -g prefix C-a`, colors in the status-bar section, add keybinds with `bind <key> <command>`; `tmux show-options -g` inspects. Plugin manager TPM can be added if desired (`~/.tmux/plugins`).
- **Troubleshooting:** config errors → `tmux -f ~/.config/tmux/tmux.conf new-session -d -s test` (check stderr), reload with `Ctrl+A r`; if tmux ignores config, ensure `~/.tmux.conf` doesn't exist (tmux 3.x prefers `~/.config/tmux/tmux.conf` when `~/.tmux.conf` is absent); clipboard not working → ensure `wl-copy` works in Wayland session (`echo hi | wl-copy`).
- **Remove:** delete `~/.config/tmux/tmux.conf` (or restore backup); `sudo dnf remove tmux`.

## zellij

- **Why:** modern terminal multiplexer with built-in UI/panes and a Tokyo Night theme; alternative to tmux.
- **What:** config sets `theme "tokyo-night"`, mouse mode, scrollback 10000, wl-copy clipboard, `default_shell "/usr/bin/zsh"`, startup tips off.
- **How to use:** `zellij` starts a session; `Ctrl+G` toggles pane/locked mode; `Ctrl+P` then `n`/`r`/`d` for new pane/right/down; `Ctrl+T` new tab; `Ctrl+O` session manager; `Ctrl+Q` quit. (See `zellij setup --dump-keybinds default` or press `Ctrl+G` for hints.) Sessions persist with `zellij attach <name>`.
- **Where:** binary `~/.local/bin/zellij` (v0.46.1); config `~/.config/zellij/config.kdl`; data/cache `~/.local/share/zellij`, `~/.cache/zellij`.
- **Customize:** edit `config.kdl`: `theme "catppuccin-mocha"` / `"gruvbox-dark"` / `"tokyo-night-storm"` (built-in), `pane_frames false`, `simplified_ui true` if arrows don't render; `zellij setup --check` validates the config. Layouts in `~/.config/zellij/layouts/`.
- **Troubleshooting:** `zellij setup --check` for config validity; if it complains about arrow separators, use a Nerd Font or `simplified_ui true`; stuck in a mode → `Ctrl+G`; `zellij delete-all-sessions --force` resets sessions if needed.
- **Remove:** delete `~/.config/zellij/config.kdl`; `rm ~/.local/bin/zellij`; delete `~/.local/share/zellij` and `~/.cache/zellij`. Reinstall from GitHub release or `cargo install --locked zellij`.

## Neovim + kickstart.nvim

- **Why:** modern editor preconfigured for learning/extending; install chosen was kickstart.nvim.
- **What:** Neovim 0.13 with kickstart.nvim (single heavily commented `init.lua`, uses built-in `vim.pack` instead of lazy.nvim); includes telescope, tokyonight, blink.cmp, LSP (mason), treesitter, gitsigns, which-key, todo-comments, conform, mini.nvim, etc. 19 plugins pre-installed.
- **How to use:** `nvim` (first launch may finish tree-sitter parser downloads). `:Tutor` learns basics; `Space` is leader (press `Space` and wait for which-key); `Space sf` find files, `Space sg` live grep (needs `rg`), `Space sh` help, `Space e` file explorer, `:checkhealth`, `:Mason` manage LSP servers/formatters, `:TSInstall <lang>` treesitter parsers. `:q` quit, `:w` save.
- **Where:** binary `~/.local/bin/nvim` (v0.13.0) → `~/.local/opt/nvim-linux-x86_64`; config `~/.config/nvim/init.lua` + `~/.config/nvim/lua/`; plugins `~/.local/share/nvim/site/pack/core/opt/`; parsers/queries `~/.local/share/nvim/site/{parser,queries}`; mason data `~/.local/share/nvim/mason`.
- **Customize:** edit `~/.config/nvim/init.lua` (options near top, keymaps around `Keymaps`, plugin setup near bottom; kickstart lists optional extras like LSP server config, colorscheme). Plugin management with `vim.pack`: `:lua vim.pack.update()`, inspect `:h vim.pack`.
- **Troubleshooting:** errors on launch → `nvim --headless "+checkhealth" +qa` or `:checkhealth`; missing `rg`/`fd` breaks telescope → install `ripgrep`/`fd-find`; treesitter parsers still building → `:TSUpdate` and wait; if config breaks, start clean with `nvim -u NONE`; reset config by `mv ~/.config/nvim ~/.config/nvim.bak` and re-clone kickstart.
- **Remove:** `rm -rf ~/.config/nvim ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim`; `rm ~/.local/bin/nvim`; delete `~/.local/opt/nvim-linux-x86_64`. (`sudo dnf remove neovim` if you installed the Fedora package.)

## opencode AI helpers & completions

- **Why:** terminal "chat completions" experience: ask AI from the shell, generate commands, explain things; uses your existing opencode setup (no new API keys).
- **What:** zsh functions in `~/.config/zsh/functions/ai.zsh`:
    - `ai "question"` → one-shot answer (`opencode run "$*"`)
    - `chat` → full opencode TUI in current dir (`opencode "$@"`)
    - `?? describe a task` → prints only a zsh command (review before running!)
    - `explain "command or error"` → concise explanation, no edits
    - `local-ai`, `local-??`, `local-explain` → same via local Ollama model (see Ollama section)
    - Tab completions for `opencode` flags via `~/.config/zsh/completions/_opencode` (generated with `opencode --completions zsh`)
- **How to use:** `?? find files larger than 100MB` → copy/run command; `ai "summarize this repo"`; `explain "zsh: command not found: lg"`; `chat` for interactive sessions. `opencode` remains installed at `~/.opencode/bin/opencode` (v2.6.4); `~/.zshrc` adds `~/.opencode/bin` to PATH so the helpers work in fresh Ghostty-launched shells too (`command -v opencode` to verify).
- **Where:** functions `~/.config/zsh/functions/ai.zsh` (loaded by `30-tools.zsh`); completions `~/.config/zsh/completions/_opencode`; opencode config `~/.config/opencode/` (`cli.json` UI settings, `opencode.jsonc` provider config; `service.json` holds a local password — don't share).
- **Customize:** edit prompt wording / add aliases in `ai.zsh`; set `OLLAMA_LOCAL_MODEL=...` for local helpers; change opencode default model via `/models` or `opencode.jsonc`; opencode theme in `~/.config/opencode/cli.json`.
- **Troubleshooting:** `opencode: command not found` in zsh → check `~/.zshrc` includes `$HOME/.opencode/bin` in `path=(...)` (add it to `~/.config/zsh/conf.d/05-path.zsh` if missing) and that `~/.opencode/bin/opencode` exists; AI returns permission/tool errors → run `chat` interactively or check model/config via `opencode models`; `??` gives a risky command → always review, never blind-run; test completions with `opencode --completions zsh | head`; reinstall opencode with `opencode upgrade` / see opencode docs.
- **Remove:** remove the opencode functions block from `ai.zsh` (or the whole file + its source line in `30-tools.zsh`); remove `~/.config/zsh/completions/_opencode`; remove opencode itself with `opencode uninstall` if desired; delete `~/.config/opencode` and `~/.local/share/opencode` for full removal.

## Local Ollama (and opencode/zsh wiring)

### Hardware reality check for this machine

- GPU: **NVIDIA GeForce GTX 1050 Mobile, 4 GB VRAM** (driver 580.196.07; `nvidia-smi` works).
- RAM: **7.6 GB total** (keep other apps light while running a model).
- Recommended model: **`qwen2.5-coder:3b`** (~1.9 GB, Q4) — fits in 4 GB VRAM and is good at code/commands.
  Avoid 7B+ models (they spill to CPU and get slow); smaller/faster alternatives if needed: `qwen2.5-coder:1.5b` (~1 GB) or `gemma3:1b` (~0.8 GB).
- Check GPU usage after loading: `ollama ps` → `Processor` column should show `100% GPU`.

### Install — official script + systemd service (recommended, needs sudo)

```bash
curl -fsSL https://ollama.com/install.sh | sh
ollama --version
sudo systemctl status ollama --no-pager
ollama pull qwen2.5-coder:3b
ollama run qwen2.5-coder:3b "hello"
```

- Installs `/usr/local/bin/ollama`, libraries under `/usr/local/lib/ollama`, systemd unit `/etc/systemd/system/ollama.service`, service user `ollama` (home `/usr/share/ollama`), models `/usr/share/ollama/.ollama/models`, and adds your user to the `ollama` group.
- Verify GPU: `ollama ps` shows `100% GPU`; logs: `journalctl -u ollama -n 50 --no-pager`.
- `ollama` commands talk to the running service at `http://127.0.0.1:11434`.
- Models live in `~/.ollama/models`; data/config in `~/.ollama/`; binary symlinked in `~/.local/bin/ollama`; logs via `journalctl --user -u ollama -n 50 --no-pager`.
- If the binary complains it cannot find GPU libraries, set `Environment=OLLAMA_LIBRARY_PATH=%h/.local/opt/ollama/lib/ollama` in the unit and restart.

### Wiring already applied in this session

1. **opencode** (`~/.config/opencode/opencode.jsonc`) — adds the Ollama provider:
    ```jsonc
    {
    	"$schema": "https://opencode.ai/config.json",
    	"providers": {
    		"ollama": {
    			"settings": { "baseURL": "http://127.0.0.1:11434/v1" },
    		},
    	},
    }
    ```
    Once Ollama is running and a model is pulled, opencode auto-discovers completion models from `127.0.0.1:11434`:
    ```bash
    curl -s http://127.0.0.1:11434/api/tags | head   # server check
    opencode models | grep ollama                     # should list ollama/qwen2.5-coder:3b
    opencode run -m ollama/qwen2.5-coder:3b "explain this repo in 3 bullets"
    # or inside the opencode TUI: /models → pick the ollama model
    ```
    If discovery doesn't list it, add the model explicitly under `providers.ollama.models` (`"qwen2.5-coder:3b": { "name": "Qwen2.5 Coder 3B (local)" }`).
2. **zsh helpers** (`~/.config/zsh/functions/ai.zsh`) — `local-ai`, `local-??`, `local-explain` run the local model via `ollama run "$OLLAMA_LOCAL_MODEL"` (default `qwen2.5-coder:3b`); `ai`/`??`/`explain`/`chat` stay on opencode's configured cloud/free models. Override model per shell with `export OLLAMA_LOCAL_MODEL=qwen2.5-coder:1.5b`. Until Ollama is installed, these print a friendly message and return 127.

### How to use / customize Ollama

- Everyday commands: `ollama list`, `ollama ps`, `ollama pull <model>`, `ollama rm <model>`, `ollama run <model> "prompt"`, `ollama show <model>`, `ollama serve` (if not using service).
- Server env vars (systemd): `sudo systemctl edit ollama` and add lines under `[Service]`:
    ```ini
    Environment="OLLAMA_HOST=127.0.0.1:11434"
    Environment="OLLAMA_KEEP_ALIVE=10m"
    Environment="OLLAMA_CONTEXT_LENGTH=8192"
    Environment="OLLAMA_KV_CACHE_TYPE=q8_0"
    Environment="OLLAMA_NO_CLOUD=1"
    ```
    Then `sudo systemctl daemon-reload && sudo systemctl restart ollama`. For user mode, edit `~/.config/systemd/user/ollama.service` and use `systemctl --user daemon-reload && systemctl --user restart ollama`.
- Change models directory: `OLLAMA_MODELS=/path` (system service user `ollama` needs ownership: `sudo chown -R ollama:ollama /path`).
- Disable cloud features for pure-local usage: `OLLAMA_NO_CLOUD=1` or `{"disable_ollama_cloud": true}` in `~/.ollama/server.json` (user mode) — restart service. Default bind is localhost only; don't expose `0.0.0.0` unless you understand the risks.
- Default local helper model: `export OLLAMA_LOCAL_MODEL=...` in `~/.zshrc` or edit `ai.zsh`.

### If Ollama goes wrong

- Service down → `systemctl status ollama` (or `systemctl --user status ollama`), `journalctl -u ollama -n 100 --no-pager`; restart `sudo systemctl restart ollama`.
- Port in use → `ss -ltnp | grep 11434`; change `OLLAMA_HOST` or stop the conflicting process.
- API check → `curl -s http://127.0.0.1:11434/api/tags`; logs show model load errors.
- Slow or high RAM/VRAM → `ollama ps` shows `CPU/GPU` split; use a smaller model, lower `OLLAMA_CONTEXT_LENGTH`, close other apps; `ollama stop <model>` unloads it.
- GPU not used → verify `nvidia-smi`, driver installed (580 present); Option B archive includes CUDA libs; check `journalctl` for "no compatible GPUs found".
- opencode doesn't show Ollama models → ensure service is running and reachable (`curl .../api/tags`), baseURL includes `/v1` in `opencode.jsonc`, then restart opencode; per opencode docs, discovery only lists models whose metadata includes the `completion` capability.
- Re-run installer to upgrade: `curl -fsSL https://ollama.com/install.sh | sh` (system) or re-download the tarball (user).

### How to remove Ollama

- Remove model only: `ollama rm qwen2.5-coder:3b`.
- Option A system install:
    ```bash
    sudo systemctl disable --now ollama
    sudo rm -f /etc/systemd/system/ollama.service
    sudo systemctl daemon-reload
    sudo rm -rf /usr/local/bin/ollama /usr/local/lib/ollama /usr/share/ollama
    sudo userdel ollama 2>/dev/null || true
    rm -rf ~/.ollama
    ```
- Option B user install:
    ```bash
    systemctl --user disable --now ollama.service
    rm -f ~/.config/systemd/user/ollama.service ~/.local/bin/ollama
    systemctl --user daemon-reload
    rm -rf ~/.local/opt/ollama ~/.ollama /tmp/ollama-linux-amd64.tar.zst
    ```
- Wiring removal: delete the `providers.ollama` block in `~/.config/opencode/opencode.jsonc` (or remove the file) and remove the `# --- Local Ollama helpers` section from `~/.config/zsh/functions/ai.zsh`.

## References

- Starship: https://starship.rs/ · presets https://starship.rs/presets/ · config https://starship.rs/config/ · advanced https://starship.rs/advanced-config/
- Zsh: https://www.zsh.org/ · zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions · zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting · fzf-tab https://github.com/Aloxaf/fzf-tab
- fzf https://github.com/junegunn/fzf · zoxide https://github.com/ajeetdsouza/zoxide · eza https://github.com/eza-community/eza · bat https://github.com/sharkdp/bat
- atuin https://atuin.sh/ (docs https://docs.atuin.sh/) · lazygit https://github.com/jesseduffield/lazygit · delta https://github.com/dandavison/delta
- direnv https://direnv.net/ · mise https://mise.jdx.dev/ · zellij https://zellij.dev/ (config docs https://zellij.dev/documentation/) · tmux https://github.com/tmux/tmux/wiki
- Ghostty config https://ghostty.org/docs/config (run `ghostty +list-themes`, `ghostty +validate-config`) · Nerd Fonts https://www.nerdfonts.com/
- Neovim kickstart https://github.com/nvim-lua/kickstart.nvim · Neovim https://neovim.io/doc/
- opencode https://opencode.ai/docs/ (providers https://opencode.ai/docs/providers/ → Ollama section)
- Ollama https://ollama.com/ · docs https://docs.ollama.com/ (FAQ, GPU, troubleshooting)
