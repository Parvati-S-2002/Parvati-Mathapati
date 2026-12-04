# GC Swift Refund Workflow Enhancement — Approved Software Architecture

## Status and scope

- Status: Approved
- Selected approach: ARCH-A — Single-instance modular monolith demo
- Approved by: developer
- Approved at: 2026-12-03T15:58:38+05:30
- Scope: Software architecture and technology stack for a new Refund workflow demo application (Node.js, React, PostgreSQL only) with simulated external systems application.

## Architecture drivers and constraints

- Scope: the application implements the whole refund workflow (Case Initiation, Zonal Operation, Refunding, Discrepancy-RTS, BM/ZM Approval, Refund Approval, 64VB Pending, HO OPS Finance, Payment Authorization, Exit) under one persistent WIN (BRD s4.6, BRULE-033).
- Eight roles: Case Initiator, Zonal Operation user, Refunding user, DOA approving authority, Discrepancy-RTS user, HO OPS Finance user, DOA/Zonal table maintainer, Enquiry user (BRD s4.1).
- DOA allocation is deterministic from matrix, band, branch, Major Class, LOB and voucher amount, with pool allocation (first to claim), no-match hold, maker-checker on DOA changes and segregation of duties (BRD BRULE-015 to BRULE-020).
- Email approve or reject for Zonal Operation and DOA approvers: single-use link tied to approver and WIN, 48-hour expiry, identity verified, late or duplicate actions rejected, all actions audited (BRD BRULE-022).
- Interactive lookups, voucher creation and deletion (all-or-nothing), balance hard-stop, duplicate-refund guard, end-of-day UTR update, 64VB rechecks, DMS archival after Exit, daily reconciliation, retry then exception queue owned by HO OPS Finance (BRD BR-004, BR-005, BR-017, BRULE-031).
- Documents: at least one supporting document per case; PDF, JPG, PNG, DOC, DOCX, XLS, XLSX; 10 MB per file; 10 files per case; Refund Note PDF after Payment Voucher authorization (BRD BRULE-029).
- Audit: append-only read-only Remark History with entry and completion times, user, decision, remarks and discrepancy reason; DOA change, voucher, email-action and segregation attempts recorded (BRD BR-014).
- Developer scope decision: this is a demo application. The only dependencies are Node.js, React and PostgreSQL (with the PostgreSQL client driver for Node, which Node does not provide). Tests are included. External systems are simulated inside the application.
- Developer decisions kept from the earlier review: React frontend, app-owned user accounts and passwords without MFA, local-disk case files with no backup, no cache, data and backups stay in the country of operation, indefinite retention, no named regulation.

## Approved approach

**Single-instance modular monolith demo.** One Node.js process with strict module boundaries, one PostgreSQL database, a React client, an in-process job runner and simulated external systems.

Fit: Fits a demo restricted to Node.js, React and PostgreSQL while keeping the transactional guarantees the BRD needs.

Principal trade-offs:

- No redundancy or scaling.
- Simulated integrations are unverified against real systems.
- Hand-written HTTP, validation, PDF and job code.

## System context and boundaries

```mermaid
flowchart LR
  N1["React SPA"] --> N2["Node.js application"]
  N2["Node.js application"] --> N3["PostgreSQL"]
  N2["Node.js application"] --> N4["Local file disk"]
  N5["Job runner (timer)"] --> N3["PostgreSQL"]
  N5["Job runner (timer)"] --> N6["Simulated external systems"]
```

- system-boundaries: Modular monolith in one Node.js process (DEC-005).

## Component responsibilities

Component responsibilities follow the boundaries in the approved flow and decision register. Components must expose explicit interfaces and own their internal data and behavior.

## Request, data, and asynchronous flows

```mermaid
flowchart LR
  N1["React SPA"] --> N2["Node.js application"]
  N2["Node.js application"] --> N3["PostgreSQL"]
  N2["Node.js application"] --> N4["Local file disk"]
  N5["Job runner (timer)"] --> N3["PostgreSQL"]
  N5["Job runner (timer)"] --> N6["Simulated external systems"]
```

## Frontend architecture

