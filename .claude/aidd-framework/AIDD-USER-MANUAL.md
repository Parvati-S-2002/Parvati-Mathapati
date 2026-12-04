# AIDD Framework — User Manual

**Process version:** 2.4.12
**Who this is for:** developers and team members who build projects with Claude using the AIDD framework.
**Need a quick answer?** Type `/aidd:ask <your question>` in Claude Code at any time.

---

## Contents

1. [What AIDD is](#1-what-aidd-is)
2. [The journey at a glance](#2-the-journey-at-a-glance)
3. [Before you start](#3-before-you-start)
4. [Set up a project folder](#4-set-up-a-project-folder)
5. [Start: `/aidd:init`](#5-start-aiddinit)
6. [Step 1 — Business requirements (BRD)](#6-step-1--business-requirements-brd)
7. [Step 2 — Application architecture](#7-step-2--application-architecture)
8. [Step 3 — UI design (optional)](#8-step-3--ui-design-optional)
9. [Project details and setup complete](#9-project-details-and-setup-complete)
10. [Git setup](#10-git-setup)
11. [Project design](#11-project-design)
12. [Building a phase](#12-building-a-phase)
13. [Finishing a phase](#13-finishing-a-phase)
14. [Approvals — how to say "yes"](#14-approvals--how-to-say-yes)
15. [When the process pauses you](#15-when-the-process-pauses-you)
16. [Getting help](#16-getting-help)
17. [Coming back later](#17-coming-back-later)
18. [Common problems and fixes](#18-common-problems-and-fixes)
19. [Files you should and shouldn't touch](#19-files-you-should-and-shouldnt-touch)
20. [Daily checklist](#20-daily-checklist)
21. [Command reference](#21-command-reference)
22. [Glossary](#22-glossary)
23. [Frequently asked questions](#23-frequently-asked-questions)
24. [Golden rules](#24-golden-rules)

---

## 1. What AIDD is

AIDD is a step-by-step way to build software with Claude so that nothing important is skipped. Instead of "just prompting", every project follows the same path:

- **Clear requirements first** — a Business Requirements Document (BRD) written with you.
- **Architecture decided up front** — technologies and structure agreed before any code.
- **Small, planned pieces of work** — each one planned, built test-first, checked, and recorded.
- **Built-in reviews** — code review after every plan and a security review at the end of every phase.
- **Safe Git habits** — controlled branches, commits, and pull requests.
- **Nothing lost between sessions** — progress is saved in files, so you (or a teammate) can continue any time.

A **process guard** runs in the background and keeps the steps in the right order. If something is attempted too early, it pauses and tells you what to do first.

**When to use AIDD:** client projects, anything going to production, apps with real users or sensitive data, team projects, anything maintained over time.
**When not to:** quick prototypes, one-off scripts, tiny experiments — plain prompting is faster for those.

---

## 2. The journey at a glance

```text
Set up folder ─▶ /aidd:init
                   ├─ Welcome + tools check
                   ├─ Step 1: BRD (required)
                   ├─ Step 2: Architecture (required)
                   ├─ Step 3: UI design (optional — complete or skip)
                   └─ Project details confirmed ─▶ Setup complete
                 ─▶ Git setup ─▶ Project design (approved)
                 ─▶ For each phase:
                      Phase branch
                      Repeat for each plan:  PLAN ─▶ APPLY ─▶ tests ─▶ UNIFY ─▶ code review ─▶ commit
                      Security review ─▶ Graphify refresh ─▶ documentation ─▶ wrap-up ─▶ push ─▶ pull request ─▶ merged
                 ─▶ Next phase … until the milestone is complete
```

How the work is organised:

| Level | Meaning | Example |
|---|---|---|
| **Project** | The whole application | Employee Leave Management |
| **Milestone** | A releasable target made of several phases | Version 1 |
| **Phase** | A major group of related features, on its own Git branch | Login and user roles |
| **Plan** | A small, buildable piece of a phase | "Password reset by email" |

Every plan goes through **PLAN → APPLY → UNIFY**: write the plan, build it, then compare what was built with the plan and record it.

---

## 3. Before you start

### Tools

You don't need to check these yourself — `/aidd:init` checks them and offers to install anything missing (nothing is installed without your OK).

| Tool | Required? | Why |
|---|---|---|
| Claude Code | Required | Runs the process |
| PowerShell | Required | Runs the process guard (Windows) |
| Git | Required | Saves and shares your work |
| Python 3.10 or newer | Required | Checks BRD and architecture files; needed by Graphify |
| uv | Required | Installs Graphify |
| Graphify | Required | Builds a map of the codebase at the end of each phase |
| Superpowers plugin | Required | Brainstorming and test-first development steps |
| Node.js | Optional | Only for the UI design prototype |
| pypdf | Optional | Only if your BRD is a PDF the architecture step must read |

Your project's own technology (Node, Python, Java, .NET, a database, etc.) is chosen in the architecture step and installed as part of the project, not by AIDD.

### Have ready

- Your requirements: notes, an email, a feature list, or an existing BRD — anything is a good starting point.
- Access to your Git hosting (GitHub, GitLab, Bitbucket) and the repository URL.
- Your Git name and email (used in commit history).

---

## 4. Set up a project folder

1. Create an empty folder for the project.
2. Unzip the **latest AIDD template** into it. Use a fresh copy of the template for every project — never a copy of another project.
3. Check that the hidden `.claude` and `.aidd` folders were copied.
4. **Windows only, once per folder:** files from a downloaded ZIP can be blocked by Windows. Open PowerShell in the project folder and run:

   ```powershell
   Get-ChildItem -Path ".claude" -Recurse -File | Unblock-File
   ```

   This only removes the "downloaded from the internet" mark; it doesn't change the files.
5. Open Claude Code **in the project folder itself** (not a parent folder).

---

## 5. Start: `/aidd:init`

Type:

```text
/aidd:init
```

Every time `/aidd:init` starts you'll see a short welcome explaining the journey. After that, Claude checks your tools and shows a table:

- ✅ **All required tools ready** → it continues straight away.
- ❌ **Something missing** → choose **Install all missing**, **Choose which to install**, **Explain each tool first**, or **Don't install now**.
- After installing, you may be asked to run `uv tool update-shell` once in a new terminal, then **close and reopen Claude Code** and run `/aidd:init` again. Nothing is lost — it continues where it stopped.
- If a **required** tool is still missing, setup stops and tells you what to install. Optional tools only show a warning.

Then come the three preparation steps below (the **pre-init gate**). For each one, Claude first looks for existing work, so you never redo something already done, and asks one multiple-choice question.

---

## 6. Step 1 — Business requirements (BRD)

The BRD describes **what** the software must do. Everything later is built from it, so it is required.

### Your options

| You'll see this when… | Option | What happens |
|---|---|---|
| A finished BRD from our BRD skill exists | **Reuse this BRD** | Used as-is; no questions repeated |
| A BRD was started but not finished | **Continue the unfinished BRD** | Picks up exactly where it stopped |
| Only a draft (`.md`) exists | **Generate the formatted BRD** | Creates the final Word/PDF; no questions repeated |
| Always | **I have my own BRD somewhere else** | It's copied into the `.brd` folder (your original stays untouched) |
| Always | **Create a new BRD now** | Runs `/generate-brd` |

If you bring your own BRD, Claude recommends running `/generate-brd` at least once with your BRD as input — its questions usually catch gaps early. It's your choice.

### How `/generate-brd` works

1. Share whatever you have — notes, an email, a feature list, a rough idea.
2. Claude asks questions in **rounds**, starting with the most important ones. Expect several rounds for a real project; this is where the project becomes clear.
3. **Critical and important questions must be answered.** "TBD", "skip" or "later" isn't accepted for them — Claude will explain and ask again.
4. **Low-priority** questions can stay "TBD" only if you explicitly confirm each one. They're listed in the BRD's *Open Questions / TBD* section.
5. Claude may suggest missing items (marked *Suggestion — for confirmation*). You accept, reject, or defer each one.
6. Before generating, you choose the format: **Word (.docx)** — editable, easy for clients to comment on — or **PDF (.pdf)** — ready to send.
7. The final BRD is saved in the **`.brd`** folder with a cover page, version history, table of contents, and tables. Its progress file is kept next to it, so it can be reused or revised later.

---

## 7. Step 2 — Application architecture

The architecture decides **how** the system is built: structure, data, security, and technologies. It is required.

Options: **Reuse** an approved architecture, **Continue** an unfinished one, or **Create** it now.

> **Note:** this step can only be started by you. When Claude asks, type the command it shows, e.g. `/design-application-architecture .brd/<your-brd>.docx`.

### How it works

1. Claude reads the BRD and confirms the scope with you.
2. **Interview** — in-depth technical questions about the areas that matter for your project (scale, data, security, caching, integrations, reliability, and so on). Each question shows the **context** from your BRD, the exact **decision**, and its **impact**.
3. If you're unsure, pick **"Not sure — explain more"**. Claude explains the trade-offs in more depth for your project and asks again.
4. **Every question needs a real answer.** Open, deferred, or "TBD" answers aren't allowed in the architecture. "Not now, revisit when X happens" *is* a real answer — for example, "no cache initially; add one if pages get slow".
5. Claude compares 2–3 architecture options with scores, then helps you choose technologies.
6. You review each section, then give final approval by typing **`APPROVE ARCHITECTURE`**.
7. Output: `docs/architecture/<project>/architecture.md` plus a visual HTML report.

Cost and budget are never part of these questions — choices are compared on technical merit only.

If the architecture still has anything open, `/aidd:init` won't continue. It lists the open items and offers to finish the architecture.

---

## 8. Step 3 — UI design (optional)

Screens, a design system, and a clickable prototype.

- **Create the UI design now** — runs `/ui-design`. You choose the main pages, review the prototype, and for each design choose **Approve**, **Request Changes**, or **Generate Alternative**.
- **Skip UI design** — perfectly fine (for example for APIs). It's recorded as a deliberate skip, and you can still run `/ui-design` later.
- **Reuse** or **Continue** appear when design work already exists.

Output: the `design` folder (approved pages, design system, prototype).

---

## 9. Project details and setup complete

You won't be asked the same questions again. Claude drafts the project details — name, description, main features, technology, constraints, success criteria — **from your BRD and architecture**, shows where each came from, and asks:

- **Looks correct** — they're saved and setup finishes.
- **Change something** — tell Claude what to change.

Anything genuinely missing from both documents is asked separately.

You may also be asked about optional extras: **SonarQube** code scanning, **enterprise plan audit** (an extra plan review step), and **extra project skills**. "Skip for now" is fine for all of them.

When setup finishes you'll see **✅ Setup complete** with one next step (Git setup) and a technical summary of the files created.

---

## 10. Git setup

1. **`/git-repository-bootstrap`** checks the Git repository, your commit name and email, and the remote (`origin`). It asks only for what's missing.
2. **Base branch** — you give the exact name of your project's main working branch and confirm which remote branch it starts from. Claude never invents branch names.
3. The setup files are committed and pushed to that base branch.

Git rules the process follows for you: explicit files only (never "add everything"), clear commit messages like `feat: add leave approval`, and **never** a force push.

---

## 11. Project design

Before the first phase, Claude runs a **brainstorming** session with you to turn the approved BRD and architecture into a concrete design and phase breakdown: scope, roles, features, data, security decisions, and the list of phases.

Read it carefully and approve it. It's committed and pushed before the first phase starts.

---

## 12. Building a phase

### Start the phase

Give the exact **phase branch** name when asked. One phase = one branch; all plans of that phase go on it.

### The loop — repeat for each plan

| Step | What happens | What you do |
|---|---|---|
| **PLAN** `/aidd:plan` | Claude writes the plan: goal, tasks, files, acceptance criteria, tests. It always uses your BRD, architecture, and UI design. | Read the plan. Optionally run an **AUDIT** (extra risk review). **Approve** it (see section 14). |
| **APPLY** `/aidd:apply` | Claude builds the plan **test-first**: write a failing test, make it pass, tidy up — task by task. | Answer any checkpoint questions. **Approve** when asked. |
| **Full regression** | The complete test suite runs; results go into the phase test log. | Review the summary. |
| **Custom tests** | Claude asks if you want extra tests. | Approve **none** or **requested** (and describe the tests). |
| **UNIFY** `/aidd:unify` | Claude compares what was built with the plan and writes a **SUMMARY**, including any differences. | Read the summary. |
| **Code review** `/phase-code-review` | Claude reviews the code (architecture compliance first) and lists findings. When the plan changed screens or UI code, it also runs a **UI check** (forms, labels, errors, delete confirmation, tooltips, long text, date and number formats, mobile layout…), using a built-in checklist as guidance and only what fits your project. | Choose which findings to fix; **approve** the review. Fixes are re-tested. |
| **Commit** | The plan's work is committed on the phase branch (no push yet). | — |
| **Next sub-phase or phase end** | Claude checks the roadmap. If planned sub-phases are left, it goes straight to planning the next one; after the last one it goes on to the security review. No question is asked. | Nothing. To add work to this phase, tell Claude before it moves on. |

If something looks wrong during APPLY, Claude asks what kind of issue it is: the **goal changed** (re-plan), the **plan was wrong** (fix the plan, then the code), or the **code is wrong** (fix the code).

---

## 13. Finishing a phase

After the last planned sub-phase of a phase, these steps follow in order:

1. **Security review** `/phase-security-review` — Claude checks the phase for security issues and writes **`security-issues.md`** in the phase folder. You choose which findings to fix; fixes are recorded in **`security-log.md`**, tested, and committed. You approve the review.
2. **Graphify refresh** — Claude builds the code map the first time (`graphify extract .`) or updates it (`graphify update .`), and commits it if needed.
3. **Documentation** `/generate-documentation` — Claude updates two documents: **`docs/technical/TECHNICAL-GUIDE.md`** (for developers: architecture, setup, APIs, data, tests, security) and **`docs/business/PRODUCT-GUIDE.md`** (plain language: features, users, how to use it, what's new). The same two files are updated every phase, with a history entry. You review both and approve.
4. **Phase wrap-up** — roadmap and project status are updated and committed (together with the two documents).
5. **Push** — the phase branch is pushed once.
6. **Pull request** — Claude gives you a ready-to-paste PR title and description (tests, code review, security review). **You** create the PR in GitHub/GitLab/Bitbucket. Check the destination is your **base branch** — not automatically `main`.
7. **Merge** — after the PR is merged, tell Claude and approve the merge step. The next phase starts with a new branch. Approving the merge updates three record files after the last commit (`.aidd/APPROVALS.md`, `.aidd/FLOW-STATE.md` and the phase's PR handoff file). They stay uncommitted, carry onto the new phase branch and are committed at its first commit step, so the merge record appears in the next phase's pull request. Do not stash, reset, clean or delete them.

---

## 14. Approvals — how to say "yes"

Some steps need **your** approval: the design, each plan, each apply, the custom-test decision, each code review, each security review, each phase's documentation, and each merge.

Claude shows a box like this:

> ✋ **Your approval is needed: Plan for Phase 2**
> **What you're approving:** the plan shown above.
> **What happens next:** Claude starts building it.
> **To approve, type:** `approve`

Just **type `approve` and send it**. It approves the step you're on right now.

When there's a choice, add the choice word:

| Type | Meaning |
|---|---|
| `approve none` | Custom tests: no extra tests for this plan |
| `approve requested` | Custom tests: run extra tests you describe |

If you type `approve` at a step that doesn't need approval, or forget the choice word, you'll get a short message telling you what to type. The longer form `workflow approve <step> <number> [choice]` also still works.

**Why typing it yourself?** It's a safety feature: Claude can't approve anything on your behalf, and clicking a button doesn't count. Typing "yes" won't work — type `approve`.

**Approval record:** every approval is saved with your Git user name and email (set them with `git config user.name` and `git config user.email`) and the choice you typed. The process keeps a table of all approvals in `.aidd/APPROVALS.md`, which is committed with your phase so your team lead can see it in the repository.

---

## 15. When the process pauses you

If something is attempted out of order, you'll see:

> ⛔ **Paused by the process guard.** What was stopped, in plain words.
> **Why:** …  **Next:** the one step to do now.
> *Technical message:* `WORKFLOW BLOCKED: …`

This is **not an error** — it's the process keeping steps in order. Do the "Next" step. If you're unsure why, ask: `/aidd:ask why was I paused?`

There's no way to skip required steps, and Claude won't try to work around the guard. If you believe a step genuinely doesn't fit your project, talk to whoever maintains your AIDD template.

---

## 16. Getting help

| Command | Use it to |
|---|---|
| `/aidd:ask <question>` | Ask anything about the process in plain words — "what happens after code review?", "what does UNIFY mean?", "where am I?" It only reads; it never changes anything. |
| `/aidd:progress` | See where you are and the **one** next action. |
| `/aidd:help` | List all AIDD commands. |
| `/aidd:resume` | Continue after a break or in a new session. |

---

## 17. Coming back later

Open Claude Code in the project folder and run `/aidd:progress` (or `/aidd:resume`). Everything is saved in the project files, so a new session — or a teammate — continues from exactly the right step. Don't tell Claude to "continue from memory"; let it read the saved progress.

To stop in the middle of work, use `/aidd:pause`.

### Keeping AIDD up to date

Run `/aidd:update` to check for a newer AIDD version (`/aidd:init` also checks when you start a new project). When Claude starts, it also shows a one-line notice if updates are available, which ones you can apply now and which not yet. It checks the AIDD repository at most every 6 hours and never applies anything by itself.

1. Claude lists each update item: what it changes, and whether it can be applied **now**. An item is either part of a new AIDD version, or a single skill the maintainer improved (shown as `name skill 1.0.0 -> 1.0.1`).
   - **A new AIDD version** (for example 2.4.9 → 2.4.10) is applied only to a **new project**, before `/aidd:init`. Once `/aidd:init` is done, the project keeps its AIDD version; Claude only tells you that a newer version exists for new projects.
   - **Skill updates** are offered to running projects too.
2. Claude asks about one item at a time. To apply it, **you** type `approve update <number>` (for example `approve update 1`). To leave it, say skip. Claude never approves an update for you.
3. The process guard copies the official files from the AIDD repository, keeps a backup of the old files in `.aidd/update-backups/`, and adds a row to `.aidd/AIDD-UPDATES.md` with your name.
4. The guard also updates `.claude/skills/VERSIONS.md`: the skill's version, a change-history row, and the process version once every item of that version is applied.
5. The changed files are committed at your next commit step, so your team gets the same version.

Each skill update has a level that says when it can be applied in a running project:

| Level | When |
|---|---|
| `anytime` | Any time, even in the middle of a phase (for example an improved review skill). |
| `boundary` | Only after the current phase is merged and before the next one starts. |
| `new-projects` | Only for a project that hasn't run `/aidd:init` yet (for example a major skill change). Running projects keep their current version. |

If Bitbucket asks you to sign in, do it in the window Git opens. Never give Claude a password or token.

---

## 18. Common problems and fixes

| Problem | What to do |
|---|---|
| **"Approval does not match"** | You used the long `workflow approve …` form and the step moved on. Just type `approve` (plus the choice word if the step has one). |
| **"Not digitally signed" (PowerShell)** | In PowerShell, in the project folder: `Get-ChildItem -Path ".claude" -Recurse -File \| Unblock-File`, then retry. |
| **`graphify` not found** | Run `uv tool update-shell` in a new terminal, then reopen Claude Code. |
| **Paused at the Graphify step** | Ask Claude to run the Graphify refresh itself: `graphify extract .` the first time (no `graphify-out/graph.json` yet; add `--code-only` without an AI key), otherwise `graphify update .`. Running it in your own terminal isn't recorded. |
| **"Next: run the full test suite" (or another "Next" without a `/`)** | That's a description of the step, not a command to type. Ask Claude to do what it says. |
| **Tests need a database/service that isn't running** | Start the service (and run migrations/seed data), then ask Claude to rerun the same tests. The first failure is recorded in the test log. |
| **Architecture won't finish** | Something is still open. Answer the listed items — "Not sure — explain more" helps. |
| **BRD came out as Markdown only** | Run `/aidd:init` again and choose **Generate the formatted BRD**, or ask `/generate-brd` for Word or PDF. |
| **Wrong PR destination** | The PR must go into your project's base branch. Check it before merging. |
| **Anything else** | Ask `/aidd:ask` with the exact message you see. |

---

## 19. Files you should and shouldn't touch

**Yours to read and review:** the BRD (`.brd`), architecture (`docs/architecture`), UI design (`design`), plans and summaries (`.aidd/phases`), `.aidd/PROJECT.md`, `.aidd/ROADMAP.md`, and your application code and tests. Change them through the process (for example, revise the BRD with `/generate-brd`) rather than by hand.

**Don't edit by hand:** anything in `.claude`, the progress files in `.aidd` (such as `FLOW-STATE.md`, `APPROVALS.md`, `AIDD-UPDATES.md` and the `workflow-runtime` folder), and `CLAUDE.md`. They keep the process consistent; editing them can confuse the process or lose progress. To get a newer AIDD version, use `/aidd:update`.

---

## 20. Daily checklist

**Starting work**
- [ ] Open Claude Code in the project folder.
- [ ] Run `/aidd:progress` and follow the one next action.
- [ ] Make sure you're on the right branch and understand any uncommitted changes.

**Before approving a plan**
- [ ] Read the whole plan, including acceptance criteria and tests.
- [ ] Check it matches the BRD and architecture.

**Before a commit**
- [ ] UNIFY summary exists, code review is resolved, fixes were re-tested.

**Before pushing a phase**
- [ ] Security review done, fixes tested, Graphify refreshed, documentation updated and approved, wrap-up committed.

**Before merging a PR**
- [ ] Source is the phase branch; destination is the base branch.
- [ ] Tests, code review, and security review results are in the PR description.

---

## 21. Command reference

| Need | Command |
|---|---|
| Start / set up a project | `/aidd:init` |
| Ask a question about the process | `/aidd:ask <question>` |
| Where am I / what next | `/aidd:progress` |
| List commands | `/aidd:help` |
| Continue later | `/aidd:resume` |
| Check for and apply AIDD updates | `/aidd:update`, then `approve update <number>` |
| Pause | `/aidd:pause` |
| Write or revise the BRD | `/generate-brd` |
| Design the architecture | `/design-application-architecture <BRD path>` |
| Design the UI | `/ui-design` |
| Git setup | `/git-repository-bootstrap` |
| Branches, commits, pushes | `/git-workflow` |
| Plan / build / close a plan | `/aidd:plan`, `/aidd:apply`, `/aidd:unify` |
| Code review | `/phase-code-review` |
| Security review | `/phase-security-review` |

---

## 22. Glossary

| Term | Meaning |
|---|---|
| **BRD** | Business Requirements Document — what the software must do. |
| **Architecture** | How the software is built: structure, data, security, technologies. |
| **Pre-init gate** | The three preparation steps (BRD, architecture, UI decision) completed before setup. |
| **Milestone** | A group of phases that together make a release. |
| **Phase** | A chunk of the project, built and reviewed as one unit on its own branch. |
| **Plan** | A small piece of a phase, with tasks and acceptance criteria. |
| **PLAN** | Writing the plan. |
| **AUDIT** | Optional extra review of a plan for risks before building. |
| **APPLY** | Building the plan, test-first. |
| **Regression** | Re-running all existing tests to make sure nothing broke. |
| **UNIFY** | Comparing what was built with the plan and recording it in a SUMMARY. |
| **SUMMARY** | The record of what a plan actually delivered. |
| **Deviation** | Something done differently from the plan — always recorded. |
| **Graphify** | Tool that builds a map of the codebase at the end of each phase. |
| **Process guard** | The background checker that keeps steps in order. |
| **Base branch** | Your project's main working branch; phase PRs merge into it. |
| **Phase branch** | The branch for one phase's work. |
| **CR test** | A short special workflow used to test the process itself (`/cr-test`) — not for normal development. |

---

## 23. Frequently asked questions

**Can I skip the BRD or architecture?**
No — every later step is built from them. If you already have a BRD, reuse it; the architecture can be reused once approved.

**Can I leave something "TBD"?**
In the BRD, only low-priority items, and only if you confirm each one. In the architecture, no — every decision needs a real answer ("not now, revisit when X" counts).

**Why does the process ask for approval so often?**
Approvals are where you stay in control: you see each plan, each build, and each review before the project moves on.

**Can Claude approve for me?**
No. Only a line you send yourself counts. That's deliberate.

**Can I change requirements later?**
Yes — revise the BRD with `/generate-brd` (and the architecture if needed) before planning the affected work, so plans stay consistent with the documents.

**Do I have to use AIDD for every small change?**
No. For prototypes or one-off scripts, plain prompting is fine. Use AIDD for real projects.

**Can someone else continue my project?**
Yes. Everything is saved in the project files. They open the folder and run `/aidd:progress`.

**What does `/aidd:ask` not do?**
It never changes files or moves the process forward, and it won't help skip or work around steps. It explains what to do and why.

---

## 24. Golden rules

1. Follow the **one** next action Claude shows.
2. **Read before you approve** — plans, reviews, and designs.
3. **Approve by typing `approve` yourself** (add the choice word when Claude asks for one).
4. Answer critical questions properly — no "TBD" where it matters.
5. Never skip UNIFY, tests, or reviews.
6. Don't edit process files by hand.
7. Check the PR destination is your **base branch**.
8. Trust the saved progress, not memory.
9. When unsure, **ask**: `/aidd:ask <question>`.
