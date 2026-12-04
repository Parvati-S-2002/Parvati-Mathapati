# Interview Question Guide (Phase 2)

Use this file as a **thinking checklist** while writing Phase 2 interview questions. It helps keep questions technical and in-depth across projects.

Rules for using this guide:

- It contains **no fixed questions, options, thresholds, or values**. Never copy text from here into a question as if it were a project fact.
- Every context fact, option, number, and trigger must come from the project's source document or the user's earlier answers.
- Ask only about areas and aspects that could change this project's architecture. Skip aspects the source already answers, and mark non-applicable areas with a reason.
- Never ask about or mention cost of any kind (project, budget, deployment, hosting, infrastructure, running cost, licensing fees).

For each area: **Name the decision** with its correct technical term, **ground it** in concrete project facts, and **explain the impact** on components and later decisions.

## 1. Product shape and quality priorities
- Technical terms to name: availability target, latency target (e.g. p95), consistency model, criticality tier, expected lifespan.
- Ground it in: user roles, core journeys and which of them are business-critical, stated performance or uptime expectations.
- Impact to explain: drives redundancy, consistency, and performance decisions later in the interview.

## 2. Scale and workload
- Technical terms: concurrent users, throughput, peak-to-average ratio, read/write mix, payload size, batch windows, growth horizon.
- Ground it in: user counts, organisations/tenants, periodic events (month-end, year-start, deadlines), reports and exports named in the source.
- Impact: sizing of the data tier, need for background processing, caching and scaling decisions.

## 3. System style and boundaries
- Technical terms: modular monolith, service-oriented, microservices, event-driven, serverless, bounded context, module boundary, synchronous vs asynchronous communication.
- Ground it in: functional modules in the source, expected future scope, integration points.
- Impact: deployment units, data ownership, release coupling, operational complexity.

## 4. Frontend architecture
- Technical terms: CSR/SPA, SSR, SSG, hydration, real-time updates (WebSocket/SSE/polling), offline support, accessibility standard (e.g. WCAG level), same-origin vs cross-origin (CORS, cookies).
- Ground it in: client types (web, mobile, desktop), public vs authenticated pages, SEO needs, screens that need live data.
- Impact: rendering layer, auth/cookie model, frontend-backend contract.

## 5. Backend architecture
- Technical terms: synchronous request/response, background jobs, scheduled jobs, long-running tasks, idempotency, transaction boundary, concurrency control (optimistic/pessimistic locking), partial-failure handling.
- Ground it in: workflows with multiple steps, approvals, scheduled or bulk operations, external calls inside workflows.
- Impact: worker components, retry and rollback behaviour, data integrity.

## 6. Data architecture
- Technical terms: source of truth, relational vs document/key-value, ACID transactions, isolation level, multi-tenancy model (shared schema / schema-per-tenant / DB-per-tenant), retention, soft vs hard delete, archival, schema migration strategy.
- Ground it in: entities and relationships, balances/counters that must stay consistent, tenancy, retention or deletion rules in the source.
- Impact: database choice, integrity guarantees, tenant isolation, lifecycle jobs.

## 7. Storage and files
- Technical terms: local filesystem vs object storage, signed URLs, access control, malware scanning, metadata store, lifecycle rules, backup.
- Ground it in: uploads/attachments/exports named in the source, their sensitivity and expected size or volume.
- Impact: statelessness of app servers, security scanning path, backup scope.

## 8. Caching
- Technical terms: cache-aside, read-through, write-through, TTL, staleness tolerance, invalidation (time-based / event-based), cache key scoping (per user/tenant), cache stampede.
- Ground it in: read-heavy screens, aggregates, dashboards, reference data; stated performance targets.
- Impact: freshness guarantees, invalidation ownership, private-data leakage risk, extra component.

## 9. Rate limiting and abuse protection
- Technical terms: per-IP / per-user / per-tenant limits, token bucket / sliding window, burst allowance, lockout, CAPTCHA, `Retry-After`, resource-heavy endpoints.
- Ground it in: unauthenticated endpoints (login, reset, signup, public APIs), resource-heavy operations, external exposure.
- Impact: security posture, user experience under attack, where limits are enforced.

## 10. Queues, events, and asynchronous processing
- Technical terms: message queue, event bus, at-least-once / exactly-once semantics, ordering, dead-letter queue, retries with backoff, outbox pattern, delayed jobs.
- Ground it in: notifications, integrations, bulk or scheduled work, audit events.
- Impact: decoupling, delivery guarantees, failure isolation, extra infrastructure. Do not add a broker merely for fashion.

## 11. Workload distribution and scaling
- Technical terms: stateless processes, horizontal vs vertical scaling, load balancing, session affinity, worker pools, partitioning, hot keys, backpressure, scaling trigger.
- Ground it in: availability expectation, peak events, background workloads.
- Impact: session strategy, number of instances, redundancy.

## 12. Integrations
- Technical terms: webhooks vs polling, timeouts, retries, circuit breaker, idempotency keys, duplicate delivery, API versioning, quotas, failure isolation.
- Ground it in: external systems named in the source (email, SSO, payment, HRMS, etc.).
- Impact: resilience of workflows that depend on third parties.

## 13. Identity, authorization, and security
- Technical terms: authentication source (local / SSO / OIDC / SAML), server-side sessions vs stateless JWT, token revocation, RBAC/ABAC, tenant isolation, MFA, secrets handling, encryption in transit/at rest, field-level encryption, audit log immutability, password hashing.
- Ground it in: roles and permissions in the source, privileged operations, sensitive data, compliance statements.
- Impact: auth component design, revocation behaviour, data protection, auditability.

## 14. Privacy and compliance
- Technical terms: personal data / PII, data residency, consent, retention period, right to erasure, data export, audit requirements, named standards only if the source names them.
- Ground it in: the personal or regulated data the system holds and any stated legal or policy requirements. Do not assume a legal regime.
- Impact: hosting region, deletion/export features, audit and logging design.

## 15. Reliability and recovery
- Technical terms: RPO, RTO, backup type (snapshot, point-in-time recovery), restore testing, graceful degradation, single points of failure, failover.
- Ground it in: critical writes and workflows, business impact of downtime or lost data stated or implied in the source.
- Impact: backup strategy, redundancy, recovery procedures.

## 16. Observability and operations
- Technical terms: structured logging, metrics, distributed tracing, correlation IDs, health/readiness checks, alerting, audit logs vs application logs.
- Ground it in: jobs or workflows whose silent failure would hurt (scheduled jobs, notifications, integrations), who operates the system.
- Impact: failure detection time, support diagnostics. Do not choose deployment tooling.

## 17. Configuration and secrets
- Technical terms: environment separation, configuration vs secrets, secrets manager vs environment variables, rotation, feature flags.
- Ground it in: credentials and keys the system needs (DB, email, SSO, integrations), environments mentioned in the source.
- Impact: secret exposure risk, rotation process, deploy-time configuration.

## 18. Maintainability and organization
- Technical terms: module ownership, release coupling, architecture-level testing strategy, repository structure (mono vs multi-repo), extensibility points, vendor lock-in, rate of change.
- Ground it in: expected evolution in the source (future modules, phases). Never ask about team size, skills, or headcount.
- Impact: code structure, boundaries, how easily future scope is added.

## 19. Technology constraints
- Technical terms: license type and obligations (e.g. copyleft vs permissive), mandated or prohibited technologies, managed vs self-operated components (operational effort only), operational capacity.
- Ground it in: technologies the source mandates or forbids, hosting or platform constraints stated in the source.
- Impact: narrows Phase 5 technology options. Never discuss cost or fees.
