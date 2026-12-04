---
name: aidd:milestone
description: Create a new milestone in the project
argument-hint: "[milestone-name]"
allowed-tools: [Read, Write, Edit, Bash, Glob, Skill, AskUserQuestion]
---

<objective>
Create a new milestone with defined scope and phases.

**When to use:** Starting a new milestone cycle after completing the previous one.
</objective>

<execution_context>
@./.claude/aidd-framework/workflows/create-milestone.md
</execution_context>

<context>
$ARGUMENTS

@.aidd/PROJECT.md
@.aidd/STATE.md
@.aidd/ROADMAP.md
@.aidd/FLOW-STATE.md
</context>

<process>
First follow `@./.claude/workflows/reconcile-workflow-state.md`.

Follow workflow: @./.claude/aidd-framework/workflows/create-milestone.md
</process>

<success_criteria>
- [ ] Milestone created in MILESTONES.md
- [ ] ROADMAP.md updated with milestone grouping
- [ ] STATE.md reflects new milestone
</success_criteria>
