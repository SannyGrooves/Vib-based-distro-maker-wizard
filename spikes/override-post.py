#!/usr/bin/env python3
"""Finish the spike's GSettings override (decision G-001) from theme-defaults.py's output.

Adds icon-theme and cursor-theme to org.gnome.desktop.interface and writes every group twice: plain and with the
`:ubuntu` desktop suffix, because Ubuntu's own overrides set their defaults in `[schema:ubuntu]` groups and those win
in an Ubuntu session. The theme names are passed in from what the installers actually created. Spike code; Phase 4
moves this into Go.
"""
import argparse
import re


def gv(s: str) -> str:
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'") + "'"


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("src")
    ap.add_argument("dst")
    ap.add_argument("--icon-theme")
    ap.add_argument("--cursor-theme")
    a = ap.parse_args()
    groups: dict[str, list[str]] = {}
    cur = None
    for line in open(a.src, encoding="utf-8"):
        line = line.rstrip("\n")
        m = re.match(r"^\[([^\]]+)\]$", line)
        if m:
            cur = m.group(1)
            groups.setdefault(cur, [])
        elif cur and line.strip() and not line.startswith("#"):
            groups[cur].append(line)
    iface = groups.setdefault("org.gnome.desktop.interface", [])
    if a.icon_theme:
        iface.append("icon-theme=" + gv(a.icon_theme))
    if a.cursor_theme:
        iface.append("cursor-theme=" + gv(a.cursor_theme))
    out = ["# Written by the ISO Builder spike (G-001): plain and :ubuntu groups."]
    for name, keys in groups.items():
        for g in (name, name + ":ubuntu"):
            out.append(f"[{g}]")
            out.extend(keys)
            out.append("")
    with open(a.dst, "w", encoding="utf-8", newline="\n") as fh:
        fh.write("\n".join(out))


if __name__ == "__main__":
    main()
