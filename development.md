# Development

How each feature is built: scripts, data flow, APIs, edge cases, tests and source IDs. One heading per feature ID in
`features.md`. Sections are filled in by the phase that builds the feature; until then a section names that phase.
Replaces `development-vib.md` (now `docs/retired/development-vib.md`).

## How the remaster pipeline works end to end

Based on `docs/cubic-analysis.md` (Cubic's behaviour, S37), S39 (casper) and S40 (subiquity, `install-sources.yaml`),
and the Phase 0 ISO facts in `docs/decisions.md` (U1–U8, P-001). Proven by hand in `spikes/` (not run yet, E-001).

1. **Preflight (Go).** The host adapter (WSL2 or native Linux) checks the work dir is on ext4, the tools exist, there
   is 60 GiB free (SC14) and root is available for the chroot steps (U3).
2. **Verify the source ISO (Go).** Size and SHA-256 against Ubuntu's `SHA256SUMS`, and its GPG signature.
3. **Analyze (`00-analyze.sh`).** `xorriso -report_el_torito as_mkisofs` and `-report_system_area as_mkisofs` give the
   boot template; `casper/install-sources.yaml` gives the layer layout (24.04: list; 26.04: version-2 dict); the root
   gives the GNOME Shell version. Output: `analysis.json`.
4. **Extract (`10-extract.sh`).** `xorriso -osirrox on -extract` copies the ISO tree (no loop mount). `unsquashfs`
   `minimal` to the root, `minimal.standard` to a temp dir; overlay whiteouts (0/0 character devices) delete their
   targets in the root, then the rest is copied over. `minimal.standard.live` is unpacked separately and stays a layer.
   The `enhanced-secureboot` layers (26.04) are dropped (SC10).
5. **Customize in a chroot (`20-` to `59-`).** Plain `chroot` with binds of `/dev`, `/dev/pts`, `/proc`, `/sys`, `/run`,
   a temporary `resolv.conf` and a `policy-rc.d` that blocks service starts. apt installs only named packages, never
   upgrades, and holds the kernel, bootloader, `casper` and installer packages (SC11). Theme, audio, legacy, Wine and app
   steps run here; each writes only files listed in the confirmed recipe. `59-chroot-down.sh` always unmounts.
6. **Manifest (`60-manifest.sh`).** `dpkg-query` versions for the root, `.size` files, component manifest with every
   pinned input (tag or SHA, sha256).
7. **Live layer (`65-live-layer.sh`).** The live layer shadows `gschemas.compiled` and `dpkg/status` (U6). The schemas are
   recompiled from the root's schema dir plus the live layer's own overrides into the live layer, so the live session
   gets the same defaults as an installed system.
8. **Boot (`70-boot.sh`).** Kernel parameters go into `boot/grub/grub.cfg` and `boot/grub/loopback.cfg` (live) and into
   `/etc/default/grub.d/` (installed); the source ISO's own entries are kept (LEG-02).
9. **Squash and ISO (`80-squash.sh`, `90-iso.sh`).** zstd `mksquashfs` of the root to `minimal.squashfs` and of the live
   layer; `minimal.standard.squashfs` becomes a symlink to `minimal.squashfs`; `install-sources.yaml` is written back in
   the form it was read with one merged source and no `variations`; `md5sum.txt` and (24.04) `casper/SHA256SUMS` are
   regenerated and `SHA256SUMS.gpg` is dropped; `xorriso -as mkisofs` with the source's boot template builds the ISO.
10. **Verify (`95-verify.sh` and Go).** Output SHA-256, structure checks, QEMU boot under SeaBIOS and OVMF, theme readout
    in the live session, the autoinstall-driven install test (U14) and the installed system's boot.

## FND Foundations

### FND-01 Go module `isobuilder`, LF endings, `.gitattributes`, `.gitignore`

Phase 1. Status: built. To be written by that phase.

### FND-02 Structured JSON logs with secret redaction (`internal/logging`)

Phase 1. Status: built. To be written by that phase.

### FND-03 Stable exit codes and `docs/exit-codes.md` (`internal/exitcode`)

Phase 1. Status: built. To be written by that phase.

### FND-04 CI on `windows-latest` and `ubuntu-latest`: gofmt, vet, tests, builds

Phase 1. Status: built (first run on GitHub pending). To be written by that phase.

### FND-05 Host-scope check (rule 1), owner's brief excluded

Phase 1. Status: built. To be written by that phase.

### FND-06 Hygiene check: CRLF, BOM, Windows-hostile names

Phase 1. Status: built. To be written by that phase.

### FND-07 Repo layout of brief section 3 (`cmd/isobuilder/` for the desktop app)

Phase 1. Status: adapt. To be written by that phase.

### FND-08 Engine harness: run `engine/*.sh` through the host adapter, parse `STAGE

Phase message`. Status: P1. To be written by that phase.

### FND-09 Retire the container runner (`internal/runner`)

Phase 1. Status: adapt. To be written by that phase.

## HOST Host adapters and preflight

### HOST-01 `HostAdapter` interface (run, paths, work dir, copy in/out, capabilities)

Phase 1. Status: built. To be written by that phase.

### HOST-02 Windows WSL2 adapter (`wsl.exe --exec`, UTF-16 list parsing, exit-code normalising)

Phase 1. Status: built. To be written by that phase.

### HOST-03 Linux native adapter

Phase 1. Status: built. To be written by that phase.

### HOST-04 Adapter selection, never runs `wsl --install`, guidance instead

Phase 1. Status: built. To be written by that phase.

### HOST-05 Preflight: reachability first, then work dir on ext4, xorriso, squashfs-tools, git, QEMU, KVM, disk 60 GiB, RAM 8 GiB, CPUs, network, sudo

Phase 1. Status: adapt (drop Vib/engine checks, add sudo/privilege). To be written by that phase.

### HOST-06 Privilege: least-privileged working option (U3), asked once with the reason

Phase 1. Status: planned. To be written by that phase.

### HOST-07 Thresholds from spike measurements

Phase 1. Status: not run (E-001). To be written by that phase.

## PLN Build plan, project and recipe

### PLN-01 Project model and resumable project folder

Phase 3. Status: planned. To be written by that phase.

### PLN-02 `build-recipe.yml` schema, validator and generator

Phase 3. Status: planned. To be written by that phase.

### PLN-03 Confirmation gate: recipe written only after the tick (rule 3), atomic write

Phase 3. Status: planned. To be written by that phase.

### PLN-04 Overlay-file preview (GSettings override, limits, sysctl, units) before the gate

Phase 3. Status: planned. To be written by that phase.

### PLN-05 Name validation (Windows-hostile names, ISO label ≤ 32 chars)

Phase 1. Status: built. To be written by that phase.

### PLN-06 Pinned-input model: tag or commit SHA plus sha256 (rule 4, D-004)

Phase 3. Status: planned. To be written by that phase.

## ISO Source ISO and remaster engine

### ISO-01 Verify the source ISO against `SHA256SUMS` and its GPG signature

Phase 2. Status: planned (checksums done by hand; signature not verified). To be written by that phase.

### ISO-02 Analyze: release, suite, layers, Shell version, boot template (`00-analyze.sh`)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-03 Extract without loop mounts, merge layers with whiteouts (`10-extract.sh`)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-04 Plain chroot up/down with binds and `policy-rc.d` (`20-`, `59-`)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-05 Live-layer step: recompile schemas, apply defaults (`65-live-layer.sh`, U6)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-06 zstd squashfs, layer symlink, `.size` files (`80-squash.sh`)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-07 `install-sources.yaml` rewrite in the form read: list or v2 dict, one merged source, no variations (SC10)

Phase 2. Status: planned (spike written, untested). To be written by that phase.

### ISO-08 `md5sum.txt` and `casper/SHA256SUMS` regenerated, `.gpg` dropped, user told the ISO is unsigned (SC10)

Phase 2. Status: planned. To be written by that phase.

### ISO-09 ISO built with `xorriso -as mkisofs` from the source's boot report (`90-iso.sh`)

Phase 2. Status: planned (spike written). To be written by that phase.

### ISO-10 Manifests: `dpkg-query` per layer and component manifest (`60-manifest.sh`)

Phase 2. Status: planned. To be written by that phase.

### ISO-11 apt safety: no upgrade, holds on kernel, bootloader, casper, installer (SC11)

Phase 2. Status: planned. To be written by that phase.

### ISO-12 POSIX-only chroot scripts tested in 24.04 and 26.04 roots (SC12)

Phase 2. Status: planned. To be written by that phase.

## THM Theme stack

### THM-01 WhiteSur GTK at tag `2026-09-10`, Light and Dark, default WhiteSur-Dark

Phase 4. Status: planned (spike written). To be written by that phase.

### THM-02 WhiteSur Shell theme where the Shell has its own directory (24.04 on, 26.04 off, SC3)

Phase 4. Status: planned. To be written by that phase.

### THM-03 WhiteSur icons (tag `2026-09-10`) as default icons

Phase 4. Status: planned. To be written by that phase.

### THM-04 WhiteSur cursors (commit `e190baf…`) as default cursor

Phase 4. Status: planned. To be written by that phase.

### THM-05 User Themes from the Ubuntu package (SC4)

Phase 4. Status: planned. To be written by that phase.

### THM-06 Blur my Shell `v78` from upstream; enabled on 24.04, disabled on 26.04 until verified (SC4)

Phase 4. Status: planned. To be written by that phase.

### THM-07 Ubuntu Dock kept and tuned via `99_` override on `dash-to-dock` schema, `:ubuntu` groups (SC2, G-001)

Phase 4. Status: planned. To be written by that phase.

### THM-08 `enabled-extensions` computed from the root's value plus our UUIDs (G-001)

Phase 4. Status: adapt (`theme-defaults.py`). To be written by that phase.

### THM-09 Theme options page values: opacity, colour, accent, scheme, Nautilus, panel; vendor-named options hidden (H6)

Phase 4. Status: planned. To be written by that phase.

### THM-10 GTK4/libadwaita through `/etc/skel`

Phase 4. Status: planned. To be written by that phase.

### THM-11 GDM login theme (`tweaks.sh -g`), opt-in, off until verified

Phase 4. Status: planned. To be written by that phase.

### THM-12 Flatpak theme access, opt-in

Phase 4. Status: planned. To be written by that phase.

### THM-13 Licence files shipped for each theme component

Phase 4. Status: planned. To be written by that phase.

### THM-14 Activities icon and wallpaper: a non-vendor, licensed asset (TS-002)

Phase 4. Status: planned. The Phase 0 spike installs WhiteSur with `--shell -i simple` and fails the theme step if the
vendor logo's path data appears under `/usr/share/themes`; the product's own asset is chosen in Phase 4.

### THM-15 Theme build kept out of the target root (H-P4-1, SC11)

Phase 4. Status: planned. The spike showed that installing WhiteSur's build tools in the target upgrades GLib and
libxml2; Phase 4 builds in a throwaway copy and copies only the installed files.

## AUD Audio workstation profile

### AUD-01 `@audio` real-time limits in `limits.d`

Phase 5. Status: planned. To be written by that phase.

### AUD-02 First user and live user in `audio` (U7)

Phase 5. Status: planned. To be written by that phase.

### AUD-03 `threadirqs` and `preempt=full` in ISO boot menu and installed GRUB

Phase 5. Status: planned (U4 confirmed both valid). To be written by that phase.

### AUD-04 CPU governor `performance` mechanism

Phase 5. Status: planned. To be written by that phase.

### AUD-05 sysctl: swappiness and inotify watches, with zram interplay

Phase 5. Status: planned. To be written by that phase.

### AUD-06 rtirq for sound and USB IRQs (`rtirq-init`)

Phase 5. Status: planned. To be written by that phase.

### AUD-07 PipeWire: `pipewire-jack`, quantum and rate drop-in; WirePlumber per version (SC12)

Phase 5. Status: planned. To be written by that phase.

### AUD-08 `mitigations=off` as a separate option, off by default, warned (rule 11)

Phase 5. Status: planned. To be written by that phase.

### AUD-09 Dropout sources: codec power saving, USB autosuspend, PCIe PM, C-states

Phase 5. Status: planned. To be written by that phase.

### AUD-10 rtcqs pinned with a launcher

Phase 5. Status: planned (S49 link 404). To be written by that phase.

### AUD-11 Optional kernel flavours only after booted checks (SC9)

Phase 5. Status: planned. To be written by that phase.

## LEG Legacy hardware profile

### LEG-01 BIOS and UEFI boot parity with the source ISO

Phase 5. Status: planned. To be written by that phase.

### LEG-02 Fallback boot entries (keep safe graphics; 26.04 `nomodeset` unverified, SC13)

Phase 5. Status: planned. To be written by that phase.

### LEG-03 Adaptive effects first-login script (software rendering, low RAM)

Phase 5. Status: planned. To be written by that phase.

### LEG-04 zram swap below the measured RAM threshold

Phase 5. Status: planned. To be written by that phase.

### LEG-05 Squashfs compression and block size from measurements

Phase 5. Status: planned. To be written by that phase.

### LEG-06 Lean build (off by default)

Phase 5. Status: planned. To be written by that phase.

### LEG-07 32-bit UEFI only if feasible and tested (U9)

Phase 5. Status: not run (E-001). To be written by that phase.

### LEG-08 Measured hardware floor and page 7 warning

Phase 5. Status: not run (E-001). To be written by that phase.

## WIN Wine, yabridge, iLok

### WIN-01 Wine version check and Checkpoint 2 (SC5 proposal)

Phase 6. Status: planned. To be written by that phase.

### WIN-02 WineHQ repo with pinned key fingerprint, exact version held

Phase 6. Status: planned. To be written by that phase.

### WIN-03 i386 multiarch on 24.04 only

Phase 6. Status: planned. To be written by that phase.

### WIN-04 yabridge 5.1.1 on 24.04 with Wine 9.21 (SC6)

Phase 6. Status: planned. To be written by that phase.

### WIN-05 iLok License Manager, experimental, off by default (SC7)

Phase 6. Status: planned. To be written by that phase.

### WIN-06 Source-build path for versions not in WineHQ (rule 7, owner's choice)

Phase 6. Status: planned. To be written by that phase.

## APT Ubuntu package search

### APT-01 Fetch and verify `InRelease` with the Ubuntu keyring

Phase 7. Status: planned. To be written by that phase.

### APT-02 Parse `Packages.xz` for the three suites (amd64; i386 on 24.04 for Wine)

Phase 7. Status: planned. To be written by that phase.

### APT-03 Search with offline cache (optional trigram index)

Phase 7. Status: planned. To be written by that phase.

### APT-04 Version comparison, dependencies, Conflicts/Breaks

Phase 7. Status: planned. To be written by that phase.

### APT-05 Selected-apps list on page 3

Phase 7. Status: planned. To be written by that phase.

## GH GitHub apps

### GH-01 GitHub search with rate-limit handling

Phase 8. Status: planned. To be written by that phase.

### GH-02 Token only in Credential Manager / Secret Service (rule 8)

Phase 8. Status: planned. To be written by that phase.

### GH-03 Pin selections to a commit, zip with sha256

Phase 8. Status: planned. To be written by that phase.

### GH-04 Place zips on every new user's desktop

Phase 8. Status: planned. To be written by that phase.

## CMP Compatibility checks

### CMP-01 Installer safety and `install-sources.yaml` consistency

Phase 9. Status: planned. To be written by that phase.

### CMP-02 Chroot maintainer-script risks (DKMS, services)

Phase 9. Status: planned. To be written by that phase.

### CMP-03 Penguins' Eggs works on the chosen release (SC8, U12)

Phase 9. Status: planned. To be written by that phase.

### CMP-04 Wine availability per suite and arch

Phase 9. Status: planned. To be written by that phase.

### CMP-05 Theme stack version matching, exactly one dock

Phase 9. Status: planned. To be written by that phase.

### CMP-06 Audio: kernel supports the parameters (SC9)

Phase 9. Status: planned. To be written by that phase.

### CMP-07 Legacy: options against the hardware floor

Phase 9. Status: planned. To be written by that phase.

### CMP-08 Redistribution: licences and Ubuntu trademark notice (U13)

Phase 9. Status: planned. To be written by that phase.

### CMP-09 apt safety: held packages untouched (SC11)

Phase 9. Status: planned. To be written by that phase.

## UI Wizard

### UI-01 Page 1: project and source ISO, detected release and layout

Phase 10. Status: planned. To be written by that phase.

### UI-02 Page 2: locked sources plus optional custom sources

Phase 10. Status: planned. To be written by that phase.

### UI-03 Page 3: official Ubuntu apps

Phase 10. Status: planned. To be written by that phase.

### UI-04 Page 4: GitHub apps

Phase 10. Status: planned. To be written by that phase.

### UI-05 Page 5: always-included items and options (WhiteSur shown locked)

Phase 10. Status: planned. To be written by that phase.

### UI-06 Page 6: customize (theme, audio, legacy, warnings)

Phase 10. Status: planned. To be written by that phase.

### UI-07 Page 7: review and compatibility

Phase 10. Status: planned. To be written by that phase.

### UI-08 Page 8: recipe confirmation gate

Phase 10. Status: planned. To be written by that phase.

### UI-09 Page 9: build progress, logs, cancel, resume

Phase 10. Status: planned. To be written by that phase.

### UI-10 Page 10: result with checks and statuses

Phase 10. Status: planned. To be written by that phase.

### UI-11 Environment page (preflight)

Phase 1. Status: built (Vib-era, adapt). To be written by that phase.

## BLD Build

### BLD-01 Stage graph with checkpoints and resume

Phase 11. Status: planned. To be written by that phase.

### BLD-02 Cancel safely (chroot always torn down)

Phase 11. Status: planned. To be written by that phase.

### BLD-03 Live logs with redaction

Phase 11. Status: planned. To be written by that phase.

### BLD-04 Headless CLI: preflight, analyze, generate, check, build, verify, dry-run

Phase 11. Status: adapt (preflight built). To be written by that phase.

### BLD-05 `Build-Iso.ps1` thin wrapper

Phase 11. Status: planned. To be written by that phase.

## VER Verification

### VER-01 Output SHA-256 and ISO structure checks

Phase 11. Status: planned. To be written by that phase.

### VER-02 QEMU boot test under SeaBIOS and OVMF

Phase 2. Status: planned (spike written). To be written by that phase.

### VER-03 Install test (autoinstall, U14) and installed-system boot

Phase 11. Status: planned. To be written by that phase.

### VER-04 Theme check in the live session

Phase 4. Status: planned (spike written). To be written by that phase.

### VER-05 Audio check (rtcqs report, limits, parameters, group)

Phase 5. Status: planned. To be written by that phase.

### VER-06 Constrained-machine legacy check

Phase 5. Status: planned. To be written by that phase.

### VER-07 `docs/test-report.md` with booted-ISO evidence

Phase 11. Status: planned. To be written by that phase.

## ERR Errors

### ERR-01 Network retries with backoff, jitter and cap

Phase 12. Status: planned. To be written by that phase.

### ERR-02 Source integrity failures

Phase 12. Status: planned. To be written by that phase.

### ERR-03 Resolver conflicts with suggested fixes

Phase 12. Status: planned. To be written by that phase.

### ERR-04 Environment errors (WSL missing, E-001, no KVM) with fix steps

Phase 12. Status: partly built (preflight). To be written by that phase.

### ERR-05 Stage failures with log tail and resume

Phase 12. Status: planned. To be written by that phase.

### ERR-06 Theme, Wine and iLok failures

Phase 12. Status: planned. To be written by that phase.

### ERR-07 ISO stage failures

Phase 12. Status: planned. To be written by that phase.

### ERR-08 Diagnostics bundle with redaction

Phase 12. Status: planned. To be written by that phase.

## PKG Packaging

### PKG-01 Windows portable exe in a zip plus installer

Phase 13. Status: planned. To be written by that phase.

### PKG-02 Linux AppImage and `.deb`

Phase 13. Status: planned. To be written by that phase.

### PKG-03 SHA-256 checksums for every artifact

Phase 13. Status: planned. To be written by that phase.

### PKG-04 Third-party notices generated from `go.mod`

Phase 13. Status: planned. To be written by that phase.

### PKG-05 Release workflow on both CI hosts

Phase 13. Status: planned. To be written by that phase.

### PKG-06 End-to-end scripts on clean Windows 11 + WSL2 and clean Linux

Phase 13. Status: planned. To be written by that phase.
