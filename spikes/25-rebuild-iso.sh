#!/usr/bin/env bash
# Phase 0 spike, step 3: live-layer step, rebuild the squashfs layers and the ISO (P-001, SC10, U6).
# Sources: S27 (xorriso -as mkisofs from the source ISO's own boot report), S28 (mksquashfs zstd),
# cubic-analysis.md 3.5-3.6 (behaviour only).
set -euo pipefail
. "$(dirname "$0")/lib.sh"
C="$WORK/iso/casper"
OS_ID="${OS_ID:-isobuilder}"
export C OS_ID

live_layer() {
  # The live layer shadows gschemas.compiled (U6). Compile the merged root's schemas plus the live layer's own
  # overrides into the live layer, so the live session sees our 99_ defaults.
  # Compiled with the target's own glib-compile-schemas (chroot into the merged root), not the build host's.
  local in="$WORK/root/tmp/isob-schemas-in" out="$WORK/root/tmp/isob-schemas-out"
  sudo rm -rf "$in" "$out"; sudo mkdir -p "$in" "$out"
  sudo cp -a "$WORK/root/usr/share/glib-2.0/schemas/." "$in/"
  sudo cp -a "$WORK/live/usr/share/glib-2.0/schemas/." "$in/" 2>/dev/null || true
  sudo rm -f "$in/gschemas.compiled"
  sudo chroot "$WORK/root" /usr/bin/glib-compile-schemas --targetdir=/tmp/isob-schemas-out /tmp/isob-schemas-in
  sudo mkdir -p "$WORK/live/usr/share/glib-2.0/schemas"
  sudo install -m 0644 "$out/gschemas.compiled" "$WORK/live/usr/share/glib-2.0/schemas/gschemas.compiled"
  sudo rm -rf "$in" "$out"
  sudo mkdir -p "$WORK/live/etc/systemd/system"
  # Boot marker and live-session theme readout on the serial port (read by 30-boot-test.sh and 40-theme-check.sh).
  sudo tee "$WORK/live/etc/systemd/system/isobuilder-spike.service" > /dev/null <<'UNIT'
[Unit]
Description=ISO Builder spike: boot marker and theme defaults on ttyS0
After=graphical.target
[Service]
Type=oneshot
Environment=GSETTINGS_BACKEND=memory XDG_CURRENT_DESKTOP=ubuntu:GNOME
ExecStart=/bin/sh -c 'echo > /dev/ttyS0; for k in "org.gnome.desktop.interface gtk-theme" "org.gnome.desktop.interface icon-theme" "org.gnome.desktop.interface cursor-theme" "org.gnome.shell enabled-extensions" "org.gnome.shell.extensions.user-theme name"; do echo "THEME $k = $(gsettings get $k 2>&1)"; done > /dev/ttyS0; echo ISOBUILDER-BOOT-OK > /dev/ttyS0'
[Install]
WantedBy=graphical.target
UNIT
  sudo mkdir -p "$WORK/live/etc/systemd/system/graphical.target.wants"
  sudo ln -sf ../isobuilder-spike.service "$WORK/live/etc/systemd/system/graphical.target.wants/isobuilder-spike.service"
  # Second readout from inside the live user's session (casper creates that user at boot): extension state via
  # `gnome-extensions info` / `list --active` (help read from the 24.04 root, 2026-12-15), the session's effective theme
  # keys, and extension errors from the journal. Lines start with SESSION; ISOBUILDER-SESSION-DONE ends them.
  sudo mkdir -p "$WORK/live/etc/isobuilder-spike"
  sudo tee "$WORK/live/etc/isobuilder-spike/session-readout.sh" > /dev/null <<'SH'
#!/bin/sh
b=""
for i in $(seq 1 60); do
  for s in /run/user/*/bus; do [ -S "$s" ] && { b="$s"; break 2; }; done
  sleep 5
done
if [ -z "$b" ]; then echo "SESSION no user session bus after 300s" > /dev/ttyS0; echo ISOBUILDER-SESSION-DONE > /dev/ttyS0; exit 0; fi
sleep 30
uid="$(basename "$(dirname "$b")")"; u="$(getent passwd "$uid" | cut -d: -f1)"
run() { runuser -u "$u" -- env DBUS_SESSION_BUS_ADDRESS="unix:path=$b" XDG_RUNTIME_DIR="/run/user/$uid" "$@"; }
{
  echo; echo "SESSION user=$u uid=$uid"
  for x in user-theme@gnome-shell-extensions.gcampax.github.com blur-my-shell@aunetx ubuntu-dock@ubuntu.com; do
    echo "SESSION ext $x: $(run gnome-extensions info "$x" 2>&1 | grep -E 'State|Enabled' | tr '\n' ' ')"
  done
  echo "SESSION active: $(run gnome-extensions list --active 2>&1 | tr '\n' ' ')"
  for k in "org.gnome.desktop.interface gtk-theme" "org.gnome.desktop.interface icon-theme" \
           "org.gnome.desktop.interface cursor-theme" "org.gnome.shell.extensions.user-theme name"; do
    echo "SESSION $k = $(run gsettings get $k 2>&1)"
  done
  journalctl -b -o cat 2>/dev/null | grep -iE 'blur-my-shell|user-theme|JS ERROR|had error' | tail -n 15 | sed 's/^/SESSION journal: /'
  echo ISOBUILDER-SESSION-DONE
} > /dev/ttyS0 2>&1
SH
  sudo chmod 0755 "$WORK/live/etc/isobuilder-spike/session-readout.sh"
  sudo tee "$WORK/live/etc/systemd/system/isobuilder-spike-session.service" > /dev/null <<'UNIT'
[Unit]
Description=ISO Builder spike: theme readout from the live user's session on ttyS0
After=graphical.target
[Service]
Type=oneshot
ExecStart=/etc/isobuilder-spike/session-readout.sh
[Install]
WantedBy=graphical.target
UNIT
  sudo ln -sf ../isobuilder-spike-session.service \
    "$WORK/live/etc/systemd/system/graphical.target.wants/isobuilder-spike-session.service"
}

squash() {
  rm -f "$C/minimal.squashfs" "$C/minimal.standard.squashfs" "$C/minimal.standard.live.squashfs" "$C"/*.enhanced-secureboot*
  sudo mksquashfs "$WORK/root" "$C/minimal.squashfs" -comp zstd -noappend -quiet
  sudo mksquashfs "$WORK/live" "$C/minimal.standard.live.squashfs" -comp zstd -noappend -quiet
  sudo chown "$(id -u):$(id -g)" "$C"/*.squashfs
  ln -s minimal.squashfs "$C/minimal.standard.squashfs"   # Cubic's layout: standard is merged into minimal
  local size; size="$(sudo du -sb "$WORK/root" | cut -f1)"
  printf '%s\n' "$size" > "$C/minimal.size"
  rm -f "$C/minimal.standard.size"
  python3 "$HERE/rewrite-install-sources.py" "$C/install-sources.yaml" --size "$size" | tee -a "$REPORT"
  # The checksums no longer match and the signature cannot be recreated (SC10).
  rm -f "$C/SHA256SUMS.gpg"
  if [ -f "$C/SHA256SUMS" ]; then (cd "$C" && sha256sum -- *.squashfs *.yaml > SHA256SUMS); fi
  (cd "$WORK/iso" && find . -type f ! -name md5sum.txt ! -path './boot.catalog' -print0 | sort -z | xargs -0 md5sum > md5sum.txt)
}

make_iso() {
  # Reuse the source ISO's own boot setup: its el torito report as mkisofs options (it refers back to $ISO for the
  # appended EFI partition, so the source ISO must stay in place).
  eval "set -- $(tr '\n' ' ' < "$WORK/report/el_torito.mkisofs")"
  rm -f "$OUT_ISO"
  # The report carries the boot setup only; Rock Ridge (-r) is needed for the layer symlink and long names, and
  # -iso-level 3 allows files over 4 GiB (S27).
  xorriso -as mkisofs -r -iso-level 3 "$@" -o "$OUT_ISO" "$WORK/iso" 2>> "$WORK/report/xorriso.log"
  log "ISO: $OUT_ISO $(stat -c %s "$OUT_ISO") bytes"
}

export -f live_layer squash make_iso
step "live-layer step" live_layer
step "rebuild squashfs" squash
step "build ISO" make_iso
