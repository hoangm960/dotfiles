#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

run_packages=true
run_grub=true

for arg in "$@"; do
  case "$arg" in
    --packages-only) run_grub=false ;;
    --grub-only) run_packages=false ;;
    -h|--help)
      echo "Usage: ./install.sh [--packages-only|--grub-only]"
      exit 0
      ;;
    *)
      echo "Unknown arg: $arg" >&2
      echo "Usage: ./install.sh [--packages-only|--grub-only]" >&2
      exit 1
      ;;
  esac
done

if [[ "$run_packages" == true ]]; then
  bash "$SCRIPT_DIR/install-packages.sh"
fi

if [[ "$run_grub" == true ]]; then
  bash "$SCRIPT_DIR/install-grub.sh"
fi

echo "=== Install complete ==="
