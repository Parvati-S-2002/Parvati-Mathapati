---
name: aidd:resume
description: Restore context from handoff and continue work
argument-hint: "[optional: handoff path, e.g., '.aidd/HANDOFF-phase10-audit.md']"
allowed-tools: [Read, Glob, Bash]
---

<objective>
Restore AIDD context after a session break, determine current position, and suggest exactly ONE next action.

**When to use:** Starting a new session on an existing AIDD project.

**Handoff lifecycle:** Detects handoffs, presents content, archives after work proceeds.
</objective>

<execution_context>
@./.claude/aidd-framework/workflows/resume-project.md
</execution_context>

<context>
$ARGUMENTS (optional handoff path)

@.aidd/STATE.md
@.aidd/FLOW-STATE.md
@.aidd/SPECIAL-FLOWS.md
</context>

<process>
**Follow workflow: @./.claude/aidd-framework/workflows/resume-project.md**

The workflow implements:
1. Verify .aidd/ exists
2. Detect handoff files (use $ARGUMENTS if provided, else find most recent)
3. Load and reconcile STATE.md, FLOW-STATE.md, SPECIAL-FLOWS.md, the active profile, handoff, and evidence
4. Present handoff content if detected
5. Reconcile handoff vs STATE.md
6. Determine exactly ONE next action based on loop position
7. Display resume status with single routing
8. After work proceeds: archive/delete consumed handoff

**Key behavior:** Suggest exactly ONE next action, not multiple options.

**Handoff pattern:** `.aidd/HANDOFF-{context}.md` (e.g., `HANDOFF-phase10-audit.md`)
</process>

<success_criteria>
- [ ] Context restored from STATE.md and/or handoff
- [ ] Markdown workflow state reconciled
- [ ] Loop position correctly identified
- [ ] Exactly ONE next action suggested (not multiple options)
- [ ] User can proceed or redirect with context
</success_criteria>
