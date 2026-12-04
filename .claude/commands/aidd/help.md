---
name: aidd:help
description: Show available AIDD commands and usage guide
---

<objective>
Display the complete AIDD command reference.

Output ONLY the reference content below. Do NOT add:

- Project-specific analysis
- Git status or file context
- Next-step suggestions
- Any commentary beyond the reference
</objective>

<reference>
# AIDD Command Reference

**AIDD** (Plan-Apply-Unify Loop) is a structured AI-assisted development framework for Claude Code.

## The Loop

Every unit of work follows this cycle:

```
┌─────────────────────────────────────┐
│  PLAN ──▶ APPLY ──▶ UNIFY          │
│                                     │
│  Define    Execute    Reconcile     │
│  work      tasks      & close       │
└─────────────────────────────────────┘
```

**Never skip UNIFY.** Every plan needs a summary.

## Quick Start

1. `/aidd:init` - Initialize AIDD and the Markdown workflow profiles
2. Verify or run required `/generate-brd`
3. Verify or run required `/design-application-architecture`
4. Verify, run, or explicitly skip optional `/ui-design`
5. `/git-repository-bootstrap` - Verify repository, author, and remote
6. Follow the normal production profile through PLAN, APPLY, and UNIFY

## Commands Overview

| Category | Commands |
|----------|----------|
| Core Loop | init, plan, apply, unify, help |
| Session | pause, resume, progress, handoff |
| Roadmap | add-phase, remove-phase |
| Milestone | milestone, complete-milestone, discuss-milestone |
| Pre-Planning | discuss, assumptions, discover, consider-issues |
| Research | research, research-phase |
| Specialized | `/cr-test`, flows, config, map-codebase, update |
| Quality | verify, plan-fix, audit |

---

## Core Loop Commands

### `/aidd:init`
Initialize AIDD in a project.

- Creates `.aidd/` directory structure
- Creates PROJECT.md, STATE.md, ROADMAP.md
- Prompts for project context and phases
- Optionally configures integrations (SonarQube, etc.)

Usage: `/aidd:init`

---

### `/aidd:plan [phase]`
Enter PLAN phase - create an executable plan.

- Reads current state from STATE.md
- Creates PLAN.md with tasks, acceptance criteria, boundaries
- Populates skills section from SPECIAL-FLOWS.md (if configured)
- Updates loop position

Usage: `/aidd:plan` (auto-detects next phase)
Usage: `/aidd:plan 3` (specific phase)

---

### `/aidd:apply [plan-path]`
Execute an approved PLAN.md file.

- **Blocks if required skills not loaded** (from SPECIAL-FLOWS.md)
- Validates plan exists and hasn't been executed
- Executes tasks sequentially
- Handles checkpoints (decision, human-verify, human-action)
- Reports completion and prompts for UNIFY

Usage: `/aidd:apply`
Usage: `/aidd:apply .aidd/phases/01-foundation/01-01-PLAN.md`

---

### `/aidd:unify [plan-path]`
Reconcile plan vs actual and close the loop.

- Creates SUMMARY.md documenting what was built
- Audits skill invocations (if SPECIAL-FLOWS.md configured)
- Records decisions made, deferred issues
- Updates STATE.md with loop closure
- **Required** - never skip this step

Usage: `/aidd:unify`
Usage: `/aidd:unify .aidd/phases/01-foundation/01-01-PLAN.md`

---

### `/aidd:help`
Show this command reference.

Usage: `/aidd:help`

---

## Session Commands

### `/aidd:pause [reason]`
Create handoff file and prepare for session break.

- Creates HANDOFF.md with complete context
- Updates STATE.md session continuity section
- Designed for context limits or multi-session work

Usage: `/aidd:pause`
Usage: `/aidd:pause "switching to other project"`

---

### `/aidd:resume [handoff-path]`
Restore context from handoff and continue work.

- Reads STATE.md and any HANDOFF files
- Determines current loop position
- Suggests exactly ONE next action
- Archives consumed handoffs

Usage: `/aidd:resume`
Usage: `/aidd:resume .aidd/HANDOFF-context.md`

---

### `/aidd:progress [context]`
Smart status with routing - suggests ONE next action.

- Shows milestone and phase progress visually
- Displays current loop position
- Suggests exactly ONE next action (prevents decision fatigue)
- Accepts optional context to tailor suggestion
- Warns about context limits

Usage: `/aidd:progress`
Usage: `/aidd:progress "I only have 30 minutes"`

---

### `/aidd:update`
Check for a newer AIDD version and update it item by item.

- Lists each available update item, what it changes, and whether it can be applied now
- You approve each item yourself by typing `approve update <number>`
- The process guard copies the official files, keeps a backup and records the update in `.aidd/AIDD-UPDATES.md`
- A new AIDD version is applied only to a new project (before `/aidd:init`); running projects get skill updates only
- When Claude starts, a one-line notice shows available updates (checked at most every 6 hours)
- Some skill updates can only be applied between phases, or only to new projects

