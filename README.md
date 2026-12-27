# TinyMikuCore

**TinyMikuCore** is an independent, lightweight x86_64 Linux project based on **Tiny Core Linux 16.2 Pure64**.

This repository contains the experimental 0.4 Tiny Core-based edition. It uses the upstream Tiny Core kernel, initramfs components, extension system, and `tce-load` package manager, with project-specific configuration, desktop setup, branding, and build scripts.

TinyMikuCore is an independent project and is not affiliated with Eclipse Linux.

## Project status

- **Version:** 0.4
- **Codename:** Experimental
- **Base:** Tiny Core Linux 16.2 Pure64
- **Architecture:** x86_64
- **Desktop/window manager:** Fluxbox (with Openbox configuration also included)
- **Package management:** Tiny Core extensions (`.tcz`) through `tce-load`
- **Installer:** No graphical installer is currently provided
- **Status:** Experimental snapshot; not recommended as a production or daily-use operating system

## What is included

- Tiny Core Linux 16.2 Pure64 base and kernel
- Fluxbox and Openbox configuration
- Xorg-based graphical environment and selected extensions
- PCManFM file manager, Aterm terminal, and Feh image viewer
- Fastfetch configuration and TinyMikuCore ASCII logo
- Small helper commands: `tinymikucore-about` and `tinymikucore-pkg`
- Scripts for integrating the root filesystem and building a hybrid BIOS/UEFI ISO

## Building

The build scripts expect a Linux environment with the required Tiny Core source ISO and build dependencies already available.

1. Review `scripts/install-build-deps.sh`.
2. Place the original Tiny Core Pure64 ISO at `build/tinycore.iso`.
3. Run:

```sh
chmod +x scripts/*.sh
./scripts/validate.sh
./scripts/build-iso.sh
```

The generated image is written to `dist/TinyMikuCore-0.4.iso`.

Build output is not a substitute for testing. The ISO should be tested in a virtual machine and on representative hardware before distribution.

## Important upstream notices

TinyMikuCore is built on Tiny Core Linux and includes upstream components and extensions. Their original copyright notices, licenses, and attribution must be preserved. Consult the license and documentation files included with the upstream components and extensions before modifying or redistributing them.

This repository does not currently declare a single project-wide license for all original project files. Do not assume that every included component has the same license.

## Project independence

TinyMikuCore is maintained independently. Its name, documentation, system identity, and project-specific helper tools are separate from Eclipse Linux. The use of Tiny Core Linux as an upstream base is stated explicitly; TinyMikuCore does not claim to have created the upstream kernel, package manager, or base system.
