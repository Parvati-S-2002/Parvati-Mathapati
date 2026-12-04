# AIDD Skill Versions

**Process version:** 2.4.12

Each custom skill has its own version in the `metadata.version` field of its `SKILL.md` header. Skill versions change independently of the process version, so one skill can be updated without re-sending the whole template.

| Skill | Version | Notes |
|---|---|---|
| `design-application-architecture` | 1.0.0 | |
| `dummy1` | 1.0.3 | Test-only skill. |
| `dummy2` | 1.0.2 | Test-only skill. |
| `generate-brd` | 1.0.0 | |
| `generate-documentation` | 1.0.0 | New: technical guide + product guide, updated every phase. |
| `git-repository-bootstrap` | 1.0.2 | |
| `git-workflow` | 1.0.8 | |
| `phase-code-review` | 1.1.1 | |
| `phase-security-review` | 2.0.1 | Outputs renamed to `security-issues.md` / `security-log.md`. |
| `ui-design` | 1.1.0 | Components page first. |

## How to update a single skill

In a project, skills are updated only with `/aidd:update`: the process guard copies the skill folder, backs up the old one and updates this file. Never copy a skill in by hand.

The maintainer publishes a skill update in the central AIDD repository:

1. Change the skill in `.claude/skills/<skill-name>/` (whole folder).
2. Raise `metadata.version` in its `SKILL.md` header using `MAJOR.MINOR.PATCH`:
   - **PATCH** (1.0.0 → 1.0.1): wording or bug fixes; same behaviour.
   - **MINOR** (1.0.0 → 1.1.0): new behaviour that stays compatible with the process.
   - **MAJOR** (1.0.0 → 2.0.0): changes other workflow files must follow (inputs, outputs, file paths, gates).
3. Add `update_note: "<one sentence: what changed>"` under `metadata` (developers see it in `/aidd:update`). Optional: `update_level: anytime | boundary | new-projects` (default: `anytime`, or `new-projects` for a MAJOR change).
4. Update the table above and add a line to the change history below.
5. Push to `main`. No new process version, `LATEST` or tag is needed for a skill update.
6. A change outside a skill folder (`.claude/aidd-framework/`, `.claude/hooks/`, `.claude/rules/`, `.claude/commands/`, `.claude/settings.json`, `CLAUDE.md`) needs a new process version with `UPGRADE-NOTES.md` and a tag instead.

## Change history

