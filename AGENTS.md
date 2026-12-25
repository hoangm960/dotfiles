# AGENTS.md

## Scope
- Personal Arch Linux dotfiles repo (no app build/test pipeline, no CI).
- Root scripts are the real entrypoints; `README.md` is the human-facing guide. Keep `README.md` in sync when script behavior/flags change.

## Commands (verified)
- Full setup: `./install.sh` (runs packages then GRUB).
- Partial setup: `./install.sh --packages-only` or `./install.sh --grub-only`.
- Direct scripts: `./install-packages.sh`, `./install-grub.sh`, `./secureboot.sh`.
- Secure Boot: `./secureboot.sh` (interactive confirmations) or `./secureboot.sh -y` (non-interactive).
- Safe syntax check only: `bash -n install.sh install-packages.sh install-grub.sh secureboot.sh grub-theme/install.sh`.

## Operational gotchas
- Root scripts use `set -e` and make real system changes with `sudo` (pacman/yay installs, `/etc/default/grub` edits, GRUB theme copy, `grub-mkconfig`, `sbctl`, `grub-install`). Do not run them as "tests".
- `install-packages.sh` is Arch-specific (`pacman`/`yay`, `--needed`); it installs `yay` via `pacman` if missing (not an AUR bootstrap). It also installs `opencode`/`obsidian` via `pacman` at the end.
- `install-grub.sh` copies repo `grub/etc/default/grub` to `/etc/default/grub` (`cp -an` backup to `/etc/default/grub.bak`), installs theme to `/usr/share/grub/themes/SpideyTracker`, sets `GRUB_THEME`, then rebuilds config via `update-grub` / `grub-mkconfig` / `grub2-mkconfig` (no `grub-install`).
- `secureboot.sh` expects firmware Secure Boot in Setup Mode. It may run `grub-install` (`--target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB --modules="tpm" --disable-shim-lock`), enroll keys with `--microsoft`, auto-sign unsigned files via `sbctl verify | sed 's/✗ /sbctl sign -s /e'`, then rebuilds `/boot/grub/grub.cfg` only.
- `grub-theme/install.sh` is a standalone/theme-only installer (not executable in repo, no `set -e`); it installs `SpideyTracker_theme` but does not copy `grub/etc/default/grub`.

## Repo layout
- Dotfiles are stow-style package dirs mirroring `$HOME` (e.g. `nvim/.config/nvim`, `fish/.config/fish`, `tmux/.config/tmux`, `hypr/.config/...`). `stow` is installed by the package script, but no stow/apply wrapper exists in this repo.
- `grub/` holds tracked GRUB default config (`grub/etc/default/grub`) used by `install-grub.sh`.
- `grub-theme/SpideyTracker_theme/` is the installable GRUB theme payload (`theme.txt`, assets). `grub-theme/SpideyTracker/` contains source/project files (e.g. `.grubstudio.json`, fonts).

## Local/ignored files
- `.gitignore` ignores local/generated items: `nvim/.config/nvim/lazy-lock.json`, tmux plugins (`tmux/.config/tmux/plugins/`, keep `!tmux/.config/tmux/plugins/tpm`), fcitx5 cache/crash files, and `grub-theme/opencode.json`.
- `grub-theme/opencode.json` is local-only MCP config for the GRUB theme workspace (`http://127.0.0.1:3847/mcp`); treat as local config, not repo-wide policy.
