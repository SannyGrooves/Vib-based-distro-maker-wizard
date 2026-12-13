#!/usr/bin/env bash
# Run the whole Phase 0 remaster spike and collect the evidence in spike-report.txt.
# Usage: ISO=/path/ubuntu-24.04.5.1-desktop-amd64.iso bash spikes/run-all.sh
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
export REPORT="${REPORT:-$PWD/spike-report.txt}"
: > "$REPORT"
echo "spike started $(date -u +%Y-%m-%dT%H:%M:%SZ) on $(uname -sr), $(nproc) CPUs, $(free -g | awk '/Mem:/{print $2}') GiB RAM" | tee -a "$REPORT"
[ "${SKIP_SETUP:-0}" = 1 ] || bash "$HERE/00-setup.sh"
bash "$HERE/10-analyze-extract.sh"
bash "$HERE/20-chroot-theme.sh"
bash "$HERE/25-rebuild-iso.sh"
bash "$HERE/30-boot-test.sh"
bash "$HERE/40-theme-check.sh"
echo "spike finished $(date -u +%Y-%m-%dT%H:%M:%SZ)" | tee -a "$REPORT"
