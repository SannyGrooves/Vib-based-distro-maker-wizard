#!/usr/bin/env bash
# Phase 0 spike, step 2: in a plain chroot, install WhiteSur (GTK, icons, cursors), User Themes, Blur my Shell and one
# apt package, then write the GSettings defaults. Theme options and keys: decisions H6, U10, TS-001, G-001, SC2-SC4.
# Sources: S16, S17, S18, S43, S44, S20 + glib-compile-schemas man page (nn_ precedence).
set -euo pipefail
. "$(dirname "$0")/lib.sh"
R="$WORK/root"
OS_ID="${OS_ID:-isobuilder}"
export R OS_ID

chroot_up() {
  for d in dev dev/pts proc sys run; do sudo mount --bind "/$d" "$R/$d"; done
  # Keep Ubuntu's resolv.conf (a symlink) aside and put it back in chroot_down, so the ISO never ships ours.
  if [ ! -e "$WORK/resolv.conf.orig" ] && [ ! -L "$WORK/resolv.conf.orig" ]; then sudo mv "$R/etc/resolv.conf" "$WORK/resolv.conf.orig"; fi
  sudo cp --remove-destination /etc/resolv.conf "$R/etc/resolv.conf"
  # No services start inside the chroot.
  printf '#!/bin/sh\nexit 101\n' | sudo tee "$R/usr/sbin/policy-rc.d" > /dev/null
  sudo chmod 0755 "$R/usr/sbin/policy-rc.d"
}
chroot_down() {
  sudo rm -f "$R/usr/sbin/policy-rc.d"
  sudo rm -rf "$R/tmp/isob-src" "$R/tmp/isob-ovr" "$R/tmp/theme-defaults.py"   # also after a failed step
  if [ -e "$WORK/resolv.conf.orig" ] || [ -L "$WORK/resolv.conf.orig" ]; then
    sudo rm -f "$R/etc/resolv.conf"; sudo mv "$WORK/resolv.conf.orig" "$R/etc/resolv.conf"
  fi
  for d in run sys proc dev/pts dev; do sudo umount "$R/$d" 2>/dev/null || true; done
}
trap chroot_down EXIT
in_root() { sudo chroot "$R" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin HOME=/root LANG=C.UTF-8 DEBIAN_FRONTEND=noninteractive "$@"; }
export -f in_root

apt_step() {
  in_root apt-get update
  # Shell 46 (24.04): User Themes ships in gnome-shell-extensions; Shell 50 (26.04): gnome-shell-extension-user-theme (SC4).
  local ut=gnome-shell-extension-user-theme
  in_root sh -c 'gnome-shell --version' | grep -q ' 46\.' && ut=gnome-shell-extensions
  # SC11: no upgrade; install only what is named. One apt package for the spike: pipewire-jack (audio profile).
  in_root apt-get install -y --no-install-recommends \
    "$ut" pipewire-jack sassc libglib2.0-dev-bin libxml2-utils gettext make git
  in_root dpkg-query -W -f '${Package} ${Version}\n' "$ut" pipewire-jack | tee -a "$REPORT"
}

