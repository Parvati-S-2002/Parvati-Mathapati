---
name: dummy2
description: Test-only CR workflow skill that proves execution after successful AIDD APPLY.
metadata:
  version: "1.0.2"
  update_note: "Test: skill-only update for the second developer test. It changes nothing."
---

# Dummy 2 — After AIDD APPLY Evidence

<when_to_use>Run only when `.aidd/FLOW-STATE.md` declares `cr-test` active, APPLY succeeded, and dummy2 is the current pending step.</when_to_use>

<process>
1. Reconcile Markdown workflow state.
2. Require `.aidd/test-artifacts/{workflow-id}-before-aidd-apply.md` and completed APPLY evidence.
3. Create `.aidd/test-artifacts/{workflow-id}-after-aidd-apply.md` with workflow ID, skill name, checkpoint, and timestamp.
4. If matching evidence already exists, verify and reuse it without duplicating the marker.
5. Advance dummy2 through `workflow-control.ps1 -Action Advance -Evidence <marker-path>`; the guard updates FLOW-STATE and selects `/aidd:unify`.
</process>

Do not run after a failed or incomplete APPLY. Do not modify application code, AIDD plans, Git state, or any other file.

_Update test (2.4.7): this line was added only to test `/aidd:update`. It changes nothing._

_Skill-only update test (dummy2 1.0.2): published on main without a new AIDD version. It changes nothing._