- frontend: React SPA without a build tool, server-defined form metadata, desktop browsers, WCAG 2.1 AA, 30-second polling (DEC-006, DEC-007, DEC-022).

## Backend architecture

- backend: Embedded state machine, transactional outbox, idempotent handlers, database-enforced concurrency (DEC-008, DEC-009, DEC-010).

## Data and storage architecture

- data: PostgreSQL with constraints, indefinite retention, in-country data (DEC-009, DEC-017).
- storage: Local disk with quarantine and type/size checks, no backup, no malware scan (DEC-011, DEC-014).

## Caching decision

- caching: No cache (DEC-015).

## Rate limiting and abuse protection

- rate-limiting: In-memory limits on login, reset, email-action and upload (DEC-016).

## Queues, events, and background work

- queues-events: PostgreSQL job table with in-process timer and outbox (DEC-010).

## Workload distribution and scaling

- workload-distribution: Single process (DEC-018).
- scaling: No scaling in the demo; triggers recorded for production (DEC-018).

## Integrations

- integrations: All external systems simulated behind integrations-module interfaces with timeout, retry and breaker (DEC-013, DEC-019, DEC-029).

## Identity, security, privacy, and compliance

- security: App-owned accounts with scrypt and signed tokens, RBAC, append-only audit, field encryption (DEC-012, DEC-023, DEC-025).
- privacy: Data stays in the country; retained indefinitely (DEC-017).
- compliance: No external regulation named (DEC-026).

## Reliability, backup, and recovery

- reliability: No redundancy; manual restart; file loss handled by missing-evidence flag (DEC-001, DEC-014, DEC-021).
- backup-recovery: No automated backup; reseed script; no file backup (DEC-004, DEC-014).

## Observability, configuration, and secrets

- observability: JSON logs, health endpoint and in-app queues; no stack (DEC-020).
- configuration: Env-file configuration; masters in database (DEC-024).
- secrets: Environment variables from an excluded env file (DEC-024).

## Approved technology stack

| Area | Selected | Considered alternatives | Rationale |
|---|---|---|---|
| Frontend | React single-page application without JSX or a bundler | React with a bundler and JSX | React is specified; no other frontend dependency is allowed. |
| Backend runtime | Node.js with built-in modules only (http, crypto, fs, timers) | NestJS, Java Spring Boot | Dependency rule: Node.js, React and PostgreSQL only. |
| API style | REST over HTTP with JSON, documented in a Markdown API reference | OpenAPI tooling, GraphQL | No API tooling dependency. |
| Primary database | PostgreSQL with the node-postgres (pg) driver | MariaDB | Constraints, row locking and privileges the guards need; pg is the unavoidable client for Node. |
| Authentication tokens | scrypt password hashing and 10-minute HMAC-signed access tokens from Node crypto, plus revocable refresh-token rows in PostgreSQL | Hashing and JWT libraries | Built-in crypto avoids extra packages while keeping revocation. |
| Background jobs | PostgreSQL job table polled by an in-process timer | pg-boss, message broker | No job library is allowed. |
| Configuration and secrets | Environment variables loaded with Node --env-file from an excluded file | Secrets server | No secrets product is allowed. |
| Observability | Structured JSON log lines on stdout and a health endpoint | Metrics and alerting stack | No monitoring product is allowed. |
| Refund Note PDF | Small in-house PDF writer in Node | PDF library, Headless browser | No PDF library is allowed. |
| Testing | Node built-in test runner (node:test with assert) against a separate PostgreSQL test database | Jest or Vitest, Playwright | Tests are required; no test framework dependency is allowed. |
| Field encryption | AES-256-GCM through Node crypto | Encryption library | Built-in primitive. |

## Decision register

### DEC-001 — Availability target

- Decision: Demo availability: one application process and one PostgreSQL instance. No redundant instances, load balancer or database standby. A restart is acceptable.
- Rationale: The developer reduced the scope to a demo.
- Important trade-off: An instance or database failure stops the demo until restarted.
- Reconsider when: Before any production use, move to redundant stateless instances and a database standby.
### DEC-002 — Scale design point

