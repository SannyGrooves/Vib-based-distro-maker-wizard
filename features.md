# Features

Every feature of the merged brief with an ID (prefixes from brief section 3), a short description, priority, phase and
status. Priority: **P1** needed for the definition of done, **P2** default-on option, **P3** opt-in or nice to have.
Status: `planned`, `built` (code exists, not yet verified on a booted ISO), `adapt` (Vib-era code to change),
`verified` (checked on a booted ISO), `not run` (blocked, reason in the phase doc). The Vib-era list is in
`docs/retired/features-vib.md`.

## FND Foundations

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| FND-01 | Go module `isobuilder`, LF endings, `.gitattributes`, `.gitignore` | P1 | 1 | built |
| FND-02 | Structured JSON logs with secret redaction (`internal/logging`) | P1 | 1 | built |
| FND-03 | Stable exit codes and `docs/exit-codes.md` (`internal/exitcode`) | P1 | 1 | built |
| FND-04 | CI on `windows-latest` and `ubuntu-latest`: gofmt, vet, tests, builds | P1 | 1 | built (first run on GitHub pending) |
| FND-05 | Host-scope check (rule 1), owner's brief excluded | P1 | 1 | built |
| FND-06 | Hygiene check: CRLF, BOM, Windows-hostile names | P1 | 1 | built |
| FND-07 | Repo layout of brief section 3 (`cmd/isobuilder/` for the desktop app) | P1 | 1 | adapt |
| FND-08 | Engine harness: run `engine/*.sh` through the host adapter, parse `STAGE|STATUS|message` | P1 | 1 | planned |
| FND-09 | Retire the container runner (`internal/runner`) | P1 | 1 | adapt |

## HOST Host adapters and preflight

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| HOST-01 | `HostAdapter` interface (run, paths, work dir, copy in/out, capabilities) | P1 | 1 | built |
| HOST-02 | Windows WSL2 adapter (`wsl.exe --exec`, UTF-16 list parsing, exit-code normalising) | P1 | 1 | built |
| HOST-03 | Linux native adapter | P1 | 1 | built |
| HOST-04 | Adapter selection, never runs `wsl --install`, guidance instead | P1 | 1 | built |
| HOST-05 | Preflight: reachability first, then work dir on ext4, xorriso, squashfs-tools, git, QEMU, KVM, disk 60 GiB, RAM 8 GiB, CPUs, network, sudo | P1 | 1 | adapt (drop Vib/engine checks, add sudo/privilege) |
| HOST-06 | Privilege: least-privileged working option (U3), asked once with the reason | P1 | 1 | planned (spike on 24.04, 2026-12-15: `wsl -u root` works) |
| HOST-07 | Thresholds from spike measurements | P1 | 1 | planned (measured by the spike on 24.04, 2026-12-15: 21 GiB peak, 60 GiB kept) |

## PLN Build plan, project and recipe

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| PLN-01 | Project model and resumable project folder | P1 | 3 | planned |
| PLN-02 | `build-recipe.yml` schema, validator and generator | P1 | 3 | planned |
| PLN-03 | Confirmation gate: recipe written only after the tick (rule 3), atomic write | P1 | 3 | planned |
| PLN-04 | Overlay-file preview (GSettings override, limits, sysctl, units) before the gate | P1 | 3 | planned |
| PLN-05 | Name validation (Windows-hostile names, ISO label ≤ 32 chars) | P1 | 1 | built |
| PLN-06 | Pinned-input model: tag or commit SHA plus sha256 (rule 4, D-004) | P1 | 3 | planned |

