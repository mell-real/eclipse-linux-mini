#!/bin/bash
set -euo pipefail

WORK="$PWD/build"
ISO="$WORK/tinycore.iso"
SRC="$WORK/source"
INIT="$WORK/initramfs"
EXT="$WORK/extensions"
MBR="$WORK/mbr"
OUTPUT="$PWD/dist/EMini-0.4.iso"

echo "=== Building Eclipse Linux Mini 0.4 ==="

[ -f "$ISO" ] || { echo "ERROR: Original Tiny Core ISO missing"; exit 1; }
[ -f rootfs/etc/os-release ] || { echo "ERROR: rootfs missing"; exit 1; }

# Preserve extensions
rm -rf "$EXT"
mkdir -p "$EXT"

if [ -d "$SRC/cde/optional" ]; then
    cp -a "$SRC/cde/optional/." "$EXT/"
fi

# Extract original ISO
rm -rf "$SRC" "$INIT" "$MBR"
mkdir -p "$SRC" "$INIT" "$MBR"

xorriso -osirrox on -indev "$ISO" -extract / "$SRC"

# Extract original boot images
xorriso -osirrox on -indev "$ISO" \
    -extract_boot_images "$MBR"

# Restore extensions
mkdir -p "$SRC/cde/optional"
cp -a "$EXT/." "$SRC/cde/optional/"

# Prepare initramfs
gzip -dc "$SRC/boot/corepure64.gz" |
    (cd "$INIT" && cpio -idm --quiet)

# Integrate EMini root filesystem
cp -a rootfs/. "$INIT/"


# Ensure logo and Fastfetch configuration
mkdir -p "$INIT/usr/local/share/emini"
mkdir -p "$INIT/home/tc/.config/fastfetch"

cp rootfs/usr/local/share/emini/logo.txt \
   "$INIT/usr/local/share/emini/logo.txt"

if [ -f rootfs/home/tc/.config/fastfetch/config.jsonc ]; then
    cp rootfs/home/tc/.config/fastfetch/config.jsonc \
       "$INIT/home/tc/.config/fastfetch/config.jsonc"
fi

# Update onboot list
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

# Update BIOS menu
sed -i \
    -e 's/MENU TITLE TinyCorePure64/MENU TITLE Eclipse Linux Mini 0.4/' \
    -e 's/MENU LABEL Boot TinyCorePure64$/MENU LABEL Boot Eclipse Linux Mini 0.4/' \
    -e 's/MENU LABEL Boot TinyCorePure64 (on slow devices, waitusb=5)/MENU LABEL Boot Eclipse Linux Mini 0.4 (slow devices)/' \
    "$SRC/boot/isolinux/isolinux.cfg"

# Update UEFI menu
cat > "$SRC/EFI/BOOT/grub/grub.cfg" <<'GRUB'
if loadfont unicode ; then
    set gfxmode=auto
    set gfxpayload=keep
    set gfxterm_font=unicode
    terminal_output gfxterm
fi

set default=0
set timeout=7

menuentry "Eclipse Linux Mini 0.4" {
    linux /boot/vmlinuz64 loglevel=3 cde vga=791
    initrd /boot/corepure64.gz
}

menuentry "Eclipse Linux Mini 0.4 (slow devices)" {
    linux /boot/vmlinuz64 loglevel=3 cde waitusb=5 vga=791
    initrd /boot/corepure64.gz
}

menuentry "Eclipse Linux Mini 0.4 (Core)" {
    linux /boot/vmlinuz64 loglevel=3 vga=791
    initrd /boot/corepure64.gz
}

menuentry "Eclipse Linux Mini 0.4 (Core, slow devices)" {
    linux /boot/vmlinuz64 loglevel=3 waitusb=5 vga=791
    initrd /boot/corepure64.gz
}
GRUB

# Build hybrid BIOS + UEFI ISO
mkdir -p "$(dirname "$OUTPUT")"

xorriso -as mkisofs \
    -r -J -joliet-long \
    -V "EMINI_04" \
    -o "$OUTPUT" \
    -isohybrid-mbr "$MBR/mbr_code_isohybrid.img" \
    -c boot/isolinux/boot.cat \
    -b boot/isolinux/isolinux.bin \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -eltorito-alt-boot \
    -e EFI/BOOT/efiboot.img \
    -no-emul-boot \
    "$SRC"

echo "=== EMini 0.4 ISO created ==="
echo "$OUTPUT"
