#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_NAME="SpideyTracker"
THEME_SRC="$SCRIPT_DIR/grub-theme/${THEME_NAME}_theme"
GRUB_DEFAULT_SRC="$SCRIPT_DIR/grub/etc/default/grub"
THEME_DST="/usr/share/grub/themes/$THEME_NAME"

if [[ ! -f "$THEME_SRC/theme.txt" ]]; then
  echo "Theme not found: $THEME_SRC/theme.txt" >&2
  exit 1
fi

if [[ ! -f "$GRUB_DEFAULT_SRC" ]]; then
  echo "GRUB default config not found: $GRUB_DEFAULT_SRC" >&2
  exit 1
fi

echo "=== Installing GRUB config ==="
sudo cp -an /etc/default/grub /etc/default/grub.bak
sudo cp "$GRUB_DEFAULT_SRC" /etc/default/grub

echo "=== Installing GRUB theme: $THEME_NAME ==="
sudo rm -rf "$THEME_DST"
sudo mkdir -p "$THEME_DST"
sudo cp -a "$THEME_SRC/." "$THEME_DST/"

if grep -q '^GRUB_THEME=' /etc/default/grub; then
  sudo sed -i "s|^GRUB_THEME=.*|GRUB_THEME=\"$THEME_DST/theme.txt\"|" /etc/default/grub
else
  echo "GRUB_THEME=\"$THEME_DST/theme.txt\"" | sudo tee -a /etc/default/grub >/dev/null
fi

echo "=== Rebuilding GRUB config ==="
if command -v update-grub >/dev/null 2>&1; then
  sudo update-grub
elif command -v grub-mkconfig >/dev/null 2>&1; then
  sudo grub-mkconfig -o /boot/grub/grub.cfg
elif command -v grub2-mkconfig >/dev/null 2>&1; then
  if [[ -d /boot/grub2 ]]; then
    sudo grub2-mkconfig -o /boot/grub2/grub.cfg
  else
    sudo grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg
  fi
else
  echo "No grub-mkconfig command found" >&2
  exit 1
fi

echo "=== GRUB install complete ==="
