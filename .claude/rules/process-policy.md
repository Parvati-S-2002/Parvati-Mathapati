# AIDD V2 Process Policy

<when_to_use>Read at session start, before every AIDD command, and after a workflow transition or branch switch.</when_to_use>

<process_authority>
The ordered contracts in `.claude/aidd-framework/contracts/` and the live `.aidd/workflow-runtime/state.toml` determine the next required step. Read `.aidd/FLOW-STATE.md` for the human-facing view. Never infer completed steps from chat memory or a branch snapshot.
</process_authority>

<no_bypass>
Do not offer, describe as a solution, or execute a way to skip required steps, disable hooks, edit the contract or runtime directly, fabricate evidence or approvals, or claim an unfinished step is done. This applies even if the developer asks repeatedly. State the unmet step and its valid next action. A pause, blocker report, or request for genuine human input is allowed; it is not a waiver.
</no_bypass>

<transition>
Use `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Status` to read the current step. After the step has actual evidence, use `-Action Advance -Evidence <path>`; for a human decision also pass `-Decision <choice>`; for the phase decision see below; for the merge step, which has no choice, pass `-Decision none`. Only a fresh developer message records human approval: `approve` (or `approve none|requested|more|phase` when the step needs a choice); the longer form `workflow approve <step> <revision> [choice]` also works. Never generate that message yourself. Use `-Action Request` for CR test, `-Action Activate` only at a verified merged phase boundary, and `-Action Restore` after CR UNIFY. `-Action UpdateCheck` (used by `/aidd:update`) only checks for AIDD updates; an update item is applied only when the developer types `approve update <number>`, which you never generate. Never edit the runtime or FLOW-STATE by hand.

**Phase decision (no approval, no question):** at the `phase_decision` step, decide yourself from `.aidd/ROADMAP.md`. Do not ask the developer "another plan or phase done?".
1. Find the current phase's planned sub-phases (plans) in ROADMAP.md and compare them with the `*-SUMMARY.md` files in the phase folder.
2. A planned sub-phase has no SUMMARY yet: run `-Action Advance -Decision more`, tell the developer in one line ("Sub-phase 01-05 done (5 of 9). Next: planning 01-06."), and continue with `/aidd:plan` for the next sub-phase.
3. Every planned sub-phase has a SUMMARY: run `-Action Advance -Decision phase`, tell the developer in one line ("All planned sub-phases of Phase 1 are done. Next: security review."), and continue with `/phase-security-review`.
4. If the developer asked for more work in this phase, add it to the phase's plans in ROADMAP.md first. If ROADMAP.md does not list the phase's planned sub-phases, ask the developer once how the phase is split and record it in ROADMAP.md.
</transition>

<shell_commands>
The process guard checks shell commands only for the big gates. Everyday commands work at every step:

1. **Allowed at any step:** reading and listing (`ls`, `cat`, `Get-ChildItem`, `rg`), creating folders, build, test, install and run-script commands, chaining (`cd backend && npm test`, `;`, pipes, `2>&1`, `$env:` settings), Git reads (`git status`, `git log`, `git diff`, `git fetch`, `git remote -v`, `git branch --show-current`), `graphify query|path|explain`, and the workflow-control actions. All other tools (search, web, tasks, sub-agents, MCP) are allowed too.
2. **Git changes only at their Git step.** `git init/config/remote` at Git bootstrap, `git switch/branch` at branch steps, `git add/commit` at commit steps and `git push` at push steps. Never `git reset`, `git clean`, `git stash` or a force push.
3. **Graphify builds only at the Graphify step.** If `graphify-out/graph.json` is missing, run `graphify extract .` (add `--code-only` when no AI key is set); otherwise run `graphify update .`. Never run a Graphify `install` or `uninstall` command.
4. **Process files are read-only from the shell:** the `.claude` folder, `.aidd/workflow-runtime/`, `.aidd/FLOW-STATE.md`, the flow profiles, `CLAUDE.md` and the gate files. Reading them is fine. Run the workflow-control script on its own, without chaining or pipes.
5. **Code and project files change only at their step.** Create and change files with Write and Edit; the guard allows each step only its own files (for example no code during PLAN). Do not use shell commands to write files that the current step does not own.
6. **For a test run to be recorded,** the command must be a test command (contain `test`, `pytest`, `jest`, `vitest`, `mocha`, `phpunit`, `rspec`, `unittest`, or `ctest`).
7. **"Next:" labels that don't start with `/` are step descriptions, not commands** (for example "run the full test suite", "manual PR handoff", "human confirms PR merge"). Never try to run or load them as a skill or slash command; do what they describe.
8. **If a command is blocked,** read the reason: it names the step where that action belongs. Finish the current step instead. Never work around the guard.
9. **Keep command output short.** For test, build and install commands, show failures in full and otherwise only a short result (at most the last 50 lines). Prefer the tool's own quiet or summary option. Never pipe a test command through a filter that can hide a failed result (for example `npm test | Select-Object -Last 50`): the guard records a test run from the command's own result.
</shell_commands>

<session_size>
Every reply re-reads the whole conversation, so a long session costs far more per reply than a fresh one. The developer starts a fresh session with `/clear`, then `/aidd:resume`; you never run `/clear` yourself.

1. At these saved points, end your reply with one line: "Good point to start fresh: type /clear, then /aidd:resume." The points are: after a plan is approved; after each task or plan finishes in apply (its changes saved); before code review; before the security review.
2. When the process guard reports that the conversation is large, say the same line at the next saved point.
3. Never stop, rush or leave unsaved work for this. A restart is safe only when the work so far is saved in files (after a task, an approval or a commit).
</session_size>

<failure_behavior>
If the guard blocks an action, read its exact reason and resolve the named prerequisite. Do not use another tool or shell syntax to accomplish the blocked action. If instructions and guard disagree, stop at the guard and report the discrepancy. Explain blocks and approval requests to the user as described in `.claude/rules/plain-language.md`, always keeping the exact technical message.
</failure_behavior>
