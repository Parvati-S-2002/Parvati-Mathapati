# AIDD upgrade notes

One section per version, newest first. Format: maintainer-tool/PUBLISHING-UPDATES.md.

## 2.4.12
| Item | Paths | Level | Change |
|---|---|---|---|
| lower-token-use | .claude/rules/process-policy.md, .claude/hooks/workflow-control.ps1, .claude/aidd-framework/step-cards/, .claude/commands/aidd/plan.md, .claude/commands/aidd/apply.md, .claude/commands/aidd/unify.md, .claude/aidd-framework/workflows/plan-phase.md, .claude/aidd-framework/workflows/apply-phase.md, .claude/workflows/reconcile-workflow-state.md, .claude/skills/phase-code-review/, .claude/skills/phase-security-review/, .claude/aidd-framework/AIDD-USER-MANUAL.md, .claude/commands/aidd/init.md | new-projects | Fresh-session reminders and a guard notice for large conversations, short command output, step cards in place of the whole SPECIAL-FLOWS file, and Graphify-first code lookup. |

## 2.4.11
| Item | Paths | Level | Change |
|---|---|---|---|
| phase-end-records | .claude/skills/git-workflow/SKILL.md, .claude/aidd-framework/templates/SPECIAL-FLOWS.md, .aidd/SPECIAL-FLOWS.template.md, .claude/workflows/check-phase-boundary.md, .claude/workflows/reconcile-workflow-state.md, .claude/aidd-framework/AIDD-USER-MANUAL.md, .claude/commands/aidd/init.md | new-projects | The record files that change after a phase merge carry onto the next phase branch and are committed at its first commit step (no separate commit or pull request). |

## 2.4.10
| Item | Paths | Level | Change |
|---|---|---|---|
| update-notice | .claude/settings.json, .claude/hooks/workflow-control.ps1, .claude/commands/aidd/update.md, .claude/commands/aidd/help.md, .claude/commands/aidd/init.md, .claude/aidd-framework/AIDD-USER-MANUAL.md | new-projects | A one-line update notice when Claude starts (checked at most every 6 hours, never applies anything). |

## 2.4.9
| Item | Paths | Level | Change |
|---|---|---|---|
| aidd-process | .claude/hooks/workflow-control.ps1, .claude/hooks/tests/workflow-control.tests.ps1, .claude/aidd-framework/contracts/normal.md, .claude/aidd-framework/workflows/unify-phase.md, .claude/rules/process-policy.md, .claude/rules/plain-language.md, .claude/commands/aidd/update.md, .claude/commands/aidd/help.md, .claude/commands/aidd/ask.md, .claude/commands/aidd/init.md, .claude/aidd-framework/AIDD-USER-MANUAL.md | new-projects | New AIDD versions only for new projects; no phase-decision question (next planned sub-phase starts automatically); update lists from an older update tool are refreshed instead of failing. |

## 2.4.8
| Item | Paths | Level | Change |
|---|---|---|---|
| update-feature | .claude/hooks/workflow-control.ps1, .claude/commands/aidd/update.md, .claude/aidd-framework/workflows/init-project.md | boundary | /aidd:update also offers single skill updates published on main (no new AIDD version needed), and keeps .claude/skills/VERSIONS.md up to date after each update. Only the update part of the process guard changes. |
| user-manual | .claude/aidd-framework/AIDD-USER-MANUAL.md, .claude/commands/aidd/init.md | anytime | User manual and setup welcome describe skill updates. |

## 2.4.7
| Item | Paths | Level | Change |
|---|---|---|---|
| dummy1 | .claude/skills/dummy1/ | anytime | Test only: one harmless line added to the dummy1 test skill. |
| dummy2 | .claude/skills/dummy2/ | boundary | Test only: one harmless line added to the dummy2 test skill. |

## 2.4.6
| Item | Paths | Level | Change |
|---|---|---|---|
