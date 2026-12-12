#!/bin/bash

# Grub2 Theme Installer — Generated with Grub Designer

ROOT_UID=0
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="/usr/share/grub/themes"
THEME_NAME="SpideyTracker"
DISPLAY_NAME="SpideyTracker"
SOURCE_DIR="${SCRIPT_DIR}/${THEME_NAME}_theme"

MAX_DELAY=20                                        # max delay for user to enter root password

# COLORS (Grub Designer Studio Palette - ANSI 256-color)
CDEF="\033[0m"                                     # default reset
CMUTED="\033[38;5;103m"                            # studio muted (#8A909E)
CACCENT="\033[38;5;69m"                            # studio brand accent (#4F75FF)
CCIN="\033[38;5;111m"                              # studio info accent (#9BB4FF)
CGSC="\033[38;5;78m"                               # studio success (emerald-400)
CRER="\033[38;5;210m"                              # studio error (rose-400)
CWAR="\033[38;5;220m"                              # studio warning (amber-400)
b_CACCENT="\033[1;38;5;111m"                       # bold studio accent
b_CCIN="\033[1;38;5;111m"                          # bold info color
b_CGSC="\033[1;38;5;78m"                           # bold success color
b_CRER="\033[1;38;5;210m"                          # bold error color
b_CWAR="\033[1;38;5;220m"                          # bold warning color

# Print formatted messages with Studio colors
prompt () {
  case ${1} in
    "-s"|"--success")
      shift
      echo -e "${b_CGSC}$*${CDEF}";;
    "-e"|"--error")
      shift
      echo -e "${b_CRER}$*${CDEF}";;
    "-w"|"--warning")
      shift
      echo -e "${b_CWAR}$*${CDEF}";;
    "-i"|"--info")
      shift
      echo -e "${b_CCIN}$*${CDEF}";;
    *)
      echo -e "$*"
      ;;
  esac
}

# Welcome banner
echo -e ""
echo -e "${CACCENT}  ****************************************${CDEF}"
echo -e "${b_CACCENT}  *  ${DISPLAY_NAME} - Grub2 Theme${CDEF}"
echo -e "${CMUTED}  *  Generated with Grub Designer${CDEF}"
echo -e "${CACCENT}  ****************************************${CDEF}"

# Check command availability
function has_command() {
  command -v "$1" > /dev/null 2>&1
}

# Validate theme source directory before modifying system files
if [[ ! -f "${SOURCE_DIR}/theme.txt" ]]; then
  prompt -e "\n [ Error! ] -> Theme files not found at: ${SOURCE_DIR}/theme.txt\n"
  exit 1
fi

prompt -w "\nChecking for root access...\n"

# Checking for root access and proceed if it is present
if [ "$UID" -eq "$ROOT_UID" ]; then

  # Create themes directory if not exists
  prompt -i "\nChecking for the existence of themes directory...\n"
  [[ -d "${THEME_DIR}/${THEME_NAME}" ]] && rm -rf "${THEME_DIR:?}/${THEME_NAME}"
  mkdir -p "${THEME_DIR}/${THEME_NAME}"

  # Copy theme
  prompt -i "\nInstalling ${DISPLAY_NAME} theme...\n"
  cp -a "${SOURCE_DIR}/." "${THEME_DIR}/${THEME_NAME}/"

  # Set theme
  prompt -i "\nSetting ${DISPLAY_NAME} as default...\n"

  # Backup grub config
  cp -an /etc/default/grub /etc/default/grub.bak

  grep "GRUB_THEME=" /etc/default/grub 2>&1 >/dev/null && sed -i '/GRUB_THEME=/d' /etc/default/grub

  echo "GRUB_THEME=\"${THEME_DIR}/${THEME_NAME}/theme.txt\"" >> /etc/default/grub

  # Update grub config
  prompt -i "\nUpdating grub config...\n"
  if has_command update-grub; then
    update-grub
  elif has_command grub-mkconfig; then
    grub-mkconfig -o /boot/grub/grub.cfg
  elif has_command grub2-mkconfig; then
    if [[ -d /boot/grub2 ]]; then
      grub2-mkconfig -o /boot/grub2/grub.cfg
    elif has_command dnf; then
      grub2-mkconfig -o /boot/efi/EFI/fedora/grub.cfg
    else
      grub2-mkconfig -o /boot/grub2/grub.cfg
    fi
  fi

  # Success message
  prompt -s "\n\t          ***************\n\t          *  All done!  *\n\t          ***************\n"

else

  # Error message
  prompt -e "\n [ Error! ] -> Run me as root "

  # Persisted execution of the script as root
  read -r -p "[ trusted ] specify the root password : " -t"${MAX_DELAY}" -s
  echo ""
  if [[ -n "$REPLY" ]]; then
    sudo -S <<< "$REPLY" "$0"
  else
    prompt -w "\n Operation canceled. Bye"
    exit 1
  fi
fi
