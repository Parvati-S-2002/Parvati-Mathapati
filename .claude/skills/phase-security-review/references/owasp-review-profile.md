# OWASP review profile

Use this compact profile on every phase review. It supplements rather than replaces the 12 required review areas.

## Pinned baseline

| Resource | Version | Role |
|---|---:|---|
| OWASP Top 10 | 2025 | Mandatory gap analysis and finding classification |
| OWASP ASVS | 5.0.0 | Detailed, selectively retrieved verification requirements |
| OWASP API Security Top 10 | 2023 | Conditional API and external-service analysis |
| OWASP WSTG | 4.2 | Conditional, versioned runtime test procedures |

The Top 10 is an awareness taxonomy, not proof of security. ASVS mappings are scoped evidence, not a claim that the application satisfies an entire ASVS level.

## Map the 12 areas to OWASP

Use this table to choose ASVS chapters and classify findings. The mappings are starting points, not automatic findings.

| Required area | Primary Top 10:2025 mapping | Common ASVS 5.0 chapters |
|---|---|---|
| Authentication | A07 Authentication Failures | V6 Authentication; V7 Session Management; V9 Tokens; V10 OAuth/OIDC |
| Authorization | A01 Broken Access Control | V8 Authorization; V4 API and Web Service |
| Input validation | A05 Injection; A10 Exceptional Conditions | V1 Encoding and Sanitization; V2 Validation and Business Logic; V3 Web Frontend; V4 API |
| SQL injection | A05 Injection | V1 Encoding and Sanitization |
| XSS | A05 Injection | V1 Encoding and Sanitization; V3 Web Frontend Security |
| Sensitive data exposure | A04 Cryptographic Failures; A02 Misconfiguration | V11 Cryptography; V12 Secure Communication; V14 Data Protection; V16 Logging and Error Handling |
| Secrets management | A02 Misconfiguration; A04 Cryptographic Failures; A08 Integrity Failures | V11 Cryptography; V13 Configuration; V14 Data Protection; V15 Secure Coding and Architecture |
| Password security | A07 Authentication Failures; A04 Cryptographic Failures | V6 Authentication; V11 Cryptography; V14 Data Protection |
| API security | A01 Access Control; A02 Misconfiguration; A06 Insecure Design; A10 Exceptional Conditions | V4 API and Web Service; V8 Authorization; V12 Communication; V13 Configuration; V16 Logging and Errors |
| File uploads | A05 Injection; A06 Insecure Design; A08 Integrity Failures | V5 File Handling; V1 Encoding and Sanitization; V14 Data Protection |
| Dependencies | A03 Software Supply Chain Failures; A08 Integrity Failures | V13 Configuration; V15 Secure Coding and Architecture |
| Error handling and leakage | A02 Misconfiguration; A09 Logging and Alerting; A10 Exceptional Conditions | V13 Configuration; V16 Security Logging and Error Handling |

## Top 10:2025 gap pass

After the 12 areas, explicitly consider whether phase behavior exposes an evidenced gap in:

- A01 Broken Access Control, including SSRF where relevant.
- A02 Security Misconfiguration.
- A03 Software Supply Chain Failures.
- A04 Cryptographic Failures.
- A05 Injection.
- A06 Insecure Design, including missing abuse-case controls.
- A07 Authentication Failures.
- A08 Software or Data Integrity Failures.
- A09 Security Logging and Alerting Failures.
- A10 Mishandling of Exceptional Conditions, including fail-open behavior.

Do not add a finding solely because a category was considered. Record material untested exposure as a coverage gap.

## ASVS selection rules

1. Select chapters from phase behavior, trust boundaries, and shared controls—not merely filenames.
2. Start with applicable Level 1 requirements. Add relevant Level 2 or 3 requirements only when the project requires that assurance or the risk warrants deeper verification.
3. Use only the smallest relevant set of chapter mappings from this Markdown profile.
4. Record requirement IDs only when the review actually evaluated evidence for them.
5. A requirement may be `verified`, `partial`, or `not tested`; static code review cannot establish runtime enforcement.
6. Do not claim ASVS certification, compliance, or whole-level coverage.

## Frequently missed gaps

- CSRF and sensitive-action reauthentication for server-rendered forms.
- Session invalidation after password or privilege changes.
- SSRF, redirect, DNS, private-address, timeout, and response-size controls for outbound calls.
- Resource consumption, pagination bounds, batch operations, and cost-amplifying requests.
- Audit-event usefulness, alerting, and failure-path behavior—not only log presence.
- Package provenance, install scripts, lockfile integrity, build-system trust, and transitive dependencies.

## Source and attribution

- ASVS 5.0.0: `https://owasp.org/www-project-application-security-verification-standard/`
- Top 10:2025: `https://top10.owasp.org/2025/`
- API Security Top 10:2023: `https://api-security.owasp.org/editions/2023/en/0x00-header/`
- WSTG 4.2: `https://wstg.owasp.org/v4.2/`

OWASP documents retain their respective Creative Commons licenses. Preserve attribution when redistributing the package.
