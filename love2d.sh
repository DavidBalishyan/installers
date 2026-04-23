#!/usr/bin/env bash
set -e

echo "[+] Detecting OS..."

OS=""
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
else
    echo "Unsupported OS (no /etc/os-release)"
    exit 1
fi

echo "[+] OS detected: $OS"

install_deps_debian() {
    sudo apt update
    sudo apt install -y \
        build-essential cmake git \
        libsdl2-dev libsdl3-dev \
        libopenal-dev \
        libvorbis-dev libogg-dev \
        libtheora-dev \
        libmodplug-dev \
        libmpg123-dev \
        libfreetype6-dev \
        libharfbuzz-dev \
        libjpeg-dev \
        libpng-dev \
        libwebp-dev \
        libtiff-dev \
        libluajit-5.1-dev \
        libphysfs-dev
}

install_deps_fedora() {
    sudo dnf install -y \
        gcc gcc-c++ cmake git \
        SDL2-devel SDL3-devel \
        openal-soft-devel \
        libvorbis-devel libogg-devel \
        libtheora-devel \
        libmodplug-devel \
        mpg123-devel \
        freetype-devel harfbuzz-devel \
        libjpeg-turbo-devel libpng-devel libwebp-devel libtiff-devel \
        luajit-devel physfs-devel
}

install_deps_arch() {
    sudo pacman -Sy --noconfirm \
        base-devel cmake git \
        sdl2 sdl3 \
        openal \
        libvorbis libogg \
        libtheora \
        libmodplug \
        mpg123 \
        freetype2 harfbuzz \
        libjpeg-turbo libpng libwebp libtiff \
        luajit physfs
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
        echo "Unsupported distro: $OS"
        exit 1
        ;;
esac

echo "[+] Cloning LÖVE..."
rm -rf love-src
git clone https://github.com/love2d/love.git love-src
cd love-src

echo "[+] Building..."
cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr/local
cmake --build build -j$(nproc)

echo "[+] Installing..."
sudo cmake --install build

echo "[+] Updating linker cache..."
sudo ldconfig

echo "[+] Done! Run with: love"
