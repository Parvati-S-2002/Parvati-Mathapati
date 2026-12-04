# Check Phase Boundary

<when_to_use>
Run immediately after phase completion, immediately after human confirmation of PR merge, before creating or switching to a next-phase branch, and before planning the first plan of a new phase. A generic yes or continue does not skip this check.
</when_to_use>

<required_reading>
Read `.aidd/STATE.md`, `.aidd/FLOW-STATE.md`, `.aidd/SPECIAL-FLOWS.md`, the active profile, and the completed phase's evidence. Follow `reconcile-workflow-state.md` first.
</required_reading>

<process>
1. Read the files from disk again; do not rely on an earlier read or conversation memory. Preserve the pending workflow's exact ID and request details.
2. If a specialized workflow is already active, return its next action and stop normal-phase routing.
3. If required phase-end gates, phase publication, or PR merge confirmation are missing, keep any switch pending and return exactly the next unfinished normal gate. Phase completion alone is not merge confirmation.
4. After confirmed PR merge, if a switch is pending, verify AIDD is between phases and no next phase has started. Follow `activate-special-workflow.md` immediately. Return only the specialized workflow's first action; do not propose, create, switch to, or plan the next normal phase.
5. If no switch is pending and all normal boundary gates are satisfied, return the next normal phase's branch-creation action or the normal milestone-completion action.
6. Report the boundary result and its evidence in your reply. Do not edit FLOW-STATE (the process guard writes it) or STATE.md (not writable at this step; its session continuity is updated at the next step that allows it).
</process>

<branch_state_preservation>
Before any branch switch, inspect and retain the exact current workflow state, pending ID, handoff paths and evidence references. Compare the destination ref's corresponding tracked files using read-only Git inspection. A clean worktree does not prove the destination has current workflow memory. If the destination lacks newer state or evidence, stop with a state-publication recovery action before switching. Exception: the post-merge record files (`.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder) are expected to be newer. They stay uncommitted and carry onto the new branch (Branch Creation Rules, rule 3). Do not let an older branch snapshot clear a pending request or completed evidence.

After every authorized switch, reread and reconcile STATE and FLOW-STATE before any further work. If they differ from the verified pre-switch state unexpectedly, stop; do not silently overwrite, reset, merge or infer completion. Late bookkeeping commits on an already merged phase branch require an explicit recovery route; never assume they reached the base branch.
</branch_state_preservation>

<publication_order>
Commit phase-transition bookkeeping and the pending-switch record with explicit paths before the final phase push and manual PR merge. Keep push and merge confirmation evidence truthful: do not mark an operation successful before it succeeds. Recording the push, the PR handoff and the merge changes `.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder after the phase's last commit. Do not commit them on the merged phase branch: keep them uncommitted, carry them onto the next phase branch and stage them at that phase's first commit step. Never stash, reset, clean or delete them. If any other state change is unpublished, stop and report the required recovery action. Never leave necessary workflow memory only in an unmerged old-branch commit.
</publication_order>