## ISO Source ISO and remaster engine

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| ISO-01 | Verify the source ISO against `SHA256SUMS` and its GPG signature | P1 | 2 | planned (checksums done by hand; signature not verified) |
| ISO-02 | Analyze: release, suite, layers, Shell version, boot template (`00-analyze.sh`) | P1 | 2 | planned (spike passed on 24.04) |
| ISO-03 | Extract without loop mounts, merge layers with whiteouts (`10-extract.sh`) | P1 | 2 | planned (spike passed on 24.04, 2:45) |
| ISO-04 | Plain chroot up/down with binds and `policy-rc.d` (`20-`, `59-`) | P1 | 2 | planned (spike passed on 24.04; EXIT trap checked after a failure) |
| ISO-05 | Live-layer step: recompile schemas, apply defaults (`65-live-layer.sh`, U6) | P1 | 2 | planned (spike: defaults reached the booted 24.04 live session) |
| ISO-06 | zstd squashfs, layer symlink, `.size` files (`80-squash.sh`) | P1 | 2 | planned (spike passed on 24.04, about 2 min) |
| ISO-07 | `install-sources.yaml` rewrite in the form read: list or v2 dict, one merged source, no variations (SC10) | P1 | 2 | planned (spike passed on the 24.04 list form; 26.04 dict form not run) |
| ISO-08 | `md5sum.txt` and `casper/SHA256SUMS` regenerated, `.gpg` dropped, user told the ISO is unsigned (SC10) | P1 | 2 | planned (spike regenerated them on 24.04) |
| ISO-09 | ISO built with `xorriso -as mkisofs` from the source's boot report (`90-iso.sh`) | P1 | 2 | planned (spike: booted under SeaBIOS and OVMF; needs `-r -iso-level 3`) |
| ISO-10 | Manifests: `dpkg-query` per layer and component manifest (`60-manifest.sh`) | P1 | 2 | planned |
| ISO-11 | apt safety: no upgrade, holds on kernel, bootloader, casper, installer (SC11) | P1 | 2 | planned (spike: theme build tools upgraded GLib and libxml2, H-P4-1) |
| ISO-12 | POSIX-only chroot scripts tested in 24.04 and 26.04 roots (SC12) | P1 | 2 | planned |

## THM Theme stack

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| THM-01 | WhiteSur GTK at tag `2026-09-10`, Light and Dark, default WhiteSur-Dark | P1 | 4 | planned (spike: active in the booted 24.04 session) |
| THM-02 | WhiteSur Shell theme where the Shell has its own directory (24.04 on, 26.04 off, SC3) | P1 | 4 | planned (spike: active on booted 24.04) |
| THM-03 | WhiteSur icons (tag `2026-09-10`) as default icons | P1 | 4 | planned (spike: active on booted 24.04) |
| THM-04 | WhiteSur cursors (commit `e190baf…`) as default cursor | P1 | 4 | planned (spike: set in the booted 24.04 session) |
| THM-05 | User Themes from the Ubuntu package (SC4) | P1 | 4 | planned (spike: ACTIVE on booted 24.04) |
| THM-06 | Blur my Shell `v78` from upstream; enabled on 24.04, disabled on 26.04 until verified (SC4) | P1 | 4 | planned (spike: State ERROR on booted 24.04, schema fix not verified) |
| THM-07 | Ubuntu Dock kept and tuned via `99_` override on `dash-to-dock` schema, `:ubuntu` groups (SC2, G-001) | P1 | 4 | planned (spike: dock ACTIVE; no tuning keys written yet) |
| THM-08 | `enabled-extensions` computed from the root's value plus our UUIDs (G-001) | P1 | 4 | adapt (`theme-defaults.py`) |
| THM-09 | Theme options page values: opacity, colour, accent, scheme, Nautilus, panel; vendor-named options hidden (H6) | P2 | 4 | planned |
| THM-10 | GTK4/libadwaita through `/etc/skel` | P2 | 4 | planned |
| THM-11 | GDM login theme (`tweaks.sh -g`), opt-in, off until verified | P3 | 4 | planned |
| THM-12 | Flatpak theme access, opt-in | P3 | 4 | planned |
| THM-13 | Licence files shipped for each theme component | P1 | 4 | planned |
| THM-14 | Activities icon and wallpaper: a non-vendor, licensed asset; WhiteSur installed with `--shell -i simple` and a rule 10 check (TS-002) | P1 | 4 | planned (spike: three-dot icon on booted 24.04) |
| THM-15 | Theme build kept out of the target root so build tools upgrade nothing (H-P4-1, SC11) | P1 | 4 | planned |

