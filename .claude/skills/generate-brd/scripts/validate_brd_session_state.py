#!/usr/bin/env python3
"""Validate a Generate_BRD session-state JSON file."""
import json
import sys
from pathlib import Path

REQUIRED = {
    "schema_version", "brd_status", "facts", "questions", "suggestions",
    "decisions", "dependencies", "approved_tbd", "coverage", "revision_log",
    "decision_tree", "frontier", "question_rounds", "contradictions",
    "completion_audit"
}
STATUSES = {"discovery", "suggestion-review", "ready-for-generation", "generated", "revision"}
PRIORITIES = {"critical", "important", "low"}
NODE_STATUSES = {
    "unexamined", "source-described", "ready", "asked", "confirmed",
    "not-applicable", "needs-evidence", "tbd-low"
}
COVERAGE_STATUSES = {
    "unexamined", "source-described", "decision-incomplete", "blocked",
    "confirmed", "not-applicable-with-rationale"
}
AUDIT_FIELDS = {
    "frontier_empty", "contradictions_resolved",
    "critical_and_important_resolved", "coverage_confirmed",
    "acceptance_traceability_complete", "decision_summary_confirmed", "passed"
}


def fail(message: str) -> None:
    print(f"INVALID: {message}", file=sys.stderr)
    raise SystemExit(1)


def main() -> None:
    if len(sys.argv) != 2:
        fail("usage: validate_brd_session_state.py PATH")
    path = Path(sys.argv[1])
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except Exception as exc:
        fail(f"cannot read valid UTF-8 JSON: {exc}")
    if not isinstance(data, dict):
        fail("root must be a JSON object")
    missing = sorted(REQUIRED - data.keys())
    if missing:
        fail("missing required keys: " + ", ".join(missing))
    if data["brd_status"] not in STATUSES:
        fail("invalid brd_status")
    for key in (
        "facts", "decision_tree", "frontier", "question_rounds", "questions",
        "contradictions", "suggestions", "decisions", "dependencies",
        "approved_tbd", "revision_log"
    ):
        if not isinstance(data[key], list):
            fail(f"{key} must be an array")
    node_ids = set()
    for index, node in enumerate(data["decision_tree"]):
        if not isinstance(node, dict):
            fail(f"decision_tree[{index}] must be an object")
        node_id = node.get("id")
        if not isinstance(node_id, str) or not node_id:
            fail(f"decision_tree[{index}] has invalid or missing id")
        if node_id in node_ids:
            fail(f"duplicate decision-tree id: {node_id}")
        node_ids.add(node_id)
        if node.get("priority") not in PRIORITIES:
            fail(f"decision_tree[{index}] has invalid or missing priority")
        if node.get("status") not in NODE_STATUSES:
            fail(f"decision_tree[{index}] has invalid or missing status")
        for key in ("prerequisites", "dependents", "evidence"):
            if not isinstance(node.get(key), list):
                fail(f"decision_tree[{index}].{key} must be an array")
    for node_id in data["frontier"]:
        if node_id not in node_ids:
            fail(f"frontier references unknown decision-tree id: {node_id}")
    for index, question in enumerate(data["questions"]):
        if not isinstance(question, dict):
            fail(f"questions[{index}] must be an object")
        if question.get("priority") not in PRIORITIES:
            fail(f"questions[{index}] has invalid or missing priority")
    for index, item in enumerate(data["approved_tbd"]):
        if not isinstance(item, dict) or item.get("priority") != "low" or item.get("explicitly_marked_by_developer") is not True:
            fail(f"approved_tbd[{index}] must be low priority and explicitly marked by developer")
    if not isinstance(data["coverage"], dict):
        fail("coverage must be an object")
    for domain, value in data["coverage"].items():
        if not isinstance(value, dict):
            fail(f"coverage.{domain} must be an object")
        if value.get("status") not in COVERAGE_STATUSES:
            fail(f"coverage.{domain} has invalid or missing status")
        if not isinstance(value.get("evidence"), list):
            fail(f"coverage.{domain}.evidence must be an array")
    audit = data["completion_audit"]
    if not isinstance(audit, dict):
        fail("completion_audit must be an object")
    missing_audit = sorted(AUDIT_FIELDS - audit.keys())
    if missing_audit:
        fail("completion_audit missing fields: " + ", ".join(missing_audit))
    if any(not isinstance(audit[field], bool) for field in AUDIT_FIELDS):
        fail("completion_audit fields must be booleans")
    if data["brd_status"] in {"ready-for-generation", "generated"}:
        if data["frontier"]:
            fail("ready/generated state requires an empty frontier")
        if audit.get("passed") is not True or any(audit[field] is not True for field in AUDIT_FIELDS):
            fail("ready/generated state requires every completion audit field to be true")
        incomplete = [
            domain for domain, value in data["coverage"].items()
            if value.get("status") not in {"confirmed", "not-applicable-with-rationale"}
        ]
        if incomplete:
            fail("ready/generated state has incomplete coverage: " + ", ".join(sorted(incomplete)))
    print("VALID: BRD session state, frontier, coverage, and completion audit passed")


if __name__ == "__main__":
    main()
