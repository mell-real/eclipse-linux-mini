#!/bin/sh
set -eu

apk update
apk add bash curl xorriso cpio gzip findutils file grub grub-bios mtools dosfstools unzip

echo "EMini build dependencies installed."
