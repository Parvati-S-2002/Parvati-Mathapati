# OWASP API Security Top 10:2023 profile

Read this only when the phase adds or changes a machine-consumed API, service endpoint, webhook, or outbound API integration. Generic web routes remain covered by the 12 areas and ASVS even when this profile is not loaded.

| ID | Risk | Phase-review focus |
|---|---|---|
| API1:2023 | Broken Object Level Authorization | Object ownership, tenant boundaries, predictable identifiers, cross-user access |
| API2:2023 | Broken Authentication | Credential validation, token/session lifetime, alternate authentication paths |
| API3:2023 | Broken Object Property Level Authorization | Response-field exposure, writable fields, mass assignment, property filtering |
| API4:2023 | Unrestricted Resource Consumption | Pagination, batch size, request/response size, concurrency, timeouts, cost controls |
| API5:2023 | Broken Function Level Authorization | Role/function enforcement, administrative routes, verb/path variants |
| API6:2023 | Unrestricted Access to Sensitive Business Flows | Automation and abuse resistance for valuable workflows, not only request rate |
| API7:2023 | Server Side Request Forgery | URL allowlists, redirects, DNS rebinding, private/link-local targets, egress, credential leakage |
| API8:2023 | Security Misconfiguration | CORS, TLS, methods, debug features, headers, parser discrepancies, exposed files |
| API9:2023 | Improper Inventory Management | Undocumented versions, deprecated endpoints, shadow routes, environment exposure |
| API10:2023 | Unsafe Consumption of APIs | Treat upstream data as untrusted; validate, constrain, authenticate, time out, and fail safely |

## Applicability rules

- Apply API1, API3, and API5 when identifiers, roles, fields, or tenant-owned objects are present.
- Apply API4 and API6 when callers control pagination, batching, expensive work, messaging, purchases, signups, or other automatable flows.
- Apply API7 and API10 to webhooks, callbacks, URL fetchers, third-party integrations, and service-to-service calls.
- Apply API9 when endpoints, versions, documentation, environments, or deprecation changed.
- Map a finding to multiple API identifiers only when the evidence supports each mapping. Do not duplicate findings.

## Runtime evidence

Negative tests require an authorized local/test target and appropriate identities or credentials. If those are unavailable, mark enforcement `partial` or `not tested`; source inspection alone does not prove rejection at the deployed boundary.

Source: `https://api-security.owasp.org/editions/2023/en/0x00-header/` (CC BY-SA 4.0).
