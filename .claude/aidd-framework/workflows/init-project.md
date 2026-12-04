<purpose>
Initialize AIDD structure in a new project. Creates .aidd/ directory with PROJECT.md, ROADMAP.md, STATE.md, and phases/ directory. Gathers project context through a type-adapted requirements walkthrough before populating files — instead of leaving skeleton placeholders for planning to fill.
</purpose>

<when_to_use>
- Starting AIDD in a project that doesn't have .aidd/ directory
- User explicitly requests project initialization
- Beginning a new project from scratch
</when_to_use>

<loop_context>
N/A - This is a setup workflow, not a loop phase.
After init, project is ready for first PLAN.
</loop_context>

<philosophy>
**Flow and momentum:** Init should feel like the natural start of work, not a chore.
- Ask questions conversationally — instead of presenting all sections at once, because users disengage when faced with a wall of questions
- Populate files from answers (user doesn't edit templates)
- Adapt depth to what the user is actually building — instead of one-size-fits-all, because a CLI tool and a SaaS platform need different scoping depth
- End with ONE next action
- Build momentum into planning
</philosophy>

<references>
@.claude/aidd-framework/templates/config.md
@.claude/aidd-framework/templates/aidd-toml.md
@.claude/aidd-framework/references/toml-sync.md
@.claude/aidd-framework/references/sonarqube-integration.md
</references>

<process>

<step name="welcome" priority="first">
Before any tool, file read, or check: if the welcome from `.claude/commands/aidd/init.md` (the `<first_message>` block) has not been shown yet in this run, show it now, word for word, as your message. Show it only once per run. Then continue with `check_existing`.
</step>

<step name="check_existing" priority="early">
1. Check if .aidd/ directory exists:
   ```bash
   ls .aidd/ 2>/dev/null
   ```
2. If exists:
   - "AIDD already initialized in this project."
   - Route to `/aidd:resume` or `/aidd:progress`
   - Exit this workflow
3. If not exists: proceed with initialization
</step>

<step name="check_requirements" priority="early">
**Run this after `check_existing` and before `pre_init_gate`. Do not create any files in this step.**

Same question style as the pre-init gate: one `AskUserQuestion` at a time, plain-language options that say what will happen, technical names kept in brackets.

**1. Welcome**

The welcome is shown in the `welcome` step at the start of this workflow. If it has not been shown yet in this run, show it now, word for word, before running any tool; if it has, continue with the tools check.

**2. Check every tool yourself — never ask the user whether something is installed.**

This process is Windows-only. Run each check through PowerShell (e.g. `powershell.exe -NoProfile -Command "<check>"`) so it works from either the Bash or PowerShell tool:

| Tool | Required? | Needed for | Check | Passes when |
|---|---|---|---|---|
| PowerShell (`powershell.exe`) | Required | Process checks (hooks) on every step | `$PSVersionTable.PSVersion` | Any version prints |
| Git (`git`) | Required | Branches, commits, pushes | `git --version` | Any version prints |
| Python (`python`) | Required | BRD and architecture validators; needed by Graphify | `python --version` (fallback `py -3 --version`) | Version is **3.10 or newer**. "Python was not found" or a Microsoft Store prompt = missing |
| uv (`uv`) | Required | Installs and runs Graphify | `uv --version` | Any version prints |
| Graphify (`graphify`) | Required | Code knowledge graph and file-read guard (hooks) | `graphify --version`, and `Test-Path "$HOME\.claude\skills\graphify\SKILL.md"` | Command works **and** the Claude Code skill file exists |
| Superpowers plugin | Required | `/superpowers:brainstorming` and `/superpowers:test-driven-development` steps | `claude plugin list` | Output lists `superpowers` as enabled |
| Node.js (`node`) | Optional | UI design prototype (`/ui-design`) | `node --version` | Any version prints |
| pypdf (Python package) | Optional | Reading a PDF BRD in the architecture step | `python -c "import pypdf"` | No error |

If Graphify's command works but its skill file is missing, treat it as "installed, not connected to Claude Code" and offer only the global skill install from the table below (`graphify install --platform claude`, run from the home folder).

**3. Show the result as a table** with ✅ Installed / ❌ Missing / ⚠️ Too old, plus a one-line summary, e.g.:

> 4 of 6 required tools are ready. Missing: Graphify (`graphify`), Superpowers plugin. Optional missing: pypdf.

**Duplicate Superpowers check (warning only, never blocks):** if `claude plugin list` shows `superpowers` enabled at **more than one scope** (for example both `project` and `user`), add one line under the table:
> ⚠️ Superpowers is installed twice (project and user). It still works, but Claude may see each Superpowers skill twice. To keep one, run in a terminal: `claude plugin uninstall superpowers@anthropic-plugin-directory --scope project` (or `--scope user` to keep the project copy).

Do not uninstall anything yourself.

- **All required tools ready:** say so in one line (mention any missing optional tool and what it affects), then continue to `pre_init_gate`. Do not ask a question.
- **Something missing:** ask one question with only the options that apply:

| Option label | What will happen |
|---|---|
| Install all missing (recommended) | "I install every missing tool listed above, one by one, and show each result." |
| Choose which to install | "I ask about each missing tool separately; you pick yes or no for each." |
| Explain each tool first | "I explain in plain words what each missing tool does, then ask again." |
| Don't install now | "Nothing is installed. If a required tool is missing, setup stops here." |

**4. Install commands** (run only after the user agrees; run one at a time and show the result):

| Tool | Install command |
|---|---|
| Git | `winget install --id Git.Git -e --source winget` |
| Python 3.10+ | `winget install --id Python.Python.3.12 -e --source winget` |
| uv | `winget install --id astral-sh.uv -e --source winget` |
| Graphify | `uv tool install graphifyy` (two y's), then the **global** skill install run from the home folder: `powershell.exe -NoProfile -Command "Push-Location $HOME; graphify install --platform claude; Pop-Location"`. It writes only `~\.claude\skills\graphify\SKILL.md` and a registration block in the user's own `~\.claude\CLAUDE.md` |
| Superpowers plugin | `claude plugin install superpowers@anthropic-plugin-directory --scope project` |
| Node.js (optional) | `winget install --id OpenJS.NodeJS.LTS -e --source winget` |
| pypdf (optional) | `python -m pip install pypdf` |

Rules:
- Install in dependency order: Python → uv → Graphify. Graphify cannot install without Python and uv.
- **Never run `graphify claude install`, `graphify hook install`, or any Graphify command with `--project` in this process.** Those write Graphify's own `CLAUDE.md` section and hooks into the project, replacing AIDD's rules (e.g. Graphify's "update after every code change" conflicts with AIDD's phase-end Graphify refresh). AIDD's `.claude/settings.json` already contains the Graphify hooks it needs (`graphify hook-guard search` and `graphify hook-guard read`).
- **Protect AIDD's process files.** `CLAUDE.md` and `.claude/settings.json` are part of the AIDD framework; no tool may change them. Before the first install, save copies outside the project and record their hashes, e.g. `powershell.exe -NoProfile -Command "New-Item -ItemType Directory -Force $env:TEMP\aidd-init-backup | Out-Null; Copy-Item CLAUDE.md,.claude\settings.json $env:TEMP\aidd-init-backup\ -Force; Get-FileHash CLAUDE.md,.claude\settings.json"`. After all installs, compare the hashes again. If either file changed, restore it from the backup, confirm the hash matches the original, and tell the user which tool changed it and that it was restored. The only expected exception: installing Superpowers at project scope lets Claude Code add the plugin entry to `.claude/settings.json`; keep that one entry, and restore anything else that changed.
- **PATH is a user step.** Do not run `uv tool update-shell` yourself. After installing uv or Graphify, ask the user to open a new terminal and run `uv tool update-shell` once. AIDD's Graphify hooks call `graphify` by name, so it must be on `PATH` in new terminals.
- If `winget` itself is missing or a command fails, show the error in plain words and give the official download page as a manual option (git-scm.com, python.org, docs.astral.sh/uv, nodejs.org). Do not retry the same failing command repeatedly.
- Never install anything the user did not agree to. Never change `.claude/settings.json` yourself. (Installing Superpowers at project scope makes Claude Code record it in this project's settings by itself; that is expected.)
- After installing, re-run the checks and show the updated table.

**5. Restart when needed.** New commands (`PATH` changes) and plugins load only after a restart. If anything was installed, say:

> ✅ Installed: <tools>. If uv or Graphify was installed, first open a new terminal and run `uv tool update-shell` once. Then **close and reopen Claude Code**, and run `/aidd:init` again. I'll re-check the tools and continue from here — nothing has been set up yet, so nothing is lost.

Then stop this run.

**6. Required tool still missing → stop.** If the user declines, or an install fails and a required tool is still missing:

> ⛔ **Setup can't continue yet.** These tools are required by the AIDD framework: <list>. Without them, the process checks (hooks) and required steps will fail. Install them (commands above), restart Claude Code, and run `/aidd:init` again.

Do not continue to `pre_init_gate`. A missing optional tool never stops setup; just state what it affects.
</step>

<step name="check_updates" priority="early">
**Run this after `check_requirements` (all required tools ready) and before `pre_init_gate`. Do not create any files in this step.**

Check whether a newer AIDD version exists, so a new project starts with the latest process:

`powershell.exe -NoProfile -ExecutionPolicy Bypass -File .claude/hooks/workflow-control.ps1 -Action UpdateCheck`

- **"not set up"**, or no numbered list (everything up to date): say nothing and continue to `pre_init_gate`.
- **"Could not reach"** or another problem: one line ("Couldn't check for AIDD updates: <reason in plain words>. Continuing with this version.") and continue.
- **A numbered list** (process or skill updates available): show one line with what is available (for example "AIDD 2.4.9 is available" or "2 skill updates are available"), then ask one question:

| Option label | What will happen |
|---|---|
| Update first (recommended) | "Setup stops here. Type `/aidd:update`, approve the items you want, then run `/aidd:init` again." |
| Continue with this version | "Setup continues now. You can still run `/aidd:update` later, but some items can only be applied before setup." |

Never apply updates yourself. If the user picks "Update first", stop this run.
</step>

<step name="pre_init_gate" priority="early">
**Complete this before creating any `.aidd/` files.**

The rules of this gate are unchanged: a final BRD (`/generate-brd`) and an approved architecture (`/design-application-architecture`) are required, UI design (`/ui-design`) is optional but must be completed or explicitly skipped, and nothing under `.aidd/` is created until `.AIDD-PRE-INIT-GATE.md` is written from verified paths. What follows defines how to ask, so a first-time user understands every choice.

**Question style (applies to every question in this step):**
- Ask ONE question at a time with `AskUserQuestion` (multiple choice, at most 4 options; "Other" is added automatically). Wait for the answer before the next question.
- Before each question, give 1–2 plain-language sentences: what this item is and why the project needs it.
- Every option label says what the user is choosing; every option description says, in one short line, what will happen next if they pick it.
- Keep the technical names in brackets so experienced users can still recognise them, e.g. "the BRD folder (`.brd/`)", "the pre-init gate (`.AIDD-PRE-INIT-GATE.md`)". Never drop a technical name, path, or command.
- Inspect the project folder BEFORE asking, and show only the options that fit what was found. Never ask the user for something you can check yourself.
- If the user picks "Other" or seems unsure, explain in plain words and ask the same question again; do not move on with a guess.
- If a skill cannot be started by you (for example `/design-application-architecture` is user-invoked only), tell the user the exact command to type, wait for it to finish, then verify its output and continue.

**0. Pre-init gate intro (show once, before the first question):**

> Before AIDD sets up this project, we need three things in place — this is the **pre-init gate** (`.AIDD-PRE-INIT-GATE.md`):
> 1. **Business requirements (BRD)** — what the software must do. *Required.* (`/generate-brd`, saved in `.brd/`)
> 2. **Application architecture** — how the system will be built. *Required.* (`/design-application-architecture`, saved in `docs/architecture/<project>/`)
> 3. **UI design** — screens and a clickable prototype. *Optional — you can skip it.* (`/ui-design`, saved in `design/`)
>
> Every later step (planning, coding, review) is built from these, so we'll check each one now. I'll look for existing work first, so you won't redo anything already done.

**1. Business requirements (BRD) — required (`/generate-brd`)**

Check first:
- `.brd/brd-session-state.json` — read `brd_status` and `final_brd_path`; validate it with `python .claude/skills/generate-brd/scripts/validate_brd_session_state.py .brd/brd-session-state.json`.
- Any non-empty `.md`, `.docx`, or `.pdf` final BRD under `.brd/` (or the legacy `docs/requirements/`).

Then ask "Step 1 of 3 — Business requirements (BRD)", showing only the options that apply:

| Situation found | Option label | What will happen (option description) |
|---|---|---|
| State says `generated`, it validates, and `final_brd_path` points to an existing non-empty `.docx` or `.pdf` in `.brd/` | Reuse this BRD (recommended) | "Uses `<path>`, created earlier by our BRD skill. No questions repeated; we move to architecture." |
| State says `generated` but only a `.md` exists (no `.docx`/`.pdf` from our skill) | Generate the formatted BRD (recommended) | "Runs `/generate-brd` to produce the final document in Word (.docx) or PDF (.pdf), your choice. Discovery answers are kept; no questions repeated." |
| State exists with `discovery`, `suggestion-review`, `ready-for-generation`, or `revision` | Continue the unfinished BRD (recommended) | "Resumes `/generate-brd` from where it stopped (saved in `.brd/brd-session-state.json`). Earlier answers are kept." |
| A BRD file is in `.brd/` or `docs/requirements/` but has no generated session state | Use this BRD as it is | "Uses `<path>` directly. We recommend checking it with `/generate-brd` first (see warning)." |
| Always | I have my own BRD somewhere else | "You give me its location; I copy it into `.brd/` (the original stays where it is). See warning." |
| Always | Create a new BRD now | "Runs `/generate-brd`: I ask questions in rounds until the requirements are clear, then save the final BRD in `.brd/`. Takes several rounds; you can share notes or an existing BRD as input." |

**Warning for BRDs not made by our skill** (show before using an existing file without a generated session state, or before copying an outside file):
> ⚠️ Recommended: run `/generate-brd` at least once, even if you already have a BRD. Its question rounds catch gaps and make the project much clearer before coding. You can give it your existing BRD as the starting input. Do you still want to use your BRD as it is?

Offer: "Use my BRD as it is" / "Improve it with `/generate-brd` first (recommended)".

Rules:
- Copying an outside BRD: accept only `.md`, `.docx`, or `.pdf`. Copy it to `.brd/<original-file-name>` (create `.brd/` if needed); never move or change the original; if a file with that name already exists in `.brd/`, ask before overwriting; verify the copy is non-empty. If the format is different, explain the allowed formats and offer `/generate-brd` with that file as input.
- After `/generate-brd` finishes, use the saved path in `final_brd_path`. For a BRD made by our skill, accept only a `.docx` or `.pdf`; a `.md` from `/generate-brd` is not a finished BRD. (BRDs the user brings in — the "use as it is" and "somewhere else" options — may still be `.md`, `.docx`, or `.pdf`.)
- Record the exact verified BRD path. Continue accepting `docs/requirements/` for older projects.

**2. Application architecture — required (`/design-application-architecture`)**

Check first: `docs/architecture/*/architecture.md` and `docs/architecture/*/architecture-review-state.json`.

Ask "Step 2 of 3 — Application architecture" with only the options that apply:

| Situation found | Option label | What will happen |
|---|---|---|
| A non-empty, approved `architecture.md` exists | Reuse this architecture (recommended) | "Uses `<path>` after checking it has no open, deferred, or TBD items. We move to UI design." |
| A review state exists but no approved `architecture.md` | Continue the unfinished architecture (recommended) | "Resumes with `/design-application-architecture --resume <state file>`. Earlier decisions are kept." |
| Always (when nothing approved exists) | Create the architecture now | "Runs `/design-application-architecture <BRD path>` using the BRD from step 1. You compare options and approve one; it is saved in `docs/architecture/<project>/`." |

**Before accepting any architecture (reused, just created, or continued) — no open items allowed:**

1. The architecture must be finalized: `architecture.md` exists and is non-empty, and **no** `architecture-review-state.json` remains in the same folder (the skill deletes it only after `APPROVE ARCHITECTURE` and a successful finalize).
2. Run the skill's checker (it also confirms check 1):
   `python .claude/skills/design-application-architecture/scripts/check_open_items.py "docs/architecture/<project>/architecture.md"`
   `CLEAN` means pass. It reports only strict markers (`TBD`, `TBC`, "to be decided/confirmed", "deferred decision", "don't know yet", "open question") with line numbers, so business words such as "Pending" do not trigger it.
3. If a review state still exists, or the scan reports anything: **stop**. Do not write `.AIDD-PRE-INIT-GATE.md`. Tell the user plainly what is open, e.g.

   > ⛔ **The architecture still has open items, so setup can't continue.** Every architecture question must have a real answer before the pre-init gate (`.AIDD-PRE-INIT-GATE.md`) — no open, deferred, or TBD items are allowed.
   > Found: <unfinished review state / markers and where they appear>.

   Then ask one question:
   - **Finish the architecture now (recommended):** "Runs `/design-application-architecture --resume <state file>` (or `/design-application-architecture <BRD path>` if no state file exists) and answers the open items. We continue when it is finalized."
   - **Stop setup for now:** "Nothing is created. Run `/aidd:init` again after the architecture is complete."

   After the skill finishes, repeat checks 1–2. Continue only when both pass.

Record the exact verified path to `docs/architecture/<project>/architecture.md`.

**3. UI design — optional (`/ui-design`)**

Check first: `design/approvals.json` and whether `design/` exists.

Ask "Step 3 of 3 — UI design (optional)" with only the options that apply:

| Situation found | Option label | What will happen |
|---|---|---|
| `design/approvals.json` exists and is non-empty | Reuse this UI design (recommended) | "Uses the approved design in `design/`. We finish the gate." |
| `design/` exists without approvals | Continue the unfinished UI design | "Resumes `/ui-design` from the saved `design/` files." |
| Otherwise | Create the UI design now | "Runs `/ui-design`: builds a design system and clickable prototype for you to approve, saved in `design/`." |
| Always | Skip UI design | "No UI design for now. Recorded as an explicit skip (`ui_design_status = "skipped"`, `ui_design_path = "none"`); you can still run `/ui-design` later." |

**4. Write the gate**

Create root-level `.AIDD-PRE-INIT-GATE.md` from the gate template using the verified paths. This temporary file may exist before `.aidd/` does. Then show a short plain summary, e.g.:

> ✅ Pre-init gate complete (`.AIDD-PRE-INIT-GATE.md`)
> - BRD: `<path>`
> - Architecture: `<path>`
> - UI design: `design/approvals.json` / skipped
>
> Next, I'll ask a few questions about the project to set up AIDD (`.aidd/`).

Do not create `.aidd/STATE.md` or continue initialization until this gate is complete. The runtime initializer validates it and archives it as `.aidd/PRE-BOOTSTRAP-GATE.md`.
</step>

<step name="detect_base" priority="early">
**Detect BASE version for ecosystem integration.**

1. Check for base binary:
   ```bash
   which base 2>/dev/null
   ```

2. **If base binary found:**
   ```bash
   base --version 2>/dev/null
   ```
   - If output contains a semver (e.g., "base 0.1.0") → Rust binary (v2) detected
     - Store `base_v2_available = true`
     - Silent pass — continue init
   - If output is empty, errors, or doesn't match semver → v1/Python detected
     - **HARD STOP.** Display:
       ```
       ════════════════════════════════════════
       ⛔ BASE v1 detected — not compatible with this framework
       ════════════════════════════════════════

       BASE v1 (Python/MCP) is no longer supported.
       AIDD now integrates with BASE v2 (Rust) for the
       full Agentic OS experience. Upgrade BASE to v2.
       ════════════════════════════════════════
       ```
     - Do NOT proceed with init

3. **If no base binary on PATH:**
   - Store `base_v2_available = false`
   - Display:
     ```
     ℹ️ BASE not detected. AIDD works standalone, but for the
     full Agentic OS — workspace intelligence, proactive context,
     knowledge graph — install BASE v2.
     ```
   - Continue with init (not a hard stop)

4. **Additional v1 artifact check** (even if no base binary):
   - Check for `.base/data/*.json` files (v1's JSON store):
     ```bash
     ls .base/data/*.json 2>/dev/null
     ```
   - If found: display v1 warning (same hard stop as step 2) — these are v1 artifacts that indicate an incompatible installation
</step>

<step name="detect_planning_md" priority="early">
**Check for existing PLANNING.md (from SEED graduation or manual creation).**

1. Check if PLANNING.md exists in project root:
   ```bash
   ls PLANNING.md 2>/dev/null
   ```
2. **If found:**
   - Display:
     ```
     Found PLANNING.md in this directory.

     This file contains project requirements that can populate your AIDD setup
     automatically — instead of answering setup questions from scratch.

     [1] Yes, import from PLANNING.md
     [2] No, start fresh
     ```
   - Wait for response
   - **If "1" or "yes" or "import":**
     - Read PLANNING.md fully
     - Parse: project name, description, core value, type, tech stack, requirements, constraints, phases, success criteria
     - Store all parsed fields
     - Skip to `create_structure` → then directly to `create_project_md` (using imported data)
     - Skip the requirements walkthrough (PLANNING.md already covers it)
   - **If "2" or "no" or "fresh":**
     - Proceed with normal flow

3. **If not found:** Proceed with normal flow (no message needed)
</step>

<step name="create_structure">
Create directories first (gives immediate feedback):
```bash
mkdir -p .aidd/phases
```

Display:
```
AIDD structure created.

Before planning, I need to understand what you're building.
```
</step>

<step name="draft_from_source_artifacts">
**Use the approved BRD and architecture instead of asking the user again.**

The pre-init gate already verified a final BRD and an approved architecture (`.AIDD-PRE-INIT-GATE.md`). The user has answered these questions once; do not make them answer again.

1. Read the BRD at the gate's `brd_path` and the architecture at `architecture_path` (and `design/` when UI design is complete).
2. Draft every value the next steps need, citing where each came from:
   - `project_name` — BRD title/project name (fallback: directory or `package.json` name)
   - `description` — 1–2 sentences from the BRD Executive Summary / Project Objective
   - `core_value` — the main business outcome from the BRD objectives
   - `project_type` — infer (a BRD with an approved software architecture is normally **Application**)
   - `complexity` — infer from the number of modules, roles, and integrations (never ask)
   - Requirements sections for the type: core features (BRD functional requirements), tech stack and deployment target (**architecture technology decisions — never suggest a different stack**), data model (BRD entities / architecture data decisions), known constraints (BRD constraints, compliance, integrations), success criteria (BRD acceptance criteria)
3. Show one short confirmation with `AskUserQuestion`:

   > 📋 **Project details — drafted from your approved documents**
   > I filled these in from the BRD (`<brd_path>`) and architecture (`<architecture_path>`), so you don't need to answer them again:
   > - **Name:** … *(BRD title)*
   > - **What we're building:** … *(BRD §1)*
   > - **Core value:** … *(BRD §2)*
   > - **Type / size:** Application · standard *(inferred)*
   > - **Main features:** … *(BRD §3)*
   > - **Technology & deployment:** … *(architecture)*
   > - **Constraints:** … · **Success criteria:** … *(BRD)*

   Options:
   - **Looks correct (recommended)** — "These go into the project file (`.aidd/PROJECT.md`). Nothing else is asked."
   - **Change something** — "Tell me what to change; I update the draft and show it again."
4. For any value that is genuinely missing from both documents, mark it "not found" in the draft and ask only for that value, one question at a time, using the matching question from `gather_core_value` … `requirements_walkthrough` below.
5. Store the confirmed values under the same names those steps use (`core_value`, `description`, `project_name`, `project_type`, `complexity`, and the section data), then continue to `create_project_md`.

Never contradict the approved BRD or architecture. If the user wants a change that conflicts with them, explain that the BRD (`/generate-brd`) or architecture (`/design-application-architecture`) must be revised first.
</step>

<!-- Fallback questions: used only for values the BRD and architecture do not provide (see draft_from_source_artifacts). -->
<step name="gather_core_value">
**Fallback only:** skip this step when `draft_from_source_artifacts` already confirmed this value; run it only for values marked "not found".

**Ask ONE question at a time — instead of batching questions, because single-question flow produces more thoughtful answers and builds conversational momentum.**

**Question 1: Core Value**
```
What's the core value this project delivers?

(Example: "Users can track expenses and see spending patterns")
```

Wait for user response. Store as `core_value`.
</step>

<step name="gather_description">
**Fallback only:** skip this step when `draft_from_source_artifacts` already confirmed this value; run it only for values marked "not found".

**Question 2: What are you building?**
```
What are you building? (1-2 sentences)

(Example: "A CLI tool for managing Docker containers"
 or "An email drip campaign for our SaaS launch"
 or "An automation that syncs CRM contacts to our email platform")
```

Wait for user response. Store as `description`.
</step>

<step name="gather_project_name">
**Fallback only:** skip this step when `draft_from_source_artifacts` already confirmed this value; run it only for values marked "not found".

**Question 3: Project name**

Infer from:
1. Directory name
2. package.json name field
3. Ask if unclear

If obvious, confirm:
```
Project name: [inferred-name]

Is this correct? (yes/different name)
```

Store as `project_name`.
</step>

<step name="detect_project_type">
**Fallback only:** skip this step when `draft_from_source_artifacts` already confirmed this value; run it only for values marked "not found".

**Determine what kind of project this is — instead of assuming everything is a software application, because AIDD manages campaigns, workflows, and other non-code projects equally well.**

Present type selection:
```
What kind of project is this?

[1] Application — software (web app, CLI, API, mobile app)
[2] Campaign — marketing (funnel, ads, email sequence, launch)
[3] Workflow — automation (integrations, processes, pipelines)
[4] Other — tell me what you're building
```

Wait for user response.

**If "4" or "other":**
- Ask: "Describe it briefly — I'll adapt the setup questions."
- Store response, proceed with universal sections only

Store as `project_type`.

**Infer complexity from description + type:**
- **Simple:** description mentions single purpose, 1-2 features, small scope → store `complexity = simple`
- **Standard:** typical scope for the type → store `complexity = standard`
- **Complex:** multi-service, multi-channel, enterprise, or user mentions multiple major systems → store `complexity = complex`

Do NOT ask the user about complexity — infer it. If uncertain, default to `standard`.
</step>

<step name="requirements_walkthrough">
**Fallback only:** skip this step when `draft_from_source_artifacts` already confirmed this value; run it only for values marked "not found".

**Type-adapted requirements gathering. Work through sections conversationally — offer concrete suggestions when the user is stuck, push toward decisions when it's time, let ideas breathe when they need space.**

**Style rules:**
- Present 1-2 related sections at a time, not all at once — instead of dumping every question, because focused conversations produce deeper answers
- If the user already addressed something naturally in prior answers, acknowledge it and move on — instead of re-asking, because repetition kills momentum
- Offer concrete suggestions: "For this kind of project, most builders use X because..." or "Given your timeline, you might consider Y"
- If the user is stuck, propose a direction: "Here's one way this could work: ..."
- If the user is going too broad, gently constrain: "That's ambitious — what's the minimum slice that proves the concept?"

**Section routing by type:**

**Application projects — ask in this order:**
1. **Tech Stack:** Use the approved architecture's technology decisions and deployment target. Ask only if the architecture genuinely does not state them, and never suggest a stack that differs from the approved architecture.
2. **Core Features:** "What are the 3-5 things a user does in this app? What's the minimum slice that proves the concept?"
3. **Data Model (skip if complexity=simple):** "What are the core things this app tracks? How do they relate? Start with 3-5 entities."
4. **Deployment Target (skip if complexity=simple):** "Where does this run? Local dev, cloud, Docker? CI/CD needed?"
5. **Known Constraints:** "Any auth requirements? External APIs you need to integrate? Compliance needs? Hard timeline?"
6. **Success Criteria:** "What does 'working' look like? How will you know this project succeeded?"

**Campaign projects — ask in this order:**
1. **Deliverables:** "What are the deliverables? (landing pages, emails, ad copy, video scripts, etc.)"
2. **Platforms & Tools:** "What platforms are you using? (GHL, ClickFunnels, Mailchimp, Meta Ads, etc.)"
3. **Target Audience:** "Who is this for? What channels will you reach them on? What's the timeline?"
4. **Known Constraints:** "Budget limits? Brand guidelines? Approval chains? Hard deadlines?"
5. **Success Metrics:** "What metrics define success? (conversion rate, open rate, ROAS, lead volume, etc.)"

**Workflow projects — ask in this order:**
1. **Automation Scope:** "What does this automate? What triggers it?"
2. **Integrations & Tools:** "What systems does this connect? APIs, webhooks, platforms involved?"
3. **Data Flow:** "What data goes in, what comes out? Where does it execute — cron, webhook, manual trigger?"
4. **Known Constraints:** "Rate limits? Auth requirements? Error handling needs? SLAs?"
5. **Success Criteria:** "What does 'done' look like? How do you verify it works?"

**Other projects — universal sections only:**
1. **Core Deliverables:** "What are the main things this project produces or delivers?"
2. **Tools Involved:** "What tools, platforms, or technologies are involved?"
3. **Known Constraints:** "Any hard limits, requirements, or timeline constraints?"
4. **Success Criteria:** "How will you know this project succeeded?"

**Adaptive depth:**
- If `complexity = simple`: Ask core features/deliverables + constraints + success criteria only. Skip data model, deployment detail, and any section not essential.
- If `complexity = standard`: Full walkthrough for the selected type.
- If `complexity = complex`: Full walkthrough. After completing, trigger `seed_recommendation` step.

Store all gathered data by section name.

Wait for user response at each section boundary before proceeding.
</step>

<step name="seed_recommendation">
**Skip this step when the pre-init gate has a final BRD and approved architecture (always true in this process) — they already provide the detailed planning SEED would produce.** Otherwise:

**Only triggers if `complexity = complex` OR if user's answers were notably thin across 2+ sections.**

Present SEED recommendation:
```
This project has significant scope. For deeper incubation — detailed planning,
phased breakdown, design decisions, data model design — AIDD has a companion
tool called SEED that specializes in this.

SEED produces a PLANNING.md that AIDD can consume directly.

[1] Install SEED and start there (recommended for complex projects)
[2] Continue with AIDD init using what we've gathered
```

Wait for user response.

**If "1" or "install":**
1. Run: `npx aidd-framework add-skill seed` (or applicable install command)
2. Display: "SEED installed. Starting ideation with your project context..."
3. Hand off to `/seed` — pass project_name, description, core_value, project_type, and any gathered requirements as context
4. Exit init workflow (SEED will handle the rest; user returns via `/seed launch`)

**If "2" or "continue":**
- Proceed to create_project_md with gathered data
</step>

<step name="create_project_md">
**Generate PROJECT.md populated from walkthrough data — instead of skeleton placeholders, because plans built against real requirements produce better output.**

Create `.aidd/PROJECT.md` with index-compatible frontmatter:

```markdown
---
description: "[core_value one-liner from walkthrough]"
type: Project
about: "[project_name]"
---

# [project_name]

## What This Is

[description]

## Core Value

[core_value]

## Current State

| Attribute | Value |
|-----------|-------|
| Type | [project_type] |
| Version | 0.0.0 |
| Status | Initializing |
| Last Updated | [timestamp] |

## Requirements

### Core [Features / Deliverables / Automation Scope — label adapts by type]

[Populated from walkthrough — the 3-5 core items identified]
- [item 1]
- [item 2]
- [item 3]

### Validated (Shipped)
None yet.

### Active (In Progress)
None yet.

### Planned (Next)
[If phases were discussed during walkthrough, list high-level phase goals here]

### Out of Scope
[If user mentioned things they explicitly excluded during walkthrough, capture here]

## Constraints

### Technical Constraints
[Populated from known constraints — tech/platform/deployment limits]
- [constraint 1]

### Business Constraints
[Populated from known constraints — timeline, budget, dependencies]
- [constraint 1]

## Key Decisions

| Decision | Rationale | Date | Status |
|----------|-----------|------|--------|
[If tech stack or approach decisions were made during walkthrough, record them]

## Success Metrics

| Metric | Target | Current | Status |
|--------|--------|---------|--------|
[Populated from success criteria walkthrough — label adapts by type]
| [metric 1] | [target] | - | Not started |

## Tech Stack / Tools

| Layer | Technology | Notes |
|-------|------------|-------|
[Populated from tech stack / platforms / tools walkthrough — adapts by type]
[Application: Framework, DB, Hosting, Auth, etc.]
[Campaign: Platform, Ad tools, Email tool, etc.]
[Workflow: Integration platform, APIs, Scheduler, etc.]

---
*Created: [timestamp]*
```

**If PLANNING.md was imported:** Populate all sections from parsed PLANNING.md data instead of walkthrough data. Preserve all decisions, tech stack choices, phase breakdowns, and constraints from the original document.

**Fallback:** If any section has no data from the walkthrough (user skipped or answered minimally), use a single-line placeholder: `- To be defined during /aidd:plan` — instead of multi-line placeholder blocks, because minimal placeholders signal "not yet explored" without cluttering the document.
</step>

<step name="create_roadmap_md">
Create `.aidd/ROADMAP.md` with index-compatible frontmatter:

```markdown
---
description: "[project_name] — milestone and phase structure"
type: Roadmap
about: "[project_name]"
---

# Roadmap: [project_name]

## Overview
[description]

## Current Milestone
**v0.1 Initial Release** (v0.1.0)
Status: Not started
Phases: 0 of TBD complete

## Phases

| Phase | Name | Plans | Status | Completed |
|-------|------|-------|--------|-----------|
| 1 | TBD | TBD | Not started | - |

## Phase Details

Phases will be defined during `/aidd:plan`.

---
*Roadmap created: [timestamp]*
```

Note: Phase details are populated during planning, not init.
</step>

<step name="create_state_md">
Create `.aidd/STATE.md` with index-compatible frontmatter:

```markdown
---
description: "[project_name] — current position and accumulated context"
type: ProjectState
about: "[project_name]"
---

# Project State

## Project Reference

See: .aidd/PROJECT.md (updated [timestamp])

**Core value:** [core_value]
**Current focus:** Project initialized — ready for planning

## Current Position

Milestone: v0.1 Initial Release
Phase: Not yet defined
Plan: None yet
Status: Ready to create roadmap and first PLAN
Last activity: [timestamp] — Project initialized

Progress:
- Milestone: [░░░░░░░░░░] 0%

## Loop Position

Current loop state:
```
PLAN ──▶ APPLY ──▶ UNIFY
  ○        ○        ○     [Ready for first PLAN]
```

## Accumulated Context

### Decisions
[If any decisions were made during init walkthrough, record them here]

### Deferred Issues
None yet.

### Blockers/Concerns
None yet.

## Session Continuity

Last session: [timestamp]
Stopped at: Project initialization complete
Next action: Run /aidd:plan to define phases and first plan
Resume file: .aidd/PROJECT.md

---
*STATE.md — Updated after every significant action*
```
</step>

<step name="create_aidd_toml">
**Create project manifest and session ledger for BASE-v2 graph integration.**

Reference: @.claude/aidd-framework/templates/aidd-toml.md, @.claude/aidd-framework/references/toml-sync.md

Auto-detect workspace-relative path: determine `path` from cwd relative to workspace root (e.g., if cwd is `/home/user/my-workspace/apps/my-app` and workspace root is `/home/user/my-workspace`, path = `"apps/my-app"`).

Create `.aidd/aidd.toml`:
```toml
name = "[project_name]"
version = "0.0.0"
status = "active"
path = "[workspace_relative_path]"
tags = []

[aidd]
version = "[current AIDD framework version]"

[milestone]
name = "None"
version = "0.0.0"
status = "not_started"
phases = 0

[phase]
number = 0
name = "None"
status = "not_started"
plans_completed = 0

[loop]
position = "IDLE"

[satellite]
groom = true

[stats]
total_plans = 0
total_phases = 0
last_activity = "[ISO timestamp]"
```

Create `.aidd/ledger.toml`:
```toml
# .aidd/ledger.toml — Session history for cost/time attribution
# Append-only. BASE extracts for usage analytics cross-reference.
```

**Note:** aidd.toml and ledger.toml are infrastructure — no extra display or user prompts needed.
</step>

<step name="select_tags">
**Domain-aware tag selection (if BASE v2 available).**

**If `base_v2_available = false`:** Skip this step silently. Tags remain `[]` in aidd.toml.

**If `base_v2_available = true`:**

1. Read available domains from BASE:
   ```bash
   base domain list 2>/dev/null
   ```
   If this fails, try reading domains.toml directly:
   ```bash
   cat .base/domains.toml 2>/dev/null || cat ~/.base-gbl/domains.toml 2>/dev/null
   ```
   Parse domain names from `[[domain]]` tables.

2. Present domain-based tag suggestions:
   ```
   BASE v2 detected. Tags connect your project to BASE domains
   for automatic context injection.

   Available domains:
     [1] BACKEND
     [2] FRONTEND
     [3] DEVELOPMENT
     [4] CONTENT
     ...

   Select tags (comma-separated numbers, or type custom tags):
   Example: "1,3" or "rust, framework, api"
   Press Enter to skip (can add later in aidd.toml).
   ```

3. Parse response:
   - Numbers → map to domain names (lowercased)
   - Text → split by comma, trim whitespace
   - Enter/empty → keep tags as `[]`

4. Update `.aidd/aidd.toml` tags field with selected values.
</step>

<step name="prompt_integrations">
**Ask about optional integrations:**

```
Optional integrations:

Would you like to enable SonarQube code quality scanning?
(Requires SonarQube server and MCP server - can enable later)

[1] Yes, enable SonarQube
[2] Skip for now
```

Wait for user response.

**If "1" or "yes" or "enable":**

1. Prompt for project key:
   ```
   SonarQube project key?
   (Press Enter to use: [project_name])
   ```

   - If user presses Enter: use `project_name`
   - Otherwise: use provided key

2. Create `.aidd/config.md`:
   ```markdown
   # Project Config

   **Project:** [project_name]
   **Created:** [timestamp]

   ## Project Settings

   ```yaml
   project:
     name: [project_name]
     version: 0.0.0
   ```

   ## Integrations

   ### SonarQube

   ```yaml
   sonarqube:
     enabled: true
     project_key: [project_key]
   ```

   ## Preferences

   ```yaml
   preferences:
     auto_commit: false
     verbose_output: false
   ```

   ---
   *Config created: [timestamp]*
   ```

3. Store `integrations_enabled = true`

**If "2" or "skip" or "no":**

Store `sonarqube_enabled = false`
(Don't create config.md yet - check enterprise audit next)
</step>

<step name="prompt_enterprise_audit">
**Ask about enterprise plan audit:**

```
Is this a commercial/enterprise project that needs architectural plan auditing?
(Adds enterprise-grade review step between PLAN and APPLY)

[1] Yes, enable enterprise plan audit
[2] Skip for now
```

Wait for user response.

**If "1" or "yes" or "enable":**

Store `enterprise_audit_enabled = true`

**If "2" or "skip" or "no":**

Store `enterprise_audit_enabled = false`
</step>

<step name="create_config_if_needed">
**Create config.md if any integration was enabled.**

If `sonarqube_enabled` OR `enterprise_audit_enabled`:

Create `.aidd/config.md`:
```markdown
# Project Config

**Project:** [project_name]
**Created:** [timestamp]

## Project Settings

```yaml
project:
  name: [project_name]
  version: 0.0.0
```

## Integrations

### SonarQube

```yaml
sonarqube:
  enabled: [true/false based on sonarqube_enabled]
  project_key: [project_key if enabled]
```

### Enterprise Plan Audit

```yaml
enterprise_plan_audit:
  enabled: [true/false based on enterprise_audit_enabled]
```

## Preferences

```yaml
preferences:
  auto_commit: false
  verbose_output: false
```

---
*Config created: [timestamp]*
```

Store `integrations_enabled = true`

**If neither was enabled:**

Store `integrations_enabled = false`
(Don't create config.md - user can add later via /aidd:config)
</step>

<step name="check_specialized_flows">
**Install the standard workflow profiles and initialize the runtime — in this exact order.**

⚠️ **Never create `.aidd/FLOW-STATE.md` yourself.** The Initialize action creates it. Before the runtime exists, the process guard treats an existing `FLOW-STATE.md` as "runtime missing" and blocks every tool (including reads and file writes) except the Initialize command — and Initialize refuses to run until `.aidd/STATE.md` exists. Creating `FLOW-STATE.md` early therefore locks setup.

1. **Before Initialize**, confirm these exist (create any that are missing; all writes are allowed at this point):
   - `.aidd/PROJECT.md`, `.aidd/ROADMAP.md`, `.aidd/STATE.md`, `.aidd/aidd.toml`, `.aidd/ledger.toml` (from the earlier steps)
   - `.aidd/SPECIAL-FLOWS.md` from `.aidd/SPECIAL-FLOWS.template.md`, replacing project placeholders. Create it now: after Initialize it is a protected file and can no longer be written.
2. **Run Initialize** as its own command: `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Initialize`. This revalidates root-level `.AIDD-PRE-INIT-GATE.md`, archives it as `.aidd/PRE-BOOTSTRAP-GATE.md`, generates `.aidd/SOURCE-ARTIFACTS.md`, creates the ignored live state, and **creates `.aidd/FLOW-STATE.md`** from it.
3. **After Initialize** (the guard allows exactly these two at the `initialize` step, once each):
   - `.aidd/NORMAL-FLOW.md` from `templates/NORMAL-FLOW.md`
   - `.aidd/CR-TEST-FLOW.md` from `templates/CR-TEST-FLOW.md`
4. Advance `initialize` using the archived gate as evidence; the next action becomes Git bootstrap. Never accept chat memory without artifact verification.

If the guard reports "V2 runtime missing" before Initialize has run, `FLOW-STATE.md` was created too early: stop, and ask the user to delete `.aidd/FLOW-STATE.md` (plus `.aidd/NORMAL-FLOW.md` and `.aidd/CR-TEST-FLOW.md` if they exist) by hand, then continue from step 1. Do not work around the guard.

Store `specialized_flows_enabled = true`. Then ask whether the user wants to add project-specific skills beyond the installed normal and CR-test profiles:

```
Do you have specialized skills or commands for this project?
(e.g., /revops-expert, /frontend-design, custom workflows)

[1] Yes, configure now
[2] Skip for now (add later via /aidd:flows)
```

Wait for user response.

**If "1" or "yes" or "configure":**

1. Store `specialized_flows_enabled = true`
2. Route to: @workflows/configure-special-flows.md
3. After completion, return to init confirmation
4. Store `skills_configured_count` from workflow output

**If "2" or "skip" or "no":** Keep the installed standard profiles unchanged. The user can add more later via `/aidd:flows`.
</step>

<step name="confirm_and_route">
**Display confirmation with ONE next action:**

**Display based on enabled features:**

```
✅ Setup complete for [project_name]!
Your BRD, architecture, and UI design decision are now linked to this project,
so every plan and every piece of code will follow them.

▶ Next step: /git-repository-bootstrap
  Checks the Git repository, your commit name/email, and the remote (origin)
  so your work can be saved, reviewed, and shared safely.

Technical details (for experienced users):
════════════════════════════════════════
AIDD INITIALIZED
════════════════════════════════════════

Project: [project_name]
Type: [project_type]
Core value: [core_value]

Created:
  .aidd/PROJECT.md    ✓  (requirements populated from walkthrough)
  .aidd/ROADMAP.md    ✓
  .aidd/STATE.md      ✓
  .aidd/aidd.toml     ✓  (project manifest for BASE-v2 graph integration)
  .aidd/ledger.toml   ✓  (session history for cost/time attribution)
  .aidd/config.md     ✓  (if integrations_enabled: list enabled integrations)
  .aidd/SPECIAL-FLOWS.md  ✓  (normal policy and specialized-flow registry)
  .aidd/FLOW-STATE.md     ✓  (resumable Markdown workflow state)
  .aidd/NORMAL-FLOW.md    ✓  (production workflow profile)
  .aidd/CR-TEST-FLOW.md   ✓  (two-step test workflow profile)
  .aidd/SOURCE-ARTIFACTS.md ✓  (authoritative BRD, architecture, and UI artifact registry)
  .aidd/phases/       ✓

────────────────────────────────────────
▶ NEXT: /git-repository-bootstrap
  BRD, architecture, and UI decision are validated and indexed in .aidd/SOURCE-ARTIFACTS.md.
────────────────────────────────────────

```

Then ask with `AskUserQuestion` (instead of waiting for a typed "yes"):
- **Continue to Git setup (recommended)** — "Runs `/git-repository-bootstrap` now."
- **Ask questions first** — "Nothing runs yet; ask anything about the setup, then continue when ready."

**Note:** Only show config.md when integrations were enabled. Always show the four workflow files.

**Config line detail:** When showing config.md, list what's enabled:
- If sonarqube_enabled: include "SonarQube"
- If enterprise_audit_enabled: include "Enterprise Plan Audit"
- Example: `.aidd/config.md ✓ (SonarQube, Enterprise Plan Audit enabled)`

**Do NOT suggest multiple next steps.** ONE action only.
</step>

</process>

<output>
- `.aidd/` directory structure
- `.aidd/PROJECT.md` (populated from walkthrough or PLANNING.md import)
- `.aidd/ROADMAP.md` (skeleton for planning)
- `.aidd/STATE.md` (initialized state)
- `.aidd/aidd.toml` (project manifest for BASE-v2 graph integration)
- `.aidd/ledger.toml` (session history for cost/time attribution)
- `.aidd/config.md` (if integrations enabled)
- `.aidd/SPECIAL-FLOWS.md`
- `.aidd/FLOW-STATE.md`
- `.aidd/NORMAL-FLOW.md`
- `.aidd/CR-TEST-FLOW.md`
- `.aidd/phases/` (empty directory)
- Verified routing through `.aidd/PRE-BOOTSTRAP-GATE.md` before `/git-repository-bootstrap`
</output>

<error_handling>
**Permission denied:**
- Report filesystem error
- Ask user to check permissions

**User declines to answer:**
- Use single-line placeholder: "- To be defined during /aidd:plan"
- Note that planning will ask for this information

**Partial creation failure:**
- Report what was created vs failed
- Offer to retry or clean up

**PLANNING.md parse failure:**
- Warn: "Couldn't parse all sections from PLANNING.md. I'll use what I can and ask about the rest."
- Fall back to walkthrough for unparsed sections
</error_handling>
