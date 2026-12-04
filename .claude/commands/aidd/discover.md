---
name: aidd:discover
description: Research technical options before planning a phase
argument-hint: "<phase or topic>"
allowed-tools: [Read, Bash, Glob, Grep, WebSearch, WebFetch, Task, AskUserQuestion]
---

<objective>
Execute discovery to inform planning decisions. Produces DISCOVERY.md with findings, recommendation, and confidence level.

**When to use:** Before planning a phase with technical unknowns (library selection, architecture decisions, integration approaches).

**Distinct from /aidd:research:** Research is for gathering documentation/information. Discover is for making technical decisions.
</objective>

<execution_context>
@./.claude/aidd-framework/workflows/discovery.md
@./.claude/aidd-framework/templates/DISCOVERY.md
</execution_context>

<context>
$ARGUMENTS (phase number or topic)

@.aidd/STATE.md
@.aidd/ROADMAP.md
</context>

<process>
**Follow workflow: @./.claude/aidd-framework/workflows/discovery.md**

The workflow implements:
1. Determine depth level (quick/standard/deep)
2. Identify unknowns for the phase
3. Research options using subagents
4. Cross-verify findings
5. Create DISCOVERY.md with recommendation
6. Assign confidence level
7. Route to planning when complete
</process>

<success_criteria>
- [ ] Discovery depth determined
- [ ] Unknowns identified
- [ ] Options researched with sources
- [ ] DISCOVERY.md created (for standard/deep)
- [ ] Recommendation provided with confidence
- [ ] Ready for /aidd:plan
</success_criteria>
