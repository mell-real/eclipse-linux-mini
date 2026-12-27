# TinyMikuCore Development Workflow

This document defines the development and release process for TinyMikuCore.

## Project baseline

- Upstream: Tiny Core Linux 16.2 Pure64
- Target architecture: x86_64
- Current project version: 0.4 (experimental)
- Current working branch: `tinymikucore-rebrand`
- A successful ISO build is not considered a release until it passes the boot and runtime checks below.

## Change workflow

1. **Inspect** — identify the affected files, upstream behavior, and dependencies before editing.
2. **Plan** — describe the intended change and its acceptance criteria.
3. **Implement** — keep changes small and focused; avoid unrelated refactors.
4. **Static checks** — run shell syntax checks and the repository validation script.
5. **Build** — build the ISO from the documented Tiny Core base image and retain the complete build log.
6. **Test** — boot the ISO in a VM, test both BIOS and UEFI where supported, then check the desktop and core functions.
7. **Review** — inspect the diff, confirm upstream notices are preserved, and document known issues.
8. **Commit** — use a descriptive commit message. Do not mark an untested image as stable or release-ready.

## Minimum test matrix

| Area | Acceptance criteria |
|---|---|
| Source validation | Required files exist; shell scripts pass syntax checks |
| ISO creation | Build exits successfully and produces a non-empty ISO |
| BIOS boot | Reaches the expected TinyMikuCore boot menu and userspace |
| UEFI boot | Reaches the expected TinyMikuCore boot menu and userspace |
| Desktop | Xorg starts and the configured window manager launches |
| Extensions | Every configured onboot extension is present and loads |
| Identity | `/etc/os-release`, hostname, issue, and helper commands identify TinyMikuCore |
| Persistence | Behavior matches the documented Tiny Core persistence model |
| Regression | No critical regression from the upstream Tiny Core base |

## Working rules

- TinyMikuCore is a derivative project, not a Linux kernel or base system written from scratch.
- Preserve Tiny Core and third-party copyright notices and licenses.
- AI tools may assist with research, drafting, and debugging. The person making a change remains responsible for understanding it, reviewing the diff, and testing the result.
- Do not delete upstream files or extensions merely to make the repository look cleaner.
- Keep generated ISO files and temporary extraction directories out of commits unless there is a specific, documented reason to version them.
- Record failed tests honestly; do not silently convert an untested result into a success claim.

## Initial audit and changes

The initial repository review found several build-process issues. The working branch now contains these first corrections:

- `scripts/install-build-deps.sh` supports Debian/Ubuntu, Fedora, Arch/Manjaro, and Alpine package managers instead of assuming Alpine only.
- `scripts/validate.sh` checks required project files, build-tool availability, shell syntax, and the presence of a non-empty base ISO.
- `scripts/build-iso.sh` now uses a dedicated `.build-work/` directory. It no longer deletes the tracked `build/source`, `build/initramfs`, `build/mbr`, or `build/extensions` directories during a build.
- The build script now stages project extensions from `build/extensions/` into the extracted ISO and checks that every configured onboot extension is present.
- BIOS and UEFI boot paths still require an actual build and VM testing.
- The repository contains a base ISO, but its upstream provenance and checksum still need to be recorded and verified.

These changes have not yet been validated by a local ISO build. Do not treat the current branch as release-ready.
