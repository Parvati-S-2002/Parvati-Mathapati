# Reconcile Workflow State

<objective>Validate Markdown workflow state before routing work.</objective>

<process>
1. Read `.aidd/STATE.md`, `.aidd/FLOW-STATE.md`, `.aidd/SPECIAL-FLOWS.md`, and the active profile. When the calling command loaded a step card (`/aidd:plan`, `/aidd:apply` or `/aidd:unify`), use that card in place of `.aidd/SPECIAL-FLOWS.md` and follow the card's rules on when to read the full file.
2. Confirm all required sections exist and exactly one workflow is active.
3. Confirm pending and suspended fields obey the FLOW-STATE invariants.
4. Confirm the handoff, step status, AIDD loop position, and evidence agree.
5. Report the result in your reply. FLOW-STATE is written by the process guard; never edit it.
6. Expose exactly one next action.
7. At phase completion, PR merge confirmation, or next-phase entry, follow `check-phase-boundary.md` after this reconciliation. If reconciliation was called by that boundary workflow, return to its caller instead of recursing. After a branch switch, compare pending IDs and evidence with verified pre-switch state; stop on an unexpected older snapshot.
</process>

<failure_behavior>On any conflict, set the next action to resolve the named conflict and stop. Never guess or advance.</failure_behavior>
