# Decisions

Every confirmed or corrected hypothesis, default and design choice. Each entry cites the source ID from
`optimized-prompt.md` section 1, the URL or file actually read, and the date it was read.

Status values: **confirmed**, **corrected**, **decided**, **open**, **not run** (a check that could not run, with the reason),
**superseded** (kept for history, never deleted).

Brief in force: the merged brief "Ubuntu ISO builder: WhiteSur desktop, low-latency audio, legacy-hardware support"
(`optimized-prompt.md`, 96,840 bytes, last changed 2026-12-13 15:49). Its stable choices SC1–SC14 win over anything older
in this file.

---

## W-001 Wording (first entry, decided 2026-12-13)

- "Low audio" in the owner's requests means **low-latency audio** (an audio workstation profile), not low volume.
- "Legacy hardware" means **older x86-64 PCs** (amd64 only, BIOS or UEFI, little RAM, weak or no GPU), not 32-bit CPUs.
  The ISOs stay amd64; 32-bit UEFI firmware on a 64-bit CPU is in scope only if U9 shows it boots.

## A-001 How the Vib brief and the Ubuntu brief were reconciled (Appendix A, adopted 2026-12-13)

Source: `optimized-prompt.md` Appendix A. Resolutions in short; the brief has the reasons.

| Topic | Resolution |
|---|---|
| Build pipeline | Remaster a stock Ubuntu ISO only. Vib, Vanilla OS, ABRoot, apx and bootc-image-builder are retired. |
| Recipe file | `build-recipe.yml` in our own schema, written only after the confirmation gate. |
| Base system | Ubuntu 24.04 and 26.04 (mutable). Immutable-root rules dropped; the `/usr` GSettings override stays. |
| Package sources | Three locked Ubuntu lines per release, `InRelease` checked with the Ubuntu keyring. |
| UI stack | Go + Wails (D-001). `Build-Iso.ps1` is a thin wrapper over the CLI. |
| Names | Working name kept (D-003); one place to rename. |
| Where Linux work happens | Bash engine scripts driven by Go; the container runner is dropped (`internal/runner` retires in Phase 1). |
| Root and mounts | No loop mounts; root only where chroot needs it, asked once (U3). |
| chroot method | Plain `chroot` with explicit binds and `policy-rc.d`, not `systemd-nspawn`. |
| WhiteSur | Locked on (rule 2). |
| Theme stack | WhiteSur GTK, icons, cursors, User Themes, Blur my Shell, Ubuntu Dock kept (**SC2 overrides the Appendix A "union" row**: no Dash to Dock). |
| Vendor branding | Hide vendor-named options (H6) and ship no vendor artwork (rule 10). |
| GDM login theme | Opt-in, off until verified on a booted ISO of each release. |
| Defaults | Audio, Wine and legacy support on; lean build off. **SC7 and SC8 override Appendix A for iLok and Eggs: both off by default.** |
| Kernel | ISO kernel plus parameters (SC9). |
| Swap tuning | zram and `vm.swappiness` interplay rules in brief section 9. |
| Audio latency vs old CPUs | Larger starting quantum when legacy support is also on. |
| `mitigations=off` | Separate option, off by default (rule 11). |
| Wine | Version is a parameter; Checkpoint 2 (SC5). |
| iLok | Experimental, off by default (SC7). |
| Checkpoints | After Phase 0 and after the Wine check. |
| CI | Mini-ISO fixtures on hosted runners; real builds nightly or local. |
| Reference clones | `daw-iso/upstream/` gitignored, reference only. |
| Source IDs | S1–S36 keep their numbers; new ones from S37. |
| Hypothesis IDs | H1–H5 and H7 superseded, H6 kept; new U1–U14. |
| Disk threshold | **60 GiB** provisional (SC14 overrides the 40 GiB in Appendix A). |
| Phase structure | Phases 0–13. |

## SC Stable choices SC1–SC14 (adopted 2026-12-13)

Adopted as written in `optimized-prompt.md` section 2. Phase 0 evidence that bears on them:

- **SC2 (dock)** confirmed by the ISOs: Ubuntu Dock's vendor override is `[org.gnome.shell.extensions.dash-to-dock:ubuntu]`
  in `10_ubuntu-dock.gschema.override` (both ISOs), so it uses Dash to Dock's schema id. A second copy would collide.
  Upstream S45 `github.com/micheleg/dash-to-dock` now redirects to `github.com/ubuntu/dash-to-dock` (same repo id 4308240),
  which also carries the `ubuntu-dock-*` packaging tags (read 2026-12-13).
- **SC3 (WhiteSur Shell theme)** confirmed: `libs/lib-core.sh` maps Shell ≥ 48 to `48-0`, 47 to `47-0`, 46 to `46-0`
  (clone HEAD `d578265`, 2026-09-11; newest tag still `2026-09-10` = `99247ecd219bdc1c7409baff062b4aafcf1102a7`, S16 tags API, 2026-12-13).
- **SC4 (extension sources)** confirmed: no `blur-my-shell` or `dash-to-dock` package in any suite (S9 packages.ubuntu.com
  name search, 2026-12-13). Blur my Shell pin: tag `v78` = commit `66c7e7a282f6cbee7b3d36004a7aca91d8ce35af`, `metadata.json`
  at that commit lists Shell 46–51, uuid `blur-my-shell@aunetx`, schema `org.gnome.shell.extensions.blur-my-shell`
  (S17, `raw.githubusercontent.com/aunetx/blur-my-shell/66c7e7a…/metadata.json`, 2026-12-13). sha256 of the archive is taken
  when the engine first fetches it (D-004: the 40-hex SHA is the hash for git sources).
