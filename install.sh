#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

run_packages=true
run_grub=true
optional_mode=""

usage() {
  cat <<'EOF'
Usage: ./install.sh [--packages-only|--grub-only] [--with-optional|--no-optional]

Options:
  --packages-only    Run package installation only
  --grub-only        Run GRUB setup only
  --with-optional    Install all optional package categories (passed to install-packages.sh)
  --no-optional      Skip all optional package categories (passed to install-packages.sh)
  -h, --help         Show this help
EOF
}

for arg in "$@"; do
  case "$arg" in
    --packages-only) run_grub=false ;;
    --grub-only) run_packages=false ;;
    --with-optional) optional_mode="--with-optional" ;;
    --no-optional) optional_mode="--no-optional" ;;
    -h|--help)
      usage
      exit 0
      ;;
    *)
      echo "Unknown arg: $arg" >&2
      usage >&2
      exit 1
      ;;
  esac
done

if [[ "$run_packages" == true ]]; then
  if [[ -n "$optional_mode" ]]; then
    bash "$SCRIPT_DIR/install-packages.sh" "$optional_mode"
  else
    bash "$SCRIPT_DIR/install-packages.sh"
  fi
fi

if [[ "$run_grub" == true ]]; then
  bash "$SCRIPT_DIR/install-grub.sh"
fi

echo "=== Install complete ==="
