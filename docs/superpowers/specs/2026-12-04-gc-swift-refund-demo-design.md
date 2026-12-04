# GC Swift Refund Workflow Demo — Design

**Date:** 2026-12-04
**Status:** Draft for approval
**Sources (authoritative):**
- BRD: `.brd/gc-swift-refund-workflow-enhancement-brd.pdf` (v1.1, Final)
- Architecture: `docs/architecture/gc-swift-refund-workflow-enhancement/architecture.md` (ARCH-A, approved 2026-12-03)
- UI spec: `design.md` + logo `docs/brand/generali-central-logo.svg` (`/ui-design` explicitly skipped)

This document does not restate the BRD or the architecture. It decides **how the build is sequenced** and the few calls the sources leave open. Where this document and the BRD or architecture disagree, the BRD and architecture win.

---

## 1. Intent and the why

Build a runnable demonstration of the GC Swift Payment Services refund workflow for client review: one refund under one WIN from Case Initiation to Exit, with DOA governance, financial controls, full audit and simulated external systems (BRD OBJ-001 to OBJ-009).

The developer's priority: **get the happy path clickable first.** Stakeholders should be able to watch a Standalone Refund travel end to end as early as possible; controls, exceptions and failure handling are layered on afterwards without rebuilding anything.

## 2. Goals, non-goals, anti-goals

**Goals**
- An end-to-end clickable Standalone Refund (happy path) by the end of Phase 2.
- Every BRD route in §4.6 demonstrable by the end of the milestone, using seeded users and Demo Controls (AC-001 to AC-064).
- Every concurrency-critical rule (duplicate guard, claim race, append-only audit, all-or-nothing voucher deletion) enforced by the database and covered by a database integration test (DEC-009, DEC-027).

**Non-goals** (from the BRD and architecture)
- Real integrations, production availability/scaling/backup, malware scanning, MFA, browser end-to-end test tooling.
- Hindi or regional-language UI (see §6, call C-2).

**Anti-goals** (failure even if it "works")
- A happy path that has to be rewritten later: Phase 2 must run on the real state machine, real database and real Remark History, not on mocks or client-side state.
- Business rules or validation messages duplicated in React (architecture guardrail: the server owns form rules, DEC-007).
- Any dependency beyond Node.js, React, PostgreSQL and `pg` (DEC-028).
- A UI that does not look like Generali Central (`design.md`).

## 3. Constraints

All constraints of the approved architecture apply unchanged, in particular:
- Modular monolith in one Node.js process, built-in modules only; React SPA without JSX or bundler; PostgreSQL via `pg`; `node:test` against a separate, reset test database.
- A WIN changes workstep only through the workflow module's transition function; each transition writes Remark History in the same transaction; jobs are enqueued in that same transaction (outbox).
- Versioned SQL migrations run by a small script; a seed script recreates schema, masters, users and sample cases.
- UI: `design.md` tokens as plain CSS custom properties, desktop-first (1280 px+) and usable down to 360 px, WCAG 2.1 AA, ₹ amounts with lakh/crore grouping, logo from `docs/brand/`.

## 4. Approaches considered

| | Approach | Trade-off | Verdict |
|---|---|---|---|
| **A** | **Thin real slice, then layers.** Real foundation first, then one Standalone Refund clickable end to end with core fields and always-succeeding simulators; later phases add full rules, exceptions, failure handling, admin and hardening on the same engine. | First showing looks simpler (fewer fields/validations) than the final product. | **Chosen** by the developer: earliest real end-to-end demo, nothing built twice. |
| B | Happy path with full rules per workstep before moving on. | First clickable demo 3–4 phases in instead of 2. | Rejected: delays the developer's priority. |
| C | Clickable React screens on fake data first, backend after. | Fastest to show, but conflicts with DEC-007/DEC-008; much would be rebuilt. | Rejected: breaks the approved architecture. |

## 5. Phase design (approach A)

Each phase ends demonstrable and fully tested. Phase sub-plans are decided in `/aidd:plan`; the scope lines below are the commitment.

