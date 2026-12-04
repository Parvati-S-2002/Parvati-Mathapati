---
description: "Every refund follows one controlled, auditable workflow under one WIN to exactly one correct DOA approver, with over-balance and duplicate refunds blocked"
type: Project
about: "GC Swift Refund Workflow Enhancement"
---

# GC Swift Refund Workflow Enhancement

## What This Is

A demonstration application that runs the whole Payment Services refund lifecycle in GC Swift under one persistent WIN: Case Initiation → Zonal Operation → Refunding → Discrepancy-RTS → BM/ZM Approval and Refund Approval (DOA) → 64VB Pending → HO OPS Finance → Payment Authorization → Exit, with Refund Note generation and DMS archival. External systems (P Asia, TCS Bancs, HB, PAsia System, Salesforce, DMS, email service, UTR API and master-data sources) are simulated inside the application. *(BRD §1)*

## Core Value

Every refund follows one controlled, auditable workflow to exactly one correct DOA approving authority, with refunds above the available balance and duplicate refunds of the same receipt blocked. *(BRD §2, OBJ-001 to OBJ-003)*

## Current State

| Attribute | Value |
|-----------|-------|
| Type | Application (complex) |
| Version | 0.0.0 |
| Status | Initializing |
| Last Updated | 2026-12-04 |

## Requirements

### Core Features

- Case Initiation and data capture with interactive lookups, conditional validation and at least one supporting document (BR-001 to BR-003, BR-022)
- Deterministic DOA allocation (matrix, band, branch, Major Class, LOB, voucher amount), pool claim, no-match hold, maker-checker on DOA changes (BR-009, BR-010)
- Financial controls: account-balance hard-stop, duplicate-refund guard, segregation of duties, amount-change visibility (BR-004, BR-017 to BR-019)
- Zonal Operation and DOA approvals including secure single-use, 48-hour email approve/reject via simulated Salesforce (BR-006, BR-010)
- Refunding, Discrepancy-RTS and return-to-origin routing (BR-007, BR-008)
- Vouchers (create, status, all-or-nothing deletion), 64VB Pending, HO OPS Finance authorization, Payment Authorization with UTR, Exit, Refund Note PDF and DMS archival (BR-005, BR-011 to BR-013, BR-015, BR-016)
- Append-only, read-only Remark History and audit (BR-014)
- Integration failure handling: retry, exception queue, idempotency, daily reconciliation (BR-020)
- User administration, sign-in, lockout, rate limits, field encryption (BR-021)
- Demo Controls screen and seeded data for every role and path (BR-023)

### Validated (Shipped)
None yet.

### Active (In Progress)
None yet.

### Planned (Next)
- To be defined during /aidd:plan

### Out of Scope
- Real integrations with external systems — simulated in this release (BRD §1, DEC-029)
- Production-grade availability, scaling, backup and recovery (DEC-001, DEC-004, DEC-018)
- Malware scanning of uploaded files and MFA (DEC-011, DEC-012)
- Browser end-to-end test tooling (DEC-027)

## Target Users

**Primary:** Payment Services operations — Case Initiator, Zonal Operation user, Refunding user, DOA approving authority, Discrepancy-RTS user, HO OPS Finance user
**Secondary:** DOA / Zonal Operation table maintainer, Enquiry user, User Administrator *(BRD §4.2)*

## Constraints

### Technical Constraints
- Dependencies limited to Node.js, React and PostgreSQL plus the node-postgres (`pg`) driver; no framework, job/PDF/hashing library, test framework or monitoring stack (DEC-028)
- React SPA without JSX or a bundler (`React.createElement`), served as static files (DEC-006)
- Modular monolith, single process; state in PostgreSQL; workstep changes only via the workflow module transition, with Remark History in the same transaction (DEC-005, DEC-008)
- Concurrency-critical rules enforced by database constraints; audit tables insert-only (DEC-009, DEC-025)
- All external systems behind integrations-module interfaces, simulated, 10 s timeout, retry and breaker (DEC-019, DEC-029)
- Desktop-first browsers, WCAG 2.1 AA, 30-second queue polling (DEC-022)
- **UI must follow `design.md` (Generali Central design spec, plain CSS custom properties) and use the logo `docs/brand/generali-central-logo.svg`** — `/ui-design` was explicitly skipped; this is the UI reference during APPLY (developer instruction, 2026-12-04)

### Business Constraints
- Delivered as a demonstration; business owner and sponsor NA in the source; sign-off at client review
- Documents: PDF, JPG, PNG, DOC, DOCX, XLS, XLSX; 10 MB per file; 10 files per case (BRULE-029)

### Compliance Constraints
- No external regulation named (DEC-026); data stays in the country of operation, retained indefinitely (DEC-017)

## Key Decisions

| Decision | Rationale | Date | Status |
|----------|-----------|------|--------|
| ARCH-A single-instance modular monolith demo | Fits Node/React/PostgreSQL-only rule with transactional guarantees | 2026-12-03 | Active |
| App-owned accounts (scrypt, HMAC tokens), no MFA | Developer choice, no extra libraries (DEC-012) | 2026-12-03 | Active |
| UI design skill skipped; UI follows `design.md` + Generali Central logo | Developer instruction at init | 2026-12-04 | Active |

## Success Metrics

| Metric | Target | Current | Status |
|--------|--------|---------|--------|
| Refund paths in BRD §4.6 executable end to end under one WIN | 100% (OBJ-001, OBJ-009) | - | Not started |
| DOA allocation resolves to exactly one approver or holds with alert | 100% (AC-028 to AC-032) | - | Not started |
| Over-balance and duplicate refunds blocked | 100% (AC-014, AC-051) | - | Not started |
| BRD acceptance criteria passing | AC-001 to AC-064 | - | Not started |
| Concurrency-critical rules covered by DB integration tests | 100% (DEC-027) | - | Not started |

## Tech Stack / Tools

| Layer | Technology | Notes |
|-------|------------|-------|
| Frontend | React SPA, no JSX/bundler | DEC-006; styled per `design.md` |
| Backend | Node.js built-in modules (http, crypto, fs, timers) | DEC-005 |
| API | REST/JSON, Markdown API reference | Server-defined form metadata (DEC-007) |
| Database | PostgreSQL + `pg` | Versioned SQL migrations, seed script |
| Auth | scrypt, 10-min HMAC tokens, revocable refresh rows | DEC-012 |
| Jobs | PostgreSQL job table + in-process timer, outbox | DEC-010 |
| PDF | In-house PDF writer | DEC-030 |
| Testing | node:test + assert, separate test DB | DEC-027 |
| Config/secrets | Env file via `node --env-file` | DEC-024 |

## Links

| Resource | URL |
|----------|-----|
| BRD | .brd/gc-swift-refund-workflow-enhancement-brd.pdf |
| Architecture | docs/architecture/gc-swift-refund-workflow-enhancement/architecture.md |
| UI design spec | design.md |

---
*Created: 2026-12-04*
