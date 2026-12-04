#!/usr/bin/env python3
"""Validate and safely persist architecture review state."""

from __future__ import annotations

import argparse
import json
import re
from pathlib import Path
from typing import Any, Literal, Sequence


REQUIRED_TOP_LEVEL = {
    "schema_version",
    "project",
    "source",
    "facts",
    "questions",
    "decisions",
    "coverage",
    "criteria",
    "approaches",
    "selected_approach_id",
    "technology_decisions",
    "section_approvals",
    "final_approval",
    "revisions",
}

REQUIRED_SECTIONS = {
    "drivers",
    "system",
    "frontend",
    "backend",
    "data",
    "cross-cutting",
    "technology",
}


# Strict markers of an unresolved item. Kept narrow on purpose: ordinary words such as
# "pending" or "unknown" can be legitimate business or source facts.
OPEN_MARKER_PATTERNS = (
    r"\bTBD\b",
    r"\bTBC\b",
    r"\bto be (?:decided|confirmed|determined|defined|finalized|finalised)\b",
    r"\bdeferred decision\b",
    r"\bdecision deferred\b",
    r"\bdon[\u2019']?t know yet\b",
    r"\bopen question\b",
)
OPEN_MARKER_RE = re.compile("|".join(OPEN_MARKER_PATTERNS), re.IGNORECASE)
UNRESOLVED_VALUES = {
    "defer",
    "deferred",
    "tbd",
    "tbc",
    "unknown",
    "don't know",
    "don\u2019t know",
    "don't know yet",
    "don\u2019t know yet",
    "not decided",
    "undecided",
    "open",
    "pending",
}


def find_open_markers(text: str) -> list[str]:
    """Return the distinct strict open-item markers found in text."""
    found: list[str] = []
    for match in OPEN_MARKER_RE.finditer(text or ""):
        marker = match.group(0)
        if marker.lower() not in {item.lower() for item in found}:
            found.append(marker)
    return found


def _strings(value: Any) -> list[str]:
    if isinstance(value, str):
        return [value]
    if isinstance(value, dict):
        return [text for item in value.values() for text in _strings(item)]
    if isinstance(value, list):
        return [text for item in value for text in _strings(item)]
    return []


def _unresolved_items(state: dict[str, Any]) -> list[str]:
    problems: list[str] = []
    checks = (
        ("questions", ("answer", "selected")),
        ("decisions", ("selected", "decision")),
        ("technology_decisions", ("selected",)),
    )
    for collection, fields in checks:
        for item in _list(state.get(collection)):
            if not isinstance(item, dict):
                continue
            label = str(item.get("id") or collection)
            for field in fields:
                value = item.get(field)
                if isinstance(value, str) and value.strip().lower().rstrip(".") in UNRESOLVED_VALUES:
                    problems.append(f"{label}.{field} = {value.strip()!r}")
            markers = find_open_markers("\n".join(_strings(item)))
            if markers:
                problems.append(f"{label} contains {', '.join(markers)}")
    for item in _list(state.get("coverage")):
        if isinstance(item, dict):
            markers = find_open_markers("\n".join(_strings(item)))
            if markers:
                problems.append(f"{item.get('id') or 'coverage'} contains {', '.join(markers)}")
    return problems


def _error(code: str, message: str) -> str:
    return f"{code}: {message}"


def load_state(path: Path) -> dict[str, Any]:
    with path.open("r", encoding="utf-8") as handle:
        value = json.load(handle)
    if not isinstance(value, dict):
        raise ValueError("STATE_NOT_OBJECT: review state must be a JSON object")
    return value