### Phase 1 — Foundation
- Repository layout: `server/` (modules per DEC-005), `client/` (static React SPA), `db/migrations/`, `db/seed/`, `test/`; `.env.example` (real `.env` git-ignored).
- Migration runner, seed script, reset-able test database; JSON logging with request id and WIN; `GET /health`.
- Hand-written HTTP router, JSON body parsing, error envelope, input validation helpers.
- Auth core: users and roles tables, scrypt password hashes, 10-minute HMAC access tokens, revocable refresh-token rows, server-side RBAC check on every request. Seeded users for all nine roles plus User Administrator.
- Workflow module: workstep enum, allowed-transition table, single `transition()` function writing Remark History in the same transaction; Remark History table insert-only for the application role.
- Job table + in-process timer + outbox skeleton (no real jobs yet).
- React shell: sign-in page, header with logo, role-aware navigation, "My queue" list (30-second polling), WIN detail page with read-only Remark History; `design.md` tokens in one CSS file.
- **Demo quick sign-in:** on the sign-in page, a list of seeded users that signs in with one click (see call C-1).
- **Demonstrable:** sign in as any role, see an empty queue, open `/health`.

### Phase 2 — Happy path clickable (Standalone Refund → Exit)
Scope is the BRD §4.6.1 main line only, for the branch where LOB is **not** Group ANH/Group Health (Refund Approval only) and the receipt instrument is **not** Cheque/DD/Pay Order (no 64VB hold):
- Case Initiation with core fields only, ≥1 supporting document (type/size checks, quarantine then release), simulated account-balance lookup, Introduce → Zonal Operation.
- Zonal Operation: Approved → Refunding (in-app decision only).
- Refunding: simulated receipt retrieval, voucher creation and Get Status (voucher number, voucher amount, Deviation = No), Voucher Generated + Done → Refund Approval.
- Refund Approval: approver resolved from a seeded single-row DOA mapping (full DOA logic is Phase 4); Approved → HO OPS Finance.
- HO OPS Finance: approve and authorize the Payment Voucher, "Payment approved successfully", Refund Note PDF (in-house writer, WIN + voucher number, DEC-030), simulated PAsia approval → Payment Authorization.
- A minimal demo trigger for the end-of-day UTR update → Exit with Exit date; simulated DMS archival to a local folder.
- Server-defined form metadata (visibility, editability, mandatory, messages) for the fields in scope, used by React to render (DEC-007).
- Read-only Enquiry of any WIN.
- **Demonstrable:** a stakeholder watches one refund go from creation to Exit, switching users with quick sign-in, with Remark History filling in at every step.

### Phase 3 — Complete case data and financial controls
- Full Field Directory (BRD §4.8) for every workstep via form metadata; entity, policy, IMD, Banca and Sales Manager derivation from seeded masters; manual paths when Policy No. is unavailable (BR-001 to BR-003).
- Balance hard-stop (BR-004), duplicate-refund guard by unique receipt-to-active-WIN constraint (BR-017), amount-change visibility (BR-019).
- AES-256-GCM field encryption for Bank Customer ID, Bank Employee Code, FG Bank Branch Staff ID (DEC-023).
- File existence and hash check on entering each approval workstep; missing-evidence flag and re-upload (BR-022).
- Masters seeded (MST-001 to MST-016), including sample lists (call C-3).

### Phase 4 — DOA governance
- DOA matrices by refund type and GC&C Flag, bands by voucher amount, branch/Major Class/LOB keys (BR-009, BRULE-015 to BRULE-020).
- Shared pool queue with first-to-claim by conditional update; no-match/conflict hold in Refunding with maintainer alert.
- BM/ZM Approval route for Group ANH/Group Health, then Refund Approval.
- Segregation of duties: initiator or last editor cannot approve (BR-018).
- DOA and Zonal Operation table maintenance screens with maker-checker and audit.

### Phase 5 — Exception and alternate routes
- Rejection loops from Zonal Operation (→ Exit as rejected), BM/ZM, Refund Approval and HO OPS Finance (→ Refunding) with mandatory remarks.
- Deviation = Yes → Zonal Operation review.
- RTS → Discrepancy-RTS → Resolved (return to origin) or RTS Discard → Zonal Operation → Discard Approved (all-or-nothing voucher deletion in GC Swift and core, then Exit) or Discard Reject.
- 64VB Pending: timer checks, manual Cleared/Bounced by HO OPS Finance, Bounced → Exit, ageing alert.
- Partial/duplicate UTR handling.

### Phase 6 — Email approvals and notifications
- Email outbox shown in an in-app "Mailbox" view; NOTIF-001 to NOTIF-010.
- Single-use, 48-hour, approver- and WIN-bound approve/reject links via the simulated Salesforce endpoint calling a signed GC Swift API (DEC-013); late, duplicate and wrong-WIN actions rejected and audited.

