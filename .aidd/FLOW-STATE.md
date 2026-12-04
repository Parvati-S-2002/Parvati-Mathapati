# Workflow State

<purpose>Human-readable projection of the validated V2 runtime. Use the control command to advance.</purpose>

## Active Workflow

- ID: normal
- Profile: .aidd/NORMAL-FLOW.md
- Status: active
- Current step: design_commit_push
- Next action: /git-workflow

## Pending Switch

- ID: none
- Activate after: phase-pr-merged

## Suspended Workflow

- ID: none

## Active Workflow Steps

| Step | Status | Evidence |
|---|---|---|
| design_commit_push | active | docs/superpowers/specs/2026-12-04-gc-swift-refund-demo-design.md |

## Enforcement

- Revision: 13
- Runtime: .aidd/workflow-runtime/state.toml
- Last event: completed:design
- Next action is enforced by Claude hooks.