def write_state(path: Path, state: dict[str, Any]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    temporary = path.with_suffix(path.suffix + ".tmp")
    temporary.write_text(
        json.dumps(state, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    temporary.replace(path)


def _list(value: Any) -> list[Any]:
    return value if isinstance(value, list) else []


def _duplicate_ids(items: list[Any]) -> list[str]:
    seen: set[str] = set()
    duplicates: list[str] = []
    for item in items:
        if not isinstance(item, dict):
            continue
        item_id = item.get("id")
        if isinstance(item_id, str):
            if item_id in seen:
                duplicates.append(item_id)
            seen.add(item_id)
    return duplicates


def validate_state(
    state: dict[str, Any], mode: Literal["review", "finalize"] = "review"
) -> list[str]:
    errors: list[str] = []

    if mode not in {"review", "finalize"}:
        return [_error("INVALID_MODE", f"unsupported validation mode {mode!r}")]

    missing = sorted(REQUIRED_TOP_LEVEL - set(state))
    if missing:
        errors.append(_error("MISSING_FIELD", ", ".join(missing)))
        return errors

    if state.get("schema_version") != 1:
        errors.append(_error("SCHEMA_VERSION", "schema_version must equal 1"))

    project = state.get("project")
    if not isinstance(project, dict) or not project.get("name") or not project.get("slug"):
        errors.append(_error("PROJECT_INVALID", "project name and slug are required"))

    source = state.get("source")
    if not isinstance(source, dict) or not source.get("path") or not source.get("kind"):
        errors.append(_error("SOURCE_INVALID", "source path and kind are required"))

    collection_names = (
        "facts",
        "questions",
        "decisions",
        "coverage",
        "approaches",
        "technology_decisions",
    )
    for name in collection_names:
        items = state.get(name)
        if not isinstance(items, list):
            errors.append(_error("FIELD_TYPE", f"{name} must be a list"))
            continue
        duplicates = _duplicate_ids(items)
        if duplicates:
            errors.append(_error("DUPLICATE_ID", f"{name}: {', '.join(sorted(set(duplicates)))}"))

    approaches = _list(state.get("approaches"))
    if len(approaches) > 3:
        errors.append(_error("APPROACH_COUNT", "no more than three credible approaches are allowed"))
    for approach in approaches:
        if not isinstance(approach, dict) or approach.get("credible") is not True:
            errors.append(_error("NONCREDIBLE_APPROACH", "every listed approach must be credible"))
    recommended = [item for item in approaches if isinstance(item, dict) and item.get("recommended") is True]
    if approaches and len(recommended) != 1:
        errors.append(_error("RECOMMENDATION_COUNT", "exactly one listed approach must be recommended"))

    criteria = state.get("criteria") if isinstance(state.get("criteria"), dict) else {}
    criteria_items = _list(criteria.get("items"))
    if criteria_items:
        weights = [item.get("weight") for item in criteria_items if isinstance(item, dict)]
        if len(weights) != len(criteria_items) or any(not isinstance(weight, (int, float)) for weight in weights):
            errors.append(_error("WEIGHT_INVALID", "every criterion needs a numeric weight"))
        elif abs(sum(weights) - 100) > 0.000001:
            errors.append(_error("WEIGHT_TOTAL", "criterion weights must total 100"))

    if mode == "review":
        return errors

    decisions = _list(state.get("decisions"))
    if any(not isinstance(item, dict) or item.get("status") != "decided" for item in decisions):
        errors.append(_error("OPEN_DECISION", "all architecture decisions must be decided"))

    questions = _list(state.get("questions"))
    if any(not isinstance(item, dict) or item.get("status") != "answered" for item in questions):
        errors.append(_error("OPEN_QUESTION", "all interview questions must be answered"))

    allowed_complete_coverage = {"source_answered", "decided", "not_relevant"}
    coverage = _list(state.get("coverage"))
    if not coverage or any(
        not isinstance(item, dict) or item.get("status") not in allowed_complete_coverage
        for item in coverage
    ):
        errors.append(_error("COVERAGE_INCOMPLETE", "all relevant coverage entries must be resolved"))

    unresolved = _unresolved_items(state)
    if unresolved:
        errors.append(
            _error(
                "UNRESOLVED_ITEM",
                "every question and decision needs a real answer; no deferred, TBD, or open items: "
                + "; ".join(unresolved),
            )
        )

    if criteria.get("status") != "approved" or not criteria.get("approved_by"):
        errors.append(_error("WEIGHTS_NOT_APPROVED", "comparison criteria and weights require approval"))
    if not criteria_items:
        errors.append(_error("WEIGHTS_MISSING", "at least one approved comparison criterion is required"))

    if not 1 <= len(approaches) <= 3:
        errors.append(_error("APPROACH_COUNT", "finalization requires one to three credible approaches"))

    approach_ids = {
        item.get("id") for item in approaches if isinstance(item, dict) and isinstance(item.get("id"), str)
    }
    selected = state.get("selected_approach_id")
    if not selected or selected not in approach_ids:
        errors.append(_error("SELECTED_APPROACH_INVALID", "selected approach must reference a listed approach"))

    technology = _list(state.get("technology_decisions"))
    if not technology or any(
        not isinstance(item, dict) or item.get("status") != "decided" or not item.get("selected")
        for item in technology
    ):
        errors.append(_error("TECHNOLOGY_OPEN", "all significant technology decisions must be decided"))

    approvals = {
        item.get("section"): item.get("status")
        for item in _list(state.get("section_approvals"))
        if isinstance(item, dict)
    }
    if any(approvals.get(section) != "approved" for section in REQUIRED_SECTIONS):
        errors.append(_error("SECTION_NOT_APPROVED", "every required architecture section needs approval"))

    final_approval = state.get("final_approval") if isinstance(state.get("final_approval"), dict) else {}
    approval_text = str(final_approval.get("approval_text") or "").strip().upper()
    if (
        final_approval.get("status") != "approved"
        or not final_approval.get("approved_by")
        or not final_approval.get("approved_at")
        or approval_text != "APPROVE ARCHITECTURE"
        or not isinstance(project, dict)
        or project.get("review_status") != "approved"
    ):
        errors.append(
            _error(
                "FINAL_APPROVAL_MISSING",
                "project and final approval must be approved with exact text APPROVE ARCHITECTURE",
            )
        )

    return errors


def main(argv: Sequence[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Validate architecture review state.")
    parser.add_argument("state", type=Path)
    parser.add_argument("--mode", choices=("review", "finalize"), default="review")
    args = parser.parse_args(argv)

    try:
        state = load_state(args.state)
    except (OSError, json.JSONDecodeError, ValueError) as exc:
        print(_error("STATE_READ_FAILED", str(exc)))
        return 2

    errors = validate_state(state, args.mode)
    if errors:
        for error in errors:
            print(error)
        return 2
    print(f"VALID: {args.mode}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