Usage: `/aidd:update`

---

### `/aidd:ask <question>`
Ask a question about the AIDD framework in plain language.

- Answers from the AIDD user manual and your project's current status
- Explains steps, terms, pauses, and what to do next
- Read-only: never changes files, approves, or moves the workflow

Usage: `/aidd:ask what happens after code review?`
Usage: `/aidd:ask why was I paused?`

---

### `/aidd:handoff [context]`
Generate comprehensive session handoff document.

- Creates detailed handoff for complex session breaks
- Captures decisions, progress, blockers, next steps
- More thorough than `/aidd:pause`

Usage: `/aidd:handoff`
Usage: `/aidd:handoff "phase10-audit"`

---

## Roadmap Commands

### `/aidd:add-phase <description>`
Append a new phase to the roadmap.

- Adds phase to end of ROADMAP.md
- Updates phase numbering
- Records in STATE.md decisions

Usage: `/aidd:add-phase "API Authentication Layer"`

---

### `/aidd:remove-phase <number>`
Remove a future (not started) phase from roadmap.

- Cannot remove completed or in-progress phases
- Renumbers subsequent phases
- Updates ROADMAP.md

Usage: `/aidd:remove-phase 5`

---

## Milestone Commands

### `/aidd:milestone <name>`
Create a new milestone with phases.

- Guides through milestone definition
- Creates phase structure
- Updates ROADMAP.md with milestone grouping

Usage: `/aidd:milestone "v2.0 API Redesign"`

---

### `/aidd:complete-milestone [version]`
Archive milestone, tag, and reorganize roadmap.

- Verifies all phases complete
- Creates git tag (if configured)
- Archives milestone to MILESTONES.md
- Evolves PROJECT.md for next milestone

Usage: `/aidd:complete-milestone`
Usage: `/aidd:complete-milestone v0.3`

---

### `/aidd:discuss-milestone`
Explore and articulate vision before starting a milestone.

- Conversational exploration of goals
- Creates milestone context document
- Prepares for `/aidd:milestone`

Usage: `/aidd:discuss-milestone`

---

## Pre-Planning Commands

### `/aidd:discuss <phase>`
Articulate vision and explore approach before planning.

- Conversational discussion of phase goals
- Creates CONTEXT.md capturing vision
- Prepares for `/aidd:plan`

Usage: `/aidd:discuss 3`
Usage: `/aidd:discuss "authentication layer"`

---

### `/aidd:assumptions <phase>`
Surface Claude's assumptions about a phase before planning.

- Shows what Claude would do if given free rein
- Identifies gaps in understanding
- Prevents misaligned planning

Usage: `/aidd:assumptions 3`

---

### `/aidd:discover <topic>`
Research technical options before planning a phase.

- Explores codebase for relevant patterns
- Documents findings for planning reference
- Lightweight alternative to full research

Usage: `/aidd:discover "authentication patterns"`

---

### `/aidd:consider-issues [source]`
Review deferred issues with codebase context, triage and route.

- Reads deferred issues from STATE.md or specified source
- Analyzes with current codebase context
- Suggests routing: fix now, defer, or close

Usage: `/aidd:consider-issues`

---

## Research Commands

### `/aidd:research <topic>`
Deploy research agents for documentation/web search.

- Spawns subagents for parallel research
- Gathers external documentation
- Creates RESEARCH.md with findings
- Main session vets and reviews results

Usage: `/aidd:research "JWT best practices 2026"`

---

### `/aidd:research-phase <number>`
Research unknowns for a phase using subagents.

- Identifies unknowns in phase scope
- Deploys research agents
- Synthesizes findings for planning

Usage: `/aidd:research-phase 4`

---

## Specialized Commands

### `/aidd:flows`
Configure specialized workflow integrations.

- Creates/updates SPECIAL-FLOWS.md
- Defines required skills per work type
- Skills are enforced at APPLY time

Usage: `/aidd:flows`

### `/cr-test`
Request or continue the two-step Markdown specialized-flow proof. It becomes pending during normal work and activates at the safe between-phase boundary.

Usage: `/cr-test`

---

### `/aidd:config`
View or modify AIDD configuration.

- Shows current config.md settings
- Allows toggling integrations
- Manages project-level settings

Usage: `/aidd:config`

---

### `/aidd:map-codebase`
Generate codebase map for context.

- Creates structured overview of project
- Identifies key files and patterns
- Useful for research and planning

Usage: `/aidd:map-codebase`

---

## Quality Commands

### `/aidd:verify`
Guide manual user acceptance testing of recently built features.

- Generates verification checklist from SUMMARY.md
- Guides through manual testing
- Records verification results

