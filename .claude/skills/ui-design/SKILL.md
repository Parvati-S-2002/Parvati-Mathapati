---
name: ui-design
description: Use when designing or revising an application UI, UX flow, design system, clickable HTML prototype, major screen, dashboard, form, table, or responsive product experience before framework implementation.
metadata:
  version: "1.1.0"
  update_note: "Always builds a Components page (colours, fonts, spacing and every shared component with its states) first; you approve it before the real pages, which then reuse only what is on it."
---

# UI Design

Create a persistent, production-quality design system and one unified clickable prototype for only the representative pages the user selects. The prototype is a design artifact: backend behavior is simulated, while approval happens explicitly in the Claude Code conversation. Stop at approved HTML/CSS/JavaScript design artifacts; do not implement or convert them to Angular, React, Vue, Next.js, or another application framework.

## Start or Resume

1. Find the project root and read available requirements, screenshots, brand assets, and `design/` artifacts.
2. If `design/` exists, validate and resume it. Preserve approved pages and recorded decisions. Do not re-run discovery that the artifacts already answer.
3. For a new project, ask only missing questions in small groups:
   - application type, roles, major pages, and priority user journeys;
   - which specific pages to design now (for example Login, Dashboard, Home, or one key workflow page);
   - logo path, palette or permission to derive one, and light/dark/both;
   - visual style, references, and navigation/layout preferences.
   Choose accessible modern defaults when the user has no preference.
   Present questions in multiple-choice format whenever practical. Before the questions, say: **"These decisions are important for this project:"** Ask only decisions that materially affect the current product, and add a short reason beneath each question. Put the recommended option first and label it `(Recommended)`. Offer 2–4 distinct options plus `Other / custom`. Accept option letters, option text, or a custom response.

   Use this format:

   ```text
   These decisions are important for this project:

   1. Which pages should I design in this round?
      Why it matters: This controls design scope and token usage.
      A. Dashboard + one key workflow (Recommended)
      B. Login + Dashboard
      C. One page only
      D. Other / custom

   2. Which visual direction best fits the product?
      Why it matters: This drives typography, density, color, and component style.
      A. <project-specific recommendation> (Recommended)
      B. <relevant alternative>
      C. <relevant alternative>
      D. Other / custom
   ```

   Make options project-specific after reading requirements. Do not show generic choices when available context supports better ones. Do not repeat questions already answered by requirements or existing design artifacts.
4. Do not design every discovered page by default. Ask the user to select the representative pages. If they have no preference, recommend the smallest set that proves the shared shell, branding, navigation, forms, tables/cards, and primary interactions—usually one to three pages. Combine duplicate concepts such as Login and Sign in unless requirements distinguish them.
5. Convert those answers into a short design brief in `design/design-decisions.md`: audience, product character, brand inputs, approved/defaulted choices, selected pages, navigation model, and target breakpoints. If a logo is provided, inspect it before choosing any palette or visual direction.
6. Scaffold artifacts from this skill directory:

   ```bash
   node scripts/init-design-project.mjs --project <project-root> --name "<project name>"
   ```

   Run the command from this skill directory, or use an absolute path to the script. It refuses to overwrite an existing `design/` directory.

The scaffold is runtime infrastructure, not a design template. Its neutral colors, type, shell, and placeholder must be replaced from the project's design brief. Never carry visual choices, copy, components, or information architecture from an unrelated project into the current design.

## Design Contract

- Read [references/design-guidelines.md](references/design-guidelines.md) before creating or changing the design system or a page.
- Derive the visual direction from requirements, user answers, references, and logo analysis. Do not choose final components or page composition before discovery is recorded.
- Write the resulting tokens to `design/design-system.json` and mirror them as CSS custom properties in `design/prototype/styles.css`.
- Use plain HTML, CSS, and JavaScript by default. Tailwind CSS is optional only when the user requests it or the target project already standardizes on it; do not add a build chain merely for the preview.
- Treat `design/pages.json` as the page registry. Every destination has an id, label, status (`planned`, `designed`, or `approved`), route, and navigation metadata.
- Add all known destinations to the registry, but implement only the pages selected for this design round. Keep every other role/page at `planned` so navigation can demonstrate the complete information architecture without spending tokens designing every screen.
- Keep one prototype in `design/prototype/`. All links and controls use the registry. A planned or unknown destination renders the named missing-page panel with a Back action—never a blank view, broken link, console error, or silently generated page.
- Make visible controls meaningful: route, filter, paginate, switch tabs, open/close menus or dialogs, validate forms, or provide simulated feedback. Label simulated mutations.
- Use realistic mock data, keyboard-visible focus, semantic controls, responsive layouts, and reduced-motion support.

