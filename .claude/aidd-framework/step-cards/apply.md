# Step card: /aidd:apply

This card holds, word for word, the parts of `.aidd/SPECIAL-FLOWS.md` that `/aidd:apply` needs, so this step does not load the whole file. Every rule in the full file still applies.

Read `.aidd/SPECIAL-FLOWS.md` itself when:
1. its `## Phase Overrides` table lists the current phase, or its `## Amendment History` shows a project change made after setup (search the file for those two headings and read only those sections first);
2. this card does not settle a question; or
3. a step of the workflow tells you to read it.

If this card and the project's `.aidd/SPECIAL-FLOWS.md` ever differ, the project file wins.

<!-- verbatim:start (each line below is copied unchanged from the SPECIAL-FLOWS template) -->
## Authoritative Sequential Order

The workflow is fail-closed: an out-of-order modifying action is blocked and leaves the current step unchanged. A current step may create or update only its expected artifacts; file creation or editing does not itself authorize a later step. Only successful validation of the current step advances the workflow.

2. **Every plan/sub-phase:** `/aidd:plan` → `/aidd:apply` with TDD → full regression → user custom-test decision → requested custom tests and final regression → `/aidd:unify` → `/phase-code-review` → approved fixes, review re-check and regression → sub-phase commit.
3. **Plan loop:** after the sub-phase commit, return to `/aidd:plan` when another plan remains; otherwise enter the phase-end sequence.

| Work Type | Skill/Command | Priority | When Required | Notes |
|-----------|---------------|----------|---------------|-------|
| Feature implementation, bug fixes, refactoring, and behavior changes | /superpowers:test-driven-development | required | During /aidd:apply, before writing production code | Follow RED-GREEN-REFACTOR. Do not invoke other Superpowers skills. Exceptions require explicit user approval |

| Asset Type | Location | When Used |
|------------|----------|-----------|
| Phase test log | .aidd/phases/{NN}-{phase-name}/{NN}-test-log.md | After each plan completes with all tasks DONE/PASS, run the full test suite and append the result as the next sequential Cycle. If it fails, fix the issue, rerun, and append another Cycle until it passes. Then, after EVERY plan (every sub-phase, not only the last plan of the phase), first show the user a summary of the tests written in that plan (files, test counts, what each covers, and the regression result), then ask whether they want custom tests for that plan; if requested, write and run them, fix failures until they pass, then rerun the full suite. Do not report APPLY COMPLETE or run UNIFY for the plan until the user has answered and any custom tests and the final regression pass. See .claude/aidd-framework/references/test-log-extension.md and the Extensions section of apply-phase.md |
<!-- verbatim:end -->
