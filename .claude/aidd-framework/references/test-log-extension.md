<test_log_extension>

## Purpose

After all tasks in a plan have executed and passed their individual TDD cycles, run the phase's full test suite once more as a regression check and record the result in a per-phase log file. Then show the user a summary of the tests that this plan added or changed, and offer a blocking custom-test checkpoint before allowing APPLY to complete.

This is a human-facing audit trail, separate from the RED/GREEN cycles used during development. It records plan-level regression runs and, for every plan, any user-requested custom tests and the regression run that follows them.

## When

Fires at the end of APPLY, after every task in the current plan is DONE/PASS, right before reporting `APPLY COMPLETE` (Extension Point #2 in `apply-phase.md`).

Both the normal regression run and the custom-test checkpoint fire after **every plan** (every sub-phase), not only the last plan of the phase.

## File

One file per phase:

`.aidd/phases/{NN}-{phase-name}/{NN}-test-log.md`

Examples:

- `.aidd/phases/01-backend-foundation/01-test-log.md`
- `.aidd/phases/03-reporting/03-test-log.md`

The first plan in a phase creates the file. Every subsequent plan and every custom-test run in that phase appends to the same file.

For an existing project, rename a legacy `TEST-LOG-{NN}-{phase-name}.md` file to `{NN}-test-log.md` before using this workflow. Preserve its contents. Never overwrite either file if both names already exist; stop and ask the user which history to retain or merge.

## Format

```markdown
# Test Log: Phase {N} — {Phase Name}

## Cycle 1 — {ISO timestamp}
Trigger: Plan regression | Custom tests | Final regression
Plan: {plan ID}
Command: `{the test command actually run}`
Result: PASSED | FAILED

Tests added: {paths or "None"}

Output summary:
{brief summary — suite/test counts, or the failing test name(s) + error}

[If FAILED only:]
Issue: {what broke}
Fix: {what was changed}
```

Cycle numbers are sequential across the entire file. Never restart numbering for a new plan or for custom tests.

## Plan Regression

After every plan:

1. Run the phase's full test suite.
2. Append the run as the next cycle with `Trigger: Plan regression`.
3. If it passes, continue to the Plan Test Summary.
4. If it fails, diagnose and fix the issue, rerun the full suite, and append the next cycle.
5. Repeat until a cycle passes. Do not report `APPLY COMPLETE` while the suite is failing.

## Plan Test Summary

After the plan's regression cycle passes, and before asking the custom-test question, show the user what this plan already tests. The user decides from this summary which custom cases, if any, are still worth adding.

1. Collect the tests that belong to **this plan only**: the test files listed in the plan's `files_modified` and task `<files>`, plus any test file created or changed during this APPLY run (check `git status` and `git diff` against the last commit if the work is uncommitted). Do not list tests from earlier plans.
2. For each test file, report:
   - the path,
   - the number of test cases (count them from the file or the runner output),
   - one line on the behaviour it covers, taken from its `describe`/`it` names and the plan's acceptance criteria (AC) IDs.
3. Show the totals and the regression result from the cycle just appended.
4. Optionally add a short **Not covered yet** list of scenarios the user might want to add. Only include items grounded in the plan's acceptance criteria, boundaries or decisions, and label them as suggestions. Never invent coverage claims; if a count or purpose cannot be determined, say so.

Format:

```
════════════════════════════════════════
TESTS WRITTEN IN PLAN {plan ID}
════════════════════════════════════════

| File | Tests | Covers |
|------|-------|--------|
| {path} | {n} | {one line, with AC IDs} |

Total new tests in this plan: {n}
Full suite: {passed} passed, {total} total ({duration})

Not covered yet (suggestions, optional):
- {scenario grounded in an AC or boundary}
════════════════════════════════════════
```

## Plan Custom-Test Checkpoint

Print the Plan Test Summary as normal chat text first, so it sits directly above the question in the same message. Never ask the question without the summary visible just above it, and never put the summary inside a popup or question widget. Then ask:

> Do you want to add any custom test cases for Plan {plan ID}?
>
> [1] Yes — describe the scenarios to test (or pick from the suggestions above)
> [2] No — close the custom-test gate for this plan

This is a blocking checkpoint. Wait for the user's answer; never assume `No`.

### If the user chooses No

Append this audit entry to the same `{NN}-test-log.md`:

```markdown
## Custom-Test Gate — {ISO timestamp}
Plan: {plan ID}
Result: DECLINED
Notes: User chose not to add custom tests for this plan.
```

The gate is satisfied. APPLY may complete.

### If the user chooses Yes

1. Ask the user for the scenarios if they were not supplied with the `Yes` response.
2. Restate the requested behaviours as concrete test cases and confirm any ambiguity before editing code.
3. Write the custom tests as permanent project tests; do not put executable tests inside the log file.
4. Run the most focused command that executes the new custom tests.
5. Append every run as the next cycle with `Trigger: Custom tests` and list the test files under `Tests added`.
6. If a custom test fails because agreed behaviour is missing or incorrect, fix the implementation and rerun. Keep appending cycles until all custom tests pass.
7. After all custom tests pass, run the complete phase test suite once more.
8. Append that run with `Trigger: Final regression`.
9. If the final regression fails, fix the issue and repeat the full-suite run, appending each attempt, until it passes.

A custom test may pass on its first run when the implementation already satisfies the requested behaviour. Record that result; do not create an artificial failure.

Do not report `APPLY COMPLETE`, run UNIFY, or route onward until:

- the user has answered the checkpoint, and
- every requested custom test passes, and
- the subsequent complete regression suite passes.

If the failure cannot be resolved safely, report `BLOCKED` or `DONE_WITH_CONCERNS` as appropriate and remain in the current plan.

## Scope Note

This process is distinct from the per-task RED→GREEN cycles used during development (`superpowers:test-driven-development`). Those remain execution evidence surfaced during APPLY and are not duplicated in this file. The log records plan-level regression runs plus the custom-test gate for each plan.

</test_log_extension>

 </output>
