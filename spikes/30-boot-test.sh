#!/usr/bin/env bash
# Phase 0 spike, step 4: boot the remastered ISO headless under SeaBIOS and under OVMF and wait for the marker the
# live-layer unit writes to ttyS0 (25-rebuild-iso.sh). Adapted from the Vib spike (spikes/retired/vib/30-boot-test.sh).
# Sources: S29 (QEMU).
set -euo pipefail
. "$(dirname "$0")/lib.sh"
MARKER="ISOBUILDER-BOOT-OK"
MEM="${BOOT_MEM:-4096}"
SMP="${BOOT_SMP:-2}"

accel=tcg
if [ -w /dev/kvm ]; then accel=kvm; fi
TIMEOUT="${BOOT_TIMEOUT:-}"
if [ -z "$TIMEOUT" ]; then if [ "$accel" = kvm ]; then TIMEOUT=900; else TIMEOUT=3600; fi; fi

boot_once() {   # boot_once seabios|ovmf
  local fw="$1" serial="$WORK/serial-$1.log" fwargs=()
  : > "$serial"
  if [ "$fw" = ovmf ]; then
    local code="" vars=""
    for c in /usr/share/OVMF/OVMF_CODE_4M.fd /usr/share/OVMF/OVMF_CODE.fd; do [ -f "$c" ] && { code="$c"; break; }; done
    for v in /usr/share/OVMF/OVMF_VARS_4M.fd /usr/share/OVMF/OVMF_VARS.fd; do [ -f "$v" ] && { vars="$v"; break; }; done
    [ -n "$code" ] || { log "boot $fw: NOT RUN (no OVMF firmware found)"; return 0; }
    fwargs=(-drive "if=pflash,format=raw,readonly=on,file=$code")
    if [ -n "$vars" ]; then cp "$vars" "$WORK/ovmf-vars.fd"; fwargs+=(-drive "if=pflash,format=raw,file=$WORK/ovmf-vars.fd"); fi
  fi
  # SeaBIOS is QEMU's default firmware, so the seabios run passes no firmware options.
  local mon="$WORK/qmon-$fw.sock"; rm -f "$mon"
  qemu-system-x86_64 -machine "q35,accel=$accel" -m "$MEM" -smp "$SMP" "${fwargs[@]}" \
    -cdrom "$OUT_ISO" -boot d -display none -serial "file:$serial" -no-reboot \
    -monitor "unix:$mon,server=on,wait=off" &
  local qpid=$! result="failed (timeout ${TIMEOUT}s)" i session="not reached"
  if [ -n "${PLAIN_WAIT:-}" ]; then
    # Control run on an ISO without the marker units (for example the stock ISO): wait, screenshot, no verdict.
    sleep "$PLAIN_WAIT"; result="not checked (control run, ${PLAIN_WAIT}s plain wait)"
  else
    for ((i = 0; i < TIMEOUT; i += 5)); do
      if grep -q "$MARKER" "$serial"; then result="passed after ${i}s"; break; fi
      if ! kill -0 "$qpid" 2>/dev/null; then result="failed (qemu exited)"; break; fi
      sleep 5
    done
    # The session readout (25-rebuild-iso.sh) waits for the live user's session, then 30 s for the Shell's extensions.
    if [ "${result#passed}" != "$result" ]; then
      for ((; i < TIMEOUT; i += 5)); do
        if grep -q "ISOBUILDER-SESSION-DONE" "$serial"; then session="done after ${i}s"; break; fi
        sleep 5
      done
    fi
  fi
  # Screenshot of the live desktop SHOT_DELAY seconds later, as evidence of what the theme looks like.
  if [ "${result#failed}" = "$result" ]; then
    sleep "${SHOT_DELAY:-30}"
    local png="$WORK/screen-$fw.png"
    if python3 -I "$HERE/screendump.py" "$mon" "$png"; then
      cp "$png" "$(dirname "$REPORT")/screen-$fw-${SHOT_TAG:-24.04}.png" 2>/dev/null || true
      log "boot $fw: screenshot saved as screen-$fw-${SHOT_TAG:-24.04}.png"
    else log "boot $fw: screenshot failed"; fi
  fi
  kill "$qpid" 2>/dev/null || true; wait "$qpid" 2>/dev/null || true
  log "boot $fw ($accel, ${MEM} MiB, ${SMP} vCPU): $result; session readout: $session"
  grep -a "^THEME \|^SESSION " "$serial" | tee -a "$REPORT" || true
}

export -f boot_once
export MARKER MEM SMP TIMEOUT accel
step "boot SeaBIOS" boot_once seabios
step "boot OVMF" boot_once ovmf