theme_step() {
  local src="$WORK/src"; mkdir -p "$src"
  fetch_pinned "$WHITESUR_GTK_URL" "$WHITESUR_GTK_SHA" "$src/gtk"
  fetch_pinned "$WHITESUR_ICON_URL" "$WHITESUR_ICON_SHA" "$src/icons"
  fetch_pinned "$WHITESUR_CURSOR_URL" "$WHITESUR_CURSOR_SHA" "$src/cursors"
  fetch_pinned "$BLUR_URL" "$BLUR_SHA" "$src/blur"
  sudo rm -rf "$R/tmp/isob-src"; sudo cp -a "$src" "$R/tmp/isob-src"
  # Run as root, the WhiteSur installer writes to /usr/share/themes (its libs/lib-core.sh). Defaults otherwise: Light and
  # Dark, default accent, opacity normal and solid (brief section 2 defaults).
  # Its lib-core.sh resolves the user from SUDO_USER, logname or USER and stops (exit 2) when none is set, so USER is
  # passed; with USER=root its ownership checks name root too. It also runs setterm and clear, which need TERM.
  # Rule 10 / TS-002: the code default Activities icon is ICON_VARIANTS[0], a vendor name (lib-core.sh:123,137), copied into
  # every Shell theme as assets/activities.svg even when the icon is not shown (lib-install.sh:393). `--shell -i simple`
  # (install.sh help, `-i, -icon`) picks WhiteSur's own three-dot icon instead. The Shell background already defaults
  # to 'blank' (lib-core.sh:142).
  in_root env USER=root LOGNAME=root TERM=xterm sh -c 'cd /tmp/isob-src/gtk && ./install.sh --shell -i simple' \
    | tail -n 5 | tee -a "$REPORT"
  # Icons and cursors: their install scripts with no options; where they write is recorded, not assumed.
  in_root env USER=root LOGNAME=root TERM=xterm sh -c 'cd /tmp/isob-src/icons && ./install.sh' | tail -n 3 | tee -a "$REPORT"
  in_root env USER=root LOGNAME=root TERM=xterm sh -c 'cd /tmp/isob-src/cursors && ./install.sh' | tail -n 3 | tee -a "$REPORT"
  # Blur my Shell v78 (Makefile read at the pinned commit, 2026-12-15): `make install` runs `gnome-extensions install`,
  # which writes to the calling user's ~/.local/share, so it is not used. `make build` with the same METADATA_FILTER the
  # upstream install target sets, then the packed zip is unpacked system-wide and its schema copied to the system dir.
  # The zip carries schemas/*.gschema.xml but no gschemas.compiled, and Shell 46 reads an extension's settings from its
  # own schemas/gschemas.compiled when that folder exists: without it the booted ISO showed Blur in State ERROR
  # (journal: "Failed to open file …/schemas/gschemas.compiled", 2026-12-15). So that folder is compiled in place too.
  in_root make -C /tmp/isob-src/blur build 'METADATA_FILTER=s/,[[:space:]]*"version":[[:space:]]*[0-9]+//' \
    | tail -n 3 | tee -a "$REPORT"
  in_root python3 -I -c '
import glob, os, shutil, sys, zipfile
uuid = "blur-my-shell@aunetx"
dst = "/usr/share/gnome-shell/extensions/" + uuid
shutil.rmtree(dst, ignore_errors=True)
zipfile.ZipFile("/tmp/isob-src/blur/build/" + uuid + ".shell-extension.zip").extractall(dst)
for x in glob.glob(dst + "/schemas/*.gschema.xml"):
    shutil.copy(x, "/usr/share/glib-2.0/schemas/")
print("blur installed:", dst, sorted(os.listdir(dst)))
' | tee -a "$REPORT"
  in_root glib-compile-schemas /usr/share/gnome-shell/extensions/blur-my-shell@aunetx/schemas
  log "blur schemas: $(ls "$R/usr/share/gnome-shell/extensions/blur-my-shell@aunetx/schemas" | tr '\n' ' ')"
  sudo rm -rf "$R/tmp/isob-src"
  # Rule 10 check: the vendor logo's path data (from WhiteSur's activities-<ICON_VARIANTS[0]>.svg) must not be anywhere in the themes.
  local vlogo; vlogo="$(sudo grep -rlF 'M29.3 263.776' "$R/usr/share/themes" || true)"
  if [ -n "$vlogo" ]; then log "rule 10 FAILED, vendor logo found in: $vlogo"; return 1; fi
  log "rule 10 check: no vendor logo in /usr/share/themes"
  log "extra files from the WhiteSur installer: $(ls "$R/usr/bin/gnome-theme-switcher" "$R/usr/share/applications/org.gnome.GTK4ThemeSwitcher.desktop" 2>&1 | tr '\n' ' ')"
  log "themes: $(ls "$R/usr/share/themes" | tr '\n' ' ')"
  log "icons: $(ls "$R/usr/share/icons" | grep -i whitesur | tr '\n' ' ')"
}

