# Phase 0: Research and feasibility (`phase-00-research`)

Brief: merged Ubuntu remaster brief (`optimized-prompt.md`, stable since 2026-12-13 15:49). Date: 2026-12-13.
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
- The project is in git and pushed to `github.com/SannyGrooves/Vib-based-distro-maker-wizard` (public).
  `build-old.zip` is excluded locally, not committed.

## Errors encountered

| Error | Cause | Handling |
|---|---|---|
| WSL distro `Ubuntu-26.04` will not start: `ERROR_SHARING_VIOLATION` (E-001) | Its `ext4.vhdx` is still attached to Windows | Re-checked: unchanged. Needs a reboot or an elevated `Restart-Service WslService`, which is the owner's call. Every Linux-side check is **not run**. |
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
| Spike cannot run (E-001) | Fallback: run `spikes/run-all.sh` on a native Linux machine, or in WSL2 after a reboot. |

## Open items

- **E-001**: reboot or an elevated `Restart-Service WslService`, then run the spike on 24.04 in WSL2 (and on native
  Linux if one is available). That closes U2 (xorriso), U3, U9, U10 (chroot install), the U14 run and the thresholds.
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
- `bash -n` passes on every spike script. **None of the spike scripts was run** (E-001).
- isoprobe runs (24.04 and 26.04) completed; output in `work/isoprobe/` (gitignored), about 1 minute per ISO.
- No booted-ISO check of any kind ran in this phase.

## Exit criteria

| Criterion | Result |
|---|---|
| Every hypothesis except U11 confirmed or corrected with a source | **Partly.** Confirmed or corrected: U1, U4, U5, U6, U8, U12 (licence), U13, U14 (mechanism). Partly: U2, U7, U10. **Not run**: U3, U9 (E-001). |
| Spike produced a booting, themed ISO on Linux, or blocker documented with fallback | Blocker documented (E-001), fallback chosen (native Linux or WSL2 after a reboot). |
| WSL2 run done, or blocker documented | Blocker documented (E-001). |
| Licence table has no unresolved blocker | Met (rtcqs and yabridge licences are read before their phases). |
| Stop and report to the owner | Done: Checkpoint 1. |