| Date | Skill / process | Version | Change |
|---|---|---|---|
| 2026-11-26 | Process | 2.4.12 | Lower token use. Claude suggests a fresh session (`/clear`, then `/aidd:resume`) at saved points, and the process guard shows a notice when a conversation grows past about 200,000 tokens. Command output is kept short. `/aidd:plan`, `/aidd:apply` and `/aidd:unify` load a small step card (word-for-word extracts of SPECIAL-FLOWS) in place of the whole file. Plan, apply, code review and security review use the Graphify code graph before reading files. No step, gate or approval changes. |
| 2026-11-26 | `phase-code-review` | 1.1.1 | Uses the Graphify code graph (when it exists) to find callers and related code before reading files. |
| 2026-11-26 | `phase-security-review` | 2.0.1 | Uses the Graphify code graph (when it exists) to find shared controls and data flows before reading files. |
| 2026-11-26 | Process | 2.4.11 | Phase-end record files: approving the merge changes `.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the phase's PR handoff file after the last commit, and no step could save them. They now carry onto the next phase branch (second exception to the clean-worktree rule) and are committed at its first commit step, so the merge record appears in the next phase's pull request. The boundary workflows no longer ask to publish them before switching or to write a Last Reconciliation section. No guard or step changes. |
| 2026-11-26 | `git-workflow` | 1.0.8 | Carry the three post-merge record files onto the next phase branch and commit them at its first commit step. New projects only. |
| 2026-11-24 | `dummy1` | 1.0.3 | Test: skill update to check the start-up notice. |
| 2026-11-24 | Process | 2.4.10 | Update notice: when Claude starts (start, resume, clear), a session-start hook shows one line with the available updates, split into allowed now and not now, and gives Claude the same line. It checks the AIDD repository at most every 6 hours (1 hour after a failed check), stays silent when nothing is available, updates are not set up or the repository is unreachable, and never applies anything. No other changes. |
| 2026-11-24 | `dummy2` | 1.0.2 | Test: skill-only update for the second developer test. |
| 2026-11-24 | Process | 2.4.9 | (1) A new AIDD version is applied only to a new project, before `/aidd:init`; running projects are told it exists and get skill updates only. (2) The phase decision needs no approval: after each sub-phase commit Claude continues with the next planned sub-phase from ROADMAP.md, and after the last one goes on to the security review (the developer still approves every plan and the security review). (3) An update list made by an older update tool is refused with "run /aidd:update again" instead of an error. No other changes. |
| 2026-11-24 | `ui-design` | 1.1.0 | Always builds and approves a Components page (foundations and every shared component with its states) before the selected pages; pages reuse only what it shows. |
| 2026-11-20 | `dummy1` | 1.0.2 | Test: skill-only update (no new AIDD version). |
| 2026-11-20 | Process | 2.4.8 | Skill updates and version record: `/aidd:update` also lists every skill whose `metadata.version` on the central repository's main branch is newer than the project's (with the maintainer's `update_note`; level from `update_level`, or `anytime`, or `new-projects` for a MAJOR change). No new process version is needed to publish a skill update. After each approved update the guard updates this file: the skill's version in the table, a change-history row, and the process version once every item up to that version is applied (until then a line lists the updates applied since). No other changes. |
| 2026-11-20 | Process | 2.4.7 | Update test only: one harmless line added to the test skills `dummy1` and `dummy2`. No behaviour changes. |
| 2026-11-20 | `dummy1`, `dummy2` | 1.0.1 | Added a test line. |
| 2026-11-20 | Process | 2.4.6 | AIDD updates: new `/aidd:update` command. The process guard checks the central AIDD repository (link in `.claude/aidd-framework/update-source.toml`), lists the update items newer than this version with their level (`anytime`, `boundary`, `new-projects`), and applies one item only when the developer types `approve update <number>`. The guard copies the official files from the release tag, backs up the old files to `.aidd/update-backups/` (not committed), and records each update in `.aidd/AIDD-UPDATES.md` (protected, committed) and in the ledger. `/aidd:init` checks for updates before setup. No other changes. |
| 2026-11-20 | `git-workflow` | 1.0.7 | Stage `.aidd/AIDD-UPDATES.md` and the changed AIDD files at the next commit step after an update. |
| 2026-11-18 | Process | 2.4.5 | Clean-up only: 50 old `@src/…` file links (left from the original PAUL layout) now point to the real files under `.claude/aidd-framework/`; mentions of the non-existent `/aidd:quality-gate` now point to the quality-gate workflow and `/aidd:create-milestone` to `/aidd:milestone`; the deprecated `/aidd:status` command was removed (use `/aidd:progress`). No process, guard or skill behaviour changes. |
| 2026-11-17 | Process | 2.4.4 | Code review gains a UI check for changed UI files, guided by a local UI quality checklist (forms, destructive actions, navigation, tooltips, content, typography, images, animation, dark mode, dates and numbers, wording, mobile, framework extras; accessibility only when required). Guidance only, findings by real impact. No other changes. |
| 2026-11-17 | `phase-code-review` | 1.1.0 | Added the UI check section and `references/ui-quality-checklist.md`. |
| 2026-11-16 | Process | 2.4.3 | New `documentation` step after the Graphify commit and before the phase transition: `/generate-documentation` updates `docs/technical/TECHNICAL-GUIDE.md` and `docs/business/PRODUCT-GUIDE.md` (same two files every phase), the developer approves, and the guard requires both files before the phase continues. Only those two files can be written at this step. They are committed with the transition commit. No other changes. |
| 2026-11-16 | `generate-documentation` | 1.0.0 | New skill. Also usable on its own with `/generate-documentation`. |
| 2026-11-16 | `git-workflow` | 1.0.6 | Stage the two documentation files at the phase-transition commit. |
| 2026-11-14 | Process | 2.4.2 | Approval record: every approval in the ledger now records who approved (Git user name and email, or the Windows user if Git has no user) and the choice word. The guard also adds a row to `.aidd/APPROVALS.md` (protected from Claude edits) on every approval, so the record is committed with the phase. No other changes. |
| 2026-11-14 | `git-workflow` | 1.0.5 | Stage `.aidd/APPROVALS.md` at every commit step when it has changes. |
| 2026-11-13 | Process | 2.4.1 | Welcome fix only: `/aidd:init` now lists the welcome as step 1 (before any check), the init workflow has its own first `welcome` step, the "don't repeat it" line was replaced, and the pre-init gate explanation was renamed "Pre-init gate intro" so there is only one welcome. No other changes. |
| 2026-11-13 | Process | 2.4.0 | Renamed the process to the AIDD framework: `.aidd/` folder, `.claude/aidd-framework/`, `/aidd:*` commands, `aidd.toml`, `.AIDD-PRE-INIT-GATE.md`; third-party credit lines removed. Process guard reworked to check only the big gates: same step order, `/aidd:plan|apply|unify` gating, approvals, evidence files, test receipts and per-step file edit rules; everyday shell commands (chaining, reads, build/test/install), Git reads and all other tools now allowed at every step; Git changes only at their Git step, never reset/clean/stash/force push; process files read-only from the shell; dangerous commands blocked. Simple approvals: type `approve` (or `approve none/requested/more/phase`); the long `workflow approve …` form still works. Graphify step accepts the first build (`graphify extract .`) and later updates (`graphify update .`); Graphify install commands are blocked. |
| 2026-11-13 | `git-repository-bootstrap` | 1.0.2 | Guard notes updated: Git reads and normal shell syntax allowed; only Git changes are limited to this step. |
| 2026-11-13 | `git-workflow` | 1.0.4 | Guard notes updated: Git reads (including fetch) allowed at every step; force push never allowed; `git check-ref-format` allowed again. |
| 2026-11-12 | Process | 2.2.10 | Later-step fixes found by auditing skills against the process guard: APPLY record file (`{plan}-APPLY.md`), regression and custom-test steps before UNIFY, PR handoff saved as `{NN}-PR-HANDOFF.md`, merge advanced with `-Decision none`, test receipts for pytest/jest/vitest and similar runners, Graphify refresh via `graphify update .` (old form still accepted), regression step label; welcome moved to the top of `/aidd:init` (shown first on every run, no marker file); shell-command rules in `process-policy.md` (one plain command, subfolder options instead of `cd`, file tools instead of shell, "Next" labels are not commands). |
| 2026-11-12 | `git-workflow` | 1.0.3 | Manual PR handoff saves `{NN}-PR-HANDOFF.md` as step evidence. |
| 2026-11-12 | Process | 2.2.9 | Init drafts project details from the approved BRD and architecture; friendly setup-complete screen; plain-language rule for menus, guard blocks, and ready-to-copy approval lines; security output rename; end-user manual; read-only `/aidd:ask` command. |
| 2026-11-12 | `git-repository-bootstrap` | 1.0.1 | Use only plain single Git commands the process guard allows; no `git --version`; plain `git ls-remote origin`. |
| 2026-11-12 | `git-workflow` | 1.0.2 | May edit the root `.gitignore` (Write/Edit tool) at Git steps; the process guard allows it. |
| 2026-11-12 | `git-workflow` | 1.0.1 | Plain single commands; per-step allowed commands listed; branch names validated by `git switch -c` instead of `git check-ref-format`; no fetch at push steps. |
| 2026-11-12 | `phase-security-review` | 2.0.0 | Outputs renamed `issue.md` → `security-issues.md` and `log.md` → `security-log.md` (MAJOR: output paths changed). The process guard accepts both new and old names. |
| 2026-11-09 | Process | 2.2.8 | Skill versioning introduced; all custom skills set to 1.0.0. First-time welcome in `/aidd:init`. |
