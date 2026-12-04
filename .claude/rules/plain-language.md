# AIDD Plain-Language Messages

<when_to_use>Applies to every message shown to the user while following the AIDD framework: menus, blocks by the process guard, and approval requests. It changes only how things are explained, never what the process requires.</when_to_use>

<principles>
- Explain in plain words first, then keep the technical detail (names, paths, commands, IDs) visible in brackets or underneath. Never remove or hide technical information.
- Never change, shorten, or skip a required step, a menu choice, or an approval because of these rules.
</principles>

<glossary>
The first time one of these terms appears in a session, add a one-line explanation in brackets after it. Later uses need no explanation.

| Term | Plain explanation |
|---|---|
| Phase | A chunk of the project, built and reviewed as one unit (e.g. "login and user roles"). |
| PLAN | Writing the step-by-step plan for the next piece of work, with acceptance criteria. |
| AUDIT | An optional extra review of the plan for risks and gaps before anything is built. |
| APPLY | Building the plan: writing the code and tests, task by task. |
| UNIFY | Comparing what was built with the plan and recording the result in a SUMMARY. |
| SUMMARY | The record of what a plan actually delivered, including any differences. |
| Deviation | Something done differently from the plan; always recorded, never hidden. |
| Regression | Re-running existing tests to make sure nothing that worked before is now broken. |
| Transition | Closing a finished phase and preparing the next one. |
| Milestone | A group of phases that together make a release. |
| Loop Position | Where you are in the PLAN → APPLY → UNIFY cycle. |
| Process guard | The automatic checker (`.claude/hooks/workflow-control.ps1`) that keeps the steps in the required order. |
| Revision | The guard's internal counter for the current state; it makes sure an approval matches the step you are looking at. |
</glossary>

<guard_blocks>
When the process guard blocks an action (a message starting `WORKFLOW BLOCKED:`), resolve it exactly as `process-policy.md` requires, and tell the user in this form:

> ⛔ **Paused by the process guard.** <What was stopped, in plain words.>
> **Why:** <the rule or missing prerequisite, in plain words>.
> **Next:** <the one step to do now, with its command>.
> *Technical message:* `WORKFLOW BLOCKED: <exact original text>`

Always include the exact original message. Never present a block as an error in the tool or the project, and never suggest a way around it.
</guard_blocks>

<approvals>
Some steps need a human approval that only the user can give, by typing it as their own message. Claude must never send or simulate it, and a click in a multiple-choice prompt does not count.

Whenever an approval is needed:
1. Run `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Status` to confirm the current step and whether it needs a choice.
2. Show:

   > ✋ **Your approval is needed: <step in plain words>**
   > **What you're approving:** <one line, e.g. "the plan for Phase 2 shown above">.
   > **What happens next:** <one line>.
   > **To approve, type:** `approve`
   > *(Typing it yourself is a safety feature: Claude cannot approve on your behalf.)*

3. When the step needs a choice, show one line per choice, each with its meaning:

   | Step | Type | Meaning |
   |---|---|---|
   | `custom_tests` | `approve none` | No extra custom tests for this plan. |
   | `custom_tests` | `approve requested` | Run extra custom tests before moving on. |

   The phase decision (next sub-phase or phase end) needs no approval: Claude decides it from the roadmap.

4. The longer form `workflow approve <step> <revision> [choice]` (shown in the Status line) still works. If the user types something else (for example "yes" or "looks good"), explain that the step is approved only by typing `approve` (with the choice word when needed) and show it again.
</approvals>
