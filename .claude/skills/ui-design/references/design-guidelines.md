# Design Guidelines

Read this reference before generating or materially revising the design system or prototype pages.

The bundled `assets/prototype-starter/` contains routing and placeholder mechanics only. Replace its neutral shell after discovery; it is not an approved aesthetic and must not supply the current project's visual direction.

## Visual Direction

Translate product purpose into a deliberate visual language. Avoid generic dashboard composition: establish a clear hierarchy, a recognizable accent treatment, useful density, and one coherent navigation model. Use realistic labels and data so the design can be judged as a product, not a wireframe.

When a logo is supplied, inspect it read-only. Record sampled colors and contrast-adjusted recommendations in `design/design-decisions.md`; copy the logo into `design/brand/` only with permission. Never overwrite or recolor the original.

## Required Token Groups

Derive actual values from the user's answers, references, product needs, and logo analysis. `design-system.json` and CSS variables must cover:

- brand: primary, secondary, accent, on-brand;
- semantic: success, warning, danger, info and their subtle surfaces;
- neutral: canvas, surface, elevated surface, border, text, muted text;
- typography: display, heading, body, mono, sizes, weights, line heights;
- layout: content widths, sidebar/header sizes, grid and breakpoints;
- spacing: a consistent 4px- or 8px-based scale;
- shape: radii, border widths, focus rings;
- elevation: at least subtle, raised, and overlay shadows;
- motion: short, standard, and emphasized durations/easings.

For light and dark themes, tokens—not component selectors—own the color switch.

## Component Baseline

Define these on the Components page (see the skill's "Components Page" section) and demonstrate them there: buttons, icon buttons, links, inputs, selects, search, checkboxes, cards, tables, badges, tabs, pagination, dropdowns, dialogs, toasts, empty states, loading/skeleton states, validation, and errors. Also define sidebar, top bar, page header, breadcrumbs, and mobile navigation when the product needs them.

Every component includes default, hover, active, focus-visible, disabled, loading, and error/invalid states where meaningful. Reuse approved component classes; a new page may introduce a component only when existing patterns cannot express the need.

## Interaction and Prototype Rules

- Use semantic `<button>`, `<a>`, form, table, dialog, and heading elements.
- Give every visible control observable behavior. Disable unavailable actions and explain why.
- Keep route IDs stable. All navigation resolves through `pages.json`.
- Preserve browser Back/Forward state when practical.
- Label mock saves, deletes, uploads, and authentication as simulated.
- For planned routes, render the destination name, "This page has not been designed yet.", and a Back button.
- Never generate a missing page merely because the user clicked its placeholder.
- Implement interactions with frontend-only mock state. Forms, buttons, filters, pagination, tabs, dialogs, and saves should work, while copy or feedback clearly states that no backend persistence occurs.

## Representative Page Scope

Design only the pages the user selected for the current round. The approved design system, shared shell, components, and interaction patterns are the reusable specification for unselected roles and pages during later product implementation. Register those destinations as `planned` and preserve the missing-page experience; do not create them to make the prototype appear complete.

During discovery, present material design decisions as project-specific multiple-choice questions. Explain briefly why each decision matters, place the recommended option first, and retain an `Other / custom` path. Questions already answered by requirements, a logo, references, or existing approved artifacts are not asked again.

## Responsive and Accessible Quality Bar

- Desktop baseline: 1280–1440px. Narrow baseline: 360–390px. Check an intermediate tablet width.
- Avoid horizontal scrolling except for intentionally scrollable data tables.
- Maintain WCAG AA contrast for ordinary text, visible focus, keyboard reachability, useful labels, and status messages announced with `aria-live`.
- Respect `prefers-reduced-motion`; do not encode meaning through color alone.
- Ensure touch targets are approximately 44px where space permits.

## CSS Choice

Prefer the bundled vanilla CSS starter for portability and offline previews. Tailwind CSS is acceptable when explicitly requested or already present in the target product. If used, keep design tokens authoritative and either use the existing Tailwind pipeline or document the preview's CDN requirement; never introduce a package manager or build system only to style this prototype.

## Page Quality Checklist

- Clear page goal and primary action.
- Intentional empty, loading, error, success, and permission-limited states as relevant.
- Realistic content density and truncation behavior.
- Consistent navigation, spacing, type, components, and icon treatment.
- Routes and controls work with mouse and keyboard.
- No console errors at initial load or after the main flow.
- Desktop and narrow layouts remain legible and usable.

