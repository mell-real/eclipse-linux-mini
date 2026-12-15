# Eclipse Linux Mini (EMini)

**Version:** 0.4  
**Architecture:** x86_64  
**Base:** Tiny Core Linux 16.2 Pure64  
**Status:** Experimental

## About

Eclipse Linux Mini (EMini) is a lightweight Linux distribution based on Tiny Core Linux. Its goal is to provide a simple and minimal desktop environment for beginners while preserving the lightweight nature of Tiny Core.

## Features

- Tiny Core Linux 16.2 Pure64 base
- Original Tiny Core kernel
- Fluxbox desktop environment
- Xorg graphics system
- PCManFM file manager
- Aterm terminal emulator
- Feh image viewer
- Native Tiny Core `tce-load` package manager
- `.tcz` extension support
- Custom EMini branding
- GRUB boot menu

## Build Environment

The build scripts are designed for Alpine Linux.

Install the required packages:

    apk update
    apk add bash curl xorriso cpio gzip findutils file grub grub-bios mtools dosfstools unzip

## Building

1. Clone or extract the EMini source code.
2. Place the original Tiny Core Linux 16.2 Pure64 ISO at `build/tinycore.iso`.
3. Make the scripts executable:

       chmod +x scripts/*.sh

4. Run the build:

       bash scripts/build-iso.sh

The resulting ISO will be located at:

`dist/EMini-0.4.iso`

## Project Structure

    Eclipse-Linux-Mini/
    ├── boot/
    ├── branding/
    ├── config/
    ├── rootfs/
    ├── scripts/
    │   ├── build-iso.sh
    │   ├── integrate-initramfs.sh
    │   ├── install-build-deps.sh
    │   └── validate.sh
    ├── build/
    │   └── tinycore.iso
    ├── dist/
    └── README.md

## Package Management

EMini uses the native Tiny Core package manager:

    tce-load

Packages are distributed as `.tcz` extensions.

## Current Limitations

- Experimental release.
- Boot testing is still required.
- BIOS/UEFI compatibility has not been fully verified.
- Fastfetch is not yet included in the boot extension list.
- Dependency and hardware compatibility testing is ongoing.

## License

This project is based on Tiny Core Linux. Refer to the original project for base system licensing and individual extension licenses.
