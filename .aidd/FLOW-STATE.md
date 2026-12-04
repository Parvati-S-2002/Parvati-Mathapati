# Workflow State

<purpose>Human-readable projection of the validated V2 runtime. Use the control command to advance.</purpose>

## Active Workflow

- ID: normal
- Profile: .aidd/NORMAL-FLOW.md
- Status: active
- Current step: init_commit_push
- Next action: /git-workflow

## Pending Switch

- ID: none
- Activate after: phase-pr-merged

## Suspended Workflow

- ID: none

## Active Workflow Steps

| Step | Status | Evidence |
|---|---|---|
| init_commit_push | active | tool-receipt:base_branch |

## Enforcement

- Revision: 9
- Runtime: .aidd/workflow-runtime/state.toml
- Last event: completed:base_branch
- Next action is enforced by Claude hooks.
