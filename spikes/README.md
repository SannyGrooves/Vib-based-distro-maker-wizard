# Phase 0 spikes

Shell scripts and a Go reader that prove the remaster pipeline by hand before product code is written. Not product code.

## Remaster spike (merged brief, Phase 0)

Run on Linux, then inside WSL2, with the work dir on ext4 (never `/mnt/*`). The scripts call `sudo`; in WSL2 run them
as root with `wsl.exe -d <distro> -u root`, because the app never types a sudo password (U3):

```sh
ISO=/path/ubuntu-24.04.5.1-desktop-amd64.iso bash spikes/run-all.sh
```

| Script | Step |
|---|---|
| `00-setup.sh` | Host tools: xorriso, squashfs-tools, zstd, rsync, QEMU, OVMF, SeaBIOS (asks for sudo) |
| `10-analyze-extract.sh` | xorriso boot reports, extract the ISO with `-osirrox` (no loop mounts), unsquash and merge `minimal` + `minimal.standard` with whiteouts, keep the live layer apart |
| `20-chroot-theme.sh` | Plain chroot with binds and `policy-rc.d`; install User Themes and `pipewire-jack` from apt; WhiteSur GTK (`--shell -i simple`, TS-002), icons, cursors and Blur my Shell (`make build`, unpacked system-wide, schema compiled) from pinned commits (`pins.env`); rule 10 check; write the `99_` GSettings override (`override-post.py` adds icon/cursor keys and `:ubuntu` groups); purge the build tools |
| `25-rebuild-iso.sh` | Live-layer schema compile (with the target's own tool), boot marker unit and a session readout unit (extension state and keys from the live user's session), zstd squashfs, `install-sources.yaml` rewrite in the form it was read (`rewrite-install-sources.py`), checksums, `xorriso -as mkisofs` from the source ISO's own boot report |
| `30-boot-test.sh` | Headless QEMU boot under SeaBIOS and under OVMF; waits for the marker and the session readout on ttyS0, then saves a screenshot (`screendump.py`). Control mode for an ISO without the units: `OUT_ISO=<stock iso> PLAIN_WAIT=150 SHOT_TAG=stock-24.04` |
| `40-theme-check.sh` | Theme defaults from the root (offline) and from the live session (serial readout) |

Every step logs wall time, peak RSS and disk use to `spike-report.txt`; those numbers become the preflight thresholds.

**Status 2026-12-15:** run on 24.04.5.1 in WSL2 (as root). The ISO boots under SeaBIOS and OVMF with the WhiteSur
defaults active in the live session; Blur my Shell's schema fix is not verified yet. Numbers and errors are in
`docs/phases/phase-00-research.md`. Not run on 26.04.1 or on a native Linux machine.

## isoprobe

`isoprobe/` is a separate Go module: a read-only ISO 9660 / Rock Ridge / El Torito / MBR / GPT / squashfs / initrd reader
that runs on Windows. It produced the Phase 0 ISO facts in `docs/decisions.md` (U1, U2, U4–U8) and
`docs/cubic-analysis.md` section 8.

```sh
cd spikes/isoprobe && go build -o isoprobe . && ./isoprobe <iso> <outdir>
```

## Retired

`retired/vib/` holds the Vib-brief spike (recipe, OCI image build, image-to-ISO step). Kept for history, not run.
