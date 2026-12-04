# UI Quality Checklist (guidance for the UI check)

These are guidelines, not fixed rules. Apply only what fits this project.

- Report a gap as a normal finding (`CRV-{NN}-…`) with a severity that matches its real impact for this project: `Critical`, `Important` or `Minor`.
- If the project has a clear reason to do something differently (for example a requirement in the BRD or an approved architecture or design decision), do not report it, or note it as intentional.
- Accessibility items (last section) apply only when the BRD or architecture requires accessibility (for example "WCAG AA" or screen-reader support). Otherwise skip them.
- Check only the UI files changed in the reviewed work. Do not report style preferences as problems.

## General guidance

### Forms
- Inputs use the right `type` (`email`, `tel`, `url`, `number`, `password`) and `inputmode` where useful, so the mobile keyboard matches the field.
- Every input has a visible label tied to it (`<label for>`/`id`, or the label wraps the control), so clicking the label focuses the input or toggles the checkbox/radio.
- Paste is allowed, unless the project has a stated reason to block it.
- Validation errors appear next to the field and say how to fix the problem ("Phone number must be 10 digits"). On submit, focus moves to the first invalid field.
- Personal fields have a meaningful `name` and an `autocomplete` value so browser autofill works.
- The submit button stays usable until submission starts, then shows a busy state ("Saving…").
- Leaving a form with unsaved changes asks for confirmation.

### Destructive actions
- Delete, remove and cancel actions never complete on one click: show a confirmation naming the item and the consequence, or offer Undo for a few seconds.

### Navigation
- Navigation uses real links (`<a href>`, or the framework's link component); actions use `<button>`. No clickable `<div>` or `<span>`.
- Filters, search, tabs, sort and pagination are kept in the URL where useful, so refresh, bookmarks, shared links and Back/Forward restore the same view.

### Tooltips
- Icon-only buttons show a tooltip with their action ("Edit invoice", "Download PDF").
- Shortened text (cut with "…") shows the full text in a tooltip or title.
- Unclear terms, codes or abbreviations get a short explanation where users may not know them.
- Disabled buttons explain why they are disabled ("Fill all required fields to save").
- Tooltips also appear on keyboard focus, not only on mouse hover. On touch devices, important information is never available only inside a hover tooltip.
- Tooltips are short (one line), do not cover the element they describe, and are not used for long help text or for information required to complete a task.

### Content
- Long names, emails, company names and IDs do not break the layout: they truncate with an ellipsis (with the full text available) or wrap. Flex children that truncate have `min-width: 0`.
- Empty values and empty lists show an intentional empty state, never a broken layout.

### Typography
- Numbers in tables and changing numbers use `font-variant-numeric: tabular-nums`.
- Headings use `text-wrap: balance` (or `pretty`) to avoid a single word on the last line.
- Loading text uses the ellipsis character: "Loading…", "Saving…".

### Images
- Images have `width` and `height` (or a CSS `aspect-ratio`), so the page does not jump while loading.
- Images below the fold use `loading="lazy"`.

### Animation
- Animate only `transform` and `opacity` where possible.
- Never use `transition: all`; list the animated properties.

### Dark mode (only if the app has a dark theme)
- `<html>` sets `color-scheme` to match the active theme, and `<meta name="theme-color">` matches the page background.
- Native `<select>` and other form controls have explicit `background-color` and `color`.

### Dates, numbers and money
- Dates, times, numbers and currency are formatted with `Intl.DateTimeFormat` / `Intl.NumberFormat` (or the framework's equivalent) using the project's locale consistently, never hand-written formats.
- Brand names and code identifiers that must not be translated use `translate="no"`.

### Wording
- Buttons name the outcome ("Save Customer", "Send Invoice"), not "Continue", "OK" or "Submit".
- Error messages state the problem and the fix.
- Text uses active voice and addresses the user as "you".
- Title Case and using "&" instead of "and" are optional style choices; mention them only if the project's style guide asks for them.

### Mobile
- Full-bleed layouts pad with `env(safe-area-inset-*)` so notches and home bars do not hide content (requires `viewport-fit=cover`).
- Dialogs, drawers and sheets use `overscroll-behavior: contain`, so scrolling them does not scroll the page behind.
- Interactive elements use `touch-action: manipulation` to avoid tap delay.

### Framework extras (only when the project uses that framework)
- React / Next.js: navigation uses the framework's link component; no hydration mismatches (for example dates rendered differently on server and client); controlled inputs stay responsive while typing; very long lists are virtualised or paginated.

## Accessibility (only when the BRD or architecture requires it)
- Meaningful images have `alt` text; decorative images use `alt=""`; decorative icons use `aria-hidden="true"`.
- Icon-only buttons have an `aria-label` (for example "Delete customer").
- A "Skip to main content" link is the first focusable element.
- One `<h1>` per page; heading levels descend without skipping.
- Keyboard focus is always visible: `outline: none` is never used without a visible `:focus-visible` replacement, and sticky headers or overlays never hide the focused element.
- Motion honors `prefers-reduced-motion`; autoplaying motion longer than 5 seconds has a pause control.
- Zoom is never disabled (no `user-scalable=no` or `maximum-scale=1`).
