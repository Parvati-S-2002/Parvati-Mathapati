# Workflow State

<purpose>
Track the active workflow, pending switches, suspended work, completed steps, evidence, and the single next action using Markdown only.
</purpose>

## Active Workflow

- ID: normal
- Profile: `.aidd/NORMAL-FLOW.md`
- Status: active
- Current step: initialize
- Next action: `/aidd:init`

## Pending Switch

- ID: none
- Activate after: none
- Requested at: none

## Suspended Workflow

- ID: none
- Handoff: none

## Active Workflow Steps

| Step | Status | Evidence |
|---|---|---|
| initialize | pending | - |

## Completed Specialized Workflows

None.

## Last Reconciliation

- Result: not-run
- Checked at: not-set
- Notes: Run the Markdown reconciliation workflow before advancing after a resume or workflow switch.

<invariants>
- Exactly one workflow is active.
- A pending switch does not replace the active workflow.
- A suspended workflow exists only while another workflow is active.
- A step advances only after its Markdown evidence exists.
- State exposes exactly one next action.
- Repeating a completed command is idempotent and must not duplicate evidence or transitions.
</invariants>