- Decision: Demo scale: a handful of concurrent users and a seeded set of cases. No capacity engineering or load testing is performed; the schema keeps the indexes needed for the DOA pool, receipt link and Remark History by WIN.
- Rationale: Demo use.
- Important trade-off: No evidence the system holds production volume.
- Reconsider when: Revisit before production, when users exceed about 100 or daily cases exceed about 1,000.
### DEC-003 — Latency target

- Decision: Application work p95 at or below 1 second. Simulated external lookups answer immediately by default with a configurable delay and failure switch; external calls keep a 10-second timeout and fail safe with a retry action.
- Rationale: Keeps the BRD behaviour testable in a demo.
- Important trade-off: Real core-system latency is not exercised.
- Reconsider when: Revisit with real systems.
### DEC-004 — Recovery point objective

- Decision: No automated backup. The demo database is rebuilt from a seed script; committed demo data after the last seed may be lost.
- Rationale: Demo data is disposable.
- Important trade-off: No recovery of manually created demo data.
- Reconsider when: Add point-in-time recovery before holding real data.
### DEC-005 — System style

- Decision: Modular monolith in one Node.js process using only Node built-in modules: workflow, DOA allocation, cases and receipts, vouchers and payments, documents, notifications and email approval, audit, masters and configuration, integrations, and an in-process job runner.
- Rationale: Strong transactional needs across worksteps and audit, and a single dependency set.
- Important trade-off: Releases are coupled; hand-written HTTP routing and validation replace a framework.
- Reconsider when: Split a module into a service only if it needs independent scaling or release.
### DEC-006 — Frontend rendering model

- Decision: React single-page application served as static files and written without JSX (React.createElement) so no bundler or transpiler is needed. It consumes a JSON API.
- Rationale: React is specified by the developer; no other frontend dependency is allowed.
- Important trade-off: More verbose component code and no frontend build tooling.
- Reconsider when: Add a build tool only if the one-dependency rule is lifted.
### DEC-007 — Form rules contract

- Decision: The API returns, per case and workstep, each field's visibility, editability, mandatory state and messages. React renders from it and the server revalidates every submit, including read-only inheritance.
- Rationale: Per-workstep rules and exact validation messages exist once.
- Important trade-off: The metadata endpoint must be designed carefully.
- Reconsider when: No trigger recorded.
### DEC-008 — Workflow orchestration

- Decision: Embedded state machine: explicit worksteps and allowed transitions in the workflow module; each transition committed in one database transaction with its Remark History row.
- Rationale: Routes are fixed by business rules; audit must commit atomically with the transition.
- Important trade-off: A route change needs a code change.
- Reconsider when: Reconsider a workflow engine if business users must change routes without a release.
### DEC-009 — Primary data store

- Decision: PostgreSQL with ACID transactions, accessed through the node-postgres (pg) driver, the one supporting package because Node has no built-in PostgreSQL client. Unique constraint on receipt-to-active-WIN link for the duplicate-refund guard; conditional update for first-to-claim; foreign keys for audit links; single organisation.
- Rationale: The duplicate guard, claim race, maker-checker and all-or-nothing state changes need hard guarantees.
- Important trade-off: Vertical scaling only.
- Reconsider when: Revisit partitioning if Remark History size breaches the latency target.
### DEC-010 — Background work mechanism

- Decision: A PostgreSQL job table polled by a timer in the same Node process using row locks (FOR UPDATE SKIP LOCKED). Jobs and outgoing events are written in the same transaction as the state change (transactional outbox). Retries use exponential backoff, then an exception-queue table owned by HO OPS Finance. The same timer runs the end-of-day UTR step, 64VB checks and the daily reconciliation. Handlers are idempotent by WIN and reference.
- Rationale: No job library is allowed; a database table keeps jobs transactional.
- Important trade-off: Throughput is bounded by one process and one database.
- Reconsider when: Reconsider a broker if job volume degrades the database.
### DEC-011 — Active-case file storage and checks

