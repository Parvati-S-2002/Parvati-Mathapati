# Workflow Usage

Copy this folder, including `.claude` and `.aidd`, into the development project and start with:

```text
/aidd:init → pre-init BRD → architecture → UI design or skip → initialize AIDD
```

`/aidd:init` first prepares and validates a final BRD and approved architecture, then completes or explicitly skips optional UI design. It records `.AIDD-PRE-INIT-GATE.md` before creating AIDD state. After validation, initialization archives the gate as `.aidd/PRE-BOOTSTRAP-GATE.md`, installs the workflow files and runtime, and proceeds to Git bootstrap.

## Normal production flow

Follow `.aidd/NORMAL-FLOW.md` and `.aidd/SPECIAL-FLOWS.md`. It retains Git bootstrap and branches, approved design, TDD, test-log and custom-test gates, AIDD PLAN/APPLY/UNIFY, code review, security review, Graphify, commits, phase push, and manual pull-request handoff.

## CR test flow

Run `/cr-test` to request the specialized test flow. During active normal work it becomes pending; normal work continues until the current phase pull request is confirmed merged. At that safe boundary it runs:

```text
/dummy1 -> /aidd:apply -> /dummy2 -> /aidd:unify
```

The CR test does not run Git, SonarQube, code review, security review, Graphify, transition, push, or pull-request tasks. When it completes, normal work resumes from its Markdown handoff.

## Resume and recovery

On every resume or workflow switch, reconcile `.aidd/STATE.md`, `.aidd/FLOW-STATE.md`, `.aidd/SPECIAL-FLOWS.md`, the active profile, handoff, and evidence. Stop on disagreement and expose exactly one recovery action. Do not infer completion from chat memory.

V1 provides logical instruction flow and auditable Markdown evidence. Hard anti-bypass enforcement is intentionally deferred to V2.
