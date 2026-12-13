# Phase 0 spikes

Shell scripts and a Go reader that prove the remaster pipeline by hand before product code is written. Not product code.

## Remaster spike (merged brief, Phase 0)

Run on Linux, then inside WSL2, with the work dir on ext4 (never `/mnt/*`):

```sh
ISO=/path/ubuntu-24.04.5.1-desktop-amd64.iso bash spikes/run-all.sh
```

| Script | Step |
|---|---|
| `00-setup.sh` | Host tools: xorriso, squashfs-tools, zstd, rsync, QEMU, OVMF, SeaBIOS (asks for sudo) |
| `10-analyze-extract.sh` | xorriso boot reports, extract the ISO with `-osirrox` (no loop mounts), unsquash and merge `minimal` + `minimal.standard` with whiteouts, keep the live layer apart |
| `20-chroot-theme.sh` | Plain chroot with binds and `policy-rc.d`; install User Themes and `pipewire-jack` from apt; WhiteSur GTK, icons, cursors and Blur my Shell from pinned commits (`pins.env`); write the `99_` GSettings override |
| `25-rebuild-iso.sh` | Live-layer schema compile and boot marker unit, zstd squashfs, `install-sources.yaml` rewrite in the form it was read (`rewrite-install-sources.py`), checksums, `xorriso -as mkisofs` from the source ISO's own boot report |
| `30-boot-test.sh` | Headless QEMU boot under SeaBIOS and under OVMF; waits for the marker on ttyS0 |
| `40-theme-check.sh` | Theme defaults from the root (offline) and from the live session (serial readout) |

Every step logs wall time, peak RSS and disk use to `spike-report.txt`; those numbers become the preflight thresholds.

**Status 2026-12-13: not run.** WSL could not start (decisions E-001) and no native Linux machine was available.
The scripts pass `bash -n` only.

## isoprobe

`isoprobe/` is a separate Go module: a read-only ISO 9660 / Rock Ridge / El Torito / MBR / GPT / squashfs / initrd reader
that runs on Windows. It produced the Phase 0 ISO facts in `docs/decisions.md` (U1, U2, U4–U8) and
`docs/cubic-analysis.md` section 8.

```sh
cd spikes/isoprobe && go build -o isoprobe . && ./isoprobe <iso> <outdir>
```

## Retired

`retired/vib/` holds the Vib-brief spike (recipe, OCI image build, image-to-ISO step). Kept for history, not run.
