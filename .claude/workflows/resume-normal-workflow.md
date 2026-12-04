# Resume Normal Workflow

<preconditions>
- The specialized workflow is `ready-to-resume`.
- Its required evidence and SUMMARY exist.
- The normal-workflow handoff exists and agrees with FLOW-STATE.
</preconditions>

<process>
1. Reconcile state and verify all preconditions.
1a. Run the V2 control `-Action Restore` after CR UNIFY; it verifies the handoff and restores normal routing. Do not hand-edit the runtime or FLOW-STATE.
2. Append the specialized workflow and evidence links to `Completed Specialized Workflows`.
3. Restore `normal` from the handoff as `Active Workflow`.
4. Clear `Suspended Workflow` without deleting any evidence.
5. Set exactly one normal-workflow next action.
</process>
