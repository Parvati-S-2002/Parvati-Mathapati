# Normal Workflow Profile

<objective>
Deliver production work through AIDD while preserving Git history, test evidence, reviews, security checks, Graphify updates, and resumable Markdown state.
</objective>

<when_to_use>
Use this as the default workflow for every project unless `.aidd/FLOW-STATE.md` names an active specialized workflow.
</when_to_use>

<process>
1. Run `/aidd:init`; its preparation stage verifies or runs required `/generate-brd` and `/design-application-architecture`.
2. Verify, run, or explicitly skip optional `/ui-design`; record root `.AIDD-PRE-INIT-GATE.md`.
3. Validate the gate, initialize AIDD runtime, and generate `.aidd/SOURCE-ARTIFACTS.md`.
4. Install the workflow files from the framework templates.
5. Run `/git-repository-bootstrap`.
6. Establish the base branch and complete the initialization commit and push.
7. Use brainstorming to create the approved design; commit and push its evidence.
8. Create the phase branch.
7. For every plan, complete PLAN -> APPLY with TDD -> test log -> UNIFY -> code review -> sub-phase commit. Push at phase end per SPECIAL-FLOWS.
8. At phase end, run the full test suite, code review, security review, Graphify update, transition, commit, and push.
9. Open and merge the phase pull request manually.
10. After phase completion and immediately after merge confirmation, follow `.claude/workflows/check-phase-boundary.md`. Read FLOW-STATE again before next-phase branching or planning. Activate an eligible pending switch before any next-phase action; continue normal only when none is pending.
11. Publish necessary workflow bookkeeping before switching branches. Inspect destination workflow state before switching and reconcile again afterward; stop if an older snapshot would lose pending requests or evidence.
</process>

<failure_behavior>
Stop on missing evidence, failed tests, unresolved review findings, conflicting state, or more than one possible next action. Record the blocker in Markdown before resuming.
</failure_behavior>
