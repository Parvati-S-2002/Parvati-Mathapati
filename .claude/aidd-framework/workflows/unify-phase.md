<purpose>
Reconcile what was planned vs. what was built. Create SUMMARY.md documenting results, update STATE.md with new position, and close the loop to prepare for next PLAN.
</purpose>

<when_to_use>
- APPLY phase complete (all tasks executed or documented)
- Ready to close the current loop
- Need to record what was built for future reference
</when_to_use>

<loop_context>
Expected phase: UNIFY
Prior phase: APPLY (execution complete)
Next phase: PLAN (next plan or next phase)
</loop_context>

<required_reading>
@.aidd/STATE.md
@.aidd/phases/{phase}/{plan}-PLAN.md
</required_reading>

<references>
@./.claude/aidd-framework/references/loop-phases.md
@./.claude/aidd-framework/templates/SUMMARY.md
@./.claude/aidd-framework/workflows/transition-phase.md (loaded when last plan in phase)
</references>

<process>

<step name="gather_results" priority="first">
1. Read PLAN.md to refresh:
   - Original acceptance criteria
   - Expected outputs
   - Task definitions
2. **Detect plan track:**
   - If PLAN.md has no `<boundaries>` section AND has a single task → `is_quick_fix = true`
   - Otherwise → `is_quick_fix = false`
3. Recall execution from APPLY phase:
   - Which tasks completed successfully (with qualify results if E/Q was active)
   - Which tasks failed (if any)
   - Which checkpoints were resolved and how
   - Any deviations from the plan
   - Escalation statuses used (DONE_WITH_CONCERNS, NEEDS_CONTEXT, BLOCKED)
</step>

<step name="compare_plan_vs_actual">
Add a **Source artifact conformance** result to SUMMARY.md:
- BRD requirements/IDs followed or not applicable;
- architecture decisions and guardrails followed;
- approved UI pages/tokens/patterns followed or not applicable;
- every approved deviation, including who approved it and its impact.

Do not report conformance from memory; compare the actual implementation with the exact paths recorded in PLAN `<source_artifacts>`.
1. For each acceptance criterion:
   - Was it satisfied? (PASS/FAIL)
   - Evidence of satisfaction
2. For each task:
   - Did it complete as specified?
   - Any modifications to approach?
3. Note deviations:
   - What differed from plan
   - Why it differed
   - Impact on outcomes
</step>

<step name="audit_skill_invocations">
**Check specialized workflow usage (if configured):**

1. Check if .aidd/SPECIAL-FLOWS.md exists:
   ```bash
   ls .aidd/SPECIAL-FLOWS.md 2>/dev/null
   ```

2. If not exists: Skip this step entirely

3. If exists:
   a. Read SPECIAL-FLOWS.md
   b. For each skill with priority "required":
      - Check if skill was invoked during this APPLY phase
      - Mark as ✓ (invoked) or ○ (gap)
   c. If any gaps found:
      - Add to STATE.md Deviations section:
        ```markdown
        ### Skill Audit (Phase [N])
        | Expected | Invoked | Notes |
        |----------|---------|-------|
        | /skill-name | ○ | [reason if known] |
        ```
      - Warn user: "Skill gap(s) documented in STATE.md. Review before next phase."
   d. Do NOT block UNIFY for skill gaps (warn only)

4. If all required skills invoked:
   - Note in SUMMARY.md: "Skill audit: All required skills invoked ✓"

**Reference:** @references/specialized-workflow-integration.md
</step>

<step name="create_summary">
Create SUMMARY.md at `.aidd/phases/{phase}/{plan}-SUMMARY.md`

**If `is_quick_fix = true` — compressed SUMMARY:**

```markdown
---
phase: NN-name
plan: NN
completed: ISO timestamp
duration: Xmin
description: "[One-liner: what changed]"
type: Summary
about: "[project-name]"
---

# Phase [X] Plan [Y]: [Name] Summary

**[One-liner: what changed]**

## AC Result

| Criterion | Status |
|-----------|--------|
| AC-1: [Name] | Pass / Fail |

## Files Changed

| File | Change |
|------|--------|
| [path] | [Created/Modified — brief] |

---
*Completed: [date]*
```

Skip: detailed deviations, decisions, next-phase-readiness, issues, performance metrics, task commits. The quick-fix loop is lightweight end-to-end.

**If `is_quick_fix = false` — full SUMMARY:**

Include all standard sections:

   **Frontmatter:**
   ```yaml
   ---
   phase: NN-name
   plan: NN
   completed: ISO timestamp
   duration: approximate time
   description: "[Substantive one-liner outcome]"
   type: Summary
   about: "[project-name]"
   ---
   ```

   **Sections:**
   - Objective (brief restatement)
   - What Was Built (table: file, purpose, lines)
   - Acceptance Criteria Results (table: AC, description, status)
   - Verification Results (command outputs)
   - Deviations (if any, with explanations)
   - Key Patterns/Decisions (if any emerged)
   - Next Phase (what comes next)
</step>

