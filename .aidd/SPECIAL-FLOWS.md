# Specialized Flows

**Project:** GC Swift Refund Workflow Enhancement
**Created:** 2026-12-04
**Last Updated:** 2026-12-04

---

## Project-Level Dependencies

Skills and commands that apply to this project's work.

| Work Type | Skill/Command | Priority | When Required | Notes |
|-----------|---------------|----------|---------------|-------|
| Final business requirements | /generate-brd | required | During /aidd:init preparation | Verify the final BRD under `.brd/` (legacy `docs/requirements/` remains accepted), or run the skill and record its exact output path |
| Approved application architecture | /design-application-architecture | required | During /aidd:init preparation, after the final BRD | Verify `docs/architecture/<project>/architecture.md`, or run the skill with the BRD path through `APPROVE ARCHITECTURE` |
| UI design and prototype | /ui-design | optional | During pre-init preparation | Verify `design/approvals.json`, run the skill, or explicitly record `skipped` in `.AIDD-PRE-INIT-GATE.md` |
| Git repository bootstrap: local Git repository, commit-author identity and remote origin for first-time AIDD or development work | /git-repository-bootstrap | required | After the pre-bootstrap skill gate (first Git step; before the base branch and /superpowers:brainstorming) | Use whenever the local repository, commit-author identity or remote origin may be missing or unverified. Run once per project |
| Git branch creation (branch creation only) | /git-workflow | required | After /git-repository-bootstrap, which itself follows /aidd:init, to create the project's base branch (the only worktree changes are the untracked /aidd:init output, which carries onto the new branch) | Follow the Branch Creation Rules below. Proposed name `{{repoName}}-{{user.name}}`: ask the user to confirm it or give a different name, and never create the branch without that answer. Ask the user for the source branch (for example the remote's default branch); it must already exist on the remote. `repoName` is the last path segment of the `origin` fetch URL shown by `git remote -v` (for `git@<host>:companyname/reponame (fetch)`, e.g. on github.com, bitbucket.org or gitlab.com, it is `reponame`; drop a trailing `.git` if present). `user.name` is the value of `git config user.name`. Create the branch only: no commit, push or pull request. If there is no `origin` remote, or `user.name` is empty or the proposed name fails `git check-ref-format --branch` (such as a name with spaces), do not rewrite it: stop and ask the user |
| Git commit and push of the init output (commit and push only) | /git-workflow | required | After the base branch is created (the order is /aidd:init, /git-repository-bootstrap, base branch, then this commit), on the base branch, before any phase branch is created | Commit the files /aidd:init created or changed (staged by explicit path, following the git-workflow skill's commit standards), then push the base branch `{{repoName}}-{{user.name}}` to `origin`, so the worktree is clean and `origin/{{repoName}}-{{user.name}}` holds the init output before the first phase branch is created from it. This row is explicit authorization to push the base branch, even though it is the PR target. First confirm the current branch is the base branch; if not, stop and ask. Commit and push only: no branch creation or switching, never force-push, no pull request. If there is nothing to commit, skip the commit and the push |
| Project discovery and design | /superpowers:brainstorming | required | After the initialization commit and push succeeds; before the approved-design commit/push gate and the first phase branch | Use only this Superpowers skill, produce the approved design and AIDD Planning Handoff, obtain explicit approval, then proceed to DESIGN_COMMIT_PUSH |
| Commit and push the approved design | /git-workflow | required | DESIGN_COMMIT_PUSH: after design approval and before the first phase branch | On the verified base branch, stage only the approved design and planning-handoff files using explicit paths. Commit and push the base branch to origin; this row explicitly authorizes that base-branch push. Require fresh commit and push evidence, verify publication and a clean worktree, then complete design_committed_and_pushed. No phase-branch creation or carrying dirty design files during this gate |
| Git branch per phase (branch creation only) | /git-workflow | required | Before the first /aidd:plan of each phase (once per phase, not per plan or sub-phase) | Follow the Branch Creation Rules below. Ask the user for the exact branch name (never generated). The source branch is the base branch `{{repoName}}-{{user.name}}`: run `git fetch <remote>` first and create the phase branch from `<remote>/{{repoName}}-{{user.name}}`, which holds the earlier phases' code once their manual PRs are merged. Confirm that source with the user; if the previous phase's PR has not been merged into it yet, say so and ask before continuing. Create the branch and switch to it, so all code for the phase is written on it. No commit, push or pull request |
| Feature implementation, bug fixes, refactoring, and behavior changes | /superpowers:test-driven-development | required | During /aidd:apply, before writing production code | Follow RED-GREEN-REFACTOR. Do not invoke other Superpowers skills. Exceptions require explicit user approval |
| Code review of implementation quality (architecture, structure, readability, error handling, data/API compatibility, performance, cleanliness) | /phase-code-review | required | Immediately after each sub-phase /aidd:unify, once its `*-SUMMARY.md` exists; before that sub-phase's commit and before the next /aidd:plan. Pass the phase ID, e.g. `/phase-code-review 03` | Writes or appends `{NN}-code-review.md` and waits for user approval before any fixes. Run before /phase-security-review and /graphify on the last plan of a phase. After any approved fix, re-check the affected findings, run the full suite and append a new Cycle to the test log. The review must be resolved before the sub-phase commit |
| Git commit per sub-phase (commit only) | /git-workflow | required | After each sub-phase has completed /aidd:unify, /phase-code-review, any approved fixes and the required full regression pass | Commit the sub-phase implementation, tests, `*-SUMMARY.md`, test-log cycle and code-review artifacts on the current phase branch. First confirm you are on the phase branch (not the base branch); if not, stop and ask. Follow only the git-workflow skill's commit standards (`references/commit-standards.md`: `<type>: <summary>`, explicit file paths, never `git add .`); do not use AIDD's `feat({phase}): ...` style. Commit only: no push, no pull request, no branch creation or switching |
| Phase security review | /phase-security-review | required | After the final plan has been unified, code-reviewed, fixed, retested and committed; before Graphify and the AIDD phase transition | Writes `security-issues.md` in the phase folder, then asks which findings to fix. Creates `security-log.md` only after approved fixes are implemented. Approved fixes must pass the full suite before the phase-end security commit |
| Git commit of phase security results (commit only) | /git-workflow | required | After /phase-security-review, its user decision, any approved fixes and the required full regression pass; before Graphify | Commit `security-issues.md`, `security-log.md` when created, approved security fixes, tests and the latest test-log cycle using explicit paths. If the security review produces no tracked changes, record the gate as satisfied and do not create an empty commit. Commit only: no push, pull request, branch creation or switching |
| Refresh codebase knowledge graph at phase completion | Graphify CLI: `graphify extract .` for the first build (no `graphify-out/graph.json` yet; add `--code-only` when no AI key is set), otherwise `graphify update .` (older Graphify versions: `graphify . --update`) | required | After the phase security review and phase-security commit gate; before the AIDD phase transition (not per sub-phase or plan) | Run once per phase, not after each plan. A gap is logged if it is skipped before the phase transition |
| Git commit of Graphify output (commit only, when needed) | /git-workflow | required | Immediately after the Graphify refresh (`graphify update .`) and before the AIDD phase transition, only when Graphify creates tracked changes | Commit only the Graphify-generated tracked changes using explicit paths. If Graphify creates no tracked changes, record the gate as satisfied and do not create an empty commit. No push, pull request, branch creation or switching |
| Project documentation (technical + product guide) | /generate-documentation | required | After the Graphify commit gate and before the AIDD phase transition; needs human approval | Update `docs/technical/TECHNICAL-GUIDE.md` and `docs/business/PRODUCT-GUIDE.md` (same two files every phase, with a per-phase history entry). The developer reviews both and types `approve`. Both files are committed with the phase-transition commit |
| Git push per phase (push only) | /git-workflow | required | After the final sub-phase commit, phase-security review and commit gate, Graphify and Graphify commit gate, and the AIDD phase transition have all completed. Once per phase, never after an individual sub-phase | Push the phase branch only, to `origin`. First confirm you are on the phase branch (not the base branch) and that everything for the phase is committed; if not, stop and ask. Never force-push, never push any other branch, and do not open a pull request, create, switch or merge branches |
| Manual PR handoff (message only, no PR is created; the same block is saved as `{NN}-PR-HANDOFF.md` in the phase folder) | /git-workflow | required | Very last step of each phase, right after the phase push succeeds | Tell the developer to raise the pull request manually and print a copy-paste block with: **Title** (the git-workflow commit-standards form `<type>: <summary>`, e.g. `feat: add <what the phase delivered>`), **Description** (what the phase built from its `*-SUMMARY.md` files, latest full-suite result, `/phase-code-review` verdict, `/phase-security-review` findings and status), **Source branch** (the phase branch just pushed) and **Destination branch** (the base branch `{{repoName}}-{{user.name}}` until the PR target is configured). Never create the PR yourself, by CLI, API or browser |

**Priority Legend:**
- `required` - Gap documented if not invoked during UNIFY
- `optional` - Informational only, no gap logged

---

## Authoritative Sequential Order

The workflow is fail-closed: an out-of-order modifying action is blocked and leaves the current step unchanged. A current step may create or update only its expected artifacts; file creation or editing does not itself authorize a later step. Only successful validation of the current step advances the workflow.

1. **Project initialization:** `/aidd:init` preparation → required `/generate-brd` → required `/design-application-architecture` → optional `/ui-design` or explicit skip → validated pre-init gate → AIDD state/runtime creation → `/git-repository-bootstrap` → base-branch creation → initialization commit and push → `/superpowers:brainstorming` and approved design → DESIGN_COMMIT_PUSH on the base branch → first phase-branch creation from the updated remote base.
2. **Every plan/sub-phase:** `/aidd:plan` → `/aidd:apply` with TDD → full regression → user custom-test decision → requested custom tests and final regression → `/aidd:unify` → `/phase-code-review` → approved fixes, review re-check and regression → sub-phase commit.
3. **Plan loop:** after the sub-phase commit, return to `/aidd:plan` when another plan remains; otherwise enter the phase-end sequence.
4. **Phase end:** `/phase-security-review` → approved security fixes and regression → phase-security commit gate → Graphify refresh (`graphify extract .` first time, then `graphify update .`) → Graphify commit gate → project documentation (`/generate-documentation`, approved) → AIDD phase transition → phase push → manual PR handoff → human PR merge.
5. **Phase loop:** after phase completion, after PR merge confirmation, and before next-phase branching or planning, read FLOW-STATE again and follow `.claude/workflows/check-phase-boundary.md`. An eligible pending switch takes priority over the next phase. Do not offer next-phase planning until this check authorizes normal continuation.

### Required Phase Boundary Check

Read and reconcile `.aidd/STATE.md` and `.aidd/FLOW-STATE.md` at each phase boundary. Before merge, finish the remaining normal gates while preserving Pending Switch. Immediately after human PR merge confirmation, activate any eligible pending workflow before creating or switching branches or writing the next phase plan. Generic yes or continue must rerun this check.

Commit phase-transition bookkeeping and pending-switch state before the final phase push and PR merge. Record push and merge success only after evidence exists. The record files that change after the phase's last commit (`.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder) are not committed on the merged phase branch: they carry onto the next phase branch and are committed at its first commit step (Branch Creation Rules, rule 3). Never commit on an already merged phase branch, and never assume an old phase branch's post-merge commits exist in the base. Inspect destination workflow files before switching and reconcile again afterward. Stop if an older snapshot would lose a pending request, handoff or evidence. Do not silently reset, overwrite or discard state.

---

## Workflow Profiles

### Normal

`normal` is the default production profile. It inherits the AIDD loop and every project-level dependency above. Its detailed sequence is stored in `.aidd/NORMAL-FLOW.md`.

### CR Test

`cr-test` is a small proof workflow. It inherits the AIDD PLAN/APPLY/UNIFY core only. It does not inherit the normal profile's Git, SonarQube, code-review, security-review, Graphify, transition, push, or pull-request work. Its detailed sequence is stored in `.aidd/CR-TEST-FLOW.md`.

## Markdown Workflow State

This file defines static policy. `.aidd/FLOW-STATE.md` records the current active workflow, a pending switch, suspended workflow, evidenced steps, reconciliation result, and exactly one next action.

Before routing work, read `.aidd/STATE.md`, `.aidd/FLOW-STATE.md`, this file, and the active profile. Advance only after the current step's Markdown evidence exists. Re-running a completed step must reuse the evidence without duplicating it.

## CR Test Extensions

| Order | Skill | Position | Required evidence |
|---|---|---|---|
| 1 | `/dummy1` | Before AIDD APPLY | `.aidd/test-artifacts/{workflow-id}-before-aidd-apply.md` |
| 2 | `/dummy2` | After successful AIDD APPLY | `.aidd/test-artifacts/{workflow-id}-after-aidd-apply.md` |

### Pending Switch and Safe Boundary

`/cr-test` records one pending switch while normal work continues. Activate it only after the current phase pull request is confirmed merged, AIDD is between phases, and the next phase has not started. Write a normal-workflow handoff, suspend normal, and activate CR test. CR test changes Markdown state and evidence only; it performs no Git operation. After CR test UNIFY, restore normal from the handoff.

---

## Branch Creation Rules

These apply to both `/git-workflow` branch-creation rows (after `/aidd:init`, and before each phase). For a phase branch the source is the base branch `{{repoName}}-{{user.name}}` on the remote, refreshed by the fetch in rule 4. It contains the earlier phases' code once their manual PRs are merged into it.

1. Use the caller's remote and source branch. Default to `origin` only when unambiguous; ask for a missing or ambiguous source. Never infer it from the current branch.
2. Always ask the user to supply or confirm the exact new branch name, even if one appears in the invocation. Never generate one. Validate it with `git check-ref-format --branch`; do not rewrite invalid input.
3. Require a clean worktree; stop rather than stashing or carrying changes into the new branch. Exception: when creating the base branch right after /aidd:init, the untracked `.aidd/` init output is expected and carries onto the new branch; any other change still stops. Second exception (next-phase branch after a confirmed PR merge): the process record files `.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder change after the phase's last commit, so they are expected. They carry onto the new branch and are staged at the new phase's first commit step. Any other change still stops. Never stash, reset, clean or delete them, and never commit them on the merged phase branch.
4. Run `git fetch <remote>`. Do not switch to, pull, merge, reset, rebase, commit on, or push the local source branch.
5. Verify `<remote>/<source-branch>` exists and the proposed branch does not exist locally or remotely. If it exists, report it and ask whether to switch; never overwrite it.

---

## Phase Overrides

Skills needed for specific phases beyond project-level defaults.

| Phase | Additional Skills | Notes |
|-------|-------------------|-------|
| - | - | None configured |

---

## Templates & Assets

Reference templates, assets, or external resources for this project.

| Asset Type | Location | When Used |
|------------|----------|-----------|
| UI design specification and logo | design.md, docs/brand/generali-central-logo.svg | `/ui-design` was explicitly skipped. Read before /aidd:plan and during /aidd:apply for any UI work: all screens follow design.md (plain CSS custom properties, desktop-first, WCAG 2.1 AA) and use this logo |
| Superpowers design spec | docs/superpowers/specs/* | Read before /aidd:plan — contains the design output produced by /superpowers:brainstorming |
| Phase test log | .aidd/phases/{NN}-{phase-name}/{NN}-test-log.md | After each plan completes with all tasks DONE/PASS, run the full test suite and append the result as the next sequential Cycle. If it fails, fix the issue, rerun, and append another Cycle until it passes. Then, after EVERY plan (every sub-phase, not only the last plan of the phase), first show the user a summary of the tests written in that plan (files, test counts, what each covers, and the regression result), then ask whether they want custom tests for that plan; if requested, write and run them, fix failures until they pass, then rerun the full suite. Do not report APPLY COMPLETE or run UNIFY for the plan until the user has answered and any custom tests and the final regression pass. See .claude/aidd-framework/references/test-log-extension.md and the Extensions section of apply-phase.md |
| Security review report | .aidd/phases/{phase}/security-issues.md | Written by /phase-security-review after the phase SUMMARY exists; findings await user decision on which to fix |
| Security fix log | .aidd/phases/{phase}/security-log.md | Written by /phase-security-review only after at least one approved fix is implemented |

---

## Verification Checklist

During UNIFY, confirm:
- [ ] Required skills were invoked for matching work types
- [ ] Gaps documented in STATE.md Deviations section
- [ ] Patterns updated if intentional deviation is now standard

### Skill Audit Template

Use this during UNIFY to track invocations:

| Expected Skill | Invoked? | Gap? | Notes |
|----------------|----------|------|-------|
| /generate-brd | ○ | - | Required before Git bootstrap; verify final artifact |
| /design-application-architecture | ○ | - | Required after BRD and before Git bootstrap; verify approved architecture.md |
| /ui-design | ○ or skipped | - | Optional, but the completed-or-skipped decision is mandatory |
| /git-repository-bootstrap | ○ | - | Run after `.aidd/PRE-BOOTSTRAP-GATE.md` validates, once per project |
| /git-workflow (base branch) | ○ | - | Run after /git-repository-bootstrap (itself after /aidd:init), branch creation only |
| /git-workflow (init commit and push) | ○ | - | Run after the base branch is created (which follows /aidd:init and /git-repository-bootstrap), on the base branch, commit and push only |
| /superpowers:brainstorming | ○ | - | - |
| /git-workflow (approved-design commit and push) | ○ | - | DESIGN_COMMIT_PUSH: commit approved design/handoff files and push the base branch before creating the first phase branch |
| /git-workflow (phase branch) | ○ | - | Run before the first /aidd:plan of each phase, branch name asked from the user |
| /superpowers:test-driven-development | ○ | - | - |
| /phase-code-review | ○ | - | Run after each sub-phase unify; resolve approved fixes and pass regression before commit |
| /git-workflow (sub-phase commit) | ○ | - | Run after code review is resolved, commit only, on the phase branch |
| /phase-security-review | ○ | - | Run after the final sub-phase commit and before Graphify |
| /git-workflow (phase-security commit) | ○ | - | Commit security reports, approved fixes, tests and test log before Graphify; skip an empty commit |
| `graphify extract .` (first build) or `graphify update .` | ○ | - | Run after the security commit gate and before phase transition |
| /git-workflow (Graphify commit) | ○ | - | Commit tracked Graphify output before phase transition; skip an empty commit |
| /generate-documentation | ○ | - | Run after the Graphify commit gate and before phase transition; update both guides and get approval |
| AIDD phase transition checkpoint | ○ | - | Run only after all phase-end review, test and commit gates pass; commit the two documentation files with the transition commit |
| /git-workflow (phase push) | ○ | - | Run after phase transition and all phase-end gates, push the phase branch only |
| /git-workflow (PR handoff) | ○ | - | Very last step of each phase: copy-paste title, description, source and destination branch for a manual PR |

---

## Amendment History

| Date | Change | Reason |
|------|--------|--------|
| 2026-12-04 | Made plan and phase transitions explicitly sequential; moved code review before sub-phase commit and added phase-end commit gates | Prevent skipped or conflicting workflow transitions |
| 2026-12-04 | Copied from aidd-starter-template | Standard team setup |

---

*Copy this file to `.aidd/SPECIAL-FLOWS.md` after `/aidd:init`, and replace `GC Swift Refund Workflow Enhancement` / `2026-12-04`.*
*Leave `{{repoName}}` and `{{user.name}}` exactly as written: the git skills resolve them at run time.*
*The /git-repository-bootstrap and base-branch /git-workflow rows run right after `/aidd:init`, so by then this copy already exists.*
*Reference: @references/specialized-workflow-integration.md*
