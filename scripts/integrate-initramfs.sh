#!/bin/sh
set -eu

WORK="$PWD/build"
ISO="$WORK/tinycore.iso"
SRC="$WORK/source"
INIT="$WORK/initramfs"

mkdir -p "$INIT"

xorriso -osirrox on -indev "$ISO" -extract / "$SRC"

gzip -dc "$SRC/boot/corepure64.gz" | (cd "$INIT" && cpio -idm --quiet)

cp -a rootfs/. "$INIT/"

mkdir -p "$SRC/cde/optional"

while IFS= read -r extension; do
    [ -n "$extension" ] || continue
    grep -qxF "$extension" "$SRC/cde/onboot.lst" || echo "$extension" >> "$SRC/cde/onboot.lst"
done < config/onboot.lst

(
    cd "$INIT"
    find . -print | cpio -o -H newc --quiet | gzip -9
) > "$SRC/boot/corepure64.gz"

echo "TinyMikuCore initramfs integrated."
