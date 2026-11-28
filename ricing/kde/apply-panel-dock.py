#!/usr/bin/env python3
"""Merge the dock-style panel keys into ~/.config/plasmashellrc.

Only [PlasmaViews][Panel 2] is touched.  A timestamped .bak is written
next to the file.  Pass --dry-run to print the result without writing.
"""
from __future__ import annotations

import argparse
import shutil
import sys
import time
from pathlib import Path

SECTION = "[PlasmaViews][Panel 2]"
KEYS = {
    "floating": "1",
    "panelVisibility": "1",   # Auto Hide
    "panelOpacity": "2",      # Translucent
    "panelLengthMode": "1",   # Fit content
    "alignment": "132",       # Center
    "offset": "0",
}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    path = Path.home() / ".config/plasmashellrc"
    if not path.exists():
        print(f"skip: {path} not found", file=sys.stderr)
        return 0

    lines = path.read_text().splitlines()
    seen: set[str] = set()
    out: list[str] = []
    in_section = False

    def flush() -> None:
        for key, value in KEYS.items():
            if key not in seen:
                out.append(f"{key}={value}")

    for line in lines:
        stripped = line.strip()
        if stripped == SECTION:
            in_section = True
            out.append(line)
            continue
        if in_section and stripped.startswith("["):
            flush()
            in_section = False
        if in_section and "=" in line and not stripped.startswith("#"):
            key = line.split("=", 1)[0].strip()
            if key in KEYS:
                out.append(f"{key}={KEYS[key]}")
                seen.add(key)
                continue
        out.append(line)
    if in_section:
        flush()

    text = "\n".join(out) + "\n"
    if args.dry_run:
        print(text)
        return 0

    stamp = time.strftime("%Y%m%d-%H%M%S")
    backup = path.with_name(f"{path.name}.bak-{stamp}")
    shutil.copy2(path, backup)
    path.write_text(text)
    print(f"updated {path} (backup: {backup})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
