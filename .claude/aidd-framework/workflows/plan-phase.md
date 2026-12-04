<purpose>
Create an executable PLAN.md for the current or specified phase. Detects work size to route between quick-fix (compressed) and standard (full) ceremony, validates plan coherence against project context, and defines objective, acceptance criteria, tasks, boundaries, and verification — everything needed for APPLY phase execution.
</purpose>

<when_to_use>
- Starting a new phase (ROADMAP shows next phase ready)
- Previous plan completed (loop closed with UNIFY)
- First plan in a project (after init-project)
- Resuming work that needs a new plan
</when_to_use>

<loop_context>
Expected phase: PLAN
Prior phase: UNIFY (previous plan complete) or none (first plan)
Next phase: APPLY (after plan approval)
</loop_context>

<required_reading>
@.aidd/STATE.md
@.aidd/ROADMAP.md
@.aidd/PROJECT.md
@.aidd/FLOW-STATE.md
@./.claude/aidd-framework/step-cards/plan.md
@.aidd/phases/{prior-phase}/{plan}-SUMMARY.md (if exists and relevant)
</required_reading>

<references>
@./.claude/aidd-framework/references/plan-format.md
@./.claude/aidd-framework/references/checkpoints.md (if plan will have checkpoints)
@./.claude/aidd-framework/templates/PLAN.md
</references>

<process>

<step name="validate_preconditions" priority="first">
1. Read STATE.md to confirm:
   - Loop position is ready for PLAN (prior UNIFY complete or first plan)
   - No blockers preventing planning
2. If STATE.md shows mid-loop (APPLY or UNIFY incomplete):
   - Warn user: "Previous loop not closed. Complete UNIFY first or reset."
   - Do not proceed until resolved
</step>

<step name="identify_phase">
Before selecting a new normal phase or creating its first PLAN, follow `.claude/workflows/check-phase-boundary.md`. If it selects a specialized workflow or an unfinished phase-end gate, return that single action and stop normal planning. Do not treat ROADMAP readiness as authorization to skip a pending switch. This check does not interrupt additional plans within the same active phase.

1. Read ROADMAP.md to determine:
   - Which phase is next (first incomplete phase)
   - Phase scope and goals
   - Dependencies on prior phases
2. If multiple phases available, ask user which to plan
3. Confirm phase selection before proceeding
</step>

<step name="classify_scope">
**Detect work size and route to appropriate ceremony level — instead of applying full ceremony to every change, because a one-line fix doesn't need boundaries sections and verification checklists.**

Analyze the user's request and phase scope:

**Quick-fix signals** (all three must be true):
- User's request fits in one sentence
- Touches 1-2 files
- No architectural implications (no new patterns, no dependency changes, no structural decisions)

**Complex signals** (any one triggers):
- 6+ tasks estimated
- Multiple subsystems affected
- Architectural decisions needed
- Phase description in ROADMAP mentions multiple concerns

**Standard:** Everything else (default track).

**Confirm routing with user:**
```
This looks like a [quick-fix / standard / complex] scope.

[quick-fix]: Compressed plan — objective + 1 task + 1 AC. Still loops through apply and unify.
[standard]: Full plan with boundaries, multiple ACs, verification checklist.
[complex]: Full plan + recommend splitting into multiple plans if >3 tasks.

Proceed with [detected track]? Or override to a different track?
```

Wait for response. Store as `plan_track`.
</step>

<step name="analyze_scope">
1. Review phase goals from ROADMAP.md
2. Estimate number of tasks needed:
   - **Quick-fix:** 1 task only
   - **Standard:** Target 2-3 tasks per plan — instead of larger plans, because quality degrades past 50% context usage
   - **Complex:** If >3 tasks, actively suggest splitting into multiple plans
3. Identify files that will be modified
4. **If standard or complex:** Determine if checkpoints are needed:
   - Visual verification required? → checkpoint:human-verify
   - Architecture decision needed? → checkpoint:decision
   - Unavoidable manual action? → checkpoint:human-action (rare)
5. Set autonomous flag: true if no checkpoints (quick-fix is always autonomous)
</step>

