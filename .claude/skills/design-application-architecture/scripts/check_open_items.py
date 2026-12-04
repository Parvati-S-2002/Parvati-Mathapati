#!/usr/bin/env python3
"""Check a finalized architecture.md for unresolved (open, deferred, TBD) items.

Exit 0 and print CLEAN when none are found; exit 1 and list them otherwise.
Also fails when an architecture-review-state.json still exists next to the file,
because that means the review was never finalized.
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

SCRIPT_DIR = Path(__file__).resolve().parent
if str(SCRIPT_DIR) not in sys.path:
    sys.path.insert(0, str(SCRIPT_DIR))

from validate_review_state import find_open_markers  # noqa: E402


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("architecture_md", type=Path)
    args = parser.parse_args(argv)
    path: Path = args.architecture_md
    problems: list[str] = []
    if not path.is_file() or path.stat().st_size == 0:
        problems.append(f"MISSING: {path} does not exist or is empty")
    else:
        for number, line in enumerate(path.read_text(encoding="utf-8").splitlines(), start=1):
            markers = find_open_markers(line)
            if markers:
                problems.append(f"OPEN_ITEM: line {number}: {', '.join(markers)} -> {line.strip()[:160]}")
    state = path.parent / "architecture-review-state.json"
    if state.exists():
        problems.append(f"NOT_FINALIZED: {state} still exists; finish the review with --resume")
    if problems:
        print("\n".join(problems))
        return 1
    print("CLEAN")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
