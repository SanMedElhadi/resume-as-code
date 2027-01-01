#!/usr/bin/env python3
"""Merge resume.json with the optional private overlay.

resume.json is committed and public, so it holds no phone number or email
address. resume.private.json (gitignored) carries those, and is deep-merged
over the public file to produce build/resume.data.json, which is what the
Typst template reads.

With no overlay present the public file is copied through unchanged, so a
fresh clone still builds — the PDF simply has no contact line.

    python scripts/merge.py
"""

from __future__ import annotations

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PUBLIC = ROOT / "resume.json"
PRIVATE = ROOT / "resume.private.json"
OUT = ROOT / "build" / "resume.data.json"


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


def main() -> int:
    if not PUBLIC.exists():
        sys.exit("resume.json not found")

    data = load(PUBLIC)

    if PRIVATE.exists():
        data = deep_merge(data, load(PRIVATE))
        source = "resume.json + resume.private.json"
    else:
        source = "resume.json (no private overlay — PDF will have no contact line)"

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text(json.dumps(data, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print(f"wrote {OUT.relative_to(ROOT)} from {source}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
