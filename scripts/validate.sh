#!/bin/sh
set -eu

ROOT=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$ROOT"

echo "Checking TinyMikuCore source and build environment..."

required_files="
README.md
DEVELOPMENT.md
scripts/build-iso.sh
scripts/install-build-deps.sh
rootfs/etc/os-release
rootfs/etc/tinymikucore-release
rootfs/usr/local/bin/tinymikucore-about
rootfs/usr/local/bin/tinymikucore-pkg
rootfs/usr/local/share/tinymikucore/logo.txt
rootfs/home/tc/.xsession
rootfs/home/tc/.fluxbox/menu
config/onboot.lst
build/tinycore.iso
"

for f in $required_files; do
    if [ ! -f "$f" ]; then
        echo "MISSING: $f"
        exit 1
    fi
done

for tool in bash xorriso cpio gzip find sed grep; do
    if ! command -v "$tool" >/dev/null 2>&1; then
        echo "MISSING BUILD TOOL: $tool"
        echo "Run ./scripts/install-build-deps.sh or install it manually."
        exit 1
    fi
done

sh -n scripts/install-build-deps.sh
sh -n scripts/validate.sh
sh -n scripts/integrate-initramfs.sh
bash -n scripts/build-iso.sh

if [ ! -s build/tinycore.iso ]; then
    echo "ERROR: build/tinycore.iso is empty."
    exit 1
fi

echo "Static validation passed."
echo "This does not prove that the ISO builds or boots successfully."
