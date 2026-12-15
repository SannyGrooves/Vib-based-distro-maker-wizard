# Phase report

A running handoff log, one section per finished phase, so work can resume from here if a session ends.
Full detail lives in `docs/phases/phase-NN-*.md` and `docs/decisions.md`.

---

## Phase 0: Research and feasibility — finished 2026-12-13 (spike not run)

**What is built**
- `docs/decisions.md`: hypotheses H1–H7 confirmed or corrected with sources; design decisions D-001…D-007; environment notes E-001, E-002.
- `docs/licences.md`.
- `spikes/` — six scripts and a hand-written Vib recipe that prove recipe → image → ISO → boot → theme check.
- `internal/theme/assets/theme-defaults.py` — writes the GSettings vendor override, keeping already-enabled extensions.
- Toolchain: Go 1.27.5 at `C:\Users\LLM\sdk\go1.27.5` (on the user PATH).

**Errors**
- WSL2 distro `Ubuntu-26.04` cannot start: its `ext4.vhdx` is attached to Windows as disk 6 (`ERROR_SHARING_VIOLATION`). `wsl --shutdown`, `wsl --unmount`, `Dismount-DiskImage` did not help. Needs an elevated `Restart-Service WslService`, or a reboot.
- `curl` web fetches were blocked by the session classifier; sources were read in the in-app browser.

**Incompatible / corrected**
- Vanilla OS base images are Debian **sid** (dated snapshot), not trixie. The locked trixie sources are kept with APT pin priority 100, and the compatibility checker warns.
- `vib build` only writes the Containerfile; `vib compile` builds. Vib is GPL-3.0, so it is run as a process, never linked.
- WhiteSur's GTK4 option is per-user → copied to `/etc/skel`.
- Kernel choice: stock only until verified.

**What needs to be done**
- Run `bash spikes/run-all.sh` inside a working WSL2 distro or on a Linux host; record thresholds, the image's GNOME Shell version, and whether `base: build` works.
- Confirm WhiteSur options at the pinned commit; confirm GSettings override precedence; read the Penguins' Eggs licence.

---

## Phase 1: Foundations, host adapters, CI — finished 2026-12-13 (CI not run)

**What is built**
- Go module `isobuilder` (Go 1.27.5, Wails v2.17.2); Wails CLI installed.
- `internal/host` (+ `wsl2`, `linuxnative`, `hosttest` fake), `internal/hostselect`, `internal/runner`, `internal/preflight`, `internal/logging` (token redaction), `internal/validate` (Windows-hostile names), `internal/exitcode`, `internal/version`.
- `cmd/isobuilder-cli`: `version`, `exit-codes`, `preflight [--distro] [--json]`; `docs/exit-codes.md`.
- Wails GUI shell (`main.go`, `app.go`, `frontend/app/`) with the build-environment page.
- `.github/workflows/ci.yml` (windows-latest + ubuntu-latest), `scripts/ci/hostscope`, `scripts/ci/hygiene`, `.gitattributes`.
- Tests: 11 packages green on Windows; both repo checks pass; GUI and CLI binaries build.

**Errors**
- Preflight first reported tools as "missing" when WSL never started → fixed with a reachability check; everything else is now "skipped".
- wsl.exe exit code 4294967295 and errors on stdout → normalised to −1, message captured.
- PowerShell 5.1 wrote a BOM into a Go file → removed; hygiene check now catches BOMs.

**Incompatible**
- Wails on Linux needs webkit2gtk-4.1 + the `webkit2_41` tag (handled in CI).
- Race detector needs cgo → `-race` on the Linux runner only.

**What needs to be done**
- Push to a remote and get CI green; then pin the Actions to commit SHAs.
- Fix WSL (E-001) and run `isobuilder-cli preflight` + `spikes/run-all.sh` for real.
- Open the GUI once on screen.
- Next: Phase 2, the recipe engine.

## Phase 0 (merged Ubuntu remaster brief): research and feasibility, 2026-12-13

Full doc: `docs/phases/phase-00-research.md`. The sections above are from the Vib brief and are superseded.

**Errors**
- E-001 is still open: WSL `Ubuntu-26.04` fails with `ERROR_SHARING_VIOLATION`, so no Linux-side step ran (spike,
  xorriso reports, chroot, QEMU).