defaults_step() {
  # Theme names come from what the installers created, not from assumptions.
  local gtk icon cursor shellv
  gtk="$(cd "$R/usr/share/themes" && ls -d WhiteSur-Dark 2>/dev/null || ls -d WhiteSur* | head -1)"
  icon="$(cd "$R/usr/share/icons" && for d in WhiteSur-dark WhiteSur; do [ -f "$d/index.theme" ] && { echo "$d"; break; }; done)"
  cursor="$(cd "$R/usr/share/icons" && for d in WhiteSur*; do [ -d "$d/cursors" ] && { echo "$d"; break; }; done)"
  shellv="$(in_root gnome-shell --version | awk '{print $3}' | cut -d. -f1)"
  log "theme names found: gtk=$gtk icon=$icon cursor=$cursor shell=$shellv"
  sudo cp "$HERE/../internal/theme/assets/theme-defaults.py" "$R/tmp/theme-defaults.py"
  local args=(--os-id "$OS_ID" --gtk-theme "$gtk" --schemas-dir /tmp/isob-ovr
              --enable user-theme@gnome-shell-extensions.gcampax.github.com)
  [ "$shellv" = 46 ] && args+=(--shell-theme "$gtk" --enable blur-my-shell@aunetx)   # SC3, SC4: 24.04 only
  sudo mkdir -p "$R/tmp/isob-ovr"
  in_root python3 /tmp/theme-defaults.py "${args[@]}"
  python3 "$HERE/override-post.py" "$R/tmp/isob-ovr/zz-90-$OS_ID-theme.gschema.override" "$WORK/99_$OS_ID.gschema.override" \
    ${icon:+--icon-theme "$icon"} ${cursor:+--cursor-theme "$cursor"}
  sudo install -m 0644 "$WORK/99_$OS_ID.gschema.override" "$R/usr/share/glib-2.0/schemas/99_$OS_ID.gschema.override"
  sudo rm -rf "$R/tmp/theme-defaults.py" "$R/tmp/isob-ovr"
  in_root glib-compile-schemas /usr/share/glib-2.0/schemas
  log "override: $(tr '\n' ' ' < "$WORK/99_$OS_ID.gschema.override")"
}

purge_step() {
  # Brief section 7: WhiteSur and Blur build dependencies are build time only, purged afterwards. These are exactly the
  # packages apt_step added new for the build (its "NEW packages" list on 24.04, 2026-12-15); the version upgrades it
  # pulled in (GLib, libxml2) cannot be undone this way and are recorded in the report instead.
  local pkgs="sassc libsass1 libglib2.0-dev-bin python3-packaging libxml2-utils gettext make git git-man liberror-perl"
  local sim; sim="$(in_root apt-get -s purge $pkgs | sed -n 's/^Purg \([^ ]*\).*/\1/p' | sort)"
  local extra; extra="$(comm -23 <(echo "$sim") <(tr ' ' '\n' <<< "$pkgs" | sort))"
  if [ -n "$extra" ]; then log "purge would also remove: $extra (stopped)"; return 1; fi
  in_root apt-get purge -y $pkgs > /dev/null
  log "purged build-only packages: $(echo $sim)"
  log "autoremovable now (not removed): $(in_root apt-get -s autoremove | sed -n 's/^Remv \([^ ]*\).*/\1/p' | tr '\n' ' ')"
}

export -f chroot_up apt_step theme_step defaults_step purge_step
chroot_up
step "chroot apt install" apt_step
step "chroot theme install" theme_step
step "chroot GSettings defaults" defaults_step
step "chroot purge build deps" purge_step
