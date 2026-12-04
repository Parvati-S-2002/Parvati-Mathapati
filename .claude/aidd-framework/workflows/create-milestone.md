<purpose>
Define a new milestone in the project. Creates milestone structure in ROADMAP.md, initializes phase directories, and updates project state. Uses MILESTONE-CONTEXT.md handoff if available from discuss-milestone.
</purpose>

<when_to_use>
- User explicitly requests new milestone
- Triggered after /aidd:discuss-milestone (reads context)
- Project completed previous milestone, needs next
- Starting fresh project milestone planning
</when_to_use>

<loop_context>
N/A - This is a milestone setup workflow, not a loop phase.
After create-milestone, project is ready for first phase PLAN.
</loop_context>

<required_reading>
@.aidd/STATE.md
@.aidd/ROADMAP.md
@.aidd/MILESTONE-CONTEXT.md (if exists)
</required_reading>

<references>
@.claude/aidd-framework/templates/ROADMAP.md (milestone section format)
@.claude/aidd-framework/templates/milestone-context.md (handoff structure)
</references>

<process>

<step name="load_context" priority="first">
1. Check for MILESTONE-CONTEXT.md:
   ```bash
   cat .aidd/MILESTONE-CONTEXT.md 2>/dev/null
   ```

2. **If found:**
   - Display: "Loading context from discuss-milestone..."
   - Parse: Features, Scope, Phase Mapping, Constraints
   - Store for use in subsequent steps
   - Skip to step 4 (update_roadmap)

3. **If not found:**
   - Display: "No discussion context found. Let's define the milestone."
   - Proceed to step 2 (get_milestone_info)
</step>

<step name="get_milestone_info">
**Only if no MILESTONE-CONTEXT.md exists.**

Ask ONE question at a time:

**Question 1: Milestone name/version**
```
What version/name for this milestone?

Example: "v0.3 Roadmap Management" or "v1.0 Production Release"
```
Wait for response. Store as `milestone_name`.

**Question 2: Theme**
```
What's the focus of this milestone? (1 sentence)
```
Wait for response. Store as `milestone_theme`.
</step>

<step name="identify_phases">
**Only if no MILESTONE-CONTEXT.md exists.**

Ask about phases:

```
What phases will this milestone include?

(Example: "Templates, Workflows, Commands" or "3 phases for auth, dashboard, deployment")
```

Wait for response. Parse into phase list.

For each phase, derive:
- Phase number (next available from ROADMAP.md)
- Phase name
- Brief description
</step>

<step name="update_roadmap">
Read current ROADMAP.md and update:

1. **Add milestone header section:**
   ```markdown
   ## Current Milestone
   **{milestone_name}** ({version})
   Status: 🚧 In Progress
   Phases: 0 of {phase_count} complete
   ```

2. **Add phases to table:**
   ```markdown
   | Phase | Name | Plans | Status | Completed |
   |-------|------|-------|--------|-----------|
   | {N} | {name} | TBD | Not started | - |
   ```

3. **Add phase details section:**
   ```markdown
   ### Phase {N}: {name}

   Focus: {description}
   Plans: TBD (defined during /aidd:plan)
   ```

4. **Update footer timestamp**
</step>

<step name="create_phase_directories">
For each phase in the new milestone:

```bash
mkdir -p .aidd/phases/{NN}-{name-slug}
```

Where:
- `NN` = zero-padded phase number
- `name-slug` = lowercase, hyphenated phase name
</step>

<step name="update_state">
Update STATE.md:

1. **Current Position:**
   ```markdown
   ## Current Position

   Milestone: {milestone_name}
   Phase: {first_phase_number} of {total} ({first_phase_name})
   Plan: Not started
   Status: Ready to plan
   Last activity: {timestamp} — Milestone created
   ```

2. **Progress:**
   ```markdown
   Progress:
   - {milestone_name}: [░░░░░░░░░░] 0%
   ```

3. **Loop Position:**
   ```markdown
   ## Loop Position

   Current loop state:
   ```
   PLAN ──▶ APPLY ──▶ UNIFY
     ○        ○        ○     [Ready for first PLAN]
   ```
   ```

4. **Session Continuity:**
   ```markdown
   ## Session Continuity

   Last session: {timestamp}
   Stopped at: Milestone created, ready to plan
   Next action: /aidd:plan for Phase {first_phase_number}
   Resume file: .aidd/ROADMAP.md
   ```
</step>

<step name="sync_aidd_toml">
**Sync project manifest and ledger:**

Reference: @.claude/aidd-framework/references/toml-sync.md

**1. Sync aidd.toml** (Pattern 1):
   - Check for `.aidd/aidd.toml` first
   - If not found: create it from the TOML template and known Markdown state
   - Update fields:
     - `milestone.name` → new milestone name
     - `milestone.version` → new milestone version
     - `milestone.status` → "in_progress"
     - `milestone.phases` → total phases in new milestone
     - `version` → new milestone version string
     - `phase.number` → first phase number
     - `phase.name` → first phase name
     - `phase.status` → "not_started"
     - `phase.plans_completed` → 0
     - `loop.position` → "IDLE" (remove `plan` and `plan_path` keys entirely)
     - `aidd.version` → current AIDD framework version
     - `stats.last_activity` → current ISO timestamp

**2. Append to ledger.toml** (Pattern 2):
   ```toml
   [[entry]]
   action = "milestone_create"
   phase = [first phase number]
   at = "[ISO timestamp]"
   ```
</step>

<step name="cleanup_context">
**If MILESTONE-CONTEXT.md existed:**

Delete the handoff file:
```bash
rm .aidd/MILESTONE-CONTEXT.md
```

Display: "Cleaned up milestone context handoff."

**Note:** This file is temporary — its job is done once milestone is created.
</step>

<step name="offer_next">
Display completion with ONE next action:

```
════════════════════════════════════════
MILESTONE CREATED
════════════════════════════════════════

Milestone: {milestone_name}
Theme: {milestone_theme}
Phases: {phase_count}

Created:
  .aidd/phases/{phase-1-slug}/     ✓
  .aidd/phases/{phase-2-slug}/     ✓
  .aidd/phases/{phase-N-slug}/     ✓

ROADMAP.md updated ✓
STATE.md updated ✓

────────────────────────────────────────
▶ NEXT: /aidd:plan
  Begin planning Phase {first_phase_number}: {first_phase_name}
────────────────────────────────────────

Type "yes" to proceed, or ask questions first.
```

**Do NOT suggest multiple next steps.** ONE action only.
</step>

</process>

<output>
- ROADMAP.md updated with new milestone section
- Phase directories created in .aidd/phases/
- STATE.md updated with new position
- MILESTONE-CONTEXT.md deleted (if existed)
- Clear routing to /aidd:plan
</output>

<success_criteria>
- [ ] MILESTONE-CONTEXT.md loaded if exists
- [ ] User prompted only if no context exists
- [ ] ROADMAP.md has new milestone section
- [ ] Phase directories created
- [ ] STATE.md reflects new milestone position
- [ ] MILESTONE-CONTEXT.md cleaned up
- [ ] Single next action offered
</success_criteria>

<error_handling>
**MILESTONE-CONTEXT.md malformed:**
- Report parsing error
- Fall back to manual questions
- Clean up malformed file

**Phase directory exists:**
- Check if empty → proceed
- If has content → warn about overwrite, ask to confirm

**ROADMAP.md missing:**
- Create basic structure
- Or route to /aidd:init if project not initialized
</error_handling>