<step name="update_state">
1. Update STATE.md:

   **Current Position:**
   - Phase: N of M - Complete (or In Progress if more plans)
   - Plan: complete
   - Status: Ready for next PLAN
   - Last activity: timestamp

   **Progress:**
   - Update milestone percentage
   - Update phase percentage (100% if complete)

   **Loop Position:**
   ```
   PLAN ──▶ APPLY ──▶ UNIFY
     ✓        ✓        ✓     [Loop complete - ready for next PLAN]
   ```

   **Session Continuity:**
   - Update stopped at
   - Update next action
   - Update resume file (point to SUMMARY)
</step>

<step name="sync_aidd_toml">
**Sync project manifest and ledger:**

Reference: @.claude/aidd-framework/references/toml-sync.md

**1. Sync aidd.toml** (Pattern 1):
   - Check for `.aidd/aidd.toml` first
   - If not found: create it from the TOML template and known Markdown state
   - Update fields:
     - `phase.number` → current phase number from STATE.md
     - `phase.name` → current phase name from STATE.md
     - `phase.status` → "complete" if phase done, "in_progress" if more plans remain
     - `phase.plans_completed` → increment by 1
     - `loop.position` → "IDLE" (remove `plan` and `plan_path` keys entirely)
     - `stats.total_plans` → increment by 1
     - `aidd.version` → current AIDD framework version
     - `stats.last_activity` → current ISO timestamp

**2. Append to ledger.toml** (Pattern 2):
   ```toml
   [[entry]]
   action = "unify"
   phase = [current phase number]
   plan = "[current plan ID]"
   at = "[ISO timestamp]"
   ```
</step>

<step name="check_phase_completion">
**Determine if this is the last plan in the phase:**

1. Read the current phase's planned sub-phases (plans) in `.aidd/ROADMAP.md`
2. Count SUMMARY.md files (including the one just created)
3. Compare:
   - Every planned sub-phase has a SUMMARY → Last plan, trigger transition
   - A planned sub-phase has no SUMMARY yet → More plans remain in phase
   - If ROADMAP.md does not list the planned sub-phases, compare PLAN.md and SUMMARY.md counts instead
</step>

<step name="route_based_on_completion">
**If more plans remain in phase:**

Report with quick continuation:
```
════════════════════════════════════════
LOOP COMPLETE
════════════════════════════════════════

Plan: {NN}-{plan} — [description]
[summary of what was built]
[deviations if any]

Phase {N} progress: {X}/{Y} plans complete
Next: code review and commit; then plan {NN+1} starts automatically.
════════════════════════════════════════
```

Do not ask whether to continue. After the code review and the sub-phase commit, the `phase_decision` step continues with `/aidd:plan` for the next plan in the same phase (see `.claude/rules/process-policy.md`). The developer can pause at any time with `/aidd:pause`.
</step>

<step name="execute_transition" priority="required" gate="blocking">
**If last plan in phase — TRANSITION IS MANDATORY:**

⚠️ **NEVER skip this step. This is what makes AIDD a system, not random loops.**

1. Announce clearly:
   ```
   ════════════════════════════════════════
   PHASE {N} COMPLETE — TRANSITION REQUIRED
   ════════════════════════════════════════
   ```

2. **MUST read and execute:** @./.claude/aidd-framework/workflows/transition-phase.md

3. Transition handles (do not skip any):
   - Evolve PROJECT.md (requirements validated → shipped)
   - Update ROADMAP.md (phase status → complete)
   - Git state recorded in STATE.md (no merge or commit here; git work happens only through /git-workflow per SPECIAL-FLOWS)
   - Clean stale handoffs
   - Route to next phase or milestone completion

4. **Only after transition completes** → offer next phase routing

**Anti-pattern:** Closing UNIFY and immediately offering `/aidd:plan` for next phase WITHOUT running transition. This breaks system cohesion and skips the state updates.
</step>

</process>

<output>
- SUMMARY.md at `.aidd/phases/{phase}/{plan}-SUMMARY.md`
- Updated STATE.md
- Updated ROADMAP.md (if phase complete)
</output>

<error_handling>
**APPLY not complete:**
- Check STATE.md for actual position
- If APPLY incomplete, cannot UNIFY
- Return to APPLY to complete or document blockers

**Missing execution context:**
- If no memory of execution results, read any logs
- Ask user to confirm what was completed
- Document uncertainty in SUMMARY.md

**PLAN.md missing:**
- Cannot reconcile without original plan
- Ask user to locate or reconstruct
</error_handling>

<anti_patterns>
**Skipping SUMMARY:**
Every completed plan MUST have a SUMMARY.md. No exceptions.

**Partial state updates:**
Update ALL of: SUMMARY, STATE, ROADMAP (if phase done). Don't leave partial.

**Vague summaries:**
"It worked" is not a summary. Document files, AC results, deviations specifically.

**Forgetting loop position:**
Always show the visual loop position in STATE.md.
</anti_patterns>

## Extensions
<!-- Extensions are managed by integration installers. Do not edit manually. -->