- **SC8 (Eggs)**: release `v26.12.12` (commit `c635c0b8e0d7c102721431c36fbf893aca8023ab`, 2026-12-12) ships only static
  `eggs-setup-*` binaries; `v26.11.26` (commit `cda683d69294cd47fe83658c43c042d0b6e658d6`) still ships `penguins-eggs-debian*.zip`.
  The packaging changed a day before this check, which supports off-by-default.
- **SC9 (kernel)**: see U4. `linux-realtime` is listed in the public archive (noble-updates 6.8.1-1015.16, resolute 7.0.0-43.43.1;
  S9, 2026-12-13). On 24.04 it is older than the ISO kernel, like `linux-lowlatency`; hidden on both until a booted-ISO check.
- **SC12**: `pipewire-jack` exists in both (noble-updates 1.0.5-1ubuntu3.3, resolute-updates 1.6.2-1ubuntu1.2; S9, 2026-12-13).
- **SC4 (Blur my Shell on 24.04)** checked on a booted ISO, 2026-12-15: installed and in `enabled-extensions`, but
  `gnome-extensions info` gave **State: ERROR**; the journal says Shell 46 could not open
  `…/blur-my-shell@aunetx/schemas/gschemas.compiled`. The upstream zip from `make build` carries the schema XML but no
  compiled file. Fix written in `spikes/20-chroot-theme.sh` (compile that folder in the chroot); **not verified on a
  booted ISO** (WSL was stopped before the rerun). User Themes and Ubuntu Dock were **ACTIVE** on the same boot.
- **SC11 (apt safety)**, 2026-12-15: installing WhiteSur's build tools (`libglib2.0-dev-bin`, `libxml2-utils`) also
  **upgraded** five packages in the target root (`libglib2.0-0t64`, `libglib2.0-bin`, `libglib2.0-data`, `gir1.2-glib-2.0`
  to 2.80.0-6ubuntu3.10; `libxml2` to 2.9.14+dfsg-1.3ubuntu3.10), because the `-dev-bin` packages need the same version
  as their library. Purging the build tools afterwards does not undo that. Hypothesis for Phase 4 (H-P4-1): build the
  theme in a throwaway copy of the root (or on the build host) and copy only the installed files into the target, so the
  target gets no upgrades it did not ask for. Until then the image manifest lists these upgrades.
- **SC14 (disk)**: kept at 60 GiB. Measured on 24.04.5.1 (2026-12-15, WSL2, 8 vCPUs): the work directory peaked at
  **21 GiB** (ISO tree, merged root, live layer, theme sources and the output ISO). 60 GiB leaves room for 26.04's larger
  layers, the apt cache and a second build.

---

## Phase 0 hypotheses U1–U14 (merged brief)

All read 2026-12-13. "isoprobe" is our own read-only ISO reader (`spikes/isoprobe/`), run on Windows against the two ISOs in
`daw-iso/isos/`; its output is in `work/isoprobe/<release>/` (gitignored).

### U1. ISO layout — confirmed
- Both ISOs: layered squashfs in `casper/`: `minimal`, `minimal.standard`, `minimal.standard.live`, plus language layers
  (`.de`, `.en`, `.es`, `.fr`, `.it`, `.no-languages`, `.pt`, `.ru`, `.zh`). 26.04.1 adds `*.enhanced-secureboot*` layers.
- `install-sources.yaml`: 24.04.5.1 is a **list** of two sources (`ubuntu-desktop-minimal` default true, size 4,826,120,192;
  `ubuntu-desktop`, size 6,521,954,304; both `fsimage-layered`, `locale_support: langpack`). 26.04.1 is a **dict** with
  `kernel: {default: linux-generic-hwe-24.04}`, `sources` with `variations` (`minimal`, `minimal-enhanced-secureboot` with
  `snapd_system_label: enhanced-secureboot-desktop`, and the standard pair), `version: 2`.
- Default vs Extended: the installer offers the default (`minimal`) and the extended (`standard`) source from this file.
  Consequence of SC10's single merged source: the choice and the language-pack layers are gone; one install type remains.
- Which layers the installer copies to disk: by the `fsimage-layered` source it names; checking on an installed system is
  **not run** (no QEMU, E-001).
- Source: S40/S37 behaviour, files read by isoprobe.

### U2. Boot structure — confirmed (2026-12-15)
- El Torito (isoprobe): BIOS entry `boot/grub/i386-pc/eltorito.img` (4 sectors); UEFI entry an embedded image
  (24.04: LBA 3049214, 10160 sectors; 26.04: LBA 3162499, 10296 sectors). MBR: one protective 0xEE entry. GPT: ISO9660
  partition, EFI "Appended2" (4 MiB on 24.04, 5 MiB on 26.04), "Gap1". The ESP is FAT labelled `ESP` and holds `BOOTX64.EFI`,
  `GRUBX64.EFI`, `MMX64.EFI` (shim, GRUB, MokManager).
- Files that carry the kernel command line: `boot/grub/grub.cfg` ("Try or Install Ubuntu" `--- quiet splash`,
  "Ubuntu (safe graphics)" with `nomodeset`) and `boot/grub/loopback.cfg` (same two entries with `iso-scan/filename`).
  The installed system takes `GRUB_CMDLINE_LINUX_DEFAULT` from `/etc/default/grub` and drop-ins in `/etc/default/grub.d/`
  (26.04 ships `kdump-tools.cfg` there).
- `xorriso -report_el_torito as_mkisofs` (S27) on 24.04.5.1 gives 20 option lines (`-V`, `--modification-date`,
  `--grub2-mbr` and `-append_partition 2` as intervals of the source ISO, `-appended_part_as_gpt`, `-c /boot.catalog`,
  `-b /boot/grub/i386-pc/eltorito.img`, `-e` for the appended ESP). It carries **no `-r`**, so the build adds
  `-r -iso-level 3` (Rock Ridge for the layer symlink; files over 4 GiB). The rebuilt ISO (6,452,930,560 bytes) booted
  to the live desktop under **SeaBIOS and OVMF** (QEMU q35, KVM, 4 GiB, 2 vCPUs), 2026-12-15. The source ISO must stay
  in place while building, because the boot options read the ESP and MBR from it.

