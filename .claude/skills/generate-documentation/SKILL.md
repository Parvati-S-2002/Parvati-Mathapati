---
name: generate-documentation
description: Use when creating or updating the project's technical guide and non-technical product guide — at the AIDD documentation step before the phase push and PR, or any time the user asks to document or refresh the project's documentation.
metadata:
  version: "1.0.0"
---

# Generate documentation

Keep two living documents up to date for the project:

| File | Reader | Purpose |
|---|---|---|
| `docs/technical/TECHNICAL-GUIDE.md` | Developers | How the system is built, set up, run, tested and secured |
| `docs/business/PRODUCT-GUIDE.md` | Managers, clients, end users | What the product does and how to use it, in plain language |

Always update these same two files. Never create versioned copies (no `-v2`, no dated files).

## When this runs

- **In the AIDD process:** at the `documentation` step, after the Graphify commit and before the phase transition, push and PR. The developer must approve the updated documents before the phase continues. The documents are committed with the phase transition commit.
- **Standalone:** when the user asks for it (`/generate-documentation`). Outside the documentation step, the process guard may not allow writing to `docs/` (for example during PLAN); if a write is blocked, tell the user the documents are updated at the documentation step and stop.

## Sources

Use both the code and the project's records. Read only what you need.

1. **Project records:** `.aidd/SOURCE-ARTIFACTS.md` (paths of the BRD, architecture and UI design), `.aidd/PROJECT.md`, `.aidd/ROADMAP.md`, and this phase's `*-SUMMARY.md`, `*-code-review.md` and `security-issues.md` files under `.aidd/phases/`.
2. **The code:** the actual source tree, configuration files, dependency manifests (`package.json`, `requirements.txt`, `pom.xml`, `*.csproj`, …), scheduled-job definitions (crontab files, `node-cron`/`APScheduler`/Celery beat/Quartz/Hangfire/`@Scheduled` code, CI or cloud schedulers), database migrations or models, API routes and tests.
3. **Graphify (if `graphify-out/graph.json` exists):** use `graphify query`, `graphify path` and `graphify explain` to find modules, relationships and entry points quickly.

**The code wins.** When records and code disagree (for example, the BRD planned a feature that was not built), document what the code actually does, and list the planned-but-missing item under Limitations (product guide) or Known limitations (technical guide).

## Process

1. **Find what changed.** Read this phase's SUMMARY files and `git log` / `git diff` for the phase branch against the base branch. If the documents don't exist yet, treat everything built so far as new.
2. **Read the current documents** if they exist.
3. **Update only the affected sections.** Keep correct existing content as it is. Remove or change content only when it is no longer true, and mention the removal in the phase history entry.
4. **Add one history entry per phase** at the top of the history section of each document (newest first). If an entry for the same phase already exists (re-run), update it instead of adding a duplicate.
5. **Check before finishing:**
   - Every section in the templates below is present (write "Not applicable yet." when there is nothing to say).
   - No secrets: never write passwords, API keys, tokens, connection strings or real personal data. Name environment variables only.
   - Every file path, command, endpoint, table, dependency and scheduled job named in the technical guide exists in the code.
   - The product guide contains no code, file paths or technical jargon. Explain any unavoidable term in plain words.
   - Neither document mentions the AIDD process, the process guard, workflow state or tooling problems (for example a missing script or a blocked command). Report those to the user in the chat instead.
6. **Show the user** a short summary: which sections changed in each document and the new history entries. In the AIDD process, then ask the user to review both files and type `approve`. After approval, advance with either document as evidence:
   `powershell.exe -NoProfile -File .claude/hooks/workflow-control.ps1 -Action Advance -Evidence docs/technical/TECHNICAL-GUIDE.md`

## Technical guide template — `docs/technical/TECHNICAL-GUIDE.md`

```markdown
# <Project name> — Technical Guide

> Living document, updated every phase. Last updated: <date>, Phase <N>.

## 1. Overview
What the system is, the tech stack (languages, frameworks, database, hosting) and its main parts.

## 2. Architecture
How the parts fit together (frontend, backend, database, external services). A simple text or Mermaid diagram is welcome.

## 3. Project structure
Main folders and modules, and what each is responsible for.

## 4. Setup and running
Prerequisites, install steps, environment variables and configuration (names and purpose only, never values), and how to run locally.

## 5. Dependencies
- **Libraries and packages:** main runtime and development dependencies from the dependency manifests, with version and what each is used for (group minor utilities instead of listing every package).
- **External services:** third-party APIs, email/SMS providers, payment gateways, cloud storage, auth providers — what each is used for and which configuration names it needs.
- **System requirements:** runtimes and tools needed (for example Node 20, Python 3.12, PostgreSQL 16).

## 6. Scheduled jobs (cron)
Every scheduled or background job: name, schedule (cron expression and plain meaning, e.g. `0 2 * * *` = every day at 02:00), what it does, where it is defined (file or scheduler), and what happens if it fails. Include queue workers and recurring tasks. Write "No scheduled jobs yet." if there are none.

## 7. APIs
Endpoints or interfaces: method, path, purpose, main inputs and outputs, auth needed. Summarise; don't copy code.

## 8. Data model
Main tables or entities, key fields and relationships.

## 9. Key flows
How the important features work internally (for example, login, approval flow), step by step across components.

## 10. Testing
How to run the tests, what they cover, and where test logs are kept.

## 11. Security
Authentication, roles and permissions, and the important points from the phase security reviews (fixed and accepted risks).

## 12. Known limitations and technical debt
Open issues, deferred items and planned-but-not-built features.

## 13. Changes by phase
### Phase <N> — <short title> (<date>)
- What was added or changed technically (modules, APIs, tables, config).
```

## Product guide template — `docs/business/PRODUCT-GUIDE.md`

```markdown
# <Product name> — Product Guide

> Living document, updated every phase. Last updated: <date>, Phase <N>.

## 1. What the product is
Its purpose and the problem it solves, in plain language.

## 2. Who uses it
User roles and what each role can do.

## 3. Features
Each feature in simple words, marked **Available** or **Planned**.

## 4. How to use it
The main user journeys, step by step (for example, "Applying for leave").

## 5. Business rules
Important rules the product follows (for example, "Leave longer than 5 days needs manager approval").

## 6. Limitations
What is not included yet or is out of scope.

## 7. What's new
### Phase <N> — <short title> (<date>)
- What users can now do, in plain language.
```

## Writing style

- **Technical guide:** precise and concise; use code formatting for paths, commands, endpoints and names.
- **Product guide:** short sentences, everyday words, no code, file paths, screenshots or design links. Write for someone who has never seen the code.
- Write in the same language as the project's BRD.
