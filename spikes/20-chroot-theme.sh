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
  sudo cp --remove-destination /etc/resolv.conf "$R/etc/resolv.conf"
  # No services start inside the chroot.
  printf '#!/bin/sh\nexit 101\n' | sudo tee "$R/usr/sbin/policy-rc.d" > /dev/null
  sudo chmod 0755 "$R/usr/sbin/policy-rc.d"
}
chroot_down() {
  sudo rm -f "$R/usr/sbin/policy-rc.d"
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
  # Run as root, the WhiteSur installer writes to /usr/share/themes (its libs/lib-core.sh). No options beyond defaults
  # in the spike: Light and Dark, default accent, opacity normal (brief section 2 defaults).
  in_root sh -c 'cd /tmp/isob-src/gtk && ./install.sh' | tail -n 5 | tee -a "$REPORT"
  # Icons and cursors: their install scripts with no options; where they write is recorded, not assumed.
  in_root sh -c 'cd /tmp/isob-src/icons && ./install.sh' | tail -n 3 | tee -a "$REPORT"
  in_root sh -c 'cd /tmp/isob-src/cursors && ./install.sh' | tail -n 3 | tee -a "$REPORT"
  # Blur my Shell: upstream Makefile targets build + install (read at the clone, 2026-12-13).
  in_root sh -c 'cd /tmp/isob-src/blur && make build && make install PREFIX=/usr' | tail -n 3 | tee -a "$REPORT"
  sudo rm -rf "$R/tmp/isob-src"
  log "themes: $(ls "$R/usr/share/themes" | tr '\n' ' ')"
  log "icons: $(ls "$R/usr/share/icons" | grep -i whitesur | tr '\n' ' ')"
}

defaults_step() {
  # Existing helper (G-001 changes it in Phase 4); the spike renames its output to the 99_ precedence slot.
  sudo cp "$HERE/../internal/theme/assets/theme-defaults.py" "$R/tmp/theme-defaults.py"
  local shellv; shellv="$(in_root gnome-shell --version | awk '{print $3}' | cut -d. -f1)"
  local shell_theme=""; [ "$shellv" = 46 ] && shell_theme="WhiteSur-Dark"   # SC3: Shell theme only on 46
  local args=(--os-id "$OS_ID" --gtk-theme WhiteSur-Dark --schemas-dir /usr/share/glib-2.0/schemas
              --enable user-theme@gnome-shell-extensions.gcampax.github.com)
  [ -n "$shell_theme" ] && args+=(--shell-theme "$shell_theme")
  [ "$shellv" = 46 ] && args+=(--enable blur-my-shell@aunetx)                 # SC4: Blur enabled on 24.04 only
  in_root python3 /tmp/theme-defaults.py "${args[@]}"
  sudo rm -f "$R/tmp/theme-defaults.py"
  for f in "$R"/usr/share/glib-2.0/schemas/zz-90-"$OS_ID"-theme.gschema.override; do
    [ -f "$f" ] && sudo mv "$f" "$R/usr/share/glib-2.0/schemas/99_$OS_ID.gschema.override"
  done
  in_root glib-compile-schemas /usr/share/glib-2.0/schemas
  log "override: $(sudo cat "$R/usr/share/glib-2.0/schemas/99_$OS_ID.gschema.override" | tr '\n' ' ')"
}

export -f chroot_up apt_step theme_step defaults_step
chroot_up
step "chroot apt install" apt_step
step "chroot theme install" theme_step
step "chroot GSettings defaults" defaults_step
