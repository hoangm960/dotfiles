#!/bin/bash
set -e

optional_mode="prompt"

usage() {
    cat <<'EOF'
Usage: ./install-packages.sh [--with-optional|--no-optional]

Options:
  --with-optional   Install all optional packages without prompts
  --no-optional     Skip all optional packages without prompts
  -h, --help        Show this help
EOF
}

for arg in "$@"; do
    case "$arg" in
        --with-optional) optional_mode="all" ;;
        --no-optional) optional_mode="none" ;;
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

have_tty=false
if [[ -t 0 ]]; then
    have_tty=true
fi

prompt_choice() {
    local prompt="$1"
    local reply
    if [[ "$have_tty" != true ]]; then
        echo "n"
        return
    fi
    read -rp "$prompt" reply || true
    reply="${reply:-n}"
    printf '%s' "$reply"
}

install_pacman_pkgs() {
    local -a pkgs=("$@")
    if ((${#pkgs[@]} > 0)); then
        sudo pacman -S --needed "${pkgs[@]}"
    fi
}

install_aur_pkgs() {
    local -a pkgs=("$@")
    if ((${#pkgs[@]} > 0)); then
        yay -S --needed "${pkgs[@]}"
    fi
}

select_packages() {
    local -n _src=$1
    local -n _out=$2
    local pkg reply
    _out=()
    for pkg in "${_src[@]}"; do
        reply=$(prompt_choice "  Install $pkg? [y/N] ")
        case "$reply" in
            y|Y|yes|YES) _out+=("$pkg") ;;
        esac
    done
}

install_optional_category() {
    local name="$1"
    local -n _pacman=$2
    local -n _aur=$3
    local choice
    local -a selected_pacman=()
    local -a selected_aur=()

    echo ""
    echo "Optional category: $name"
    printf '  pacman: %s\n' "${_pacman[*]:- (none)}"
    printf '  aur:    %s\n' "${_aur[*]:- (none)}"

    case "$optional_mode" in
        all)
            choice="a"
            ;;
        none)
            choice="n"
            ;;
        prompt)
            choice=$(prompt_choice "Install $name packages? [a]ll / [s]elect / [n]one (default: n): ")
            ;;
    esac

    case "$choice" in
        a|A|all|ALL)
            selected_pacman=("${_pacman[@]}")
            selected_aur=("${_aur[@]}")
            ;;
        s|S|select|SELECT)
            if ((${#_pacman[@]} > 0)); then
                echo "Select pacman packages:"
                select_packages _pacman selected_pacman
            fi
            if ((${#_aur[@]} > 0)); then
                echo "Select AUR packages:"
                select_packages _aur selected_aur
            fi
            ;;
        *)
            echo "Skipping $name."
            return
            ;;
    esac

    if ((${#selected_pacman[@]} > 0)); then
        echo "Installing $name (pacman): ${selected_pacman[*]}"
        install_pacman_pkgs "${selected_pacman[@]}"
    fi

    if ((${#selected_aur[@]} > 0)); then
        echo "Installing $name (AUR): ${selected_aur[*]}"
        install_aur_pkgs "${selected_aur[@]}"
    fi
}

echo "=== Installing packages ==="

echo "Installing System & Base packages..."
install_pacman_pkgs \
    base \
    base-devel \
    grub \
    intel-ucode \
    sof-firmware \
    zram-generator \
    ufw \
    bluez \
    bluez-utils \
    brightnessctl \
    iw \
    iwd \
    ntfs-3g \
    sbctl \
    man-db \
    greetd \
    power-profiles-daemon \
    os-prober \
    evtest \
    exfatprogs \
    wl-clipboard \
    wtype

echo "Installing Shell & CLI packages..."
install_pacman_pkgs \
    starship \
    zoxide \
    stow \
    wget \
    fish \
    fzf \
    tmux \
    git \
    unzip

echo "Installing Audio packages..."
install_pacman_pkgs \
    pipewire \
    pipewire-alsa \
    pipewire-jack \
    pipewire-pulse \
    wireplumber \
    pavucontrol

echo "Installing Media & Graphics packages..."
install_pacman_pkgs \
    vlc \
    vlc-plugin-ffmpeg \
    imagemagick \
    ffmpegthumbnailer \
    imv \
    file-roller \
    tesseract \
    tesseract-data-eng \
    tesseract-data-vie

if command -v yay &>/dev/null || command -v pacman &>/dev/null; then
    if ! command -v yay &>/dev/null; then
        echo "Installing yay from AUR..."
        sudo pacman -S --needed yay
    fi

    echo "Installing AUR Helpers & Tools..."
    install_aur_pkgs \
        dsearch-bin

    echo "Installing GUI & Theming packages..."
    install_aur_pkgs \
        gtk-engine-murrine \
        tela-circle-icon-theme-dracula

    echo "Installing Display & Graphics packages..."
    install_aur_pkgs \
        greetd-dms-greeter-git

    echo "Installing AUR applications..."
    install_aur_pkgs \
        tmuxinator \
        zen-browser-bin \
        niri \
        xdg-terminal-exec-git

    echo "Installing GUI Tools packages..."
    install_pacman_pkgs \
        fcitx5-configtool \
        fcitx5-unikey \
        thunar \
        thunar-archive-plugin \
        thunar-volman \
        tumbler \
        fcitx5 \
        noto-fonts \
        noto-fonts-cjk \
        noto-fonts-emoji \
        ttf-jetbrains-mono-nerd

    echo "Installing Display & Graphics packages..."
    install_pacman_pkgs \
        dux-shell \
        dux-gop \
        nvidia-open \
        nvidia-utils \
        nvidia-settings \
        xwayland-satellite \
        xdg-desktop-portal-gnome \
        xdg-desktop-portal-gtk

    opt_dev_editor_pacman=(bun neovim kitty lazygit github-cli yarn fd tree-sitter-cli uv npm code matugen go mise cmake ninja)
    opt_dev_editor_aur=()
    install_optional_category "Dev / Editor & Tooling" opt_dev_editor_pacman opt_dev_editor_aur

    opt_dev_cloud_pacman=(aws-cli-v2 docker docker-compose mermaid-cli tectonic)
    opt_dev_cloud_aur=(playwright)
    install_optional_category "Dev / Cloud & Docs" opt_dev_cloud_pacman opt_dev_cloud_aur

    opt_apps_pacman=(timeshift opencode obsidian)
    opt_apps_aur=(onlyoffice-bin localsend-bin bluevein-bin yaak mister-download-manager-bin brave-origin-nightly-bin)
    install_optional_category "Apps / Productivity" opt_apps_pacman opt_apps_aur

    opt_media_pacman=(yazi jq)
    opt_media_aur=(spotify spicetify-bin)
    install_optional_category "CLI / Media Extras" opt_media_pacman opt_media_aur
fi

echo "=== Package installation complete ==="
