#!/usr/bin/env bash
# Phase 0 spike: host tools for the remaster spike (Ubuntu/Debian host or WSL2 distro). Asks for sudo once.
# Sources: S27 xorriso, S28 squashfs-tools, S29 QEMU.
set -euo pipefail
sudo apt-get update
sudo apt-get install -y --no-install-recommends \
  xorriso squashfs-tools zstd rsync git time python3 python3-yaml libglib2.0-bin \
  qemu-system-x86 ovmf seabios qemu-utils
