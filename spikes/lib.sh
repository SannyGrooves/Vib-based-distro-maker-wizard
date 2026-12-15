# Shared helpers for the Phase 0 remaster spike. Sourced, not run.
# Runs on Linux or inside WSL2 (work dir on ext4, never /mnt/*). Needs sudo for chroot and ownership.

WORK="${WORK:-$HOME/.cache/isobuilder/spike}"
REPORT="${REPORT:-$PWD/spike-report.txt}"
ISO="${ISO:?set ISO to the source Ubuntu Desktop ISO}"
OUT_ISO="${OUT_ISO:-$WORK/spike-remaster.iso}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# shellcheck source=pins.env
# Exported: the timed child shell in step() reads the pins.
set -a; . "$HERE/pins.env"; set +a

export WORK REPORT ISO OUT_ISO HERE
case "$WORK" in /mnt/*) echo "WORK must be on the Linux file system, not $WORK" >&2; exit 2 ;; esac
mkdir -p "$WORK"

log() { echo "$*" | tee -a "$REPORT"; }

# step NAME CMD... : run a step, record wall time, peak RSS of the step and disk used by $WORK afterwards.
step() {
  local name="$1"; shift
  local tf; tf="$(mktemp)"
  log "== $name =="
  # The step's functions must be exported (export -f) so the timed bash child can run them.
  if /usr/bin/time -v -o "$tf" bash -euo pipefail -c '"$@"' _ "$@"; then st=ok; else st="FAILED ($?)"; fi
  local wall rss
  wall="$(sed -n 's/.*Elapsed (wall clock) time.*: //p' "$tf")"
  rss="$(sed -n 's/.*Maximum resident set size (kbytes): //p' "$tf")"
  log "$name: $st, wall $wall, peak RSS ${rss} KiB, work dir $(sudo du -sh "$WORK" 2>/dev/null | cut -f1), free $(df -h --output=avail "$WORK" | tail -1)"
  rm -f "$tf"
  [ "$st" = ok ]
}

export -f log

# fetch_pinned URL SHA DIR : fetch exactly one commit (D-004: the 40-hex SHA is the hash). Never a branch.
fetch_pinned() {
  local url="$1" sha="$2" dir="$3"
  [[ "$sha" =~ ^[0-9a-f]{40}$ ]] || { echo "not a full commit SHA: $sha" >&2; return 1; }
  rm -rf "$dir"; git init -q "$dir"
  git -C "$dir" fetch -q --depth 1 "$url" "$sha"
  git -C "$dir" checkout -q FETCH_HEAD
  [ "$(git -C "$dir" rev-parse HEAD)" = "$sha" ] || { echo "fetched commit does not match $sha" >&2; return 1; }
}
export -f fetch_pinned
