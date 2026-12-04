---
name: phase-security-review
description: Use when reviewing a completed AIDD development phase for source-code security issues, recording phase findings, or fixing approved security findings.
metadata:
  version: "2.0.1"
  update_note: "Uses the Graphify code graph (when it exists) to find shared controls and data flows before reading files."
---

# Phase security review

Review one completed AIDD phase against implemented behavior, the 12 required review areas, and the compact Markdown OWASP profile. The first invocation is assessment-only: write `security-issues.md`, present the findings, and wait for the user's fix decision. Create `security-log.md` only after implementing at least one approved fix.

Resolve relative links from the directory containing this `SKILL.md`. Keep OWASP material progressively disclosed: read the small profile, apply only relevant ASVS chapters, and load API or runtime guidance only when its applicability condition is met.

## Select the phase and scope

1. Find the project root containing `.aidd/STATE.md` and `.aidd/phases/`. If the user supplied a phase ID or folder name, use that exact phase. Otherwise choose the latest phase directory containing at least one `*-SUMMARY.md`; a phase merely marked current or planned is not complete enough. Ask only when selection remains ambiguous.
2. Read `.aidd/STATE.md`, `.aidd/ROADMAP.md`, every `*-SUMMARY.md` and relevant `*-PLAN.md` in the selected phase, plus project security and design requirements. Treat prose as evidence of intent, then verify it against code, configuration, and tests.
3. Build application-wide context efficiently. Inventory the codebase and production configuration, then inspect the phase-touched paths and every shared control, middleware, service, trust boundary, and data flow they depend on. Expand further when evidence crosses those boundaries; do not exhaustively load unrelated source files. To find shared controls, trust boundaries and data flows: if `graphify-out/graph.json` exists, first use `graphify query "<question>"`, `graphify path "<A>" "<B>"` or `graphify explain "<concept>"` to find the relevant code, then read only the files they point to. The graph reflects the code at the last phase end, so use `git diff` and read directly any file changed in the current phase. Never read `graph.json` itself.
4. Use Git history and changed-file lists when available. Include a pre-existing issue only when it affects the phase's behavior, and label its origin `pre-existing` or `unknown` rather than claiming this phase introduced it.
5. Write reports directly in the selected phase directory: `.aidd/phases/<phase-folder>/security-issues.md` and, after approved fixes, `security-log.md`. Do not create a `summary/` subfolder. Preserve existing human decisions and notes.

## Apply OWASP selectively

1. Read [references/owasp-review-profile.md](references/owasp-review-profile.md) for every assessment. Apply OWASP Top 10:2025 as a gap analysis after the 12 areas.
2. Use the ASVS 5.0.0 chapter mappings in the Markdown profile as the detailed verification guide. Default to applicable Level 1 intent. Add Level 2 or 3 depth only when project requirements or phase risk justify it; this does not establish whole-level compliance.
3. Record exact requirement IDs only when an already available authoritative source was actually checked. Otherwise record the applicable ASVS chapter and state that requirement-level verification was not performed.
4. Apply OWASP API Security Top 10:2023 by reading [references/owasp-api-security-top10-2023.md](references/owasp-api-security-top10-2023.md) only when the phase adds or affects machine-consumed APIs, service endpoints, webhooks, or outbound API consumption.
5. Read [references/owasp-runtime-testing.md](references/owasp-runtime-testing.md) only when runtime testing is feasible, a dependency scan is applicable, or remediation needs OWASP Cheat Sheet guidance.
6. Do not create findings merely to populate an OWASP category. Map one evidenced issue to every defensible identifier without duplicating the finding. Never claim “OWASP compliant” from this phase review.

## Gather evidence

- Identify trust boundaries, exposed routes, users and roles, stored data, dependencies, configuration, external services, and relevant tests. Trace untrusted inputs to privileged operations and sensitive outputs.
- Run existing non-destructive tests relevant to the phase. Run safe negative tests only against an authorized local or test application when setup and test credentials are available. Static inspection cannot prove deployed enforcement.
- Use versioned WSTG identifiers for runtime procedures. Run ZAP only against an explicitly authorized local or test target. Do not install tools, update vulnerability databases, or scan production without separate authorization.
- Use OWASP Dependency-Check only when it is already available and applicable to changed dependencies, lockfiles, build pipelines, or container images, or when no recent equivalent scan exists. Otherwise use an available ecosystem audit and record the gap.
- Mark checks `not tested` or `partial` when the necessary application, credentials, environment, or scanner is unavailable.
- Never print secrets, tokens, passwords, or sensitive personal data into reports or tool output. Redact evidence while retaining the file, line, route, or configuration key needed to investigate it.

## Assess these 12 areas

Evaluate every applicable area, but keep `security-issues.md` focused on actual findings and material coverage gaps. Do not add a 12-row pass/fail table per area or an ASVS compliance table. Clean areas appear only through the `Checks run` table described below, which records checks actually performed and their results.

