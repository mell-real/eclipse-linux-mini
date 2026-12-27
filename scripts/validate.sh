#!/bin/sh
set -eu

echo "Checking TinyMikuCore 0.4 source..."

for f in README.md scripts/build-iso.sh scripts/install-build-deps.sh rootfs/etc/tinymikucore-release rootfs/usr/local/bin/tinymikucore-about rootfs/usr/local/bin/tinymikucore-pkg rootfs/home/tc/.xsession rootfs/home/tc/.fluxbox/menu; do
    if [ ! -f "$f" ]; then
        echo "MISSING: $f"
        exit 1
    fi
done

sh -n scripts/install-build-deps.sh
sh -n scripts/validate.sh
bash -n scripts/build-iso.sh

echo "Source files look OK."
echo "Note: ISO boot has not been tested."