<step name="load_context">
1. Read PROJECT.md for:
   - Core requirements and constraints
   - Value proposition (what matters)
2. If prior phase exists, read its SUMMARY.md for:
   - What was built
   - Decisions made
   - Any deferred issues
3. Read source files relevant to this phase's work
4. Do NOT reflexively chain all prior summaries — instead only load what's genuinely needed for THIS plan, because unnecessary context loading wastes tokens and dilutes focus
5. Read `.aidd/SOURCE-ARTIFACTS.md` as the central registry, and use `.aidd/PRE-BOOTSTRAP-GATE.md` when exact gate fields are needed.
6. Read the BRD when requirements, scope, roles, workflows, fields, rules, or acceptance criteria affect this plan. Read the approved `architecture.md` for every implementation plan.
7. When UI design is complete and the plan includes frontend work, read `design/design-system.json`, `design/pages.json`, `design/design-decisions.md`, `design/approvals.json`, and the relevant files under `design/prototype/`. Treat approved pages as locked baselines; do not silently redesign them.
8. If `graphify-out/graph.json` exists, first use `graphify query "<question>"`, `graphify path "<A>" "<B>"` or `graphify explain "<concept>"` to find the relevant code, then read only the files they point to. The graph reflects the code at the last phase end, so use `git diff` and read directly any file changed in the current phase. Never read `graph.json` itself.
</step>

<step name="check_specialized_flows">
**Check for SPECIAL-FLOWS.md and populate skills section.**

**Skip this step for quick-fix plans** — compressed format doesn't include skills section.

1. Check if `.aidd/SPECIAL-FLOWS.md` exists
2. If exists:
   - Read SPECIAL-FLOWS.md
   - Extract skills marked as "required" for the work type being planned
   - Match against phase/plan work being done
   - Prepare <skills> section content for PLAN.md
3. If not exists:
   - Add comment: "No SPECIAL-FLOWS.md - skills section omitted"
   - Skip skills section in PLAN (or include minimal placeholder)
4. Display reminder if required skills found:
   ```
   ════════════════════════════════════════
   REQUIRED SKILLS for this plan:
   ════════════════════════════════════════
   - /skill-1 (work type: X)
   - /skill-2 (work type: Y)

   These must be loaded before /aidd:apply will proceed.
   ════════════════════════════════════════
   ```

**Note:** The skills section is populated from SPECIAL-FLOWS.md during plan creation.
Required skills will BLOCK apply-phase until confirmed loaded.
</step>

<step name="create_plan">
**Generate PLAN.md — format adapts based on `plan_track`.**

1. Create phase directory: `.aidd/phases/{NN}-{phase-name}/`

**If `plan_track = quick-fix`:**

Generate compressed PLAN.md:
```markdown
---
phase: NN-name
plan: NN
plan_type: execute
autonomous: true
description: "[Goal one-liner]"
type: Plan
about: "[project-name]"
---

<objective>
## Goal
[Single sentence: what this fixes/changes]
</objective>

<context>
@.aidd/PROJECT.md
@relevant/source/file
</context>

<source_artifacts>
- BRD: [exact gate path; relevant sections/IDs or "not applicable"]
- Architecture: [exact architecture.md path; applicable decisions/guardrails]
- UI design: [exact design/ paths and approved pages, or "not applicable"]
</source_artifacts>

<acceptance_criteria>
## AC-1: [Criterion]
Given [precondition]
When [action]
Then [expected outcome]
</acceptance_criteria>

<tasks>
<task type="auto">
  <name>[Action-oriented name]</name>
  <files>[file paths]</files>
  <action>[Specific instructions]</action>
  <verify>[How to prove it worked]</verify>
  <done>AC-1 satisfied: [condition]</done>
</task>
</tasks>

<output>
After completion, create compressed SUMMARY.md
</output>
```

No boundaries, no verification checklist, no success_criteria, no skills section.
Still a valid PLAN.md that APPLY can execute and UNIFY can reconcile.

**If `plan_track = standard` or `complex`:**

