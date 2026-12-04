# CR Test Workflow Profile

<objective>
Prove that a specialized workflow can extend the AIDD loop using Markdown-only state and evidence.
</objective>

<when_to_use>
Use only when `/cr-test` is active in `.aidd/FLOW-STATE.md`.
</when_to_use>

<process>
1. Run `/dummy1` before AIDD APPLY.
2. Run `/aidd:apply` using the current approved plan.
3. Run `/dummy2` after APPLY succeeds.
4. Run `/aidd:unify`.
5. Mark the workflow ready to resume normal work.
</process>

<exclusions>
This V1 test flow does not run Git bootstrap, branching, commit, push, pull request, SonarQube, code review, security review, Graphify, or phase-transition tasks.
</exclusions>

<success_criteria>
- Dummy 1 evidence exists before APPLY.
- APPLY completes successfully.
- Dummy 2 evidence exists after APPLY.
- UNIFY completes and normal workflow state can be restored without losing evidence.
</success_criteria>