## Components Page (always first)

Before any selected page, build and approve one **Components page**. It is the living specification of the design system: everyone can see every building block in one place, and the selected pages may use only what it shows.

1. Register it in `design/pages.json` as id `components`, label `Components`, route `components` (the preview opens it at `?page=components`). Always include it in `designScope.selectedPageIds`. Show it in the navigation in a separate "Design system" group, or link it from the shell, so reviewers can always reach it.
2. Show the foundations from `design/design-system.json`, each with its token name and value: colour palette with intended use, typography scale, spacing scale, radius, shadows, breakpoints, and motion.
3. Show every shared component from the Component Baseline in [references/design-guidelines.md](references/design-guidelines.md) that the product needs, with all its meaningful states side by side: default, hover, active, focus-visible, disabled, loading and error or invalid. Include form fields with labels, help and validation messages, tables with sorting, paging and empty state, dialogs including a delete confirmation, toasts, tooltips, empty and loading states, and the navigation shell parts.
4. If the product has light and dark themes, add a theme switch so both can be checked on this page.
5. Use realistic project-specific labels and mock data, never lorem ipsum. Interactions are simulated and labelled as such.
6. Run the Page Loop below for it first. On approval, also set `design/design-system.json` `status` to `approved`.
7. Afterwards, a selected page needs a component that is not on the Components page: add it to the Components page first, following Global Changes, then use it on the page.

## Page Loop

Run this first for the Components page, then for each user-selected page only:

1. Confirm its purpose, primary user, required information, actions, states, and inbound/outbound routes from requirements and existing artifacts.
2. Set the page to `designed`; implement it in the unified prototype using approved tokens and components.
3. Verify desktop and narrow layouts, all visible interactions, route handling, empty/loading/error states where relevant, and the browser console.
4. Launch the preview:

   ```bash
   node scripts/serve-preview.mjs --dir <project-root>/design --path /prototype/
   ```

5. Follow [references/approval-workflow.md](references/approval-workflow.md). Ask the user to **Approve**, **Request Changes**, or **Generate Alternative**. Only an explicit Claude Code response can approve a page.
6. On approval, set its status to `approved`, append `design/approvals.json`, and record the version and rationale in `design/design-decisions.md`. Append feedback and alternatives to `design/history/feedback.md`.

## Completion Boundary

When the Components page (the shared design system) and the selected pages are approved:

1. Leave all unselected destinations as `planned` with working friendly placeholders.
2. Confirm that approved tokens, components, layouts, and interaction patterns are reusable for future roles and pages during product implementation.
3. Deliver the runnable `design/prototype/` plus design artifacts and stop.

Do not generate the remaining pages merely for completeness. Do not write production framework code, backend code, APIs, database logic, or framework conversion. Forms, buttons, filters, navigation, dialogs, and saves remain interactive frontend simulations and must be clearly labeled as having no backend persistence.

Read [references/artifact-schemas.md](references/artifact-schemas.md) whenever creating, repairing, or updating persistent JSON artifacts.

## Global Changes

Approved pages are locked baselines. Before a token, navigation, or shared-component change that would alter one, identify affected pages and request explicit approval. Record the decision, update them together after approval, and require reapproval for material visual or interaction changes.

## Quick Reference

| Situation | Action |
|---|---|
| Existing `design/` | Resume from registry, approvals, decisions, and feedback |
| No approved Components page | Build and approve the Components page before any selected page |
| Page needs a new component | Add it to the Components page first (Global Changes), then use it |
| Logo supplied | Analyze a copy/read-only source; never modify the original |
| Destination planned | Show named placeholder and Back action |
| Page feedback | Keep the page `designed`; revise and preview again |
| Page approved | Record approval and change status to `approved` |
| New page | Reuse approved tokens/components; run the page loop |
| Unselected page | Keep `planned`; route to the friendly placeholder |
| Selected pages approved | Hand off HTML/CSS/JS design artifacts and stop |
| Shared change | Identify approved-page impact and ask before applying |

## Common Mistakes

- Disconnected page files instead of one navigable prototype.
- Styling each page independently instead of reusing tokens and components.
- Designing selected pages before the Components page is approved, or using a component on a page that the Components page does not show.
- Treating a prototype button click, silence, or preview visit as approval.
- Replacing approved pages without recording feedback and a new approval.
- Showing controls that do nothing or claiming simulated persistence is real.
- Restarting discovery when persistent artifacts already answer the question.
- Designing every role and page when a representative approved design is sufficient.
- Continuing into framework or backend implementation after design approval.

