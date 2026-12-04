# Route Normal Workflow

<when_to_use>Use when `.aidd/FLOW-STATE.md` declares `normal` active.</when_to_use>

<process>
1. Reconcile Markdown workflow state.
2. Follow `.aidd/NORMAL-FLOW.md` and the current AIDD PLAN/APPLY/UNIFY position.
3. If `/cr-test` was requested, record it under `Pending Switch` and continue normal work.
4. Do not activate the pending switch until the current phase pull request is merged and no next phase has started.
5. After phase completion and again immediately after PR merge confirmation, follow `.claude/workflows/check-phase-boundary.md` before offering any next-phase action.
6. Before next-phase branch creation or planning, repeat that check. An eligible pending switch takes priority over the next normal phase.
</process>
