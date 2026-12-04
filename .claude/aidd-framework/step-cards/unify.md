# Step card: /aidd:unify

This card holds, word for word, the parts of `.aidd/SPECIAL-FLOWS.md` that `/aidd:unify` needs, so this step does not load the whole file. Every rule in the full file still applies.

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
| Code review of implementation quality (architecture, structure, readability, error handling, data/API compatibility, performance, cleanliness) | /phase-code-review | required | Immediately after each sub-phase /aidd:unify, once its `*-SUMMARY.md` exists; before that sub-phase's commit and before the next /aidd:plan. Pass the phase ID, e.g. `/phase-code-review 03` | Writes or appends `{NN}-code-review.md` and waits for user approval before any fixes. Run before /phase-security-review and /graphify on the last plan of a phase. After any approved fix, re-check the affected findings, run the full suite and append a new Cycle to the test log. The review must be resolved before the sub-phase commit |
| Git commit per sub-phase (commit only) | /git-workflow | required | After each sub-phase has completed /aidd:unify, /phase-code-review, any approved fixes and the required full regression pass | Commit the sub-phase implementation, tests, `*-SUMMARY.md`, test-log cycle and code-review artifacts on the current phase branch. First confirm you are on the phase branch (not the base branch); if not, stop and ask. Follow only the git-workflow skill's commit standards (`references/commit-standards.md`: `<type>: <summary>`, explicit file paths, never `git add .`); do not use AIDD's `feat({phase}): ...` style. Commit only: no push, no pull request, no branch creation or switching |

**Priority Legend:**
- `required` - Gap documented if not invoked during UNIFY
- `optional` - Informational only, no gap logged

## Verification Checklist

During UNIFY, confirm:
- [ ] Required skills were invoked for matching work types
- [ ] Gaps documented in STATE.md Deviations section
- [ ] Patterns updated if intentional deviation is now standard
<!-- verbatim:end -->