1. **Authentication:** protected endpoints, missing/invalid/expired credentials, session or JWT verification, bypass paths.
2. **Authorization:** server-side roles and permissions, object ownership, IDOR, tenant or student data isolation.
3. **Input validation:** body, query, path, headers, cookies, files, and external inputs; types, bounds, allowed values, unexpected fields.
4. **SQL injection:** parameterization and dynamic query construction; also inspect other injection sinks when relevant.
5. **XSS:** user-controlled output, unsafe HTML APIs, template escaping, and sanitization at genuine HTML sinks.
6. **Sensitive data exposure:** API responses, logs, storage, debug output, credentials, tokens, and personal data.
7. **Secrets management:** hardcoded or committed secrets, environment/config files, Docker and CI settings, secret handling.
8. **Password security:** storage, hashing, default credentials, reset-token strength/expiry, password logging and responses.
9. **API security:** CORS, allowed methods, authentication and authorization, rate limiting, request size, error responses, exposed routes.
10. **File uploads:** file size and content checks, spoofed MIME types, names and paths, executable content, storage and access controls, malware scanning where required.
11. **Dependencies:** known vulnerabilities, suspicious or unnecessary new packages, lockfiles, version changes, container base images.
12. **Error handling and information leakage:** stack traces, SQL details, internal paths/configuration, and safe client-facing errors.

Also inspect production configuration and ask: **Did AI-generated work introduce a route, trust boundary, permission, data flow, dependency, or external service without a matching control and regression test?** Record it under the relevant existing area and OWASP mapping; do not invent another pass/fail category.

## Write `security-issues.md`, then stop for a decision

Write or update `security-issues.md` even when there are no confirmed findings. Use this structure, in this order:

1. `# Security Review: Phase <N> — <name>`, then a two-column `| Item | Value |` table with rows: Phase (plans covered), Review date, Code revision, Read (plans, summaries, state/roadmap/project docs, source and config files read). Add OWASP profile versions used and the selected ASVS level, chapters and requirement IDs as extra rows (or one short line below the table).
2. An **Attack surface now** paragraph: routes grouped by access level (unauthenticated, any valid token, privileged roles), plus CLIs, jobs, or external services. Optionally add **What this review did differently from the tests** when runtime probes went beyond the existing tests.
3. `## Summary`: a table `| ID | Severity | Confidence | Title | Status |` with one row per finding (stable IDs `SEC-<phase-number>-001`, etc.; Status starts as `Open`). Follow it with one line naming hypotheses and relevant earlier-phase items that are unchanged.
4. One `## SEC-<n>-<nnn> — <title>` section per finding, with bullets: Severity and Confidence; Origin (`introduced`, `pre-existing`, or `unknown`); Location (file and line); Evidence; Misuse path (attacker precondition); Impact; Proposed fix; Verification test; and `Needs from you` when a decision such as a schema change is required. Add a mapping bullet with defensible `OWASP Top 10`, `OWASP API`, `ASVS` and `WSTG` identifiers; use `not mapped` rather than guessing.
5. `## Hypothesis` (or `## Hypotheses`): unvalidated items that need a decision, clearly not counted as findings.
6. `## Carry-forward notes`: items already planned for later phases or left open by the user's earlier choice.
7. `## Checks run`: a table `| Check | Result |` with one row per check actually performed (test command and counts, dependency audit, route map and code sweep, each runtime probe, header checks, relevant earlier tests). Never list a check that did not run, and never put an area in this table merely to say it is clean.
8. `## Coverage gaps`: relevant environments, scanners, or tests that could not run, and anything not exercised. A clean scanner result alone does not prove an area passed.

Separate confirmed issues from hypotheses. Keep the report to findings, evidence and gaps.

After writing `security-issues.md`, show its path and a concise finding summary. If actionable findings exist, ask whether to fix all, selected IDs, or none. Stop before modifying application code, tests, dependencies, or configuration. If no actionable findings exist, report coverage gaps and stop; do not create `security-log.md`.

## After the user chooses fixes

On a later invocation, re-read `security-issues.md` and the selected IDs. Fix only approved issues and necessary regression tests under the project's development rules. Verify each fix with relevant tests and scanner reruns when available; an edit alone is not verification.

Create or update `security-log.md` only after at least one approved fix is implemented. For each attempted finding, record its ID, the user's decision, exact files and changes, tests/scans and results, unresolved risk, and status (`verified fixed`, `implemented but unverified`, or `not fixed`). Preserve earlier entries and original evidence. State unverified fixes plainly.

## Common mistakes

- Loading the entire ASVS catalogue instead of selecting relevant chapters and requirements.
- Treating the Top 10 as a complete verification standard or claiming compliance.
- Running API, ZAP, or dependency workflows when their applicability or authorization gate is absent.
- Creating duplicate findings for the 12-area, Top 10, API Top 10, and ASVS views of the same defect.
- Fixing an obvious issue during the first assessment instead of pausing for the user's decision.
