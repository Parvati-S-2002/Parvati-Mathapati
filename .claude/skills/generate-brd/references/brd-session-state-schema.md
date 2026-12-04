# BRD Session State Schema

The active discovery state is stored at `.brd/brd-session-state.json` using schema version `1.1`.

Required top-level fields:

- `schema_version`: string.
- `project_name`: string or null.
- `brd_status`: `discovery` | `suggestion-review` | `ready-for-generation` | `generated` | `revision`.
- `facts`: array of `{id, statement, source, status}`.
- `decision_tree`: array of `{id, decision, prerequisites, dependents, priority, status, evidence, answer}`. Status is `unexamined`, `source-described`, `ready`, `asked`, `confirmed`, `not-applicable`, `needs-evidence`, or `tbd-low`.
- `frontier`: array of decision-tree IDs whose prerequisites are settled and whose decisions remain unresolved.
- `question_rounds`: array of `{id, question_ids, status, answers}`.
- `questions`: array of `{id, decision_id, question, context, consequence, recommendation, priority, status, answer}`.
- `contradictions`: array of `{id, evidence, impact, status, resolution}`.
- `suggestions`: array of `{id, suggestion, status, response}`.
- `decisions`: array of `{id, decision, source, affected_requirements}`.
- `dependencies`: array of `{id, description, status}`.
- `approved_tbd`: array of `{id, item, priority, explicitly_marked_by_developer, linked_requirement}`.
- `coverage`: object whose relevant domains include `{status, evidence}`. Valid statuses are `unexamined`, `source-described`, `decision-incomplete`, `blocked`, `confirmed`, or `not-applicable-with-rationale`.
- `completion_audit`: object containing `frontier_empty`, `contradictions_resolved`, `critical_and_important_resolved`, `coverage_confirmed`, `acceptance_traceability_complete`, `decision_summary_confirmed`, and `passed` booleans.
- `revision_log`: array of concise change records.

Optional field:

- `final_brd_path`: string. Relative path of the saved final BRD under `.brd/` (for example `.brd/<project-slug>-brd.docx`). Set when `brd_status` becomes `generated`. Must end in `.docx` or `.pdf`.
- `final_brd_format`: string, `docx` or `pdf`. The output format the user chose.

Priority values are `critical`, `important`, or `low`. Only a low-priority item explicitly marked TBD by the developer may be included in BRD section 9.2. A `ready-for-generation` or `generated` state requires an empty frontier and a passing completion audit.

When loading schema `1.0`, preserve the original, add the new fields, convert old coverage strings to `{status: "source-described", evidence: [...]}`, rebuild the decision tree from source facts and decisions, recompute the frontier, and validate before atomically replacing the state. Never treat a prior `ready` coverage label as proof of decision completeness.

Do not store credentials, secrets, full conversation transcripts, or verbose hidden reasoning.
