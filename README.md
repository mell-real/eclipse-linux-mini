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

The current `main` branch is the original 0.4 snapshot. Its system files still contain some of the previous Eclipse Linux Mini branding; the TinyMikuCore rebrand is being applied separately.

- Tiny Core Linux 16.2 Pure64 base and kernel
- Fluxbox and Openbox configuration
- Xorg-based graphical environment and selected extensions
- PCManFM file manager, Aterm terminal, and Feh image viewer
- Fastfetch configuration and project branding
- Scripts for integrating the root filesystem and building a hybrid BIOS/UEFI ISO

## Development

The rebrand and related system-file updates are being prepared in the [`tinymikucore-rebrand`](https://github.com/mell-real/eclipse-linux-mini/tree/tinymikucore-rebrand) branch and [pull request #1](https://github.com/mell-real/eclipse-linux-mini/pull/1).

The build scripts expect a Linux environment with the required Tiny Core source ISO and build dependencies already available. Review `scripts/install-build-deps.sh`, then run:

```sh
chmod +x scripts/*.sh
./scripts/validate.sh
./scripts/build-iso.sh
```

Build output is not a substitute for testing. Any generated ISO should be tested in a virtual machine and on representative hardware before distribution. The ISO has not yet been rebuilt and boot-tested as part of this rebrand.

## Important upstream notices

TinyMikuCore is built on Tiny Core Linux and includes upstream components and extensions. Their original copyright notices, licenses, and attribution must be preserved. Consult the license and documentation files included with the upstream components and extensions before modifying or redistributing them.

This repository does not currently declare a single project-wide license for all original project files. Do not assume that every included component has the same license.

## Project independence

TinyMikuCore is maintained independently. Its name, documentation, system identity, and project-specific helper tools are being separated from the former Eclipse Linux Mini project. The use of Tiny Core Linux as an upstream base is stated explicitly; TinyMikuCore does not claim to have created the upstream kernel, package manager, or base system.
