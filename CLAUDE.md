## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

Rules:
- For codebase questions, first run `graphify query "<question>"` when graphify-out/graph.json exists. Use `graphify path "<A>" "<B>"` for relationships and `graphify explain "<concept>"` for focused concepts. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- Refresh Graphify at the phase-end GRAPHIFY gate after security and its commit gate, following .aidd/SPECIAL-FLOWS.md.

<!-- Disabled in 2.2.8: .claude/rules/workflow-enforcement.md does not exist in this template. Original text: "Follow .claude/rules/workflow-enforcement.md and .aidd/WORKFLOW-USAGE.md." -->
Follow .aidd/WORKFLOW-USAGE.md.
Follow .claude/rules/process-policy.md. Read the live V2 workflow status before selecting a next action. The required step and evidence contract are enforced by .claude/hooks/workflow-control.ps1.
