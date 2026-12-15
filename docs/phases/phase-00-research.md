# Phase 0: Research and feasibility (`phase-00-research`)

Brief: merged Ubuntu remaster brief (`optimized-prompt.md`, stable since 2026-12-13 15:49). Dates: 2026-12-13
(research), 2026-12-15 (spike in WSL2 after the owner's reboot).
The Vib-brief Phase 0 doc is kept at `docs/retired/phase-00-research-vib.md`.

## Goal

Confirm or correct U1–U14, finish the Cubic analysis on the real ISOs, and prove the whole pipeline by hand before
writing product code. Then stop at Checkpoint 1.

## Scope

Both stock ISOs in `daw-iso/isos/` (24.04.5.1 and 26.04.1 desktop amd64), the sources named in the brief's Phase 0
"Read first" list, the starting-state files, and a hands-on spike on Linux and in WSL2.

## What's done

- Starting state reconciled:
  - `docs/decisions.md` has the wording entry W-001 first, then the Appendix A reconciliation (A-001), SC1–SC14 with
    evidence, U1–U14, the pipeline decision P-001, the theme-stack matrix TS-001 and G-001. The Vib-era entries are
    kept: H1–H5, H7, D-002, D-005 and D-006 are marked superseded, D-007 is replaced by SC14, and E-001 is updated.
  - `docs/licences.md`: the kept rows; Vib, Podman, Docker and Vanilla OS moved to "Retired"; rows added for Ubuntu
    (U13), the icon and cursor themes, Dash to Dock (reference only), rtcqs, yabridge and Wine. The Eggs licence blocker
    is closed (MIT or GPL-2.0).
  - `docs/cubic-analysis.md` copied from `daw-iso/docs/`; its section 8 is closed with the real ISO facts.
  - Vib-era `features.md`, `development-vib.md` and phase docs moved to `docs/retired/`; the Vib spike moved to
    `spikes/retired/vib/` (git moves, nothing deleted).
- Both ISOs verified: sizes match, and SHA-256 matches the local `SHA256SUMS`.
- `spikes/isoprobe`: our own read-only ISO reader (ISO 9660 with Rock Ridge, El Torito, MBR/GPT, squashfs layers,
  initrd cpio with zstd). It runs on Windows and produced the ISO facts for U1, U2, U4–U8 and cubic-analysis section 8.
  It now also reads casper's scripts from the initrd and the 26.04 diff-format manifests.
- Remaster spike written: `spikes/00-setup.sh`, `10-analyze-extract.sh`, `20-chroot-theme.sh`, `25-rebuild-iso.sh`,
  `30-boot-test.sh` (SeaBIOS and OVMF), `40-theme-check.sh`, `run-all.sh`, plus `lib.sh` (timing, RSS and disk per step),
  `pins.env` and `rewrite-install-sources.py`.
- Research read (all 2026-12-13, details and URLs in `docs/decisions.md`):
  - Ubuntu archive search (S9);
  - extension metadata, tags and licences (S16, S17, S43, S44, S45);
  - kernel parameters (S50);
  - IP policy (S41);
  - subiquity users-and-groups and autoinstall docs (S40);
  - Penguins' Eggs licence and releases (S31);
  - yabridge releases (S54).
- `features.md` with every feature ID (prefixes of brief section 3) and the `development.md` skeleton with the
  end-to-end pipeline section.
- CI checks: host-scope and hygiene skip `work/`; host-scope skips the owner's brief file. The fake tokens in tests are
  built at run time so GitHub push protection does not trip on them.
- The project is in git with the remote `github.com/SannyGrooves/Vib-based-distro-maker-wizard` (public). **Not pushed
  yet:** both pushes stopped at the GitHub sign-in (Git Credential Manager), which is the owner's to complete; the remote
  is still empty. `build-old.zip` is excluded locally, not committed.
- **Spike run on 24.04.5.1 in WSL2 (2026-12-15)**, as root through `wsl.exe -u root`, work dir on ext4
  (`/root/.cache/isobuilder/spike`). Every step ran and the rebuilt ISO booted under SeaBIOS and OVMF:

  | Step | Wall time | Result |
  |---|---|---|
  | Boot report (`xorriso -report_el_torito as_mkisofs`) | 0.1 s | 20 option lines |
  | Extract ISO tree (`xorriso -osirrox`) | 0:54 (1:43 on the first, interrupted run) | 5.9 GiB |
  | Extract and merge layers (unsquashfs + whiteouts + rsync) | 1:51 | work dir 14 GiB |
  | chroot apt install (User Themes, `pipewire-jack`, build tools) | 0:58 | 13 new, 5 upgraded (SC11 note) |
  | WhiteSur GTK, icons, cursors + Blur build | 0:14 | rule 10 check passed |
  | GSettings defaults (`99_isobuilder.gschema.override`) | 0.2 s | plain and `:ubuntu` groups |
  | Purge build tools | 0:04 | exactly the 10 added packages |
  | Live-layer schemas + marker units | 0.1 s | |
  | Rebuild squashfs (zstd, root and live) | 1:59–2:07 | merged root 6,357,399,287 bytes |
  | Build ISO (`xorriso -as mkisofs -r -iso-level 3` + report) | 0:08–0:30 | 6,452,930,560 bytes |
  | Boot SeaBIOS / OVMF (q35, KVM, 4 GiB, 2 vCPUs) | 70–75 s to the marker | both **passed** |

  Peak work dir 21 GiB; QEMU peak RSS 4.2 GB. Whole pipeline about 12 minutes on 8 vCPUs.
- Checked on the booted ISO (live user's own session, both firmwares): `gtk-theme='WhiteSur-Dark'`,
  `icon-theme='WhiteSur-dark'`, `cursor-theme='WhiteSur-cursors'`, User Themes `name='WhiteSur-Dark'`; User Themes and
  Ubuntu Dock **ACTIVE**; Blur my Shell **ERROR** (missing compiled schema, fix written, not verified). Screenshots show
  the WhiteSur Shell theme with the three-dot Activities icon (TS-002).
- New spike pieces: `screendump.py` (QEMU monitor screenshot to PNG with the standard library), a second live-layer unit
  that reads extension state and the session's keys over the live user's session bus, a purge step, a rule 10 check, and
  a control mode for booting the stock ISO (`PLAIN_WAIT`).

## Errors encountered

| Error | Cause | Handling |
|---|---|---|
| First spike run died at 5 % of the second `unsquashfs` | The WSL VM restarted while another session used the same distro (E-003) | Reran; the step is restartable. |
| `WHITESUR_GTK_URL: unbound variable` in the theme step | `pins.env` was sourced but not exported to the timed child shell | `set -a` around the source in `lib.sh`. |
| WhiteSur installer exit 2, no message | `env -i` leaves no `USER`; `lib-core.sh` runs `getent passwd ''` under `set -e` | Pass `USER=root LOGNAME=root` (U10). |
| WhiteSur installer exit 1 after "Installing 'gnome-theme-switcher' app" | `setterm: $TERM is not defined` (found with `BASH_XTRACEFD`, because the installer sends stderr to a log it deletes) | Pass `TERM=xterm`. |
| WhiteSur's default would ship the vendor logo | The code default icon (the first `ICON_VARIANTS` value, a vendor name) copies its SVG into every Shell theme | `--shell -i simple` and a rule 10 check (TS-002). |
| Blur my Shell State ERROR on the booted ISO | No `schemas/gschemas.compiled` in the extension folder | Compile it in the chroot; **not verified** (WSL stopped). |
| Blur `make install PREFIX=/usr` would install for root only | v78's `install` target runs `gnome-extensions install` | `make build`, unpack the zip system-wide (U10). |
| First OVMF readout lost its first line | GRUB leaves its last serial line without a newline | The units print a blank line first. |
| Control boot (stock ISO, OVMF) cut off | The distro was powered off from outside (owner stopped WSL) | Recorded as not run. |
| WSL distro `Ubuntu-26.04` will not start: `ERROR_SHARING_VIOLATION` (E-001) | Its `ext4.vhdx` is still attached to Windows | Cleared by the owner's reboot on 2026-12-15. |
| `api.github.com/repos/autostatic/rtcqs` 404 | rtcqs moved (S49) | Find its new home before the audio phase. |
| `git.launchpad.net` 403 for casper | The site refuses the in-app browser | Read casper's scripts from each ISO's initrd instead. |
| In-page `fetch` to api.github.com blocked | Browser policy | Opened each API URL as a page. |
| packages.ubuntu.com multi-fetch timed out (45 s) | Slow site, hidden pane | Parallel fetches with a 30–40 s abort each. |
| `rewrite-install-sources.py` could not be tested on Windows | No PyYAML; installing it is a download | Untested; the spike run tests it. |
| `features.md` overwritten before its Vib copy was saved | My ordering mistake | Restored from git (`HEAD:features.md`) into `docs/retired/features-vib.md`. |
| The brief changed during the session (79 → 97 KB, SC1–SC14, Appendix B) | Another session ("combine md mac iso builder") was editing it until 15:49 | Snapshot taken, re-read, and SC1–SC14 adopted. SC2 (keep Ubuntu Dock) and SC7/SC8 (iLok and Eggs off) override older lines elsewhere in the brief, as the brief says. |

## Incompatibilities and fallback

All of Appendix B7 still holds; Phase 0 added these:

| Found | Fallback / decision |
|---|---|
| Ubuntu enables extensions in `modes/ubuntu.json`, not `enabled-extensions` | Leave the mode file alone; add our UUIDs to `enabled-extensions` (G-001). |
| Ubuntu's overrides use `[schema:ubuntu]` groups | Write each key in `[schema]` and `[schema:ubuntu]` in `99_<os-id>.gschema.override`. |
| Live layer shadows `gschemas.compiled` | `65-live-layer.sh` recompiles into the live layer. |
| Ubuntu's RT limits are for `@pipewire`, not `@audio`; the installer adds no `audio` group | The audio profile's own `@audio` limits plus a group mechanism chosen in Phase 5. |
| WhiteSur cursors have no tags | Pin by commit SHA (D-004). |
| Eggs switched to static binaries the day before | Off by default (SC8); pin a release only after a booted check. |
| Spike cannot run (E-001) | Cleared 2026-12-15; the spike ran in WSL2. |
| Theme build tools upgrade GLib and libxml2 in the target (SC11) | H-P4-1: build the theme outside the target root and copy the result. |
| WhiteSur installs a `gnome-theme-switcher` app unasked | Decide in Phase 4 whether to keep it; it is not in the brief. |
| WSL distro can be stopped under a running build (E-003) | Steps are restartable; Phase 2 adds a clear error for it. |
| `theme-defaults.py` requires `--shell-theme`, but 26.04 gets no Shell theme (SC3) | Make it optional in Phase 4 (G-001 rewrite). |

## Open items

- **Blur my Shell fix not verified on a booted ISO.** Rerun `20`, `25`, `30`, `40` on 24.04 when WSL is free (about
  10 minutes) and check `State: ACTIVE`. Until then Blur on 24.04 counts as not working (rule 6).
- **Push to GitHub**: the owner signs in to Git Credential Manager or runs `git push -u origin main`.
- Spike on 26.04.1, the U14 unattended install run, an installed-system check (layers on disk, groups), and the U9
  cases that were not run (2 GiB, no KVM, 32-bit UEFI).
- SeaBIOS boots of our ISO showed the overview with an empty installer window at the screenshot, while OVMF and the
  stock control showed the installer page. Recheck after the Blur fix before calling it a difference.
- GPG signature of Ubuntu's `SHA256SUMS` (download `SHA256SUMS.gpg` from releases.ubuntu.com, which needs the owner's OK).
- rtcqs's new home and licence; yabridge's licence (Phase 6).
- `theme-defaults.py` changes (G-001) in Phase 4.
- The project licence (the repo is public with no `LICENSE`).
- Merged Phase 1 work:
  - retire `internal/runner`;
  - adapt preflight (drop the Vib and engine checks; 60 GiB; sudo check);
  - move the desktop app to `cmd/isobuilder/`;
  - add the engine harness.

## Test evidence

- `go vet` and `go test ./...` pass on Windows (14 packages). The host-scope and hygiene checks pass.
- isoprobe runs (24.04 and 26.04) completed; output in `work/isoprobe/` (gitignored), about 1 minute per ISO.
- Spike on 24.04.5.1, 2026-12-15: report in `work/spike/spike-report-24.04.txt`, screenshots
  `work/spike/screen-{seabios,ovmf}-24.04.png` and the stock control `screen-seabios-stock-24.04.png` (all gitignored).
  It keeps the failed runs too. Booted-ISO checks: boot marker under SeaBIOS and OVMF **passed**; the theme keys in the
  live user's session **passed**; User Themes and Ubuntu Dock **active**; Blur my Shell **failed** (State ERROR), fix
  **not run**. Control boot of the stock ISO: SeaBIOS done, OVMF **not run** (WSL stopped).
- Not run: 26.04.1 spike, unattended install, installed-system checks.

## Exit criteria

| Criterion | Result |
|---|---|
| Every hypothesis except U11 confirmed or corrected with a source | **Partly.** Confirmed or corrected: U1, U2, U4, U5, U6, U8, U10, U12 (licence), U13, U14 (mechanism). Partly: U3 (root via `wsl -u root`; `unshare`/Podman not tested), U7, U9 (two of the legacy cases). |
| Spike produced a booting, themed ISO on Linux, or blocker documented with fallback | **Met on 24.04 in WSL2**: boots under SeaBIOS and OVMF, WhiteSur GTK/icons/cursors/Shell theme active. Blur my Shell not working yet (fix not verified). Native Linux host not tried. |
| WSL2 run done, or blocker documented | Done (24.04). 26.04 not run. |
| Licence table has no unresolved blocker | Met (rtcqs and yabridge licences are read before their phases). |
| Stop and report to the owner | Done: Checkpoint 1. |
