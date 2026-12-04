# AIDD Framework 2.4.0 — Developer Test

This package keeps AIDD's Markdown workflow and TOML manifests. V2 adds PowerShell guards and Claude Code hooks around required steps.

## Developer test

1. Copy `.claude`, `.aidd`, `CLAUDE.md`, and `.gitignore` into a disposable Windows test project. Use Claude Code 2.1.295 or later. `/aidd:init` starts with a requirements check: PowerShell, Git, Python 3.10+, uv, Graphify (`uv tool install graphifyy`, then the global `graphify install --platform claude` from the home folder — never `graphify claude install`, which overwrites the project's `CLAUDE.md`) and the Superpowers plugin are required; Node.js (UI design) and pypdf (PDF BRDs) are optional. It offers to install anything missing and stops if a required tool is still missing.
2. Run `/aidd:init`. Its preparation stage verifies or runs required `/generate-brd` and `/design-application-architecture`, then verifies, runs, or explicitly skips optional `/ui-design` and records `.AIDD-PRE-INIT-GATE.md`.
3. Confirm initialization creates the workflow files, `.aidd/SOURCE-ARTIFACTS.md`, and runtime only after the gate validates; then use `-Action Status` to see the required step and revision.
4. Follow the normal production profile.
5. Run `/cr-test` during normal work and confirm it stays pending until the phase PR is merged.
6. At the safe boundary, confirm the exact sequence `/dummy1 -> /aidd:apply -> /dummy2 -> /aidd:unify`, then normal workflow resumes.

The ordered contracts are `.claude/aidd-framework/contracts/normal.md` and `cr-test.md`. After real evidence exists, advance with `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Advance -Evidence <path>`. For approval steps, the developer types `approve` as their own message; the custom-test decision needs `approve none` or `approve requested`, and the phase decision `approve more` or `approve phase`. The longer form `workflow approve <step> <revision> [choice]` still works. Git, test, and Graphify steps require successful tool receipts.

The human policy is `.claude/rules/process-policy.md`. Hooks in `.claude/settings.json` block out-of-order tool calls and slash commands. The ignored runtime survives branch switches, while `FLOW-STATE.md` is its readable projection. The guard assumes developers do not edit `.claude`, `.aidd`, or the runtime outside Claude.

Test the denied cases too: try Phase 2 while CR is pending, Dummy 2 before APPLY, and UNIFY before Dummy 2. The hooks must block each attempt on the developer's Claude Code installation.
