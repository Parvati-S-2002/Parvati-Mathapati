---
name: aidd:plan
description: Enter PLAN phase for current or new plan
argument-hint: "[phase-plan]"
allowed-tools: [Read, Write, Glob, Bash, Skill, AskUserQuestion]
---

<objective>
Create or continue a PLAN for the specified phase.

**When to use:** Starting new work or resuming incomplete plan.
</objective>

<execution_context>
@./.claude/aidd-framework/workflows/plan-phase.md
@./.claude/aidd-framework/templates/PLAN.md
@./.claude/aidd-framework/references/plan-format.md
</execution_context>

<context>
$ARGUMENTS

@.aidd/PROJECT.md
@.aidd/STATE.md
@.aidd/ROADMAP.md
@.aidd/FLOW-STATE.md
@./.claude/aidd-framework/step-cards/plan.md
</context>

<process>
First follow `@./.claude/workflows/reconcile-workflow-state.md`.

Follow workflow: @./.claude/aidd-framework/workflows/plan-phase.md
</process>

<success_criteria>
- [ ] PLAN.md created in correct phase directory
- [ ] All acceptance criteria defined
- [ ] STATE.md updated with loop position
</success_criteria>