## AUD Audio workstation profile (default on)

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| AUD-01 | `@audio` real-time limits in `limits.d` | P2 | 5 | planned |
| AUD-02 | First user and live user in `audio` (U7) | P2 | 5 | planned |
| AUD-03 | `threadirqs` and `preempt=full` in ISO boot menu and installed GRUB | P2 | 5 | planned (U4 confirmed both valid) |
| AUD-04 | CPU governor `performance` mechanism | P2 | 5 | planned |
| AUD-05 | sysctl: swappiness and inotify watches, with zram interplay | P2 | 5 | planned |
| AUD-06 | rtirq for sound and USB IRQs (`rtirq-init`) | P2 | 5 | planned |
| AUD-07 | PipeWire: `pipewire-jack`, quantum and rate drop-in; WirePlumber per version (SC12) | P2 | 5 | planned |
| AUD-08 | `mitigations=off` as a separate option, off by default, warned (rule 11) | P3 | 5 | planned |
| AUD-09 | Dropout sources: codec power saving, USB autosuspend, PCIe PM, C-states | P2 | 5 | planned |
| AUD-10 | rtcqs pinned with a launcher | P2 | 5 | planned (S49 link 404) |
| AUD-11 | Optional kernel flavours only after booted checks (SC9) | P3 | 5 | planned |

## LEG Legacy hardware profile (default on)

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| LEG-01 | BIOS and UEFI boot parity with the source ISO | P1 | 5 | planned |
| LEG-02 | Fallback boot entries (keep safe graphics; 26.04 `nomodeset` unverified, SC13) | P2 | 5 | planned |
| LEG-03 | Adaptive effects first-login script (software rendering, low RAM) | P2 | 5 | planned |
| LEG-04 | zram swap below the measured RAM threshold | P2 | 5 | planned |
| LEG-05 | Squashfs compression and block size from measurements | P2 | 5 | planned |
| LEG-06 | Lean build (off by default) | P3 | 5 | planned |
| LEG-07 | 32-bit UEFI only if feasible and tested (U9) | P3 | 5 | not run (E-001) |
| LEG-08 | Measured hardware floor and page 7 warning | P2 | 5 | not run (E-001) |

