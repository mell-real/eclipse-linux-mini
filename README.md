# Eclipse Linux Mini (EMini)

**Eclipse Linux Mini is transitioning into TinyMikuCore**, an independent project that will continue development separately from Eclipse Linux.

## Project transition

The former Eclipse Linux Mini project is being separated from the Eclipse Linux project and continued as **TinyMikuCore**. This is a project transition and independence change, not a continuation of the Eclipse Linux distribution.

- **Previous project name:** Eclipse Linux Mini (EMini)
- **New project name:** TinyMikuCore
- **Previous version:** 0.4
- **Current base:** Tiny Core Linux 16.2 Pure64
- **Architecture:** x86_64
- **Development status:** Experimental

TinyMikuCore will have its own identity, documentation, system branding, and development direction. It is no longer intended to be a component or edition of Eclipse Linux.

## Previous Eclipse Linux Mini 0.4

The 0.4 snapshot was based on Tiny Core Linux 16.2 Pure64 and included:

- Tiny Core Linux kernel and base system
- Fluxbox desktop environment, with Openbox configuration also included
- Xorg graphical environment
- PCManFM file manager
- Aterm terminal emulator
- Feh image viewer
- Native Tiny Core `tce-load` package manager and `.tcz` extension support
- Early custom Eclipse Linux Mini branding and configuration

This experimental snapshot is the starting point for the TinyMikuCore project. It should not be considered a production-ready or daily-use operating system.

## Moving to TinyMikuCore

The rebrand and separation work is being prepared in the [`tinymikucore-rebrand`](https://github.com/mell-real/eclipse-linux-mini/tree/tinymikucore-rebrand) branch and [pull request #1](https://github.com/mell-real/eclipse-linux-mini/pull/1). The changes include the new project identity, system release information, helper commands, desktop menus, and build output naming.

The pull request has not yet been merged into `main`. Until it is merged, `main` remains the previous Eclipse Linux Mini snapshot and may still contain the old branding.

## Building and testing

The build scripts require a Linux environment, the original Tiny Core Pure64 source ISO, and the required build dependencies. Review `scripts/install-build-deps.sh` and the build scripts before running them.

```sh
chmod +x scripts/*.sh
./scripts/validate.sh
./scripts/build-iso.sh
```

Any generated ISO must be tested in a virtual machine and on representative hardware before distribution. The TinyMikuCore rebrand has not yet been rebuilt and boot-tested.

## Upstream and licensing

TinyMikuCore is based on Tiny Core Linux and includes upstream components and extensions. Their original copyright notices, licenses, and attributions must be preserved. Consult the license and documentation files included with each upstream component before modifying or redistributing it.

This repository does not currently declare one project-wide license covering all original files. Do not assume that every included component has the same license.

---

**Eclipse Linux Mini was the starting point. TinyMikuCore is its independent continuation.**
