---
name: aidd:update
description: Check for a newer AIDD version and update items one at a time, each with the developer's approval
argument-hint:
allowed-tools: [Bash, Read]
---

<objective>
Check the central AIDD repository for a newer version, explain each available update item in plain words, and let the developer decide item by item.

**You only check and explain.** The process guard downloads and copies the official files, makes a backup and records the update, and only after the developer types `approve update <number>` themselves.
</objective>

<process>
The developer may already have seen a one-line "AIDD updates available" notice when Claude started. This command shows the full list.

1. Run the check exactly like this, on its own (no chaining, pipes or redirection):
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/workflow-control.ps1 -Action UpdateCheck`
2. Read the result:
   - **"not set up"**: tell the user update checks are not set up in this template and to ask their AIDD maintainer. Stop.
   - **"Could not reach"** or a missing file or tag: show the reason in plain words (network, Bitbucket sign-in, or a problem in the update repository for the maintainer). Stop. Do not try other ways to download it.
   - **"available for new projects"**: a newer AIDD version exists, but this project has already run `/aidd:init`, so it keeps its AIDD version. Say so in one line ("AIDD <version> is available for new projects; this project stays on <version>."). Then continue with any skill items listed below it.
   - **No numbered list** ("up to date", "already applied", "Nothing to update"): say in one line that everything is up to date. Stop.
   - **A numbered list**: continue. There are two kinds of items:
     - **Process items** (`name (to X.Y.Z, level …)`): part of a new AIDD version. They are listed only before `/aidd:init` (new project).
     - **Skill items** (`name skill 1.0.0 -> 1.0.1 (level …)`): one skill that the maintainer improved on its own. The text after the last dash is the maintainer's note on what changed.
3. For each item, explain in plain words:
   - what changes and what it means for the developer's daily work;
   - **ALLOWED NOW** or **NOT NOW**, and when it can be applied:
     - `anytime`: any time, even in the middle of a phase;
     - `boundary`: only after the current phase is merged, before the next phase starts;
     - `new-projects`: only for a project that has not run `/aidd:init` yet. Existing projects keep their current version of these files.
4. Ask about **one item at a time**, starting with the first allowed item: "Do you want to update **<item>**? If yes, type `approve update <number>`. If no, say skip." Wait for the answer before asking about the next item.
5. After the developer approves, the guard prints the result (updated, backup folder, items still waiting). Show it in one line, then ask about the next allowed item. The guard also updates `.claude/skills/VERSIONS.md` itself (the skill's version, the change history and, once all items of a version are applied, the process version).
6. When done, summarise in one or two lines: what was updated, what was skipped, and what is waiting for a later moment (and when).
7. Updated files show as changes in Git. Tell the user they are committed at the next commit step together with `.aidd/AIDD-UPDATES.md`.

**Rules:**
- Never type or suggest that you will type `approve update <number>` yourself. Only the developer types it.
- Never copy, edit, download or delete AIDD files yourself (`.claude/`, `CLAUDE.md`, `.aidd/AIDD-UPDATES.md`, `.aidd/update-backups/`). The guard does it.
- Never offer a NOT NOW item for approval. Explain when it will be possible instead.
- Never ask for a password or token. If Bitbucket asks the developer to sign in, they do it themselves in the window Git opens.
- If an update item changes this command or the process guard, the new version is used from the next command.
</process>

<success_criteria>
- [ ] The check was run with the guard command
- [ ] Every item was explained in plain words with its level and whether it is allowed now
- [ ] The developer decided each item themselves; nothing was approved by Claude
</success_criteria>
