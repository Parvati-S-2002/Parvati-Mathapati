<purpose>Create or refresh AIDD TOML manifests from the authoritative Markdown project state.</purpose>

<required_reading>
@.aidd/STATE.md
@.aidd/FLOW-STATE.md
@./.claude/aidd-framework/references/toml-sync.md
</required_reading>

<process>
1. Verify `.aidd/` and `.aidd/STATE.md` exist.
2. Create `.aidd/aidd.toml` from the framework template when absent; otherwise preserve and refresh owned fields.
3. Create `.aidd/ledger.toml` when absent without overwriting history.
4. Validate both TOML documents.
5. Report the paths and exactly one normal-workflow next action.
</process>