Usage: `/aidd:verify`

---

### `/aidd:audit [plan-path]`
Run enterprise-grade architectural audit on a plan.

- Performs senior engineer + compliance review
- Auto-applies must-have and strongly-recommended findings to plan
- Creates AUDIT.md report in phase directory
- Optional: enabled via `enterprise_plan_audit` in config

Usage: `/aidd:audit`
Usage: `/aidd:audit .aidd/phases/20-ai-schema/20-01-PLAN.md`

---

### `/aidd:plan-fix`
Plan fixes for UAT issues from verify.

- Reads issues identified during verify
- Creates targeted fix plan
- Smaller scope than full phase plan

Usage: `/aidd:plan-fix`

---

## Files & Structure

```
.aidd/
├── PROJECT.md           # Project context and value prop
├── ROADMAP.md           # Phase breakdown and milestones
├── STATE.md             # Loop position and session state
├── FLOW-STATE.md        # Active/pending/suspended workflow and next action
├── NORMAL-FLOW.md       # Full production profile
├── CR-TEST-FLOW.md      # Minimal two-dummy-step profile
├── config.md            # Optional integrations config
├── SPECIAL-FLOWS.md     # Production dependencies and workflow profiles
├── MILESTONES.md        # Completed milestone archive
└── phases/
    ├── 01-foundation/
    │   ├── 01-01-PLAN.md
    │   ├── 01-01-AUDIT.md    (if enterprise audit enabled)
    │   └── 01-01-SUMMARY.md
    └── 02-features/
        ├── 02-01-PLAN.md
        ├── 02-01-AUDIT.md    (if enterprise audit enabled)
        └── 02-01-SUMMARY.md
```

## PLAN.md Structure

```markdown
---
phase: 01-foundation
plan: 01
plan_type: execute
autonomous: true
---

<objective>
Goal, Purpose, Output
</objective>

<context>
@-references to relevant files
</context>

<skills>
Required skills from SPECIAL-FLOWS.md
</skills>

<acceptance_criteria>
Given/When/Then format
</acceptance_criteria>

<tasks>
<task type="auto">...</task>
</tasks>

<boundaries>
DO NOT CHANGE, SCOPE LIMITS
</boundaries>

<verification>
Completion checks
</verification>
```

## Task Types

| Type | Use For |
|------|---------|
| `auto` | Fully autonomous execution |
| `checkpoint:decision` | Choices requiring human input |
| `checkpoint:human-verify` | Visual/functional verification |
| `checkpoint:human-action` | Manual steps (rare) |

## Common Workflows

**Starting a new project:**
```
/aidd:init
/generate-brd
/design-application-architecture <BRD path>
# Run /ui-design or explicitly skip it in the pre-bootstrap gate
/git-repository-bootstrap
# Follow NORMAL-FLOW.md to plan and implement
# Approve plan
/aidd:apply
/aidd:unify
```

**Enterprise workflow (with audit enabled):**
```
/aidd:plan        # Create plan
/aidd:audit       # Audit + auto-fix plan
# Approve audited plan
/aidd:apply       # Execute
/aidd:unify       # Close loop
```

**Checking where you are:**
```
/aidd:progress   # State + ONE next action (recommended)
/aidd:ask "..."  # Ask any question about the process (read-only)
```

**Resuming work (new session):**
```
/aidd:resume     # Restores context, suggests next action
```

**Pausing work (before break):**
```
/aidd:pause      # Creates handoff, updates state
```

**Pre-planning exploration:**
```
/aidd:discuss 3       # Articulate vision
/aidd:assumptions 3   # See Claude's assumptions
/aidd:research "topic"  # Gather external info
/aidd:plan 3          # Now create the plan
```

**Managing roadmap:**
```
/aidd:add-phase "New Feature"    # Add phase
/aidd:remove-phase 5             # Remove future phase
/aidd:milestone "v2.0"           # Create milestone
/aidd:complete-milestone         # Archive milestone
```

## Key Principles

1. **Loop must complete** - PLAN -> APPLY -> UNIFY, no shortcuts
2. **Commands are thin** - Logic lives in workflows
3. **State is tracked** - STATE.md knows where you are
4. **Boundaries are real** - Respect DO NOT CHANGE sections
5. **Acceptance criteria first** - Define done before starting
6. **Skills are enforced** - Required skills block APPLY until loaded

## Getting Help

- Run `/aidd:progress` to see where you are and what to do next
- Run `/aidd:ask <question>` to ask anything about the process in plain words
- Read the user manual: `.claude/aidd-framework/AIDD-USER-MANUAL.md`
- Read `.aidd/PROJECT.md` for project context
- Read `.aidd/STATE.md` for current position
- Check `.aidd/ROADMAP.md` for phase overview

*23 commands | 14 workflows | 13 templates*
</reference>
