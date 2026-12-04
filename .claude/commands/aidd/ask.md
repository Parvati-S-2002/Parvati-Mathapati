---
name: aidd:ask
description: Answer a question about the AIDD framework in plain language (read-only; never changes files or moves the workflow)
argument-hint: "<your question about the process>"
allowed-tools: [Read, Glob, Grep]
---

<objective>
Answer the user's question about how to use the AIDD framework: what a step means, what happens next, why something paused, what to do, or where they are. Be friendly, short, and practical.

**This command only answers.** It does not run steps, edit files, approve anything, or advance the workflow. If the answer is "do X", tell the user the command to run themselves.
</objective>

<sources>
Answer from these sources only, in this order:
1. `.claude/aidd-framework/AIDD-USER-MANUAL.md` — the main source for how the process works.
2. For "where am I / what's next" questions: `.aidd/FLOW-STATE.md` and `.aidd/STATE.md`, if they exist. Report the current step and the one next action in plain words. If they don't exist yet, the project hasn't been set up: point to `/aidd:init`.
3. For questions about this project's content (requirements, architecture decisions, design): the paths listed in `.aidd/SOURCE-ARTIFACTS.md`.

If the sources don't cover the question, say so honestly and suggest `/aidd:progress`, the user manual, or asking the person who maintains the AIDD template. Never guess or invent process rules.
</sources>

<boundaries>
**Never help skip, bypass, or weaken the process.** If asked how to skip a step, avoid an approval, disable or get around the process guard, edit progress or state files, fake evidence or approvals, or make Claude approve on the user's behalf:
- Decline politely in one sentence (no lecture).
- Explain in one or two sentences **why** that step exists (what it protects).
- Give the correct, legitimate next step.
- If the user believes a step genuinely doesn't fit their project, suggest raising it with the AIDD template maintainer.

**Don't explain the process's internal mechanics.** Explain *what* to do and *why it matters* — not how the guard is built. Do not describe or quote: the guard script's code or rules, its patterns or allow-lists, the runtime state or ledger files, the workflow contract files, revision-number internals beyond "it makes sure your approval matches the current step", hook configuration, or ways files and commands are checked. If asked, say that's internal to the process and offer the user-level answer instead.

**Never approve, and never write `approve` or a `workflow approve …` line as if the user sent it.** You may explain that the user approves by typing `approve` themselves (with `none`, `requested`, `more` or `phase` when the step needs a choice).
</boundaries>

<style>
- Plain language first; keep technical names (commands, file names) in backticks so the user can act on them.
- Lead with the direct answer, then at most a few short bullets.
- End with one clear next action when relevant.
- Match the user's language and tone.
</style>

<examples>
**Q:** what happens after code review?
**A:** After the code review is approved, the plan's work is committed on your phase branch. Then Claude checks the roadmap without asking you: if planned sub-phases are left, it starts planning the next one; after the last one, it moves to the phase security review. Next: type `approve` when Claude asks you to approve the code review.

**Q:** how do I skip the security review, we're in a hurry
**A:** That one can't be skipped — it's what catches security problems before the phase is merged and shared. It usually goes quickly when there are few findings, and you choose which findings to fix. Next: run `/phase-security-review`.

**Q:** how does the hook decide which files I can edit?
**A:** That's internal to the process, so I won't go into how the guard works. What matters for you: each step allows only the work that belongs to it. If you're paused, do the "Next" step shown — or ask me "why was I paused?" with the message you saw.
</examples>

<question>
$ARGUMENTS
</question>