- The S49 rtcqs link returns 404; launchpad git returns 403 (casper was read from the initrd instead).
- `rewrite-install-sources.py` is untested (no PyYAML on Windows).
- I overwrote `features.md` before copying it aside; restored from git.

**What is built**
- Decisions: wording W-001, A-001, SC1–SC14 with evidence, U1–U14, P-001, TS-001, G-001. Vib-era entries are kept and
  marked.
- `licences.md` rewritten; the Eggs blocker is closed.
- `cubic-analysis.md` copied, section 8 closed.
- isoprobe (Windows ISO, squashfs and initrd reader) with its findings.
- Remaster spike scripts (not run).
- `features.md` (16 prefixes) and the `development.md` skeleton.
- CI check fixes.
- Repo committed locally with the remote `github.com/SannyGrooves/Vib-based-distro-maker-wizard`. *(Corrected
  2026-12-15: the push did not complete; both attempts stopped at the GitHub sign-in, and the remote is still empty.)*

**What is incompatible**
- Ubuntu enables its extensions via `modes/ubuntu.json`; overrides need `:ubuntu` groups.
- The live layer shadows `gschemas.compiled` and `dpkg/status`.
- RT limits are `@pipewire` only, and the installer adds no `audio` group.
- No WhiteSur Shell theme for Shell 50.
- Blur my Shell and Dash to Dock are not packaged in Ubuntu.
- `install-sources.yaml` comes in a list form and a dict form.
- Signed checksums are invalidated by a rebuild.

**What needs to be done**
- Clear E-001 (owner: reboot or elevated WslService restart), then run `spikes/run-all.sh` on 24.04 and record the
  thresholds.
- Verify the GPG signature of the ISO checksums (needs an OK to download `SHA256SUMS.gpg`).
- Owner reply at Checkpoint 1 before Phase 1 starts.

## Phase 0 spike run (merged brief), 2026-12-15

Full doc: `docs/phases/phase-00-research.md` (spike table, errors, open items). Decisions: SC4, SC11, SC14, U2, U3, U6,
U9, U10, TS-002, E-003.

**Errors**
- The first run died when the shared WSL VM restarted while another session used the same distro (E-003); later the
  distro was stopped from outside during the stock control boot (OVMF part not run).
- Spike bugs fixed on the way: pins not exported to the timed child shell; WhiteSur's installer needs `USER` and `TERM`
  in a cleared environment; Blur v78's `make install` installs per user; the OVMF serial readout lost its first line.
- Blur my Shell was **State ERROR** on the booted ISO (no compiled schema in its own folder). Fix written, **not
  verified** on a booted ISO.

**What is built**
- A themed 24.04.5.1 remaster, built in WSL2 as root in about 12 minutes, boots under SeaBIOS and OVMF (KVM).
- Checked in the live user's session on the booted ISO: WhiteSur GTK, icons, cursors and Shell theme are the defaults;
  User Themes and Ubuntu Dock are active.
- Measured: peak work dir 21 GiB (60 GiB kept, SC14), squashfs about 2 min, extract plus merge about 3 min, boot to the
  live session 70–75 s.
- Spike additions: QEMU screenshots (`screendump.py`), a session readout unit, a purge step, a rule 10 check, a control
  mode for the stock ISO.

**What is incompatible**
- WhiteSur's code default Activities icon is a vendor logo and is copied into the theme even when unused (TS-002):
  installed with `--shell -i simple`.
- WhiteSur's build tools upgrade GLib and libxml2 in the target (SC11): build the theme outside the target (H-P4-1).
- WhiteSur installs a `gnome-theme-switcher` app unasked.
- The live session hides the dock (stock `livecd-rootfs` override), as on the stock ISO.

**What needs to be done**
- Rerun steps 20–40 on 24.04 when WSL is free and confirm Blur my Shell is ACTIVE (about 10 minutes).
- Owner: complete the GitHub sign-in or run `git push -u origin main`.
- The 26.04.1 spike, the unattended install run (U14) and the remaining U9 cases.
- Then Phase 1 (merged): retire `internal/runner`, adapt preflight (60 GiB, privilege via `wsl -u root`), move the
  desktop app to `cmd/isobuilder/`, add the engine harness.
