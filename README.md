# Dotfiles

Personal dotfiles and bootstrap scripts for a Fedora + Ghostty + Zsh terminal setup.

## Layout

- `terminal/` — terminal and editor environment setup
  - `setup.md` — full documentation: what is installed, config locations, customization, and troubleshooting
  - `setup.sh` — install packages, user-space tools, and config files
  - `backup.sh` — archive current configs into `~/config-backups/`
  - `uninstall.sh` — roll back the setup

## Quick start

```bash
cd ~/dev/dotfiles
./terminal/setup.sh          # full install (sudo for dnf/chsh)
./terminal/setup.sh --no-sudo
./terminal/backup.sh
./terminal/uninstall.sh
```

Start with `terminal/setup.md` before running anything — it owns all setup details and rollback instructions.
