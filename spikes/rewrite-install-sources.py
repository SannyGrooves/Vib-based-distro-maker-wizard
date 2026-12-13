#!/usr/bin/env python3
"""Rewrite casper/install-sources.yaml to one merged source, keeping the form it was read in (SC10).

24.04 writes a list of sources; 26.04 writes a version-2 dict with kernel, sources and version. Keep the default
source, point it at minimal.squashfs with the new size, drop variations (their enhanced-secureboot snapd system label
no longer matches our layers) and drop the other sources. Spike code: Phase 5 replaces it with Go.
"""
import argparse
import sys

import yaml


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("file")
    ap.add_argument("--size", type=int, required=True, help="uncompressed size of the merged root in bytes")
    a = ap.parse_args()
    with open(a.file, encoding="utf-8") as f:
        doc = yaml.safe_load(f)
    sources = doc if isinstance(doc, list) else doc.get("sources")
    if not isinstance(sources, list) or not sources:
        print("install-sources.yaml: no sources list found", file=sys.stderr)
        return 1
    keep = next((s for s in sources if s.get("default")), sources[0])
    keep["path"] = "minimal.squashfs"
    keep["size"] = a.size
    keep.pop("variations", None)
    if isinstance(doc, list):
        doc = [keep]
    else:
        doc["sources"] = [keep]
    with open(a.file, "w", encoding="utf-8", newline="\n") as f:
        yaml.safe_dump(doc, f, sort_keys=False, allow_unicode=True)
    print(f"install-sources.yaml: {'list' if isinstance(doc, list) else 'dict v' + str(doc.get('version'))}, "
          f"one source {keep.get('id')}, size {a.size}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
