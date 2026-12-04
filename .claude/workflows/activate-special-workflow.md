# Activate Specialized Workflow

<preconditions>
- A specialized workflow is recorded under `Pending Switch`.
- The normal phase pull request is merged.
- AIDD is idle between phases.
- The next normal phase has not started.
</preconditions>

<process>
1. Reconcile workflow state and verify every precondition.
1a. Run the V2 control `-Action Activate` to verify the merged boundary, preserve normal state, and activate the pending workflow. Do not hand-edit FLOW-STATE.
2. Create `.aidd/handoffs/NORMAL-before-{workflow-id}.md` with the suspended normal position and next action.
3. Move `normal` to `Suspended Workflow` and the pending workflow to `Active Workflow`.
4. Populate the active steps from its Markdown profile. For `cr-test`: dummy1 -> APPLY -> dummy2 -> UNIFY.
5. Clear `Pending Switch` and set the single next action to `/dummy1`.
</process>

<constraints>Activation changes Markdown state only. It performs no Git operation.</constraints>