- Decision: Files are stored on the local disk of the single application instance, written first to a quarantine folder and released after type and size checks (allowed formats, 10 MB, 10 files). No malware scan is performed in the demo.
- Rationale: A scanner is an extra dependency that the demo rule excludes.
- Important trade-off: Uploaded files are not scanned for malware; files exist only on one disk with no backup.
- Reconsider when: Add malware scanning and shared or backed-up storage before real documents are used.
### DEC-012 — Authentication and credential ownership

- Decision: App-owned user accounts. Passwords are hashed with scrypt from Node's crypto module with complexity and lockout rules; a user-administrator role manages accounts. Access tokens are HMAC-SHA256-signed (JWT format built with Node crypto) and last 10 minutes; a revocable refresh-token row in PostgreSQL lets lockout or account disable take effect within 10 minutes. No MFA.
- Rationale: Developer chose app-owned accounts and no extra libraries. This extends the BRD scope (OOS-007).
- Important trade-off: Payment-authorizing roles rely on a password alone.
- Reconsider when: Add MFA if the demo is promoted to real use.
### DEC-013 — Email approval action design

- Decision: Salesforce is simulated inside the application. A simulator endpoint behaves like Salesforce calling a signed GC Swift API; GC Swift generates the token, owns single-use and 48-hour expiry state, verifies the signed call, the WIN and the approver, and audits every action. The simulated email is a row in an outbox table shown in the UI.
- Rationale: Keeps the BRD behaviour without real external systems.
- Important trade-off: No real email or Salesforce integration is exercised.
- Reconsider when: Replace the simulator with the real Salesforce and email service for production.
### DEC-014 — Case-file recovery policy

- Decision: No backup of case files. A stored file that cannot be found raises a missing-evidence flag; approval and finance actions are blocked until the Case Initiator re-uploads; the loss is audited.
- Rationale: Developer chose no file backup.
- Important trade-off: Cases can stall until re-upload.
- Reconsider when: Add file backup if real documents are used.
### DEC-015 — Caching

- Decision: No cache. Reference data and DOA and Zonal tables are indexed and read live from PostgreSQL.
- Rationale: Demo scale.
- Important trade-off: Every screen reads from the database.
- Reconsider when: Add a cache only if p95 app work exceeds 1 second because of reference reads.
### DEC-016 — Rate limiting and abuse protection

- Decision: Per-account and per-IP limits with lockout on login and password reset, per-source limits on the email-action API, and per-user limits on uploads, implemented with in-memory counters in the single process.
- Rationale: App-owned credentials make login the main abuse path; a single process makes in-memory counters sufficient.
- Important trade-off: Counters reset on restart.
- Reconsider when: Move counters to the database if more than one instance is run.
### DEC-017 — Retention, deletion and residency

- Decision: Retain case, audit and document data indefinitely with no purge job. Data stays in the country of operation.
- Rationale: No period supplied; audit must not be lost.
- Important trade-off: Storage grows without bound.
- Reconsider when: Add a purge job when a retention period is set.
### DEC-018 — Workload distribution and scaling

- Decision: A single application process. No load balancer and no scaling.
- Rationale: Demo scope.
- Important trade-off: No horizontal scale.
- Reconsider when: Revisit before production use.
### DEC-019 — Integration resilience

- Decision: All external systems sit behind interfaces in the integrations module and are simulated. The simulators answer with configurable delay and failure switches. Calls use a 10-second timeout; background retries use 5 attempts with exponential backoff, then the exception queue; a simple circuit breaker opens after 5 consecutive failures for 60 seconds.
- Rationale: Keeps resilience behaviour demonstrable without real systems.
- Important trade-off: Real-system behaviour is not tested.
- Reconsider when: Replace simulators with real integrations for production.
### DEC-020 — Observability and operations

- Decision: Structured JSON log lines on standard output carrying WIN and request ids, a health endpoint, and the exception queue, 64VB ageing and reconciliation differences shown in the application. No metrics, alerting or tracing stack.
- Rationale: The demo rule excludes monitoring tools.
- Important trade-off: No automatic alerting.
- Reconsider when: Add metrics and alerts before production.
### DEC-021 — Recovery time objective

- Decision: Manual restart and database restore from the seed script; no failover.
- Rationale: Demo scope.
- Important trade-off: Downtime lasts until someone restarts.
- Reconsider when: Revisit before production.
### DEC-022 — Client targets and live updates

