# Review state contract

`architecture-review-state.json` is the machine-readable source of truth while a review is active. It uses UTF-8 JSON and `schema_version: 1`.

## Required top-level fields

| Field | Purpose |
|---|---|
| `project` | Name, filesystem-safe slug, application type, and review status |
| `source` | Original path, supported kind, and SHA-256 hash |
| `facts` | Confirmed source facts and stakeholder constraints with stable `FACT-*` IDs |
| `questions` | Interview questions with stable `Q-*` IDs and `open` or `answered` status |
| `decisions` | Architecture decisions with stable `DEC-*` IDs, source, rationale, guardrails, and triggers |
| `coverage` | One entry per relevant architecture area with stable `COV-*` IDs |
| `criteria` | Comparison criteria, percentage weights, status, and approver |
| `approaches` | Zero to three credible approaches with stable `ARCH-*` IDs |
| `selected_approach_id` | User-selected architecture after comparison |
| `technology_decisions` | Significant stack choices with stable `TECH-*` IDs |
| `section_approvals` | Approval status for each major review section |
| `final_approval` | Explicit final approval identity, time, and exact approval text |
| `revisions` | Append-only revision summaries |

## Status values

- Question: `open`, `answered`
- Decision: `open`, `decided`
- Coverage: `source_answered`, `decided`, `not_relevant`, `unanswered`
- Criteria: `draft`, `approved`
- Section approval: `pending`, `approved`, `changes-requested`
- Final approval: `draft`, `approved`, `revision-requested`

## Finalization invariants

Finalization requires all of the following:

- one to three credible approaches and a selected approach that exists;
- exactly one AI-recommended approach, which may differ from the user's selection;
- no open decisions or unanswered relevant coverage;
- no deferred, TBD, open, or unknown answers in questions, decisions, technology choices, or coverage (`UNRESOLVED_ITEM`);
- the generated `architecture.md` contains no open-item markers (`OPEN_ITEMS_IN_ARCHITECTURE`);
- approved comparison weights totaling exactly 100;
- every technology decision decided;
- `drivers`, `system`, `frontend`, `backend`, `data`, `cross-cutting`, and `technology` sections approved;
- project review status and final approval status set to `approved`;
- non-empty approver and approval time;
- exact approval text `APPROVE ARCHITECTURE`.

The validator emits stable error codes. Claude must show the errors and return to the relevant review stage; it must not edit the validator or state merely to force finalization.
