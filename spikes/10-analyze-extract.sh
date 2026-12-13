#!/usr/bin/env bash
# Phase 0 spike, step 1: analyze the ISO and extract it without loop mounts (P-001).
# Sources: S27 (xorriso reports and -osirrox), S28 (unsquashfs), cubic-analysis.md sections 3.1-3.3 (behaviour only).
set -euo pipefail
. "$(dirname "$0")/lib.sh"

analyze() {
  mkdir -p "$WORK/report"
  xorriso -indev "$ISO" -report_el_torito as_mkisofs > "$WORK/report/el_torito.mkisofs" 2> "$WORK/report/xorriso.log"
  xorriso -indev "$ISO" -report_system_area as_mkisofs > "$WORK/report/system_area.mkisofs" 2>> "$WORK/report/xorriso.log"
  xorriso -indev "$ISO" -report_el_torito plain > "$WORK/report/el_torito.plain" 2>> "$WORK/report/xorriso.log"
  log "el torito template: $(wc -l < "$WORK/report/el_torito.mkisofs") lines"
}

extract_tree() {
  sudo rm -rf "$WORK/iso"; mkdir -p "$WORK/iso"
  xorriso -osirrox on -indev "$ISO" -extract / "$WORK/iso" 2>> "$WORK/report/xorriso.log"
  chmod -R u+w "$WORK/iso"
}

# Merge minimal.standard over minimal: overlayfs whiteouts are 0/0 character devices (cubic-analysis 3.3).
extract_layers() {
  local c="$WORK/iso/casper"
  sudo rm -rf "$WORK/root" "$WORK/standard" "$WORK/live"
  sudo unsquashfs -q -d "$WORK/root" "$c/minimal.squashfs"
  sudo unsquashfs -q -d "$WORK/standard" "$c/minimal.standard.squashfs"
  sudo find "$WORK/standard" -type c -print0 | while IFS= read -r -d '' w; do
    if [ "$(stat -c '%t:%T' "$w")" = "0:0" ]; then
      rel="${w#"$WORK/standard/"}"; sudo rm -rf "$WORK/root/$rel"; sudo rm -f "$w"
    fi
  done
  sudo rsync -aHAX "$WORK/standard/" "$WORK/root/"
  sudo rm -rf "$WORK/standard"
  sudo unsquashfs -q -d "$WORK/live" "$c/minimal.standard.live.squashfs"
  log "root: $(sudo du -sh "$WORK/root" | cut -f1), live: $(sudo du -sh "$WORK/live" | cut -f1)"
}

export -f analyze extract_tree extract_layers
step "analyze" analyze
step "extract ISO tree" extract_tree
step "extract and merge layers" extract_layers