- Decision: Current desktop browsers; WCAG 2.1 AA as the accessibility target; queue lists refresh by polling every 30 seconds; a claim on an already-claimed WIN returns a clear message because the database enforces claims.
- Rationale: No mobile requirement.
- Important trade-off: Up to 30 seconds of stale lists.
- Reconsider when: Add push updates if requested.
### DEC-023 — Encryption and sensitive data

- Decision: AES-256-GCM field-level encryption (Node crypto) for Bank Customer ID, Bank Employee Code and FG Bank Branch Staff ID, with the key supplied by environment configuration. TLS is required if the demo is reachable beyond localhost.
- Rationale: Personal banking identifiers are present in the data.
- Important trade-off: Encrypted fields cannot be searched directly.
- Reconsider when: Add storage-level encryption and a key store for production.
### DEC-024 — Configuration and secrets

- Decision: Configuration and secrets come from environment variables loaded with Node's built-in --env-file option from a file excluded from source control. Masters, matrices and mappings live in the database. No secrets store product.
- Rationale: The demo rule excludes a secrets server.
- Important trade-off: Secrets are held in an env file on the host.
- Reconsider when: Adopt a secrets store for production.
### DEC-025 — Authorization and audit integrity

- Decision: Server-side RBAC plus rule checks (workstep role, DOA pool, segregation of duties, maker-checker) on every request. Remark History, DOA-change and voucher-event tables are append-only: the application's database role has insert-only rights on them.
- Rationale: Audit must stay read-only.
- Important trade-off: Corrections need a new compensating row.
- Reconsider when: Add a hash chain if tamper evidence is required.
### DEC-026 — Regulation and compliance

- Decision: No external regulation or audit standard is named; the application implements the BRD controls and the decisions recorded here.
- Rationale: None named.
- Important trade-off: A later regulation may require additions.
- Reconsider when: Re-open when a regulation is named.
### DEC-027 — Repository shape and testing

- Decision: One repository with backend modules, the React client and tests. Tests use the Node built-in test runner (node:test and assert) against a separate PostgreSQL test database: unit tests for routing and DOA rules, database integration tests for the duplicate guard, claim race, append-only audit and all-or-nothing voucher deletion, and tests of the simulated integrations. No browser end-to-end tool and no boundary-checker tool; module boundaries are kept by convention and review.
- Rationale: Tests are required and no test dependency beyond Node is allowed.
- Important trade-off: No automated browser tests or boundary enforcement.
- Reconsider when: Add browser and boundary tooling if the dependency rule is lifted.
### DEC-028 — Technology constraints

- Decision: The only dependencies are Node.js, React and PostgreSQL, plus the node-postgres driver as the unavoidable PostgreSQL client for Node. No framework, job library, PDF library, hashing library, secrets store, monitoring stack, scanner or test framework.
- Rationale: Developer constraint for a demo.
- Important trade-off: More hand-written code.
- Reconsider when: Revisit if the demo becomes a product.
### DEC-029 — External systems simulation

- Decision: P Asia, TCS Bancs, PAsia System, Salesforce, DMS, the email service, the core-system UTR API and the Branch, IMD and Sales Manager sources are simulated. Masters are seeded in PostgreSQL; DMS writes to a local folder; email is an outbox table shown in the UI; the end-of-day UTR update and 64VB status are triggered through simulator controls. The authentication source is replaced by app-owned accounts (DEC-012).
- Rationale: A demo cannot reach real systems.
- Important trade-off: Real integration behaviour is unverified.
- Reconsider when: Replace each simulator with the real integration when the application leaves demo use.
### DEC-030 — Refund Note PDF

- Decision: The Refund Note is produced as a one-page text-layout PDF by a small in-house PDF writer in Node, with no PDF library.
- Rationale: A PDF library is an extra dependency.
- Important trade-off: Plain layout only.
- Reconsider when: Adopt a PDF library for richer layouts.

## Rejected alternatives

