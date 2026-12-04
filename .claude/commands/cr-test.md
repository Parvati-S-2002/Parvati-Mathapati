---
description: Request, continue, or complete the Markdown-only CR test specialized workflow
allowed-tools: Read, Write, Edit, Glob, Grep
---

# CR Test

<execution_context>
@./.claude/aidd-framework/references/markdown-workflow-state.md
@./.claude/workflows/reconcile-workflow-state.md
@./.claude/workflows/activate-special-workflow.md
@./.claude/workflows/cr-test.md
@./.claude/workflows/resume-normal-workflow.md
</execution_context>

<required_reading>
Read `.aidd/STATE.md`, `.aidd/FLOW-STATE.md`, `.aidd/SPECIAL-FLOWS.md`, and `.aidd/CR-TEST-FLOW.md` before changing state.
</required_reading>

<process>
1. Reconcile state.
1a. Run the V2 workflow control `-Action Request` once; it preserves the current normal step and records the exact pending workflow ID. Do not edit FLOW-STATE.md directly.
2. If normal is active, record one idempotent pending `cr-test` request and keep the current normal next action.
3. If the safe between-phase boundary is verified, activate `cr-test` and route to `/dummy1`.
4. If `cr-test` is already active, continue from its first incomplete evidenced step.
5. If it is ready to resume, restore normal workflow from the handoff.
</process>

<failure_behavior>Stop on missing files, ambiguous status, conflicting evidence, or an unsafe activation boundary.</failure_behavior>
