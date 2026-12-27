#!/bin/bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"

WORK="$ROOT/.build-work"
ISO="$ROOT/build/tinycore.iso"
SRC="$WORK/source"
INIT="$WORK/initramfs"
MBR="$WORK/mbr"
EXTENSIONS="$ROOT/build/extensions"
OUTPUT="$ROOT/dist/TinyMikuCore-0.4.iso"

echo "=== Building TinyMikuCore 0.4 ==="

[ -s "$ISO" ] || { echo "ERROR: Base Tiny Core ISO is missing or empty: $ISO"; exit 1; }
[ -f rootfs/etc/os-release ] || { echo "ERROR: rootfs/etc/os-release is missing"; exit 1; }
[ -d "$EXTENSIONS" ] || { echo "ERROR: Extension directory is missing: $EXTENSIONS"; exit 1; }

# Only remove the dedicated generated workspace. Never delete tracked source assets.
case "$WORK" in
    "$ROOT/.build-work") ;;
    *) echo "ERROR: Refusing to clean unexpected workspace path: $WORK"; exit 1 ;;
esac
rm -rf -- "$WORK"
mkdir -p "$SRC" "$INIT" "$MBR"

# Extract the upstream ISO into an isolated workspace.
xorriso -osirrox on -indev "$ISO" -extract / "$SRC"
xorriso -osirrox on -indev "$ISO" -extract_boot_images "$MBR"

[ -f "$SRC/boot/corepure64.gz" ] || { echo "ERROR: corepure64.gz not found in base ISO"; exit 1; }
[ -f "$SRC/boot/isolinux/isolinux.cfg" ] || { echo "ERROR: BIOS boot menu not found"; exit 1; }
[ -f "$SRC/boot/isolinux/isolinux.bin" ] || { echo "ERROR: BIOS boot image not found"; exit 1; }
[ -f "$SRC/EFI/BOOT/efiboot.img" ] || { echo "ERROR: UEFI boot image not found"; exit 1; }
[ -f "$MBR/mbr_code_isohybrid.img" ] || { echo "ERROR: isohybrid MBR image not extracted"; exit 1; }

# Add project-maintained extensions without modifying the tracked extension directory.
mkdir -p "$SRC/cde/optional"
cp -a "$EXTENSIONS/." "$SRC/cde/optional/"

# Verify every configured onboot extension is available in the ISO tree.
while IFS= read -r extension || [ -n "$extension" ]; do
    case "$extension" in
        ""|#*) continue ;;
    esac
    if [ ! -f "$SRC/cde/optional/$extension" ]; then
        echo "ERROR: Configured extension is missing: $extension"
        exit 1
    fi
done < config/onboot.lst

# Prepare and customize the upstream initramfs.
gzip -dc "$SRC/boot/corepure64.gz" |
    (cd "$INIT" && cpio -idm --quiet)

cp -a rootfs/. "$INIT/"

# Ensure project branding assets are in their expected locations.
mkdir -p "$INIT/usr/local/share/tinymikucore"
mkdir -p "$INIT/home/tc/.config/fastfetch"

cp rootfs/usr/local/share/tinymikucore/logo.txt \
   "$INIT/usr/local/share/tinymikucore/logo.txt"

if [ -f rootfs/home/tc/.config/fastfetch/config.jsonc ]; then
    cp rootfs/home/tc/.config/fastfetch/config.jsonc \
       "$INIT/home/tc/.config/fastfetch/config.jsonc"
fi

# Add configured extensions to Tiny Core's onboot list.
touch "$SRC/cde/onboot.lst"
while IFS= read -r extension || [ -n "$extension" ]; do
    case "$extension" in
        ""|#*) continue ;;
    esac
    grep -qxF "$extension" "$SRC/cde/onboot.lst" ||
        echo "$extension" >> "$SRC/cde/onboot.lst"
done < config/onboot.lst

# Rebuild the initramfs.
(
    cd "$INIT"
    find . -print | cpio -o -H newc --quiet | gzip -9
) > "$SRC/boot/corepure64.gz"

# Update the BIOS boot menu.
sed -i \
    -e 's/MENU TITLE TinyCorePure64/MENU TITLE TinyMikuCore 0.4/' \
    -e 's/MENU LABEL Boot TinyCorePure64$/MENU LABEL Boot TinyMikuCore 0.4/' \
    -e 's/MENU LABEL Boot TinyCorePure64 (on slow devices, waitusb=5)/MENU LABEL Boot TinyMikuCore 0.4 (slow devices)/' \
    "$SRC/boot/isolinux/isolinux.cfg"

# Write the UEFI boot menu.
mkdir -p "$SRC/EFI/BOOT/grub"
cat > "$SRC/EFI/BOOT/grub/grub.cfg" <<'GRUB'
if loadfont unicode ; then
    set gfxmode=auto
    set gfxpayload=keep
    set gfxterm_font=unicode
    terminal_output gfxterm
fi

set default=0
set timeout=7

menuentry "TinyMikuCore 0.4" {
    linux /boot/vmlinuz64 loglevel=3 cde vga=791
    initrd /boot/corepure64.gz
}

menuentry "TinyMikuCore 0.4 (slow devices)" {
    linux /boot/vmlinuz64 loglevel=3 cde waitusb=5 vga=791
    initrd /boot/corepure64.gz
}

menuentry "TinyMikuCore 0.4 (Core)" {
    linux /boot/vmlinuz64 loglevel=3 vga=791
    initrd /boot/corepure64.gz
}

menuentry "TinyMikuCore 0.4 (Core, slow devices)" {
    linux /boot/vmlinuz64 loglevel=3 waitusb=5 vga=791
    initrd /boot/corepure64.gz
}
GRUB

# Build a hybrid BIOS + UEFI ISO.
mkdir -p "$(dirname "$OUTPUT")"
xorriso -as mkisofs \
    -r -J -joliet-long \
    -V "TINYMIKU_04" \
    -o "$OUTPUT" \
    -isohybrid-mbr "$MBR/mbr_code_isohybrid.img" \
    -c boot/isolinux/boot.cat \
    -b boot/isolinux/isolinux.bin \
    -no-emul-boot -boot-load-size 4 -boot-info-table \
    -eltorito-alt-boot \
    -e EFI/BOOT/efiboot.img \
    -no-emul-boot \
    "$SRC"

[ -s "$OUTPUT" ] || { echo "ERROR: ISO output is missing or empty"; exit 1; }

echo "=== TinyMikuCore 0.4 ISO created ==="
echo "$OUTPUT"