### U3. Privilege — partly confirmed (2026-12-15)
- In the owner's WSL distro the default user's `sudo` needs a password (`sudo -n true`: "interactive authentication is
  required"); the app must never type it. `wsl.exe -d <distro> -u root` gives root without a password and is how the
  spike ran. So on the Windows host the WSL2 adapter can run the chroot steps as root through `-u root`; on native Linux
  the app asks once for `sudo` (or `pkexec`) and says why. `unshare` and rootless Podman are not tested yet.
- Plain `chroot` with bind mounts of `dev`, `dev/pts`, `proc`, `sys`, `run` and a `policy-rc.d` worked for apt, the
  WhiteSur installers, Blur's `make build`, `glib-compile-schemas` and a purge (2026-12-15). Inside the chroot the
  environment is cleared (`env -i`), and installers that read `USER` or `TERM` need them set (see U10).

### U4. Kernel and installer — confirmed
- 24.04.5.1: `linux-image-7.0.0-31-generic` and its config are in the **live layer only**; the installed kernel comes from
  `/etc/subiquity/kernel-meta-package` = `linux-generic-hwe-24.04`. 26.04.1: `linux-image-7.0.0-30-generic` is in the
  **minimal** layer; `install-sources.yaml` `kernel.default` is `linux-generic-hwe-24.04` (as read).
- Kernel config (both): `PREEMPT_DYNAMIC=y`, `PREEMPT_LAZY=y`, `PREEMPT_RT` not set, `IRQ_FORCED_THREADING=y`, `HZ=1000`,
  `EFI_MIXED=y`, `ZRAM=m`, `SQUASHFS_ZSTD=y`.
- S50 (`raw.githubusercontent.com/torvalds/linux/master/Documentation/admin-guide/kernel-parameters.txt`): `preempt=` "Select
  preemption mode if you have CONFIG_PREEMPT_DYNAMIC" with `none`, `voluntary`, `full`, `lazy`; `threadirqs` forces threading
  of all interrupt handlers except `IRQF_NO_THREAD`; `mitigations=` exists on X86. So `preempt=full` and `threadirqs` are
  valid on the stock kernels.
- Flavours (S9): `linux-lowlatency` and `linux-lowlatency-hwe-24.04` in noble/noble-updates and resolute; `linux-realtime`
  listed in noble-updates and resolute (see SC9).

### U5. Desktop — confirmed
- GNOME Shell 46.0-0ubuntu6~24.04.14 (24.04: Wayland and Xorg sessions) and 50.1-0ubuntu1.2 (26.04: Wayland session only).
- Ubuntu enables its extensions through the **session mode file** `/usr/share/gnome-shell/modes/ubuntu.json`, key
  `enabledExtensions` (24.04: `ubuntu-dock@ubuntu.com`, `ubuntu-appindicators@ubuntu.com`, `ding@rastersoft.com`,
  `tiling-assistant@ubuntu.com`; 26.04 adds `snapd-prompting@canonical.com`, `snapd-search-provider@canonical.com`,
  `web-search-provider@ubuntu.com`), not through the `enabled-extensions` key. The mode file also sets `colorScheme`
  and the Yaru Shell stylesheet. Consequence for the theme step: our added UUIDs go in `enabled-extensions`; the WhiteSur
  Shell theme (24.04 only, SC3) goes through User Themes; the mode file is left alone.
- Dock schema id: `org.gnome.shell.extensions.dash-to-dock` (override group `:ubuntu`). See SC2.
- Extension support: Blur my Shell v78 lists 46–51; User Themes from `gnome-shell-extensions` 46.1-2 (noble) and
  `gnome-shell-extension-user-theme` 50.0-1 (resolute).

### U6. Live layer — confirmed, a live-layer step is needed
- 24.04 live layer shadows 64 files, 26.04 shadows 121, including `usr/share/glib-2.0/schemas/gschemas.compiled` and
  `var/lib/dpkg/status`. `/etc/dconf` and `/etc/skel` are **not** shadowed. The live layer adds `livecd-rootfs.gschema.override`
  (`disabled-extensions=['ding@rastersoft.com']`, a dock group, a11y).
- Decision: `65-live-layer.sh` recompiles the schemas in the live layer over the merged root's schema directory (so our
  `99_` override reaches the live session), and the manifest is read from the merged root's `dpkg/status`.
