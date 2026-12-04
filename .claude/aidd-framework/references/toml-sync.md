# TOML Synchronization

<purpose>
Keep `.aidd/aidd.toml` and `.aidd/ledger.toml` aligned with the authoritative Markdown project state.
</purpose>

## Manifest synchronization

1. Read `.aidd/STATE.md` and the current workflow result.
2. If `.aidd/aidd.toml` is absent, create it from the AIDD TOML template and known project values.
3. Update only the fields owned by the current operation, such as loop position, active phase, plan path, framework version, and last activity.
4. Preserve unknown sections and human-managed values.
5. Validate TOML structure before reporting success.

## Ledger append

Append one `[[entry]]` record containing the action, phase, plan when applicable, timestamp, and outcome. Never rewrite earlier ledger entries.

## Rules

- Markdown files remain the human-readable source of workflow truth.
- TOML is used for AIDD project metadata and ledger integration.
- Do not create an alternate state format.
- Stop on a parse conflict rather than guessing or discarding fields.
