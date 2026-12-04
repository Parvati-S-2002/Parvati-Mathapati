# OWASP runtime and tool routing

Load this reference only when runtime testing is feasible, dependency scanning is applicable, or remediation needs OWASP implementation guidance.

## WSTG 4.2

Use the stable, versioned OWASP Web Security Testing Guide. Select only procedures relevant to the phase and cite versioned identifiers such as `WSTG-v42-ATHN-09`.

Relevant families include configuration/deployment, identity, authentication, authorization, session management, input validation, error handling, cryptography, business logic, and client-side testing. Do not attempt the entire WSTG for every AIDD phase.

Source: `https://wstg.owasp.org/v4.2/4-Web_Application_Security_Testing/`

## ZAP

Run OWASP ZAP only when all of these are true:

- The target is explicitly identified as local or test—not production.
- The application can be started safely and the required authentication setup is available.
- Scanning will not affect real users, send real messages, create real charges, or mutate uncontrolled data.
- ZAP is already available or the user separately authorizes installation/download.

Prefer a narrowly scoped passive or baseline scan first. Treat alerts as leads requiring validation, not confirmed findings. Record scan configuration, target class, authentication coverage, and results without secrets.

Automation reference: `https://www.zaproxy.org/docs/automate/automation-framework/`

## Dependency-Check

Use OWASP Dependency-Check when dependencies, lockfiles, build tooling, or container images changed, or when no recent equivalent scan exists and the project's ecosystem is supported. Prefer the project's already configured audit/SCA tool when it provides equivalent evidence.

Do not silently install the tool or update its vulnerability database. If it is unavailable, record the attempted command or absence and use an available ecosystem audit where safe. Validate matches because CPE identification can produce false positives.

Source: `https://owasp.org/projects/dependency-check`

## Cheat Sheet Series

Use the OWASP Cheat Sheet Series only to refine a proposed or approved remediation when the correct control is unclear. It is guidance, not an additional pass/fail catalogue, and should not be loaded wholesale.

Source: `https://cheatsheetseries.owasp.org/`
