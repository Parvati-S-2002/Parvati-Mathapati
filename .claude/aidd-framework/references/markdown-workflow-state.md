# Markdown Workflow State Contract

<required_reading>
Before selecting or advancing a workflow, read in this order:
1. `.aidd/STATE.md`
2. `.aidd/FLOW-STATE.md`
3. `.aidd/SPECIAL-FLOWS.md`
4. The active profile named by FLOW-STATE
</required_reading>

<transition_contract>
- Verify the current step's stated evidence.
- Update its status only after evidence exists.
- Select exactly one next step from the active profile.
- Update `Current step` and `Next action` together.
- Never infer completion from conversation memory alone.
- Repeating a completed transition must leave the same state and evidence.
</transition_contract>

<reconciliation>
Stop and report a blocker when AIDD state, workflow state, handoff, profile, or evidence disagree. Do not silently repair ambiguous state.
</reconciliation>
