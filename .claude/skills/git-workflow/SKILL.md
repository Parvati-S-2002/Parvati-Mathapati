---
name: git-workflow
description: Use when creating or switching Git branches, committing changes, pushing branches, or opening pull requests.
metadata:
  version: "1.0.8"
  update_note: "The three record files that change after a phase merge carry onto the next phase branch and are committed at its first commit step."
  update_level: new-projects
---

# Git workflow

Perform only the requested operation. Supplied names, branches, ticket IDs, messages, and remotes take precedence after validation. The caller owns timing.

| Requested operation | Do only this |
|---|---|
| Create branch | fetch the remote, then branch from its latest source ref |
| Commit | stage scoped files and create atomic commit(s) |
| Push | publish the current branch; do not create a commit automatically |
| Open pull request | propose the pushed feature branch into the confirmed target |

Before mutation, verify the repository, branch, worktree, and sanitized remote. Preserve unrelated work; never discard, reset, clean, or stash without authorization. Run network commands non-interactively. If authentication fails, stop and require external configuration. Never request or expose credentials.

## Commands under the AIDD framework guard

In an AIDD project, a process guard checks Git commands that change the repository. Git reads (`git status`, `git log`, `git diff`, `git fetch`, `git rev-parse …`, `git remote -v`, `git branch --show-current`, `git ls-remote`) are allowed at every step, and normal shell syntax (chaining, pipes, `2>&1`) is fine. If the guard blocks a command (`WORKFLOW BLOCKED: …`), read the reason; never work around the guard with another tool or syntax.

Git changes each AIDD step allows:

| AIDD step | Allowed Git commands |
|---|---|
| Base or phase branch | `git switch …`, `git branch …` |
| Commit only | `git add <explicit paths>`, `git commit …` |
| Commit and push | `git add <explicit paths>`, `git commit …`, `git push …` |
| Push only | `git push …` |

Force pushes, `reset`, `clean`, and `stash` are always refused by the guard. Use `git switch -c` (not `git checkout -b`) to create branches.

**`.aidd/APPROVALS.md`:** the process guard adds a row to this file on every human approval. At every commit step, stage it with an explicit path whenever it has changes (`git add .aidd/APPROVALS.md`), so the approval record reaches the remote repository. Never edit it. The merge-approval row is added after the phase's last commit: it carries onto the next phase branch and is committed at that phase's first commit step. Never make a separate commit or pull request only for it.

**AIDD updates:** when the developer has approved AIDD update items (`/aidd:update`), the guard has changed files under `.claude/` (and possibly `CLAUDE.md`) and added rows to `.aidd/AIDD-UPDATES.md`. At the next commit step, stage `.aidd/AIDD-UPDATES.md` and the changed AIDD files with explicit paths (check `git status`), so the whole team gets the same process version. Never stage `.aidd/update-backups/`.

**Project documentation:** at the phase-transition commit, also stage `docs/technical/TECHNICAL-GUIDE.md` and `docs/business/PRODUCT-GUIDE.md` (explicit paths) when they have changes. They are updated and approved at the documentation step just before.

**`.gitignore`:** at every Git step you may edit the project's root `.gitignore` with the Write or Edit tool (not with a shell command). Use it only to exclude files that should never be committed, such as dependencies (`node_modules/`), build output, local environment files (`.env`), or editor files. Never ignore the process's own files (`.aidd/`, `.claude/`, `.brd/`, `docs/`, `design/`, `CLAUDE.md`). Tell the user which lines you added, and commit `.gitignore` with an explicit path.

## Create a branch

For an AIDD next-phase branch, first read `.aidd/FLOW-STATE.md` and follow `.claude/workflows/check-phase-boundary.md`. An eligible pending specialized workflow must activate before branch creation. Before any switch, inspect destination workflow files against the current state as that workflow requires; after switching, reread and reconcile state before continuing. Never discard a pending switch because the destination contains an older snapshot. After a phase merge, `.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder are newer than the destination on purpose; that is not a reason to stop (rule 3). At the new phase's first commit step, stage them with explicit paths.

1. Use the caller's remote and source branch. Default to `origin` only when unambiguous; ask for a missing or ambiguous source. Never infer it from the current branch.
2. Always ask the user to supply or confirm the exact new branch name, even if one appears in the invocation. Never generate one. Validate it with `git check-ref-format --branch <name>` or when creating the branch (`git switch -c` rejects invalid names). If it is invalid, show the error and ask the user for a corrected name; do not rewrite invalid input.
3. Require a clean worktree; stop rather than stashing or carrying changes into the new branch. Exception (next-phase branch after a confirmed PR merge): the process record files `.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the merged phase's `{NN}-PR-HANDOFF.md` in its phase folder change after the phase's last commit, so they are expected. They carry onto the new branch and are staged at the new phase's first commit step. Any other change still stops. Never stash, reset, clean or delete them, and never commit them on the merged phase branch.
4. Run `git fetch <remote>`. Do not switch to, pull, merge, reset, rebase, commit on, or push the local source branch.
5. Verify `<remote>/<source-branch>` exists and the proposed branch does not exist locally or remotely. If it exists, report it and ask whether to switch; never overwrite it.
6. Create directly from the latest remote source without tracking the source branch:

   ```bash
   git switch --no-track -c <confirmed-branch-name> <remote>/<source-branch>
   ```

7. Verify the branch and that its starting commit equals `<remote>/<source-branch>`. The first push may establish the feature branch's upstream.

## Commit

Before committing, read [references/commit-standards.md](references/commit-standards.md) and follow it completely.

## Push

Verify branch and remote. Refuse to push a declared source, integration, default, or protected branch without explicit authorization. With no upstream, use `git push -u <remote> <current-branch>`. A push request never authorizes an automatic commit. If rejected, show the rejection message and stop (you may run `git fetch` and `git status` to explain why). Ask the user how to proceed. Force pushes are never allowed in an AIDD project; the developer resolves a rejected push outside this process or through a new commit.

## Manual PR handoff (AIDD phase end)

In an AIDD project the pull request is raised by the developer, not by you. At the `pr_handoff` step, print the copy-paste block the `.aidd/SPECIAL-FLOWS.md` "Manual PR handoff" row describes, **and save the same block** to `.aidd/phases/{NN}-{phase-name}/{NN}-PR-HANDOFF.md` — the process guard requires that file as the evidence for this step. Then advance with `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Advance -Evidence .aidd/phases/{NN}-{phase-name}/{NN}-PR-HANDOFF.md`. Do not create the pull request yourself.

## Open a pull request

Only when requested, verify the feature branch is pushed and confirm an ambiguous target. Create the pull request from the feature branch into the source/integration branch using available provider tooling. Include a change summary and verification evidence. Never merge, approve, or delete branches. If tooling is unavailable, report the required source and target and stop.

## Common mistakes

- Generating a branch name instead of asking.
- Updating a local source branch instead of branching from the fetched remote ref.
- Combining unrelated outcomes or staging the entire worktree.
- Inventing a ticket, auto-committing during push, or modifying/merging a protected branch.