Generate full PLAN.md following template structure:

   **Frontmatter:**
   - phase: NN-name
   - plan: 01 (or next number if multiple plans in phase)
   - plan_type: execute (or tdd/research)
   - wave: 1 (adjust if dependencies exist)
   - depends_on: [] (or prior plan IDs if genuine dependency)
   - files_modified: [list all files]
   - autonomous: true/false
   - description: [Goal one-liner from objective section]
   - type: Plan
   - about: [project name from PROJECT.md]

   **Sections:**
   - <objective>: Goal, Purpose, Output
   - <context>: @-references to project files and source
   - <source_artifacts>: exact BRD, approved architecture, and applicable approved UI artifact paths plus the decisions/requirement IDs this plan must follow
   - <acceptance_criteria>: Given/When/Then for each criterion
   - <tasks>: Task definitions with files, action, verify, done
   - <boundaries>: DO NOT CHANGE, SCOPE LIMITS
   - <verification>: Overall completion checks
   - <success_criteria>: Measurable completion
   - <output>: SUMMARY.md location

3. Ensure every task has:
   - Clear files list
   - Specific action (not vague)
   - Verification command/check
   - Done criteria linking to AC-N
4. For frontend tasks, identify the approved prototype page, tokens, layout/interaction patterns, and approval entry being implemented. Any intended difference requires a blocking user decision and must be recorded as a deviation.
</step>

<step name="validate_plan">
**If quick-fix:** Validate AC is testable and task has files + action + verify + done. Skip section completeness check.

**If standard/complex:**
1. Check all sections present
2. Verify acceptance criteria are testable
3. Confirm tasks are specific enough (files + action + verify + done)
4. Ensure boundaries protect completed work
5. Validate checkpoint placement (if any):
   - After automated work completes
   - Before dependent decisions
   - Not too frequent (avoid checkpoint fatigue)
</step>

<step name="coherence_check">
**Lightweight coherence validation — runs automatically for ALL plan tracks, surfaces only when issues found.**

This is NOT the enterprise audit — it's a quick validation pass that runs in seconds, adding friction only when contradictions exist.

1. **PROJECT.md alignment:**
   - Read PROJECT.md constraints section
   - Does the plan contradict any stated constraint?
   - Example: PROJECT.md says "no external dependencies" but plan adds a package

2. **Accumulated decisions:**
   - Read STATE.md `### Decisions` table
   - Does the plan conflict with any recorded decision?
   - Example: Decision says "use JWT auth" but plan implements session auth

3. **Recent file overlap:**
   - Check last 2-3 SUMMARY files in the current or prior phase
   - Does the plan modify files that were changed recently without acknowledging it?
   - Example: Plan modifies auth.ts which was rewritten last phase
   - **Note:** Overlap isn't always bad — just flag it so the user is aware

4. **ROADMAP scope match:**
   - Read the phase description in ROADMAP.md
   - Does the plan's scope match what the phase is supposed to deliver?
   - Example: Phase says "UI components" but plan does database migrations

**If issues found:**
```
⚠️ Coherence check found [N] items:
  1. [specific issue with file/section reference]
  2. [specific issue with file/section reference]

Review these before approving, or type "acknowledged" to proceed.
```

Wait for user response if issues found.

**If no issues:** Silent pass. No output. Zero friction.
</step>

<step name="check_audit_config">
**Check if enterprise plan audit is enabled for this project.**

1. Check if `.aidd/config.md` exists
2. If exists, read and check for `enterprise_plan_audit:` section with `enabled: true`
3. Store `audit_enabled` flag (true/false) for use in update_state prompt
4. If config missing or section missing: `audit_enabled = false`

This flag determines whether the post-plan routing suggests audit before APPLY.
</step>

<step name="update_state" priority="required">
**This step is REQUIRED. Do not skip.**

1. **Update STATE.md** with exact content:

   ```markdown
   ## Current Position

   Milestone: v0.1 [Milestone Name]
   Phase: [N] of [total] ([Phase Name]) — Planning
   Plan: [NN-PP] created, awaiting approval
   Status: PLAN created, ready for APPLY
   Last activity: [timestamp] — Created [plan-path]

   Progress:
   - Milestone: [░░░░░░░░░░] X%
   - Phase [N]: [░░░░░░░░░░] 0%

   ## Loop Position

   Current loop state:
   ```
   PLAN ──▶ APPLY ──▶ UNIFY
     ✓        ○        ○     [Plan created, awaiting approval]
   ```

   ## Session Continuity

   Last session: [timestamp]
   Stopped at: Plan [NN-PP] created
   Next action: Review and approve plan, then run /aidd:apply [plan-path]
   Resume file: [plan-path]
   ```