## WIN Wine, yabridge, iLok

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| WIN-01 | Wine version check and Checkpoint 2 (SC5 proposal) | P1 | 6 | planned |
| WIN-02 | WineHQ repo with pinned key fingerprint, exact version held | P2 | 6 | planned |
| WIN-03 | i386 multiarch on 24.04 only | P2 | 6 | planned |
| WIN-04 | yabridge 5.1.1 on 24.04 with Wine 9.21 (SC6) | P2 | 6 | planned |
| WIN-05 | iLok License Manager, experimental, off by default (SC7) | P3 | 6 | planned |
| WIN-06 | Source-build path for versions not in WineHQ (rule 7, owner's choice) | P3 | 6 | planned |

## APT Ubuntu package search

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| APT-01 | Fetch and verify `InRelease` with the Ubuntu keyring | P1 | 7 | planned |
| APT-02 | Parse `Packages.xz` for the three suites (amd64; i386 on 24.04 for Wine) | P1 | 7 | planned |
| APT-03 | Search with offline cache (optional trigram index) | P2 | 7 | planned |
| APT-04 | Version comparison, dependencies, Conflicts/Breaks | P1 | 7 | planned |
| APT-05 | Selected-apps list on page 3 | P1 | 7 | planned |

## GH GitHub apps

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| GH-01 | GitHub search with rate-limit handling | P2 | 8 | planned |
| GH-02 | Token only in Credential Manager / Secret Service (rule 8) | P1 | 8 | planned |
| GH-03 | Pin selections to a commit, zip with sha256 | P2 | 8 | planned |
| GH-04 | Place zips on every new user's desktop | P2 | 8 | planned |

## CMP Compatibility checks

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| CMP-01 | Installer safety and `install-sources.yaml` consistency | P1 | 9 | planned |
| CMP-02 | Chroot maintainer-script risks (DKMS, services) | P1 | 9 | planned |
| CMP-03 | Penguins' Eggs works on the chosen release (SC8, U12) | P3 | 9 | planned |
| CMP-04 | Wine availability per suite and arch | P2 | 9 | planned |
| CMP-05 | Theme stack version matching, exactly one dock | P1 | 9 | planned |
| CMP-06 | Audio: kernel supports the parameters (SC9) | P2 | 9 | planned |
| CMP-07 | Legacy: options against the hardware floor | P2 | 9 | planned |
| CMP-08 | Redistribution: licences and Ubuntu trademark notice (U13) | P1 | 9 | planned |
| CMP-09 | apt safety: held packages untouched (SC11) | P1 | 9 | planned |

## UI Wizard

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| UI-01 | Page 1: project and source ISO, detected release and layout | P1 | 10 | planned |
| UI-02 | Page 2: locked sources plus optional custom sources | P1 | 10 | planned |
| UI-03 | Page 3: official Ubuntu apps | P1 | 10 | planned |
| UI-04 | Page 4: GitHub apps | P2 | 10 | planned |
| UI-05 | Page 5: always-included items and options (WhiteSur shown locked) | P1 | 10 | planned |
| UI-06 | Page 6: customize (theme, audio, legacy, warnings) | P1 | 10 | planned |
| UI-07 | Page 7: review and compatibility | P1 | 10 | planned |
| UI-08 | Page 8: recipe confirmation gate | P1 | 10 | planned |
| UI-09 | Page 9: build progress, logs, cancel, resume | P1 | 10 | planned |
| UI-10 | Page 10: result with checks and statuses | P1 | 10 | planned |
| UI-11 | Environment page (preflight) | P1 | 1 | built (Vib-era, adapt) |

## BLD Build

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| BLD-01 | Stage graph with checkpoints and resume | P1 | 11 | planned |
| BLD-02 | Cancel safely (chroot always torn down) | P1 | 11 | planned |
| BLD-03 | Live logs with redaction | P1 | 11 | planned |
| BLD-04 | Headless CLI: preflight, analyze, generate, check, build, verify, dry-run | P1 | 11 | adapt (preflight built) |
| BLD-05 | `Build-Iso.ps1` thin wrapper | P2 | 11 | planned |

## VER Verification

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| VER-01 | Output SHA-256 and ISO structure checks | P1 | 11 | planned |
| VER-02 | QEMU boot test under SeaBIOS and OVMF | P1 | 2 | planned (spike passed on 24.04, both firmwares, with screenshots) |
| VER-03 | Install test (autoinstall, U14) and installed-system boot | P1 | 11 | planned |
| VER-04 | Theme check in the live session | P1 | 4 | planned (spike: keys and extension state read from the live user's session) |
| VER-05 | Audio check (rtcqs report, limits, parameters, group) | P2 | 5 | planned |
| VER-06 | Constrained-machine legacy check | P2 | 5 | planned |
| VER-07 | `docs/test-report.md` with booted-ISO evidence | P1 | 11 | planned |

## ERR Errors

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| ERR-01 | Network retries with backoff, jitter and cap | P1 | 12 | planned |
| ERR-02 | Source integrity failures | P1 | 12 | planned |
| ERR-03 | Resolver conflicts with suggested fixes | P1 | 12 | planned |
| ERR-04 | Environment errors (WSL missing, E-001, no KVM) with fix steps | P1 | 12 | partly built (preflight) |
| ERR-05 | Stage failures with log tail and resume | P1 | 12 | planned |
| ERR-06 | Theme, Wine and iLok failures | P1 | 12 | planned |
| ERR-07 | ISO stage failures | P1 | 12 | planned |
| ERR-08 | Diagnostics bundle with redaction | P1 | 12 | planned |

## PKG Packaging

| ID | Feature | Pri | Phase | Status |
|---|---|---|---|---|
| PKG-01 | Windows portable exe in a zip plus installer | P1 | 13 | planned |
| PKG-02 | Linux AppImage and `.deb` | P1 | 13 | planned |
| PKG-03 | SHA-256 checksums for every artifact | P1 | 13 | planned |
| PKG-04 | Third-party notices generated from `go.mod` | P1 | 13 | planned |
| PKG-05 | Release workflow on both CI hosts | P1 | 13 | planned |
| PKG-06 | End-to-end scripts on clean Windows 11 + WSL2 and clean Linux | P1 | 13 | planned |
