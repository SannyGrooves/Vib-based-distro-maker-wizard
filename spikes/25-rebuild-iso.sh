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
  local tmp; tmp="$(mktemp -d)"
  sudo cp -a "$WORK/root/usr/share/glib-2.0/schemas/." "$tmp/"
  sudo cp -a "$WORK/live/usr/share/glib-2.0/schemas/." "$tmp/" 2>/dev/null || true
  sudo glib-compile-schemas --targetdir="$WORK/live/usr/share/glib-2.0/schemas" "$tmp"
  sudo rm -rf "$tmp"
  # Boot marker and live-session theme readout on the serial port (read by 30-boot-test.sh and 40-theme-check.sh).
  sudo tee "$WORK/live/etc/systemd/system/isobuilder-spike.service" > /dev/null <<'UNIT'
[Unit]
Description=ISO Builder spike: boot marker and theme defaults on ttyS0
After=graphical.target
[Service]
Type=oneshot
Environment=GSETTINGS_BACKEND=memory
ExecStart=/bin/sh -c 'for k in "org.gnome.desktop.interface gtk-theme" "org.gnome.desktop.interface icon-theme" "org.gnome.desktop.interface cursor-theme" "org.gnome.shell enabled-extensions" "org.gnome.shell.extensions.user-theme name"; do echo "THEME $k = $(gsettings get $k 2>&1)"; done > /dev/ttyS0; echo ISOBUILDER-BOOT-OK > /dev/ttyS0'
[Install]
WantedBy=graphical.target
UNIT
  sudo mkdir -p "$WORK/live/etc/systemd/system/graphical.target.wants"
  sudo ln -sf ../isobuilder-spike.service "$WORK/live/etc/systemd/system/graphical.target.wants/isobuilder-spike.service"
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
  xorriso -as mkisofs "$@" -o "$OUT_ISO" "$WORK/iso" 2>> "$WORK/report/xorriso.log"
  log "ISO: $OUT_ISO $(stat -c %s "$OUT_ISO") bytes"
}

export -f live_layer squash make_iso
step "live-layer step" live_layer
step "rebuild squashfs" squash
step "build ISO" make_iso
