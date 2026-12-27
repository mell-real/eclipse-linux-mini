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

## Initial audit notes

The first repository review found items to address before calling the build process reproducible:

- `scripts/install-build-deps.sh` currently uses Alpine's `apk` package manager only, while the README describes a generic Linux build environment.
- `scripts/validate.sh` currently checks a short list of files and shell syntax, but does not check build-tool availability or whether the source ISO exists.
- `build/extensions/` exists in the repository, but the current ISO build script preserves extensions from `build/source/cde/optional`; confirm which location is intended to be authoritative.
- The build script rewrites the UEFI GRUB menu and edits the BIOS menu. Both boot paths need to be tested on the produced ISO.
- The repository currently contains a base ISO. Document its exact upstream version and checksum so future builds can be reproduced and its provenance can be verified.

These are audit findings, not claims that the current ISO has passed or failed boot testing.
