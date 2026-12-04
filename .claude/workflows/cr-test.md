# CR Test Specialized Workflow

<when_to_use>Use only when `cr-test` is the active workflow in `.aidd/FLOW-STATE.md`.</when_to_use>

<process>
1. Reconcile workflow state.
2. Require `/dummy1` evidence before AIDD APPLY.
3. Run `/aidd:apply` and require successful completion.
4. Require `/dummy2` evidence after APPLY.
5. Run `/aidd:unify`.
6. Mark `cr-test` ready to resume normal workflow.
</process>

<exclusions>No Git, SonarQube, code review, security review, Graphify, transition, push, or pull-request task belongs to this workflow.</exclusions>
