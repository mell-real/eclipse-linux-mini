
#!/bin/bash
set -euo pipefail

WORK="$PWD/build"
ISO="$WORK/tinycore.iso"
SRC="$WORK/source"
INIT="$WORK/initramfs"
EXT="$WORK/extensions"
OUTPUT="$PWD/dist/EMini-0.4.iso"

echo "=== Building EMini 0.4 ==="

# Preserve downloaded extensions
rm -rf "$EXT"
mkdir -p "$EXT"

if [ -d "$SRC/cde/optional" ]; then
    cp -a "$SRC/cde/optional/." "$EXT/"
fi

# Extract original Tiny Core ISO
rm -rf "$SRC"
mkdir -p "$SRC"

xorriso -osirrox on -indev "$ISO" -extract / "$SRC"

# Restore extensions
mkdir -p "$SRC/cde/optional"
cp -a "$EXT/." "$SRC/cde/optional/"

# Prepare a clean initramfs
rm -rf "$INIT"
mkdir -p "$INIT"

gzip -dc "$SRC/boot/corepure64.gz" |
    (cd "$INIT" && cpio -idm --quiet)

# Integrate EMini root filesystem
cp -a rootfs/. "$INIT/"

# Force Fastfetch configuration
mkdir -p "$INIT/home/tc/.config/fastfetch"
mkdir -p "$INIT/usr/local/share/emini"

cp rootfs/home/tc/.config/fastfetch/config.jsonc \
   "$INIT/home/tc/.config/fastfetch/config.jsonc"

cp rootfs/usr/local/share/emini/logo.txt \
   "$INIT/usr/local/share/emini/logo.txt"

# Add extensions to onboot list
touch "$SRC/cde/onboot.lst"

while IFS= read -r extension; do
    [ -n "$extension" ] || continue
    grep -qxF "$extension" "$SRC/cde/onboot.lst" ||
        echo "$extension" >> "$SRC/cde/onboot.lst"
done < config/onboot.lst

# Rebuild initramfs
(
    cd "$INIT"
    find . -print | cpio -o -H newc --quiet | gzip -9
) > "$SRC/boot/corepure64.gz"

# Build ISO
mkdir -p "$(dirname "$OUTPUT")"

xorriso -as mkisofs \
    -r -J -joliet-long \
    -V "EMINI_04" \
    -o "$OUTPUT" \
    -b boot/isolinux/isolinux.bin \
    -c boot/isolinux/boot.cat \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    "$SRC"

echo "=== EMini 0.4 ISO created ==="
echo "$OUTPUT"