### Phase 7 — Integration resilience and Demo Controls
- All simulators behind integrations-module interfaces with configurable delay and failure switches; 10-second timeout, 5 retries with exponential backoff, circuit breaker (5 failures / 60 s) (DEC-019).
- Exception queue owned by HO OPS Finance; idempotent handlers; daily reconciliation view (BR-020).
- Full Demo Controls screen for the User Administrator: set 64VB status per receipt, trigger end-of-day UTR, switch systems to slow/failing (BR-023). Replaces the Phase 2 minimal trigger.

### Phase 8 — User administration and hardening
- User Administrator screens: create user, roles, initial password, disable, reset with forced change (BR-021).
- Password policy, 5-failure lockout for 15 minutes, in-memory rate limits on login, reset, email-action and upload (DEC-016).
- Quick sign-in placed behind a demo flag (call C-1).
- Accessibility pass against WCAG 2.1 AA and responsive check at 1280 / 768 / 360 px; Markdown API reference completed.

## 6. Calls made in this design (not developer decisions — correct if wrong)

| ID | Call | Reason |
|---|---|---|
| C-1 | Demo quick sign-in (one-click seeded users) from Phase 1; from Phase 8 it is shown only when `DEMO_QUICK_SIGNIN=true` in the env file (default `false`). Real password sign-in exists from Phase 1. | Makes the happy-path demo fast to present without weakening BR-021 once hardening lands. |
| C-2 | English-only UI; Unicode-safe text and ₹ lakh/crore formatting. | The BRD does not require other languages; `design.md` lists it as a principle, not a requirement. |
| C-3 | MST-002 (Major Class list) and MST-011 (Discrepancy Reasons) seeded with clearly labelled sample values, replaceable from seed files. | The BRD marks both as "to be supplied by the business" (DEP-011, DEP-012). |
| C-4 | Phase 2 uses a single seeded DOA mapping row; the real DOA engine replaces it in Phase 4 behind the same allocation function. | Keeps the happy path real without pulling DOA complexity forward. |
| C-5 | Demo dataset: about 20 seeded cases across worksteps plus at least one user per role. | Enough to show every queue populated (DEC-002). |

## 7. Left to the builder

- Sub-plan split inside each phase, module file layout inside `server/`, table and column names, API route names (documented in the Markdown API reference).
- Exact seed contents beyond C-3 and C-5.
- Visual details not specified by `design.md`, staying within its tokens and components.

---

## AIDD Planning Handoff

For `/aidd:plan`. Record these phases in `.aidd/ROADMAP.md` for milestone **v0.1 Initial Release**:

| Phase | Name | Goal (one line) | Key BRD refs |
|---|---|---|---|
| 1 | Foundation | Runnable app with DB, migrations, seed, auth, RBAC, workflow state machine, Remark History and React shell | BR-014, BR-021 (core), DEC-005–DEC-012, DEC-020, DEC-024–DEC-027 |
| 2 | Happy path clickable | One Standalone Refund clickable from Case Initiation to Exit on the real engine | BR-001 (core), BR-005, BR-006, BR-007, BR-010, BR-012, BR-013, BR-015, BR-016; AC-001 |
| 3 | Complete case data and financial controls | Full field directory, derivations, balance hard-stop, duplicate guard, encryption, missing evidence | BR-001–BR-004, BR-017, BR-019, BR-022 |
| 4 | DOA governance | Deterministic DOA allocation, pool claim, BM/ZM route, segregation of duties, maker-checker | BR-009, BR-010, BR-018; AC-028–AC-032 |
| 5 | Exception and alternate routes | Rejections, deviation, RTS/Discard with voucher deletion, 64VB Pending | BR-005, BR-008, BR-011; AC-036–AC-038 |
| 6 | Email approvals and notifications | Mailbox outbox, notifications, secure single-use email approvals | BR-006, NOTIF-001–NOTIF-010; AC-021–AC-023 |
| 7 | Integration resilience and Demo Controls | Retry, breaker, exception queue, reconciliation, full Demo Controls | BR-020, BR-023; AC-055–AC-064 |
| 8 | User administration and hardening | User admin, lockout, rate limits, demo-flag sign-in, accessibility pass | BR-021; DEC-016, DEC-022 |

**Planning rules for every phase**
- TDD (`/superpowers:test-driven-development`) during APPLY; concurrency-critical rules get database integration tests.
- Any UI work reads `design.md` and uses the logo in `docs/brand/`.
- Every proposed dependency is checked against DEC-028 (Node.js, React, PostgreSQL, `pg` only).
