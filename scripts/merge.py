#!/usr/bin/env python3
"""Assemble the data a template renders.

Layers, each deep-merged over the one before:

  1. resume.json                 shared core, committed, no contact details
  2. variants/<name>.json        optional; the academic CV's extra sections
  3. resume.private.json         optional, gitignored; phone and email

The result goes to build/<name>.data.json (build/resume.data.json with no
variant), which is what the Typst template reads.

Arrays replace rather than concatenate, so a variant that lists `work` is
giving the complete version of that section. Fields identical across CVs
belong in resume.json and are never repeated in a variant.

    python scripts/merge.py                      # professional
    python scripts/merge.py --variant academic   # academic
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PUBLIC = ROOT / "resume.json"
PRIVATE = ROOT / "resume.private.json"
VARIANTS = ROOT / "variants"


def variant_path(name: str) -> Path:
    return VARIANTS / f"{name}.json"


def out_path(name: str | None) -> Path:
    return ROOT / "build" / f"{name or 'resume'}.data.json"


def load(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except json.JSONDecodeError as exc:
        sys.exit(f"{path.name} is not valid JSON: {exc}")


def deep_merge(base, overlay):
    """Overlay wins. Dicts merge key by key; lists and scalars replace."""
    if isinstance(base, dict) and isinstance(overlay, dict):
        merged = dict(base)
        for key, value in overlay.items():
            if key.startswith("_"):  # _comment and friends
                continue
            merged[key] = deep_merge(merged.get(key), value)
        return merged
    return overlay


def assemble(variant: str | None):
    """Return (merged data, description of the layers used)."""
    if not PUBLIC.exists():
        sys.exit("resume.json not found")

    data = load(PUBLIC)
    layers = ["resume.json"]

    if variant:
        path = variant_path(variant)
        if not path.exists():
            available = sorted(p.stem for p in VARIANTS.glob("*.json")) if VARIANTS.exists() else []
            sys.exit(
                f"no variant named {variant!r}"
                + (f" (available: {', '.join(available)})" if available else "")
            )
        data = deep_merge(data, load(path))
        layers.append(f"variants/{variant}.json")

    if PRIVATE.exists():
        data = deep_merge(data, load(PRIVATE))
        layers.append("resume.private.json")

    return data, " + ".join(layers)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--variant", help="name of a file in variants/, e.g. academic")
    args = parser.parse_args()

    data, layers = assemble(args.variant)
    if not PRIVATE.exists():
        layers += "  (no private overlay — PDF will have no contact line)"

    out = out_path(args.variant)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {out.relative_to(ROOT)} from {layers}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