2. **Update ROADMAP.md** milestone status:
   - If first plan of milestone: Change "Not started" → "In progress"
   - Update phase status: "Not started" → "Planning"

3. **Report with quick continuation prompt:**

   **If `audit_enabled` is true:**
   ```
   ════════════════════════════════════════
   PLAN CREATED [quick-fix / standard / complex]
   ════════════════════════════════════════

   Plan: [plan-path]
   Phase: [N] — [Phase Name]

   [plan summary - key tasks, checkpoints]

   Enterprise plan audit is enabled for this project.

   ---
   Next step?

   [1] Run AUDIT (recommended) | [2] Skip audit, run APPLY | [3] Questions first | [4] Pause here
   ```

   When showing this menu, explain each choice in one line underneath it (keep the menu text exactly as written):
   - [1] Run AUDIT — an extra review of the plan for risks and gaps before building.
   - [2] Skip audit, run APPLY — start building the plan now.
   - [3] Questions first — ask about the plan; nothing runs yet.
   - [4] Pause here — stop now; your progress is saved.
   Accept quick inputs: "1", "audit" → run `/aidd:audit [plan-path]`
   Accept quick inputs: "2", "skip", "apply" → run `/aidd:apply [plan-path]`

   **If `audit_enabled` is false (default):**
   ```
   ════════════════════════════════════════
   PLAN CREATED [quick-fix / standard / complex]
   ════════════════════════════════════════

   Plan: [plan-path]
   Phase: [N] — [Phase Name]

   [plan summary - key tasks, checkpoints]

   ---
   Continue to APPLY?

   [1] Approved, run APPLY | [2] Questions first | [3] Pause here
   ```

   When showing this menu, explain each choice in one line underneath it (keep the menu text exactly as written):
   - [1] Approved, run APPLY — start building the plan, task by task.
   - [2] Questions first — ask about the plan; nothing runs yet.
   - [3] Pause here — stop now; your progress is saved.
   Accept quick inputs: "1", "approved", "yes", "go" → run `/aidd:apply [plan-path]`
</step>

<step name="sync_aidd_toml">
**Sync project manifest and ledger:**

Reference: @.claude/aidd-framework/references/toml-sync.md

**1. Sync aidd.toml** (Pattern 1):
   - Check for `.aidd/aidd.toml` first
   - If not found: create it from the TOML template and known Markdown state
   - Update fields:
     - `loop.position` → "PLAN"
     - `loop.plan` → plan ID (e.g., "02-04")
     - `loop.plan_path` → relative path to PLAN.md (e.g., "phases/02-api-layer/02-04-PLAN.md")
     - `aidd.version` → current AIDD framework version
     - `stats.last_activity` → current ISO timestamp

**2. Append to ledger.toml** (Pattern 2):
   ```toml
   [[entry]]
   action = "plan"
   phase = [current phase number]
   plan = "[plan ID]"
   at = "[ISO timestamp]"
   ```
</step>

</process>

<output>
PLAN.md at `.aidd/phases/{NN}-{phase-name}/{NN}-{plan}-PLAN.md`

Example: `.aidd/phases/04-workflows-layer/04-01-PLAN.md`
</output>

<error_handling>
**STATE.md missing:**
- Offer to create from ROADMAP.md inference
- Or ask user to run init-project first

**ROADMAP.md missing:**
- Cannot plan without roadmap
- Ask user to create ROADMAP.md or run init-project

**Phase dependencies not met:**
- Warn user which prior phases must complete first — instead of silently proceeding, because building on incomplete foundations produces plans that can't execute
- Do not create plan until dependencies satisfied
</error_handling>

## Extensions
<!-- Extensions are managed by integration installers. Do not edit manually. -->
