---
name: aidd:init
description: Initialize AIDD in a project with conversational setup
argument-hint:
allowed-tools: [Read, Write, Bash, Glob, AskUserQuestion, Skill]
---

<first_message>
**Before running any tool, your first message must be the welcome below, shown word for word** — every time `/aidd:init` starts. Do not summarize it, shorten it, merge it with other text, or skip it. Only after it has been shown, continue with the workflow.

<!-- USER MANUAL PATH: to point the welcome at a different manual, change the path on the "User manual" line below. -->
> 👋 **Welcome to the AIDD framework (v2.4.12)!**
> AIDD is a step-by-step way to build software with Claude, so nothing important is skipped. Here's the journey:
> 1. **Requirements** — we write a clear Business Requirements Document together (`/generate-brd`).
> 2. **Architecture** — we choose how the system is built and which technologies to use (`/design-application-architecture`).
> 3. **UI design** *(optional)* — screens and a clickable prototype (`/ui-design`).
> 4. **Planning** — the work is split into phases with clear goals.
> 5. **Build** — each phase is coded test-first, then reviewed for quality and security.
> 6. **Release** — changes are committed, pushed, and merged safely.
> **First**, I'll check your computer has the tools AIDD needs — nothing is installed without your OK. You can stop any time and continue later.
> 📘 User manual: `.claude/aidd-framework/AIDD-USER-MANUAL.md` · Questions any time: `/aidd:ask <question>` · Commands: `/aidd:help`
</first_message>

<objective>
Initialize the `.aidd/` structure in a project directory through conversational setup.

**When to use:** Starting a new project with AIDD, or adding AIDD to an existing codebase.

Creates PROJECT.md, STATE.md, and ROADMAP.md populated from conversation - user does not manually edit templates.
</objective>

<execution_context>
@./.claude/aidd-framework/workflows/init-project.md
@./.claude/aidd-framework/templates/PROJECT.md
@./.claude/aidd-framework/templates/STATE.md
@./.claude/aidd-framework/templates/ROADMAP.md
</execution_context>

<context>
Current directory state (check for existing .aidd/)
</context>

<process>
**Follow workflow: @./.claude/aidd-framework/workflows/init-project.md**


The workflow implements prerequisite validation followed by conversational setup:

1. Show the welcome above, word for word, as your first message (every run) — before any tool, file read, or check
2. Check for existing .aidd/ (route to resume if exists), then run the requirements check (PowerShell, Git, Python 3.10+, uv, Graphify, Superpowers; optional Node.js and pypdf); offer to install missing tools and stop if a required tool is still missing; then check for a newer AIDD version and recommend `/aidd:update` if there is one
3. Show the pre-init gate intro, then for each item ask one plain-language multiple-choice question: reuse, continue, or run required BRD (`/generate-brd`) and architecture; complete or skip optional UI design
4. Create and validate root `.AIDD-PRE-INIT-GATE.md`
5. Create directory structure
6. Draft project details from the approved BRD and architecture, confirm them with the user (asking only for anything missing), and populate PROJECT.md, ROADMAP.md, and STATE.md
7. Archive the gate, generate `.aidd/SOURCE-ARTIFACTS.md`, and initialize runtime
8. Display ONE next action

**Key behaviors:**
- Ask ONE question at a time
- Wait for response before next question
- Populate files from answers (user doesn't edit templates)
- End with exactly ONE next action
- Build momentum into planning phase
</process>

<success_criteria>
- [ ] .aidd/ directory created
- [ ] PROJECT.md populated with core value and description from conversation
- [ ] STATE.md initialized with correct loop position
- [ ] ROADMAP.md initialized (phases TBD until planning)
- [ ] User presented with ONE clear next action
</success_criteria>