- ARCH-B — Service-oriented with a broker: Workflow, integration and document services with a message broker. Trade-offs: Distributed transactions for voucher deletion., Needs a broker, outside the demo rule.
- ARCH-C — Monolith on an external workflow engine: A separate BPM engine runs the routes. Trade-offs: A second runtime and persistence layer., Engine and application state cannot share a transaction.

## Implementation guardrails

- Application state is kept in PostgreSQL, not in process memory, so a restart loses nothing committed.
- Index the DOA pool queue, receipt-to-WIN link and Remark History by WIN.
- Every external call goes through the integrations module with an explicit timeout.
- A seed script recreates schema, masters, users and sample cases.
- Modules call each other only through documented public interfaces.
- A module must not read or write another module's private tables.
- External systems are reached only through the integrations module.
- Every submit is revalidated and authorized on the server.
- Do not duplicate validation or editability rules in React components.
- Exact validation messages live on the server only.
- A WIN changes workstep only through the workflow module's transition function.
- Every transition writes Remark History in the same transaction.
- Concurrency-critical rules are enforced by database constraints.
- Schema changes go through versioned SQL migration files run by a small script.
- Background handlers must be idempotent.
- Never enqueue a job outside the transaction that changed the state.
- File access is authorised through the application, never by direct path.
- Metadata (WIN, name, size, hash, state) is stored in the database.
- Never store or log plaintext passwords.
- Login, reset and account changes are audited and rate limited.
- The API verifies signature, WIN, approver and expiry before applying a decision.
- A file existence and hash check runs when a case enters each approval workstep.
- Never cache DOA or Zonal Operation tables.
- Limits are configurable and lockouts are audited.
- Nothing deletes business records; only a Payment Voucher is deleted under the BRD rule, audited.
- Do not assume more than one process: in-memory counters and the timer-driven job runner are single-process.
- Simulators implement exactly the interfaces the real integrations will use.
- Logs never contain passwords or tokens.
- Remark History stays business data separate from logs.
- Never trust the client's view of a queue.
- The key is never stored with the data or committed to source control.
- No secret is committed or logged.
- No UPDATE or DELETE privilege on audit tables for the application role.
- Record any newly named regulation and re-review.
- Every concurrency-critical rule has a database integration test.
- Tests run against a database that is reset before each run.
- Every proposed dependency is checked against this rule.
- Simulators sit behind the same integrations-module interfaces as the real systems.
- The note carries the WIN and Payment Voucher number.

## Risks, assumptions, and evolution triggers

Risks:

- Local-disk files are lost on disk failure.
- No malware scanning and no MFA.

Evolution triggers:

- Before any production use, move to redundant stateless instances and a database standby.
- Revisit before production, when users exceed about 100 or daily cases exceed about 1,000.
- Revisit with real systems.
- Add point-in-time recovery before holding real data.
- Split a module into a service only if it needs independent scaling or release.
- Add a build tool only if the one-dependency rule is lifted.
- Reconsider a workflow engine if business users must change routes without a release.
- Revisit partitioning if Remark History size breaches the latency target.
- Reconsider a broker if job volume degrades the database.
- Add malware scanning and shared or backed-up storage before real documents are used.
- Add MFA if the demo is promoted to real use.
- Replace the simulator with the real Salesforce and email service for production.
- Add file backup if real documents are used.
- Add a cache only if p95 app work exceeds 1 second because of reference reads.
- Move counters to the database if more than one instance is run.
- Add a purge job when a retention period is set.
- Revisit before production use.
- Replace simulators with real integrations for production.
- Add metrics and alerts before production.
- Revisit before production.
- Add push updates if requested.
- Add storage-level encryption and a key store for production.
- Adopt a secrets store for production.
- Add a hash chain if tamper evidence is required.
- Re-open when a regulation is named.
- Add browser and boundary tooling if the dependency rule is lifted.
- Revisit if the demo becomes a product.
- Replace each simulator with the real integration when the application leaves demo use.
- Adopt a PDF library for richer layouts.

## Explicit exclusions

- Implementation plan, sprint plan, and task breakdown
- Application code and detailed endpoint contracts
- Full database schema
- Deployment-provider selection, infrastructure-as-code, CI/CD, and deployment runbooks
