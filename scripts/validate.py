#!/usr/bin/env python3
"""Validate resume.json.

Two checks:
  1. the document against the upstream JSON Resume schema (vendored in
     schema/jsonresume.schema.json so the build never depends on the network);
  2. the x_ namespace against schema/extensions.schema.json.

The upstream schema sets additionalProperties:false at the root, so root-level
x_ keys are removed from a copy before check 1 and checked by check 2 instead.
Inside array items the upstream schema allows extra properties, so per-item
x_ fields are left where they are.

Draft placeholders ("TODO", "TODO-MM") would fail the upstream date patterns,
so they are stripped from the copy too and reported separately. Nothing in
JSON Resume is a required field, so removing them produces no false errors.
With --strict, any remaining placeholder fails the run. CI uses --strict for
tags only, so drafts can sit on main without breaking the build.

    python scripts/validate.py [--strict]
    python scripts/validate.py --variant academic [--strict]

A variant is validated as the merged document it actually renders, so a
placeholder in variants/academic.json blocks only the academic release.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

try:
    from jsonschema import Draft7Validator, Draft202012Validator
except ImportError as exc:
    # Draft202012Validator arrived in jsonschema 4.0, so an old version that is
    # installed fails here too. Say which it is rather than "not installed".
    try:
        import jsonschema

        sys.exit(
            f"jsonschema {jsonschema.__version__} is too old ({exc}).\n"
            "  requirements.txt asks for >=4.21. Install it, ideally in a "
            "virtualenv so other projects keep the version they expect:\n"
            "    python -m venv .venv && . .venv/bin/activate   "
            "(Windows: .venv\\Scripts\\activate)\n"
            "    pip install -r requirements.txt"
        )
    except ImportError:
        sys.exit(
            "jsonschema is not installed. Run: pip install -r requirements.txt"
        )

ROOT = Path(__file__).resolve().parent.parent
RESUME = ROOT / "resume.json"
BASE_SCHEMA = ROOT / "schema" / "jsonresume.schema.json"
EXT_SCHEMA = ROOT / "schema" / "extensions.schema.json"

TODO = re.compile(r"\bTODO\b")


def load(path: Path):
    try:
        return json.loads(path.read_text(encoding="utf-8"))
    except FileNotFoundError:
        sys.exit(f"missing file: {path.relative_to(ROOT)}")
    except json.JSONDecodeError as exc:
        sys.exit(f"{path.relative_to(ROOT)} is not valid JSON: {exc}")


def where(error) -> str:
    return "/".join(str(p) for p in error.absolute_path) or "(root)"


def find_todos(node, trail=""):
    """Yield (path, value) for every string still holding a TODO marker."""
    if isinstance(node, dict):
        for key, value in node.items():
            yield from find_todos(value, f"{trail}/{key}")
    elif isinstance(node, list):
        for index, value in enumerate(node):
            yield from find_todos(value, f"{trail}/{index}")
    elif isinstance(node, str) and TODO.search(node):
        yield trail or "(root)", node


def without_placeholders(node):
    """A copy with every TODO-valued string dropped."""
    if isinstance(node, dict):
        return {
            k: without_placeholders(v)
            for k, v in node.items()
            if not (isinstance(v, str) and TODO.search(v))
        }
    if isinstance(node, list):
        return [without_placeholders(v) for v in node]
    return node


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument(
        "--strict",
        action="store_true",
        help="fail when TODO placeholders remain (used for releases)",
    )
    parser.add_argument(
        "--variant",
        help="validate the merged result of this variant instead of resume.json alone",
    )
    args = parser.parse_args()

    if args.variant:
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        from merge import assemble

        resume, layers = assemble(args.variant)
        label = layers
    else:
        resume = load(RESUME)
        label = "resume.json"

    problems = []

    # 1. upstream JSON Resume schema (draft-07), against a copy with the
    #    root-level x_ keys and draft placeholders removed.
    base_doc = without_placeholders(
        {k: v for k, v in resume.items() if not k.startswith("x_")}
    )
    base = load(BASE_SCHEMA)
    for error in sorted(Draft7Validator(base).iter_errors(base_doc), key=where):
        problems.append(f"  schema   {where(error)}: {error.message}")

    # 2. the x_ extensions
    ext = load(EXT_SCHEMA)
    for error in sorted(Draft202012Validator(ext).iter_errors(resume), key=where):
        problems.append(f"  x_ ext   {where(error)}: {error.message}")

    if problems:
        print(f"{label} failed validation:\n" + "\n".join(problems))
        return 1

    # A release PDF is attached to a public GitHub release, so a referee's
    # address in it is published whether or not it was ever committed. Names
    # are fine; addresses belong in a file that is never released.
    leaked = [
        r.get("name", f"references[{i}]")
        for i, r in enumerate(resume.get("references", []) or [])
        if r.get("x_email")
    ]
    if leaked and args.strict:
        print(
            "ERROR: third-party contact details would be published in the "
            "release PDF for: " + ", ".join(leaked) + "\n"
            "  Referee emails belong in resume.private.json for local builds "
            "only, never in a repository secret.\n"
            "  Release PDFs are public; a secret protects the source, not the "
            "output."
        )
        return 1
    if leaked:
        print(
            "note: referee emails present for "
            + ", ".join(leaked)
            + " - fine for a local build, refused on a release tag."
        )

    todos = list(find_todos(resume))
    if todos:
        severity = "ERROR" if args.strict else "note"
        print(f"{severity}: {len(todos)} placeholder(s) still unresolved in {label}:")
        for path, value in todos[:20]:
            print(f"  {path} = {value!r}")
        if len(todos) > 20:
            print(f"  ... and {len(todos) - 20} more")
        if args.strict:
            return 1

    print(f"{label} is valid.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
