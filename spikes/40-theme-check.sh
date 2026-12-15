#!/usr/bin/env bash
# Phase 0 spike, step 5: read the theme defaults twice: from the extracted root (offline, memory backend) and from the
# live session's serial readout written during 30-boot-test.sh. Adapted from spikes/retired/vib/40-theme-check.sh.
# Sources: S19 (metadata.json shell-version), S20 + glib-compile-schemas man page, decisions U5, U6, U10.
set -euo pipefail
. "$(dirname "$0")/lib.sh"
R="$WORK/root"

log "== theme check (root, offline) =="
sudo chroot "$R" /usr/bin/env -i PATH=/usr/sbin:/usr/bin GSETTINGS_BACKEND=memory sh -c '
  echo "gnome-shell: $(gnome-shell --version 2>/dev/null || echo missing)"
  for k in "org.gnome.desktop.interface gtk-theme" "org.gnome.desktop.interface icon-theme" \
           "org.gnome.desktop.interface cursor-theme" "org.gnome.shell enabled-extensions" \
           "org.gnome.shell.extensions.user-theme name"; do
    echo "$k = $(gsettings get $k 2>&1) | ubuntu session: $(XDG_CURRENT_DESKTOP=ubuntu:GNOME gsettings get $k 2>&1)"
  done
  for u in user-theme@gnome-shell-extensions.gcampax.github.com blur-my-shell@aunetx ubuntu-dock@ubuntu.com; do
    f="/usr/share/gnome-shell/extensions/$u/metadata.json"
    if [ -f "$f" ]; then echo "$u shell-version: $(python3 -c "import json;print(json.load(open(\"$f\"))[\"shell-version\"])")"
    else echo "$u: metadata.json missing"; fi
  done
  echo "overrides: $(ls /usr/share/glib-2.0/schemas/*.gschema.override | tr "\n" " ")"
' | tee -a "$REPORT"

log "== theme check (live session, from serial) =="
for fw in seabios ovmf; do
  f="$WORK/serial-$fw.log"
  if [ -s "$f" ] && grep -q "^THEME " "$f"; then grep "^THEME " "$f" | sed "s/^/$fw: /" | tee -a "$REPORT"
  else log "$fw: not run or no readout (see the boot result)"; fi
  if [ -s "$f" ] && grep -q "^SESSION " "$f"; then grep "^SESSION " "$f" | sed "s/^/$fw: /" | tee -a "$REPORT"
  else log "$fw: no session readout (older ISO, or the session readout did not run)"; fi
done