- **Confirmed on a booted ISO (2026-12-15):** compiled with the target's own `glib-compile-schemas` (chroot into the
  merged root), the live user's session read `gtk-theme='WhiteSur-Dark'`, `icon-theme='WhiteSur-dark'`,
  `cursor-theme='WhiteSur-cursors'` and User Themes `name='WhiteSur-Dark'` (gsettings over the user's session bus).
- The live layer's `livecd-rootfs` override sets `[org.gnome.shell.extensions.dash-to-dock:ubuntu] dock-fixed=false`,
  `intellihide=false` for an "installer only" session, so the dock hides in the live session. The stock ISO does the same
  (control boot, SeaBIOS, 2026-12-15). It is live-session behaviour, not ours; the installed system uses the `10_` value.

### U7. Users and groups — partly confirmed, corrected
- Installer: subiquity's `users-and-groups` file (S40, `raw.githubusercontent.com/canonical/subiquity/main/users-and-groups`)
  lists `adm cdrom dip lpadmin plugdev sambashare debian-tor libvirtd users lxd`: **no `audio`**.
- Live user: casper `scripts/casper-bottom/25adduser` (read from each ISO's `casper/initrd`) sets the debconf `passwd/*`
  answers and runs `user-setup-apply` in the root; the groups come from `user-setup`'s defaults.
- Correction to an assumption: Ubuntu's own real-time limits on both ISOs are in
  `/etc/security/limits.d/25-pw-rlimits.conf` for **`@pipewire`** (`rtprio 95`, `nice -19`, `memlock 4194304`), not
  `@audio`. The audio profile adds its own `@audio` file (brief section 8 item 1), so membership in `audio` is what the
  profile needs; `pipewire` membership is the alternative Ubuntu already grants limits to. Mechanism (first-boot unit,
  `adduser.conf` or `pam_group`) is chosen in Phase 5 with an installed-system test; **not run** now (E-001). The live
  user needs the same (casper preseed or a live-layer unit).

### U8. Snaps — confirmed (contents), removal decided later
- Seed: minimal `core24`, `snapd`, `firefox`, `firmware-updater`, `gnome-46-2404`, `bare`, `gtk-common-themes`, `mesa-2404`,
  `snap-store`, `snapd-desktop-integration`; standard adds `thunderbird`; live adds `core22` and `ubuntu-desktop-bootstrap`
  (the installer). 26.04 live adds `desktop-security-center`, `hwctl`, `prompting-client`.
- The installer snap and its base stay. Removal of other snaps is only offered after the lean-build phase tests it.

### U9. Legacy baselines — partly run
- 2026-12-15: the rebuilt 24.04 ISO boots under SeaBIOS (BIOS) and OVMF (64-bit UEFI) in QEMU with KVM, 4 GiB RAM and
  2 vCPUs: the live session's marker unit ran after 70–75 s. Not run: 2 GiB RAM, no KVM (software CPU), 32-bit UEFI,
  older CPU models, and the 26.04 ISO. Facts read so far: kernel has `EFI_MIXED=y`; `grub-efi-ia32-bin` exists in both releases (S9);
  ISO sizes 6.25 GB and 6.48 GB need an 8 GB USB stick or a dual-layer DVD.

### U10. Theme install — confirmed in a chroot, with corrections (2026-12-15)
- GSettings precedence confirmed: glib-compile-schemas man page (Ubuntu noble, libglib2.0-bin 2.80.0-6ubuntu3.10,
  `manpages.ubuntu.com`, read 2026-12-13): vendor override files begin with `nn_` and higher numbers win. So
  `99_isobuilder.gschema.override` beats Ubuntu's `10_` files. Ubuntu's overrides use desktop-specific groups
  (`[schema:ubuntu]`); ours must write the `:ubuntu` groups too. (S20 states no precedence.)
- WhiteSur `install.sh` options read at clone HEAD: `-d -n -o -c -a -t -s -m -N -l -f -HD --shell (-i -b -p -h -sf normal)
  --round --black --darker --dialog --silent-mode -r`. Option values: opacity `normal|solid`, colour `light|dark`, accent
  `default blue purple pink red orange yellow green grey`, scheme `standard nord`. Per H6, `-m` (named after a vendor OS
  release) and vendor-logo icon values are not exposed.
- WhiteSur build dependencies exist in both suites (S9): `sassc` 3.6.1+20201027-2 / -2build1, `libglib2.0-dev-bin`
  2.80.0-6ubuntu3.10 / 2.88.0-1ubuntu0.1, `libxml2-utils` 2.9.14+dfsg-1.3ubuntu3.10 / 2.15.2+dfsg-0.1ubuntu0.3.
- Non-interactive chroot install, 24.04.5.1, pinned sources (TS-001), 2026-12-15: **works**, 14 s for all four.
  Corrections found by running it:
  - WhiteSur's `libs/lib-core.sh` sets the user from `SUDO_USER`, `logname` or `USER`, then `getent passwd`; with none
    set it stops with exit 2 and no message. It also runs `setterm` and `clear`, which stop it when `TERM` is unset. The
    chroot passes `USER=root LOGNAME=root TERM=xterm`.
  - As root it installs to `/usr/share/themes` (UID check in `lib-core.sh`) and, unasked, also installs a
    `gnome-theme-switcher` app (`/usr/bin/gnome-theme-switcher`, `/usr/share/applications/org.gnome.GTK4ThemeSwitcher.desktop`).
    Whether the product keeps it is decided in Phase 4 (it is not in the brief).
  - With no options it installs `WhiteSur-{Dark,Light}` plus `-solid` and `-hdpi`/`-xhdpi` variants (16 directories).
    Icons install `WhiteSur`, `WhiteSur-dark`, `WhiteSur-light`; cursors install `WhiteSur-cursors`.
  - Its code default Activities icon is the vendor logo (see TS-002); the spike passes `--shell -i simple`.
  - Blur my Shell v78: `make install` runs `gnome-extensions install`, which writes to the calling user's
    `~/.local/share`, so it is not used; `make build` then unpacking the zip to `/usr/share/gnome-shell/extensions/` is.
    The extension's own `schemas/` folder must be compiled (SC4).
  - The build tools are purged afterwards (brief section 7); exactly the 10 packages apt added were removed, nothing else.
- `tweaks.sh -g` (GDM theme): **not run**.

### U11. Wine, yabridge, iLok — hypothesis (by design)
- Evidence in the brief's Appendix B3. Also read: yabridge latest release `5.1.1` = commit
  `d9286758c05ae4a1d1385c36b5d041dc84b21b76`, asset `yabridge-5.1.1.tar.gz` (S54 releases API, 2026-12-13); `winetricks`
  noble 20240105-2, resolute 20250102-1build1 (S9). Decision waits for Checkpoint 2.

### U12. Penguins' Eggs — licence confirmed; works on Ubuntu: not run
- Licence: dual MIT or GPL-2.0 (S-Eggs `LICENSE`, GitHub licence API, 2026-12-13). README: rewritten in Go, static binaries,
  `casper` profile for Ubuntu. Running it needs a booted system (E-001). Off by default (SC8).

### U13. Redistribution — confirmed
- S41 (`ubuntu.com/legal/intellectual-property-policy`, redirects to `canonical.com/legal/intellectual-property-policy`,
  policy dated 15 July 2015, read 2026-12-13): Ubuntu may be modified for personal or internal commercial use; it may be
  redistributed only unmodified; a modified version associated with the trademarks needs Canonical's approval, otherwise the
  trademarks must be removed and replaced, and the policy also asks that the source be recompiled into your own binaries
  (without reducing rights under the open-source licences of each package).
- Decision: the default ISO is for **personal or internal use**. When the user marks a build "for redistribution", the
  wizard shows this notice in our own words, requires a non-Ubuntu ISO name and volume label, and lists the Ubuntu marks it
  cannot remove automatically (boot menu text, Plymouth, installer). It does not claim the result is compliant.

### U14. Install automation — confirmed (mechanism), run not done
- Subiquity docs ("Providing autoinstall configuration", `canonical-subiquity.readthedocs-hosted.com/en/latest/tutorial/
  providing-autoinstall.html`, last updated 2026-11-17, read 2026-12-13): autoinstall comes from `autoinstall.yaml` at the
  root of the installation medium, on the installation system's root, from cloud-config, or via the kernel parameter
  `subiquity.autoinstallpath=`; order: kernel command line, installation system root, cloud-config, medium root. A single
  top-level `autoinstall:` key is allowed from 24.04.
- So the QEMU install test can be unattended. Whether the desktop installer snap honours it on both releases is checked in
  the verification phase; **not run** now (E-001).

---

## P-001 Pipeline decision (decided 2026-12-13)

Keep from Cubic (behaviour only, S37): read the ISO, copy boot files, extract `minimal` to the root and merge
`minimal.standard` with whiteout handling, keep the live layer separate, customize in a chroot, rebuild squashfs,
`minimal.standard.squashfs` as a symlink to the merged `minimal.squashfs`, rewrite `install-sources.yaml`, recompute
`md5sum.txt`, build with `xorriso -as mkisofs` from the source ISO's own boot report.

Changed: no loop mounts (`xorriso -osirrox` extraction; Go reader for analysis); plain `chroot` with explicit binds and
`policy-rc.d` instead of `systemd-nspawn`; zstd squashfs (the kernel has `SQUASHFS_ZSTD=y`); `install-sources.yaml` written
back in the form it was read (list or version-2 dict, SC10); a live-layer step (U6); `casper/SHA256SUMS.gpg` dropped and
`casper/SHA256SUMS` regenerated (SC10); POSIX-only scripts inside the chroot (SC12).

Rejected: loop-mounting the ISO (needs root and loop devices, fragile in WSL); `systemd-nspawn` (needs systemd as PID 1);
rebuilding from an OCI image or debootstrap (loses Ubuntu's installer, layers and signed boot chain).

Fallback if the chroot cannot run in WSL2: build on a native Linux host, or inside a rootless Podman container in WSL2 (U3).

## TS-001 Theme-stack matrix (decided 2026-12-13)

| | 24.04.5.1 (tier 1) | 26.04.1 (tier 2) |
|---|---|---|
| GNOME Shell | 46.0 | 50.1 |
| User Themes | Ubuntu `gnome-shell-extensions` 46.1-2 (universe) | Ubuntu `gnome-shell-extension-user-theme` 50.0-1 |
| Blur my Shell | upstream `v78` (`66c7e7a…`), enabled | upstream `v78`, installed, **disabled** until a booted check (SC4) |
| Dock | Ubuntu Dock `gnome-shell-extension-ubuntu-dock` 90ubuntu3, tuned via `99_` override | Ubuntu Dock in `gnome-shell-ubuntu-extensions` 50.26.04.7ubuntu |
| WhiteSur GTK | tag `2026-09-10` (`99247ec…`) | same |
| WhiteSur Shell theme | `46-0` directory exists: **on** | no `50` directory (maps to `48-0`): **off** (SC3) |
| WhiteSur icons | tag `2026-09-10` = `73d8040da51a9ed74e47c7366e7e9ff437601a5c` (GPL-3.0) | same |
| WhiteSur cursors | no tags; commit `e190baf618ed95ee217d2fd45589bd309b37672b` (2025-04-05, GPL-3.0) | same |
| Options exposed | opacity, colour, accent, scheme, Nautilus style, libadwaita, panel opacity/height, rounded windows, darker | same, Shell-only options disabled |

Sources: S16, S43, S44 tags/commits/licence APIs; S17 metadata; S9 package search; all 2026-12-13.

## TS-002 Activities icon and Shell background (decided 2026-12-15)

Rule 10 and brief section 7 (the wallpaper and Activities icon must be a non-vendor, licensed asset). Read at the pinned WhiteSur
GTK commit `99247ec…` on 2026-12-15:
- `libs/lib-core.sh` line 123 lists `ICON_VARIANTS`; the first value is named after a vendor and line 137 makes it the
  default (`icon="${ICON_VARIANTS[0]}"`), even though `install.sh --help` says the default is "standard".
- `libs/lib-install.sh` line 393 copies `activities-<icon>.svg` into every installed Shell theme as
  `assets/activities.svg`, also when the icon is not shown in the panel. The default file's path data is the vendor's
  logo. So a WhiteSur install with no options would put that logo in the ISO.
- The Shell background already defaults to `blank` (`lib-core.sh` line 142), not the vendor-like wallpaper.

Decision: install with `--shell -i simple` (`install.sh` help: `-i, -icon`, under `--shell`). `simple` is WhiteSur's
own three-dot glyph (GPL-3.0, part of WhiteSur). It turns on icon mode for the Activities button. The spike fails the
theme step if the logo's path data is found anywhere under `/usr/share/themes`. On the booted ISO the panel showed the
three-dot icon (screenshots, 2026-12-15). The product's own Activities icon and wallpaper (section 7) are still to be
chosen and licensed in Phase 4; until then `simple` and Ubuntu's wallpaper are the defaults.

Observation for the owner (not changed): the WhiteSur icon theme draws its own versions of well-known app icons, for
example a smiling-face file manager icon. These are WhiteSur's GPL-3.0 artwork, not vendor files, and rule 2 requires
WhiteSur icons; noted in case the redistribution notice (U13) should mention it.

## G-001 GSettings defaults file (decided 2026-12-13)

`internal/theme/assets/theme-defaults.py` changes in Phase 4: write `99_<os-id>.gschema.override` (not `zz-90-…`), write
each key both in `[schema]` and `[schema:ubuntu]`, compute `enabled-extensions` from the root's current value plus our
UUIDs (never from the mode file), and leave `ubuntu.json` alone.

---

## Vib-era entries (kept; superseded where marked)

### Hypotheses from section 2

#### H1. Vib builds an OCI image, not an ISO — confirmed, command names corrected — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

- Vib generates a Containerfile from `recipe.yml`; an engine (Docker or Podman) builds the image. Vib itself never produces an ISO.
- **Correction:** the command that only writes the Containerfile is `vib build` (with `--output`/`-o` for the file name). `vib compile --runtime docker|podman` generates *and* builds. `vib test` validates that a recipe loads. Without `--runtime`, Vib uses Docker if available, then Podman.
- Vib runs on glibc Linux only, so on Windows it must run inside WSL2.
- Sources: S2 https://docs.vanillaos.org/vib/en/getting-started (2026-12-13); S1 https://dev-vib.vanillaos.org/ (2026-12-13, consistent with S2); S3 https://github.com/Vanilla-OS/vib (2026-12-13, latest release v1.1.0).
- Consequence: `internal/vib` uses `vib test` for validation, `vib build -o` to capture the Containerfile shown read-only at the gate, and the engine builds the image (`vib compile --runtime <engine>` or engine build of the captured Containerfile).

#### H2. Second stage: OCI image to bootable ISO — decided — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

Options compared:

| Option | Source | Verdict |
|---|---|---|
| Vanilla OS `live-iso` (live-build) | S6 https://github.com/Vanilla-OS/live-iso (2026-12-13) | **Rejected.** Runs `lb build` as root in a `--privileged` container and debootstraps its own system from the Vanilla mirror; it does not consume our OCI image. |
| Vanilla OS `installer-image` (Vib `finalize` + `genimage`) | S6 https://github.com/Vanilla-OS/installer-image (2026-12-13) | **Fallback.** Its README says it is "not used yet". It shows the boot design we reuse: dracut with `dmsquash-live`, `root=live:LABEL=...`, systemd-boot in `/efi`. |
| bootc-image-builder | S7 https://github.com/osbuild/bootc-image-builder | **Rejected.** Targets bootc/ostree images; Vanilla OS images are ABRoot images, not bootc images. (Not evaluated beyond scope.) |
| Export rootfs → `mksquashfs` → `xorriso` hybrid ISO | S27, S28 | **Chosen.** Works on plain directories, no loop mounts, no root needed for the ISO steps; runs the same inside a WSL2 distro or a Linux host. |

Chosen pipeline (details in `development-vib.md`, ISO-01..ISO-05):

1. The generated recipe has a second Vib stage `live` built `from` the main image stage. It installs `dracut`, the live-boot dracut module and the boot loader files, and builds a live initramfs (pattern from installer-image). The main stage stays clean so the same image can be used by ABRoot.
2. Export the `live` stage's root file system (`podman create` + `podman export`, or `docker export`).
3. `mksquashfs` the rootfs into `LiveOS/squashfs.img`.
4. Build an EFI boot image with `mkfs.vfat` + `mtools` (no loop mount), and assemble a hybrid ISO with `xorriso -as mkisofs`.
- Status: **open** until the spike boots an ISO. The spike scripts are in `spikes/`.

#### H3. Immutable-root limits — partly confirmed — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

Read from the Vanilla OS image recipes (S6, 2026-12-13):

- Derived images must run `lpkg --unlock` before apt and `lpkg --lock` after (custom-image `recipe.yml`). The generator always brackets package modules with these.
- The desktop image copies `/etc` to `/sysconf` (`rsync -a /etc/ /sysconf/`) and runs an `fsguard` module over `/usr/bin`. **Open:** whether files a derived image adds to `/etc` and `/usr/bin` survive ABRoot and FsGuard checks. The spike must test both; until then the compat checker warns on writes to `/etc` and new files in `/usr/bin`.
- The custom-image template writes `image-info/image-name` and sets it in `/usr/share/abroot/abroot.json`; the generator does the same.
- Flagged by the compat checker (heuristics, warnings): DKMS packages, maintainer scripts that write outside `/usr`, maintainer scripts that need a running systemd.
- ABRoot internals (S4) were not read this session: **open** for Phase 6.

#### H4. Vib 1.1 recipe schema and git sources — confirmed — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

- Recipe fields: `name`, `id`, `vibversion` (1.1 accepts ≥ 1.0.0), `stages`, `includespath`, `finalize`. Stage fields: `id`, `base`, `singlelayer`, `labels`, `env`, `args`, `runs`, `modules`, `adds`, `addincludes`, `copy`, `cleanup`, `expose`, `cmd`, `entrypoint`. Module: `name` (unique), `type`, type-specific fields, optional nested `modules`. Source: `type` (`git`, `tar`, `file`, `local`), `url`, `checksum` (SHA-256), `branch`|`tag`|`commit`, `packages`, `path`, `only-arches`. Sources are mounted at `/sources/<module-name>`.
- Built-in module types: `apt` (with `options`: `no_recommends`, `install_suggests`, `fix_missing`, `fix_broken`), `cmake`, `dpkg-buildpackage`, `go`, `make`, `meson`, `shell` (with `commands`, `cleanup`), `flatpak`, `includes`.
- `commit` may be `latest`; the generator never emits `branch` or `commit: latest` (rule 4) — only a 40-hex commit.
- Sources: S2 https://docs.vanillaos.org/vib/en/recipe-structure, …/use-modules, …/built-in-modules, …/project-structure (all 2026-12-13); S6 custom-image `recipe.yml` (uses `singlelayer`).

#### H5. Base image suite and GNOME Shell version — corrected — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

- **Correction:** Vanilla OS images are built from Debian **sid**, pinned to a dated snapshot of Vanilla's mirror (`repo3.vanillaos.org/<timestamp>`), not trixie. Sources: S6 pico-image `rootfs/build.sh` (`debootstrap ... sid ... https://repo3.vanillaos.org/20261109T022520Z`) and live-iso `etc/terraform.conf` (`BASECODENAME="sid"`), both read 2026-12-13.
- Custom images build on `ghcr.io/vanilla-os/gnome:latest` (S6 custom-image `recipe.yml`, 2026-12-13). This is the default base image.
- GNOME Shell in sid on 2026-12-13: `gnome-shell` 51.0-4; trixie has 48.7 (S8 https://sources.debian.org/api/src/gnome-shell/). The exact version inside `ghcr.io/vanilla-os/gnome:latest` is **open**: the spike reads it from the image.
- Consequence for the locked trixie sources (decided): they stay verbatim and locked, as required, but are written to `/etc/apt/sources.list.d/<os-id>-debian-stable.list` with an APT pin priority (100) below the base repo, so they only supply packages missing from the base repo and never downgrade it. Compatibility check 3 reports the sid/trixie mismatch as a warning on every project, and the review page shows which repo each selected package will come from.

#### H6. Theme stack — confirmed (spike verification open)

WhiteSur (S16, 2026-12-13):
- Pinned to tag `2026-09-10` = commit `99247ecd219bdc1c7409baff062b4aafcf1102a7` (tags page and commit page). Licence: MIT.
- Installer: `./install.sh [OPTIONS]`. Options used: `-d/--dest DIR`, `-o/--opacity normal|solid`, `-c/--color light|dark`, `-a/--alt normal|alt|all`, `-t/--theme default|blue|purple|pink|red|orange|yellow|green|grey|all`, `-s/--scheme standard|nord`, `-N/--nautilus stable|normal|glassy|right`, `-l/--libadwaita`, `-HD/--highdefinition`, `--round`, `--darker`, `--silent-mode` (no prompts), `--shell -p 30|45|60|75` and `--shell -h smaller|bigger`.
- Options deliberately **not** exposed: those whose values are named after another vendor's OS releases or logos (one style switch, one Nautilus style value, one Activities-icon value). Keeps the product vocabulary neutral (rule 1 spirit).
- Build deps (README "Install from source deps", Debian names): `sassc`, `libglib2.0-dev-bin`, `libxml2-utils`.
- `-l` writes to `$HOME/.config/gtk-4.0` (per-user) → the module copies `/root/.config/gtk-4.0` to `/etc/skel/.config/gtk-4.0`.
- Login screen (`tweaks.sh -g`, needs root, edits the GNOME Shell resource) and Flatpak (`tweaks.sh -F` / `flatpak override`) are opt-in, default off, and marked "not verified on ABRoot".
- README options were read on the default branch; the spike confirms them at the pinned commit. **Open.**

User Themes (S18 via S8, 2026-12-13):
- Debian sid ships it as its own binary package `gnome-shell-extension-user-theme` (source `gnome-shell-extensions` 51.0-2), which depends on `gnome-shell (>= this major, << next major)`.
- UUID `user-theme@gnome-shell-extensions.gcampax.github.com` (meson `uuid_suffix`), schema `org.gnome.shell.extensions.user-theme`, key `name` (type `s`). Licence GPL-2.0-or-later.

Blur my Shell (S17, S8, 2026-12-13):
- Debian sid ships `gnome-shell-extension-blur-my-shell` 78-1; its `gnome-shell` dependency range is generated from `metadata.json`.
- Upstream `metadata.json` v78: `shell-version` 46–51, UUID `blur-my-shell@aunetx`, schema `org.gnome.shell.extensions.blur-my-shell`. Licence GPL-3.0-or-later.

Version matching (decided): install both extensions with apt from the base image's own snapshot-pinned repo. The snapshot pins the versions (rule 4) and apt enforces the GNOME Shell bounds, so a mismatch fails at resolve time instead of at login. Fallback: upstream git at a pinned commit, matched by `shell-version`.

Defaults for all users (decided, spike verification open):
- A GSettings vendor override in `/usr/share/glib-2.0/schemas/` compiled with `glib-compile-schemas` (S20 "Vendor overrides", 2026-12-13).
- Keys: `org.gnome.desktop.interface gtk-theme`, `org.gnome.shell enabled-extensions` (type `as`, confirmed in GNOME Shell's schema, S19 2026-12-13), `org.gnome.shell.extensions.user-theme name`.
- File name `zz-90-<os-id>-theme.gschema.override` so it sorts after vendor files. S20 does not state the precedence between several override files; the post-build theme check reads the *effective* defaults, so a wrong assumption fails loudly.

#### H7. Kernel options — open — **superseded by the Ubuntu remaster pipeline** (2026-12-13)

- The core image installs its kernel through `modules/01-kernel.yml` (S6 core-image `recipe.yml`). Real-time and custom kernels are not verified, so the wizard offers **stock only** until the spike proves otherwise.

---

### Design decisions

#### D-001 Stack: Go 1.27.5 + Wails v2.17.2
- Go 1.27.5 is the latest stable (go.dev/dl JSON, 2026-12-13); installed at `C:\Users\LLM\sdk\go1.27.5` with checksum verified.
- Wails v3.1.0 (2026-11-01) and v2.17.2 (2026-12-08) are both maintained (Go module index, 2026-12-13). **Chose v2.17.2**: S25 documents v2, v2 has a built-in NSIS installer, and it is mature. The engine has no Wails imports, so a later move to v3 touches only `cmd/isobuilder` and the frontend bindings.

#### D-002 Do not link Vib's Go packages — **superseded by the Ubuntu remaster pipeline** (2026-12-13)
- Vib is GPL-3.0 (S3). Importing its packages would bind this app to the GPL. The app mirrors the recipe schema from S2 and runs the `vib` binary as a separate process.
- The project's own licence is **open** for the owner to choose; nothing in the code forces one.

#### D-003 App name and module path
- Working name "ISO Builder"; Go module `isobuilder`; binaries `isobuilder` (desktop) and `isobuilder-cli` (headless).

#### D-004 Pinned git sources
- Vib git sources accept `commit`. The generator emits only full 40-hex commit SHAs. A git commit SHA is itself a content hash of the tree, so for git sources it stands in for the sha256 required by rule 4; archives and files always carry `checksum` (sha256).

#### D-005 Image naming like the custom-image template — **superseded by the Ubuntu remaster pipeline** (2026-12-13)
- Like S6 custom-image: write `includes.container/image-info/image-name` and `base-image-name`, then set the name in `/usr/share/abroot/abroot.json` and remove `/image-info`.

#### D-006 Locked Debian sources and the sid base (see H5) — **superseded by the Ubuntu remaster pipeline** (2026-12-13)
- The three trixie lines are kept verbatim and locked (user requirement) with APT pin priority 100. Search shows trixie data; the compatibility checker shows the version that will really be installed from the base repo.

#### D-007 Preflight thresholds (provisional) — **replaced by SC14** (60 GiB kept, 2026-12-13)
- The spike has not run (see Environment E-001), so thresholds are provisional: free disk ≥ 60 GiB in the build environment, RAM ≥ 8 GiB, 4+ CPUs recommended. Marked provisional in the UI until measured.

---

### Environment notes

#### E-001 WSL2 distro could not start (2026-12-13)
- `Ubuntu-26.04` failed with `Wsl/Service/CreateInstance/MountDisk/HCS/ERROR_SHARING_VIOLATION`: its `ext4.vhdx` was attached to Windows as disk 6.
- Tried with the owner's approval: `wsl --shutdown`, `wsl --unmount`, `Dismount-DiskImage`. The disk stayed attached; releasing it needs an elevated shell (restart `WslService`) or a reboot.
- Effect: the feasibility spike, Vib integration tests and every Linux-side check are **not run** in this session.
- Re-checked 2026-12-13 after the switch to the merged brief: the same error. Still open; it blocks U2 (xorriso part), U3,
  U9, U10 (chroot part), U14 (run) and the whole Phase 0 spike. Fallback: after a reboot or an elevated
  `Restart-Service WslService` the spike runs in WSL2; a native Linux machine also works (`spikes/run-all.sh`).
- **Cleared 2026-12-15** by the owner's reboot: `Ubuntu-26.04` starts (kernel 6.18.54.1-microsoft-standard-WSL2,
  8 vCPUs, 15 GiB RAM, `/dev/kvm` present, 806 GB free on its ext4 disk). The spike then ran (see U3 and the phase doc).

#### E-003 Shared WSL distro (2026-12-15)
- The first spike run died at 5 % of the second `unsquashfs` when the WSL VM restarted; at the same time another session
  ("Build Mac Ubuntu ISO", folder `mac-iso-builder`) was extracting an ISO in the same distro and two
  `wsl.exe --install -d Ubuntu-24.04` processes started (not ours). Later the distro's systemd was powered off from
  outside during a control boot (the owner stopped WSL); QEMU got SIGHUP from `systemd-shutdown`.
- Consequence for the app: the WSL2 adapter must expect the distro to stop under it. Every step is restartable
  (extract removes its output first; the chroot step's EXIT trap unmounts and restores `resolv.conf`, checked after a
  failed run). Phase 2 records this as an error class with a "WSL stopped while building, start again" message.

#### E-002 Web access
- Plain `curl` fetches of web pages were blocked by the session's permission classifier; sources were read with the in-app browser instead.

---

### Source link changes
- S6: the useful repositories are `custom-image`, `desktop-image`, `core-image`, `pico-image`, `installer-image` and `live-iso` under https://github.com/Vanilla-OS.
- S31: penguins-eggs.net/docs/gui is in Italian with machine-translation links; the GUI is a separate Go/Fyne app (`penguins-gui`) that drives the `eggs` CLI.
- S45: `github.com/micheleg/dash-to-dock` redirects to `github.com/ubuntu/dash-to-dock` (same repository id), 2026-12-13.
- S49: `api.github.com/repos/autostatic/rtcqs` returned 404 on 2026-12-13; find rtcqs's current home before the audio phase.
- S40: `git.launchpad.net/ubuntu/+source/casper` answered 403 to the in-app browser; casper's scripts were read from each ISO's
  `casper/initrd` instead.
- S20: `docs.gtk.org/gio/glib-compile-schemas.html` returned 404; the Ubuntu man page was used (U10).
- S17: Blur my Shell's Makefile at the pinned `v78` (`66c7e7a…`, read 2026-12-15) has no `PREFIX`; `install` uses
  `gnome-extensions install`. An earlier note that assumed a `PREFIX`-based install is replaced by U10.
