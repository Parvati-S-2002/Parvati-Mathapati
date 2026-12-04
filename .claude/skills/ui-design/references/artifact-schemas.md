# Persistent Artifact Schemas

Keep JSON valid, stable, and human-readable with two-space indentation. Add fields only when a project needs them; preserve unknown existing fields.

## `design/design-system.json`

```json
{
  "schemaVersion": 1,
  "projectName": "Example",
  "status": "draft",
  "themes": ["light"],
  "colors": {
    "primary": "#6D5EF7",
    "secondary": "#152038",
    "accent": "#20C7A5",
    "background": "#F5F7FB",
    "surface": "#FFFFFF",
    "text": "#152038",
    "muted": "#64748B",
    "success": "#168A68",
    "warning": "#B56900",
    "danger": "#C2415A"
  },
  "typography": {},
  "spacing": {},
  "radius": {},
  "shadows": {},
  "breakpoints": {}
}
```

`status` is `unconfigured`, `draft`, or `approved`. A fresh scaffold uses `unconfigured` and null/empty token values until discovery and optional logo analysis establish a project-specific direction. Add a new theme token set rather than overwriting an approved theme.

## `design/pages.json`

```json
{
  "schemaVersion": 1,
  "designScope": {
    "selectedPageIds": ["dashboard", "login"]
  },
  "pages": [
    {
      "id": "dashboard",
      "label": "Dashboard",
      "route": "dashboard",
      "status": "designed",
      "version": 1,
      "showInNavigation": true,
      "roles": ["admin"],
      "connectsTo": ["customers", "reports"]
    }
  ]
}
```

IDs and routes are unique stable kebab-case strings. Status is exactly `planned`, `designed`, or `approved`. A page may navigate to planned pages.

`designScope.selectedPageIds` records only the pages chosen for the current design round, and always includes `components` (the Components page, built and approved first). Other known pages remain in the registry as `planned`; they are not generated automatically.

## `design/approvals.json`

```json
{
  "schemaVersion": 1,
  "approvals": [
    {
      "pageId": "dashboard",
      "version": 1,
      "approvedAt": "2026-01-01T12:00:00.000Z",
      "source": "claude-code-conversation",
      "note": "Approved after KPI hierarchy revision."
    }
  ]
}
```

Append entries; do not rewrite approval history. A material change increments the page version and requires a new approval entry.

## Markdown Records

`design/design-decisions.md` is append-only by dated heading and records the decision, rationale, affected pages/components, and approval impact.

`design/history/feedback.md` is append-only and records date, page/version, feedback or alternative request, action taken, and resulting status.

