# Approval Workflow

Approval is a conversation state backed by files, not a prototype interaction.

## Allowed Page Transitions

```text
planned -> designed -> approved
planned -> designed -> designed (feedback or alternative)
approved -> designed (material change explicitly authorized) -> approved
```

Do not jump from `planned` to `approved`. Opening a preview, clicking an in-prototype “approve” control, positive tone, or silence is not approval.

## Review Prompt

After verification, summarize the page goal, main route, implemented interactions, and any simulated behavior. Then ask for one explicit choice:

1. **Approve** — lock this version and reuse its patterns.
2. **Request Changes** — collect concrete feedback, revise the same direction, and preview again.
3. **Generate Alternative** — create a meaningfully different layout while retaining approved brand tokens.

Ask focused follow-ups only when the selected feedback is ambiguous enough to change the outcome.

## Recording Approval

On explicit approval:

1. Update the page status in `design/pages.json` to `approved`.
2. Append an entry to `design/approvals.json` with page id, version, UTC timestamp, approval source (`claude-code-conversation`), and a short note.
3. Add a dated decision to `design/design-decisions.md` identifying the locked layout/components.
4. Append the final feedback disposition to `design/history/feedback.md`.

Do not invent the approver's name. Do not claim approval before the files are updated.

## Feedback and Alternatives

For requested changes, keep status `designed`, append the user's feedback verbatim or as a clearly labeled faithful summary, revise, verify, and present again.

For an alternative, preserve the existing version until the user chooses. Save the alternative as a temporary variant or versioned snapshot, list the meaningful differences, and do not replace an approved baseline silently.

## Shared-System Changes

Before changing a token, navigation shell, or shared component used by approved pages:

1. List affected approved pages.
2. Explain the visible and interaction impact.
3. Request explicit authorization for the global change.
4. After authorization, update all affected pages consistently and return material changes for reapproval.

Minor content-only mock-data edits that do not change layout or behavior may be recorded without reopening approval.

## Design-Round Completion

The design round is complete when the user explicitly approves the Components page (the shared design system) and every page they selected for this round. Unselected pages remain `planned`; their placeholders are intentional and do not block completion. Hand off the vanilla HTML/CSS/JavaScript prototype and persistent design artifacts, then stop without framework conversion, application coding, or backend implementation.

