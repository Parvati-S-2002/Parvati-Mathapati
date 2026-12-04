---
name: dummy1
description: Test-only CR workflow skill that proves execution before AIDD APPLY.
metadata:
  version: "1.0.3"
  update_note: "Test: skill update to check the start-up notice. It changes nothing."
---

# Dummy 1 — Before AIDD APPLY Evidence

<when_to_use>Run only when `.aidd/FLOW-STATE.md` declares `cr-test` active and dummy1 is the current pending step.</when_to_use>

<process>
1. Reconcile Markdown workflow state.
2. Create `.aidd/test-artifacts/{workflow-id}-before-aidd-apply.md` with workflow ID, skill name, checkpoint, and timestamp.
3. If matching evidence already exists, verify and reuse it without duplicating the marker.
4. Advance dummy1 through `workflow-control.ps1 -Action Advance -Evidence <marker-path>`; the guard updates FLOW-STATE and selects `/aidd:apply`.
</process>

Do not modify application code, AIDD plans, Git state, or any other file.

_Update test (2.4.7): this line was added only to test `/aidd:update`. It changes nothing._

_Skill-only update test (dummy1 1.0.2): published on main without a new AIDD version._

_Notice test (dummy1 1.0.3): published on main to check the start-up update notice. It changes nothing._
