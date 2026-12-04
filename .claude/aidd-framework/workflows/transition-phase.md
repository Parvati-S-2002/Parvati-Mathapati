<purpose>
Handle phase-level transition after all plans in a phase are complete. Evolves PROJECT.md, verifies phase completion, cleans up, and routes to next phase or milestone completion.

**Invoked by:** unify-phase.md when it detects "last plan in phase"
**Scope:** Phase N → Phase N+1 (or milestone completion)
</purpose>

<when_to_use>
- All plans in current phase have SUMMARY.md files
- Phase is ready to close
- Moving to next phase or completing milestone
</when_to_use>

<required_reading>
@.aidd/STATE.md
@.aidd/PROJECT.md
@.aidd/ROADMAP.md
@.aidd/FLOW-STATE.md
@.aidd/SPECIAL-FLOWS.md
@.aidd/phases/{current-phase}/*-SUMMARY.md
</required_reading>

<process>

<step name="verify_phase_completion" priority="first">
1. Count PLAN.md files in current phase directory
2. Count SUMMARY.md files in current phase directory
3. **Verification:**
   - If counts match: Phase complete
   - If counts don't match: Phase incomplete

**If incomplete:**
```
════════════════════════════════════════
PHASE INCOMPLETE
════════════════════════════════════════

Phase {N} has incomplete plans:
- {phase}-01-SUMMARY.md ✓
- {phase}-02-SUMMARY.md ✗ Missing
- {phase}-03-SUMMARY.md ✗ Missing

Options:
[1] Continue current phase (execute remaining plans)
[2] Mark complete anyway (skip remaining plans)
[3] Review what's left
════════════════════════════════════════
```

Wait for user decision before proceeding.

**If complete:** Continue to next step.
</step>

<step name="cleanup_handoffs">
1. Check for stale handoffs in phase directory:
   ```bash
   ls .aidd/phases/{current-phase}/HANDOFF*.md 2>/dev/null
   ```
2. If found, delete them — phase is complete, handoffs are stale
3. Note: Active handoffs at `.aidd/` root are preserved
</step>

<step name="evolve_project">
**Read phase summaries:**
```bash
cat .aidd/phases/{current-phase}/*-SUMMARY.md
```

**Assess and update PROJECT.md:**

0. **Frontmatter:** If PROJECT.md has YAML frontmatter, update `description` if the project's core value statement has evolved during this phase. Preserve `type` and `about` fields unchanged.

1. **Requirements validated?**
   - Any requirements shipped in this phase?
   - Move to Validated section: `- ✓ [Requirement] — Phase X`

2. **Requirements invalidated?**
   - Any requirements discovered unnecessary or wrong?
   - Move to Out of Scope: `- [Requirement] — [reason]`

3. **Requirements emerged?**
   - New requirements discovered during building?
   - Add to Active: `- [ ] [New requirement]`

4. **Key Decisions to log?**
   - Extract decisions from SUMMARY.md files
   - Add to Key Decisions table

5. **Core value still accurate?**
   - If product meaningfully changed, update description
   - Keep it current

**Update footer:**
```markdown
---
*Last updated: [date] after Phase [X]*
```
</step>

<step name="review_accumulated_context">
Update STATE.md Accumulated Context section:

**Decisions:**
- Note 3-5 recent decisions from this phase
- Full log lives in PROJECT.md

**Blockers/Concerns:**
- Resolved blockers: Remove from list
- Unresolved: Keep with "Phase X" prefix
- New concerns from summaries: Add

**Deferred Issues:**
- Update count if issues were logged
- Note if many accumulated
</step>

<step name="update_state_for_transition">
When the normal profile is active, phase completion does not authorize starting the next phase. Read FLOW-STATE now and follow `.claude/workflows/check-phase-boundary.md`. Preserve a pending switch. Keep the completed phase as the current boundary position until remaining phase-end publication and PR merge gates are satisfied. Set session continuity to the next unfinished gate, or to specialized activation after merge; do not set `/aidd:plan` prematurely. The next-phase examples below apply only after the boundary check authorizes normal continuation. During an active CR test, do not run normal transition or Git gates.

Update STATE.md Current Position:

```markdown
## Current Position

Phase: [N+1] of [total] ([Next phase name])
Plan: Not started
Status: Ready to plan
Last activity: [today] — Phase [N] complete, transitioned to Phase [N+1]

Progress: [updated bar based on completed plans]
```

Update Session Continuity:
```markdown
## Session Continuity

Last session: [today]
Stopped at: Phase [N] complete, ready to plan Phase [N+1]
Next action: /aidd:plan for Phase [N+1]
Resume file: .aidd/ROADMAP.md
```
</step>

<step name="update_roadmap_completion">
Update ROADMAP.md:

1. Mark current phase complete:
   - Status: ✅ Complete
   - Completed: [date]
   - Plan count: X/X

2. Update progress summary:
   - Phases: Y of Z complete
   - Calculate percentage
</step>

<step name="sync_aidd_toml">
**Sync project manifest and ledger:**

Reference: @.claude/aidd-framework/references/toml-sync.md

**1. Sync aidd.toml** (Pattern 1):
   - Check for `.aidd/aidd.toml` first
   - If not found: create it from the TOML template and known Markdown state
   - Update fields:
     - `phase.number` → next phase number
     - `phase.name` → next phase name
     - `phase.status` → "not_started"
     - `phase.plans_completed` → 0
     - `stats.total_phases` → increment by 1
     - `aidd.version` → current AIDD framework version
     - `stats.last_activity` → current ISO timestamp

**2. Append to ledger.toml** (Pattern 2):
   ```toml
   [[entry]]
   action = "transition"
   phase = [completed phase number]
   at = "[ISO timestamp]"
   ```
</step>

<step name="commit_phase">
**Git actions for the completed phase: none run from this step.**

This step does not merge, stage or commit anything. All git work (branch creation, commits, push, pull request handoff) happens only through the `/git-workflow` rows in `.aidd/SPECIAL-FLOWS.md`. Do not run `git checkout`, `git merge`, `git branch -d`, `git add` or `git commit` from here.

**Record git state for complete-milestone:**
Read the real values; do not assume `main`:
```bash
git rev-parse --abbrev-ref HEAD
git rev-parse --short HEAD
```

Update STATE.md Accumulated Context:
```markdown
### Git State
Last commit: {short-hash}
Branch: {current branch}
Feature branches merged: none (merges happen through pull requests raised manually, per SPECIAL-FLOWS)
```

Display:
```
Git state recorded: {current branch} @ {short-hash}
```
</step>

<step name="verify_state_consistency" priority="critical">
**CRITICAL: Verify state files are aligned before declaring transition complete.**

State consistency is foundational to AIDD. If STATE.md, PROJECT.md, or ROADMAP.md are misaligned, all downstream work breaks — resume fails, progress tracking is wrong, context is lost.

**1. Re-read all three files completely:**
```bash
cat .aidd/STATE.md
cat .aidd/PROJECT.md
cat .aidd/ROADMAP.md
```

**2. Verify alignment across these fields:**

| Field | STATE.md | PROJECT.md | ROADMAP.md |
|-------|----------|------------|------------|
| Version | `Version:` field | Current State table | Version Overview |
| Phase | `Phase:` field | (implicit in Active) | Phase Structure table |
| Status | `Status:` field | `Status:` in table | Phase status column |
| Focus | `Current focus:` header | (matches Active) | Current Milestone |

**3. Check for stale references:**
- No "blocked on X" if X is complete
- No "IN PROGRESS" for completed phases
- Current focus matches current phase, not previous
- Progress bars match actual plan counts

**4. If ANY misalignment found:**
```
════════════════════════════════════════
⚠️ STATE CONSISTENCY ERROR
════════════════════════════════════════

Misalignment detected:
| Field | STATE.md | PROJECT.md | ROADMAP.md |
|-------|----------|------------|------------|
| {field} | {value} | {value} | {value} |

Fix ALL misalignments before proceeding.
This is a blocking error — do not route to next phase.
════════════════════════════════════════
```

**Fix the issues, then re-verify.**

**5. If aligned:**
```
State consistency: ✓
  STATE.md    — Phase {N+1}, v{version}, ready to plan
  PROJECT.md  — v{version}, {active_count} active requirements
  ROADMAP.md  — Phase {N} ✅, Phase {N+1} 🔵
```

**Only proceed to route_next after verification passes.**
</step>

<step name="route_next">
**Required boundary routing takes precedence over every route below.** Read `.aidd/FLOW-STATE.md` again and follow `.claude/workflows/check-phase-boundary.md`. Before PR merge, return the next unfinished phase-end gate. Immediately after merge confirmation, activate an eligible pending switch and stop normal routing. Only use Route A or B when the boundary check explicitly permits normal continuation. Re-run this check on yes or continue; never jump directly to `/aidd:plan`.

**Check if milestone complete:**

1. Read ROADMAP.md
2. Find all phases in current milestone
3. If current phase is LAST in milestone → Route B (milestone complete)
4. If more phases remain → Route A (next phase)

---

**Route A: More phases remain**

```
════════════════════════════════════════
PHASE {N} COMPLETE
════════════════════════════════════════

✓ All {X} plans complete
✓ PROJECT.md evolved
✓ Ready for next phase

---
Next: Phase {N+1} — {Name}

[1] Yes, plan Phase {N+1} | [2] Pause here
════════════════════════════════════════
```

When showing this menu, explain each choice in one line underneath it (keep the menu text exactly as written):
- [1] Yes, plan Phase {N+1} — start planning the next phase of the project.
- [2] Pause here — stop now; your progress is saved.

**Accept:** "1", "yes", "continue" → re-read FLOW-STATE and run the phase-boundary check; follow its single next action. Run `/aidd:plan` only after authorized next-phase branch creation and reconciliation.

---

**Route B: Milestone complete**

```
════════════════════════════════════════
MILESTONE COMPLETE
════════════════════════════════════════

🎉 {version} is 100% complete — all {N} phases finished!

✓ All phases unified
✓ PROJECT.md evolved
✓ Ready for next milestone or release

---
What's next?

[1] Start next milestone | [2] Review accomplishments | [3] Pause here
════════════════════════════════════════
```

When showing this menu, explain each choice in one line underneath it (keep the menu text exactly as written):
- [1] Start next milestone — begin the next group of phases (the next release).
- [2] Review accomplishments — see a summary of what this milestone delivered.
- [3] Pause here — stop now; your progress is saved.

</step>

</process>

<output>
- PROJECT.md evolved with validated/invalidated requirements
- STATE.md updated for new phase
- ROADMAP.md marked complete
- Stale handoffs cleaned
- Git state recorded in STATE.md (no merge, commit or push from this step; see SPECIAL-FLOWS)
- User routed to next phase or milestone
</output>

<success_criteria>
- [ ] Phase PLAN/SUMMARY count verified
- [ ] Stale handoffs cleaned
- [ ] PROJECT.md evolved (requirements, decisions)
- [ ] STATE.md updated (position, context, session)
- [ ] ROADMAP.md marked complete
- [ ] Git state recorded in STATE.md (no merge or commit from this step)
- [ ] **STATE CONSISTENCY VERIFIED** (all three files aligned - BLOCKING)
- [ ] User knows next steps with quick continuation
</success_criteria>

## Extensions
<!-- Extensions are managed by integration installers. Do not edit manually. -->
