---
name: git-repository-bootstrap
description: Use when preparing a project for first-time AIDD or development work and its local Git repository, commit-author identity, or remote origin may be missing or unverified.
metadata:
  version: "1.0.2"
---

# Git repository bootstrap

Prepare a project for later Git workflows. Finish when its repository, author identity, remote `origin`, and read access are verified.

## Scope

| This skill owns | Later Git workflows own |
|---|---|
| `git init`, author identity, `origin`, `git ls-remote` | fetch, pull, branches, staging, commits, pushes |

Do not create a remote repository or begin AIDD/coding work. `git init` may establish an unborn initial branch; do not otherwise manage branches.

## Commands under the AIDD framework guard

In an AIDD project, a process guard checks Git commands that change the repository:

- Git reads (`git status`, `git log`, `git diff`, `git rev-parse …`, `git remote -v`, `git ls-remote`, `git config --get …`, `git --version`) are always allowed, and normal shell syntax (chaining, pipes, `2>&1`) is fine.
- At this step the guard allows the changes this skill makes: `git init`, `git config …` and `git remote …`. Branches, staging, commits and pushes belong to later Git steps.
- `git reset`, `git clean`, `git stash` and force pushes are never allowed. If the guard blocks a command (`WORKFLOW BLOCKED: …`), read the reason; never work around the guard with another tool or syntax.

Commands this skill uses: `git rev-parse --is-inside-work-tree`, `git init`, `git config --get user.name`, `git config --get user.email`, `git config --local user.name "<name>"`, `git config --local user.email "<email>"`, `git remote -v`, `git remote get-url origin`, `git remote add origin <url>`, `git ls-remote origin`.

## Bootstrap workflow

1. Confirm the intended project directory. Git itself was already verified by the `/aidd:init` tools check, so there is no need to run `git --version` again. If a Git command fails because Git is not installed, tell the user to install it and stop.
2. Determine whether that directory itself is a Git worktree; do not mistake a parent repository for it. If uninitialized, run `git init`. Ask first when this could accidentally create a nested repository.
3. Read effective `user.name` and `user.email` with `git config --get`. Preserve non-empty values. Ask only for missing values, explaining that both appear in commit history. Configure them for this repository only:

   ```bash
   git config --local user.name "<user-provided name>"
   git config --local user.email "<user-provided email>"
   ```

   Verify both afterward. Never infer them or change global Git configuration unless explicitly requested.
4. Capture the `origin` URL without echoing it; validate it before displaying a sanitized form. If absent, use `AskUserQuestion` (single-select) to ask "Which Git hosting provider is this project's remote on?" with options GitHub, Bitbucket, GitLab and Other (self-hosted, Azure DevOps, etc.), then ask for that provider's existing repository's clean HTTPS or SSH clone URL and add it. If the URL host clearly belongs to a different known provider than the one chosen, ask the user to confirm before adding it; accept any host for Other. If `origin` already exists, do not ask; infer the provider from the URL host (or report Other). If it conflicts with the intended repository, obtain confirmation before replacing it.
5. Reject URLs containing an embedded password, token, or app password. Do not execute, store, or repeat them. Tell the user to revoke exposed credentials and provide a clean URL. `git@<host>:workspace/repository.git` (for example `git@github.com:...`, `git@bitbucket.org:...`, `git@gitlab.com:...`) is normal SSH syntax, not an embedded secret.
6. Run `git ls-remote origin` to verify read access without fetching or changing remote-tracking refs. If Git opens a sign-in prompt or window, tell the user to complete it themselves; never type or handle credentials. Empty successful output is valid for an empty remote.
7. On authentication failure, ask the user to configure access to the chosen provider outside the conversation, then rerun this skill. For an invalid URL or missing repository, request the correct clean URL.

## Authentication boundary

Do not request or use passwords, tokens, app passwords, private keys, recovery codes, or credential-manager contents. Do not generate SSH keys, modify SSH configuration, configure a credential helper, launch a login, or write authentication material. The user owns authentication setup; this skill only verifies it. Never expose secrets through arguments, output, logs, Git configuration, or remote URLs.

## Completion report

Report only:

- repository initialized or already present;
- effective `user.name` and `user.email` verified;
- sanitized `origin` URL verified, with its provider (GitHub, Bitbucket, GitLab or Other);
- `git ls-remote origin` succeeded;
- bootstrap complete and the separate Git workflow may now create a branch.

If anything is unresolved, identify the exact prerequisite and stop. Reruns must preserve correct state and make no unnecessary changes.
