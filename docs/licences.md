# Licences

What we use, its licence, how we use it, and what that obliges us to do. Read 2026-12-13 unless noted.
Brief: the merged Ubuntu remaster brief (`optimized-prompt.md`).

## Tools the app runs (separate processes, not linked)

| Component | Licence | How we use it | Obligation |
|---|---|---|---|
| squashfs-tools (S28) | GPL-2.0 | `unsquashfs`/`mksquashfs`, run as a process | None for our code. |
| xorriso (S27) | GPL-3.0 | Read the ISO (`-osirrox`), boot report, build the ISO, run as a process | None for our code. |
| QEMU (S29) | GPL-2.0 | Headless boot and install tests, run as a process | None for our code. |
| git | GPL-2.0 | Fetch pinned sources, run as a process | None for our code. |
| rtcqs (S49) | **To read**: the S49 link returned 404 on 2026-12-13 | Run inside the booted ISO by the audio profile | Read its licence at its new home before the audio phase ships it. Not a Phase 0 blocker. |

## Libraries linked into the app

| Component | Licence | Obligation |
|---|---|---|
| Go standard library | BSD-3-Clause | Keep the notice in third-party notices. |
| Wails v2.17.2 (S25) | MIT | Keep the notice. |
| gopkg.in/yaml.v3 | MIT and Apache-2.0 | Keep the notices. |
| github.com/ulikunitz/xz | BSD-3-Clause | Keep the notice. |
| golang.org/x/crypto / ProtonMail go-crypto | BSD-3-Clause | Keep the notice. |
| zalando/go-keyring (S26) | MIT | Keep the notice. |

The final list is generated from `go.mod` at release time, so this table is the plan, not the release record.
`spikes/isoprobe` is a separate Go module (with `CalebQ42/squashfs` and its compression libraries); it is a spike, never
built into the app or shipped.

## The base system in every generated ISO

| Component | Licence | How it gets in | Obligation |
|---|---|---|---|
| Ubuntu 24.04 / 26.04 Desktop (S38–S42) | Each package's own licence (mostly GPL, LGPL, MIT, BSD); Canonical IP policy (S41) for the trademarks | The user's own stock ISO, remastered | Never strip `/usr/share/doc/*/copyright`. The default ISO is for personal or internal use. Redistribution of a modified ISO: the trademarks must be removed and replaced unless Canonical approves, and S41 also asks for binaries built from source (U13). The wizard shows that notice before a "for redistribution" build. Whoever redistributes also owes the GPL source offer; the image manifest lists exact package versions so the sources can be fetched from Ubuntu's archive. |

## Components added to generated ISOs

| Component | Licence | How it gets in | Obligation |
|---|---|---|---|
| WhiteSur GTK theme (S16) | MIT | Built from git at tag `2026-09-10` (`99247ec…`) | Ship its licence file in `/usr/share/doc/whitesur-gtk-theme/`. |
| WhiteSur icon theme (S43) | GPL-3.0 | Installed from git at tag `2026-09-10` (`73d8040…`) | Ship `COPYING` in `/usr/share/doc/whitesur-icon-theme/`. The SVGs are the source; the pinned commit is the source offer. |
| WhiteSur cursors (S44) | GPL-3.0 | Installed from git at commit `e190baf…` (no tags) | As for the icons. |
| User Themes extension (S18) | GPL-2.0-or-later | Ubuntu package (`gnome-shell-extensions` on 24.04, `gnome-shell-extension-user-theme` on 26.04) | The package ships its copyright file. |
| Blur my Shell (S17) | GPL-3.0-or-later | Upstream release `v78` (`66c7e7a…`), not packaged in Ubuntu (SC4) | Ship its licence in `/usr/share/doc/blur-my-shell/`; the pinned tag is the source offer. |
| Wine (S52) | LGPL-2.1-or-later | WineHQ apt packages, exact version held (SC5) | The packages ship their copyright files. |
| yabridge (S54) | **To read in Phase 6** (upstream release 5.1.1) | Release tarball, pinned with sha256 (SC6) | Read before Checkpoint 2; ship its licence file. |
| Penguins' Eggs (S31) | **MIT or GPL-2.0, user's choice** (dual-licence `LICENSE`, read 2026-12-13) | Opt-in, off by default (SC8), pinned release when enabled | Ship its `LICENSE`. The old blocker is closed. |

## Reference only (no code copied)

| Project | Licence | Use |
|---|---|---|
| Cubic (S33, S37) | GPL-3.0 | Behaviour reference for the pipeline and wizard. No code or screenshots copied (rule 9). |
| Penguins' Eggs (S31) | MIT or GPL-2.0 | Behaviour reference for remastering. No code copied (rule 9). |
| Dash to Dock (S45) | GPL-2.0 (`COPYING`) | Settings keys only; not installed (SC2). Ubuntu Dock, a fork, is already in the ISO under Ubuntu's licence terms. |
| Subiquity, casper (S40) | GPL-3.0 / GPL | Behaviour reference (users and groups, autoinstall, live user). No code copied. |

## Retired rows (Vib brief; kept for history)

| Component | Licence | Why retired |
|---|---|---|
| Vib v1.1.0 (S3) | GPL-3.0 | The Vib pipeline is superseded (A-001). |
| Podman / Docker Engine | Apache-2.0 | The container runner is dropped; Podman may come back only as the optional rootless sandbox in U3. |
| Docker Desktop | Proprietary subscription terms | No container runner. |
| Vanilla OS base image (S6) | GPL-3.0 plus Debian package licences | The base is now the user's Ubuntu ISO. |

## The project's own licence

Not chosen yet. Nothing GPL is linked into the app or copied, so the owner can pick any licence. The GitHub repository is
public without a `LICENSE` file, which means "all rights reserved" until the owner adds one.

## Unresolved blockers

None for Phase 0. To read later, before the phase that ships the component: rtcqs (audio phase), yabridge (Phase 6).
