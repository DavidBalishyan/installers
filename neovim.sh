#!/usr/bin/env bash
set -e

echo "[+] Detecting OS..."

if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "[-] Unsupported OS (no /etc/os-release)"
    exit 1
fi

echo "[+] OS detected: $OS"

install_deps_debian() {
    sudo apt update
    sudo apt install -y \
        cmake ninja-build gettext libtool libtool-bin \
        autoconf automake g++ pkg-config curl git \
        libncurses5-dev libncursesw5-dev \
        libunibilium-dev libvterm-dev
}

install_deps_fedora() {
    sudo dnf install -y \
        cmake ninja-build gcc gcc-c++ gettext \
        libtool autoconf automake \
        pkgconf-pkg-config curl git \
        ncurses-devel \
        libunibilium-devel libvterm-devel
}

install_deps_arch() {
    sudo pacman -Sy --noconfirm \
        base-devel cmake ninja gettext libtool \
        autoconf automake pkgconf curl git \
        ncurses \
        unibilium libvterm
}

case "$OS" in
    ubuntu|debian)
        install_deps_debian
        ;;
    fedora)
        install_deps_fedora
        ;;
    arch|manjaro|endeavouros)
        install_deps_arch
        ;;
    *)
        echo "[-] Unsupported distro: $OS"
        exit 1
        ;;
esac

echo "[+] Cloning Neovim repository..."
rm -rf neovim
git clone https://github.com/neovim/neovim.git
cd neovim

echo "[+] Building Neovim..."
make CMAKE_BUILD_TYPE=Release -j"$(nproc)"

echo "[+] Installing Neovim (requires sudo)..."
sudo make install

echo "[+] Done! Run: nvim"
