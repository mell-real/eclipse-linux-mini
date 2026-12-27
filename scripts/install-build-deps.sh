#!/bin/sh
set -eu

if [ "$(id -u)" -eq 0 ]; then
    SUDO=""
elif command -v sudo >/dev/null 2>&1; then
    SUDO="sudo"
else
    echo "ERROR: Run as root or install sudo."
    exit 1
fi

if [ ! -r /etc/os-release ]; then
    echo "ERROR: Cannot identify this Linux distribution (/etc/os-release missing)."
    exit 1
fi

. /etc/os-release

case "${ID:-}" in
    debian|ubuntu|linuxmint|pop)
        $SUDO apt-get update
        $SUDO apt-get install -y bash curl xorriso cpio gzip findutils file \
            grub-pc-bin grub-efi-amd64-bin mtools dosfstools unzip
        ;;
    fedora)
        $SUDO dnf install -y bash curl xorriso cpio gzip findutils file \
            grub2-tools grub2-tools-extra mtools dosfstools unzip
        ;;
    arch|manjaro)
        $SUDO pacman -Sy --needed --noconfirm bash curl libisoburn cpio gzip \
            findutils file grub mtools dosfstools unzip
        ;;
    alpine)
        $SUDO apk update
        $SUDO apk add bash curl xorriso cpio gzip findutils file \
            grub grub-bios mtools dosfstools unzip
        ;;
    *)
        echo "ERROR: Unsupported distribution: ${ID:-unknown}"
        echo "Install bash, curl, xorriso, cpio, gzip, findutils, file,"
        echo "GRUB BIOS/UEFI tools, mtools, dosfstools, and unzip manually."
        exit 1
        ;;
esac

echo "Build dependencies installed. Run ./scripts/validate.sh to verify the environment."
