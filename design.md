# DESIGN.md — Generali Central Insurance · Responsive Web App Design Specification

**Version:** 1.0 · **Date:** 3 Dec 2026
**Scope:** desktop-first, responsive web applications (internal workflow apps, portals, dashboards). Desktop browsers are the primary target. Layouts must stay usable on tablet and mobile widths.
**Source:** brand values measured from the computed styles of the live website, https://www.generalicentralinsurance.com/.

> **Architecture alignment (GC Swift Refund Workflow Enhancement):** this spec follows the approved architecture (`docs/architecture/gc-swift-refund-workflow-enhancement/architecture.md`). It is **desktop-first** (DEC-022: current desktop browsers, WCAG 2.1 AA) and uses **plain CSS custom properties only**, with no SCSS, Tailwind, icon packages or other UI dependencies (DEC-028: Node.js, React and PostgreSQL only). Logo: `docs/brand/generali-central-logo.svg`.

> **Legend:** **[web]** values are measured from the current website and should be matched. **[proposed]** values are new additions needed for web apps (states, scales, semantic colors). Confirm these with the Generali Central brand team.

---

## 1. Brand foundations

| | |
|---|---|
| **Brand** | Generali Central Insurance Company Ltd (formerly Future Generali India Insurance) |
| **Promise** | "A new era of insurance begins. Rooted in trust. Fuelled by innovation." |
| **Personality** | Trustworthy · warm · family-first · simple · occasionally playful |
| **Signature elements** | Generali red #C21B17 · large thin Roboto headlines · white diagonal stripes on red panels · candid photos of Indian families · UPPERCASE CTAs |

### Principles
1. **Red means brand and action.** Use red for primary buttons, links, key figures and brand moments, not for decoration.
2. **Calm and clear.** Show one primary action per view, use generous white space, and break flows into short steps.
3. **Light headlines, bold numbers.** Make headings large and thin (weight 300). Make premiums and sums insured bold.
4. **Desktop-first, still responsive.** Design and build for desktop (1280 px and wider) first, then adapt down through tablet (768 px) to mobile (360 px) so no screen breaks at smaller widths.
5. **Built for India.** Format money as ₹ with lakh/crore grouping, support Hindi and regional scripts, and plan for low bandwidth.
6. **Compliance is visible.** Keep disclaimers, IRDAI details and grievance routes always reachable.

---

## 2. Color

### 2.1 Brand and core [web]

| Token | Hex | Usage |
|---|---|---|
| `--gc-red` | **#C21B17** | Primary buttons, links, active states, key figures, utility bar, brand panels |
| `--gc-ink` | **#20252B** | Primary text (headings and body) |
| `--gc-white` | #FFFFFF | Page and card surfaces |
| `--gc-slate` | **#454F58** | Footer, dark bars (e.g. product selector strip), dark surfaces |
| `--gc-slate-dark` | #394148 | Footer sub-areas, hover on slate |
| `--gc-slate-light` | #5D6770 | Secondary elements on dark |

### 2.2 Red scale [proposed — derived from #C21B17]

| Token | Hex | Usage |
|---|---|---|
| `--gc-red-50` | #FCECEB | Selected rows/cards, tinted panels |
| `--gc-red-100` | #F7CFCD | Progress tracks, subtle highlights |
| `--gc-red-300` | #E36F6B | Red text on dark backgrounds |
| `--gc-red-500` | #C21B17 | Brand / default |
| `--gc-red-600` | #A51512 | **Hover** on primary button and links |
| `--gc-red-700` | #86110E | **Active/pressed** state |

### 2.3 Neutrals [web + proposed]

| Token | Hex | Usage |
|---|---|---|
| `--gc-grey-0` | #FFFFFF | Surface |
| `--gc-grey-50` | #F8F9FA [web] | App/page background behind cards |
| `--gc-grey-100` | #F6F6F6 [web] | Alternate sections, input fill, skeletons |
| `--gc-grey-200` | #EBEBEB | Dividers, table row borders |
| `--gc-grey-300` | #CCCCCC [web] | Input borders, footer text |
| `--gc-grey-400` | #B0B2B3 [web] | Disabled, inactive dots |
| `--gc-grey-600` | #6F7072 [web] | Secondary text (lightest allowed for readable text) |
| `--gc-grey-700` | #4D4D4D [web] | Supporting text |
| `--gc-grey-900` | #20252B [web] | Primary text |

### 2.4 Semantic [proposed]

| Token | Text / icon | Background | Usage |
|---|---|---|---|
| success | #1E8E3E | #E6F4EA | Policy active, payment success, claim settled |
| warning | #B26A00 | #FFF4E0 | Renewal due, documents pending |
| error | #B3261E | #FDECEA | Validation errors, failures. Kept slightly different from the brand red |
| info | #1565C0 | #F3F9FF [web] | Notices, tips |
| new | #20252B | #FFECCC [web] | "New Plans" / "New" badges |
| whatsapp | #25D366 | — | WhatsApp entry point only |

### 2.5 Status chips (policies and claims)
| Status | Color pair |
|---|---|
| Active · Approved · Settled | success |
| Renewal due · Under review · Docs pending | warning |
| Expired · Rejected · Payment failed | error |
| Draft · Initiated | #4D4D4D on #F6F6F6 |

### 2.6 Contrast (WCAG 2.1)
- White on #C21B17 ≈ **6.1:1**, passes AA
- #20252B on white ≈ **15.4:1**, passes AAA
- #6F7072 on white ≈ **5.0:1**, passes AA (lightest grey allowed for text)
- #CCCCCC on #454F58 ≈ **5.2:1**, passes AA (footer)
- #B0B2B3 / #A0A0A0 on white fail, so use them for disabled or decorative elements only

---

## 3. Typography

### 3.1 Typeface [web]
**Roboto**, served as a web font with weights **300 Light · 400 Regular · 500 Medium · 700 Bold**.
The current site self-hosts per-weight families (`robotolight`, `robotoregular`, `robotomedium`, `robotobold`). For new web apps, use **one `Roboto` family with real `font-weight` values**: self-host WOFF2, `font-display: swap`, and preload 400 and 300.

```css
font-family: "Roboto", ui-sans-serif, system-ui, -apple-system, "Segoe UI", sans-serif;
```

Indian languages: add **Noto Sans Devanagari** and other Noto Sans scripts to the stack, loaded on demand with `unicode-range`. Give these scripts about 10–20 % more line height.

### 3.2 Responsive type scale

Desktop values are the design target and match the website. Sizes scale down fluidly to the smaller values on narrow viewports using `clamp()` (360 px to 1440 px).

| Token | Mobile (360) | Desktop (≥1200) | Line height | Weight | Usage |
|---|---|---|---|---|---|
| `--fs-display` | 32 px | **48 px** [web] | 1.25 | 300 | Page hero, landing headline |
| `--fs-h1` | 28 px | **45 px** [web hero] | 1.25 | 300 | Page title |
| `--fs-h2` | 24 px | 32 px | 1.3 | 300 / 400 | Section heading |
| `--fs-h3` | 20 px | **22–24 px** [web] | 1.35 | 400 | Card / sub-section title |
| `--fs-h4` | 18 px | 18 px [web] | 1.4 | 500 | Group labels, sheet titles |
| `--fs-body-lg` | 16 px | 18 px | 1.5 | 400 | Lead paragraphs |
| `--fs-body` | 16 px | 16 px [web] | 1.5 | 400 | Default body (16 on mobile to stop iOS zooming into inputs) |
| `--fs-body-sm` | 14 px | 14 px [web] | 1.45 | 400 | Secondary text, tables, nav |
| `--fs-caption` | 12 px | 12–13 px [web] | 1.35 | 400 | Helper text, timestamps, legal |
| `--fs-overline` | 11 px | 12 px | 1.3 | 700, UPPERCASE, 0.08em tracking | Category tags ("HEALTH XTRA") |
| `--fs-button` | 14 px | 16 px [web] | 1.2 | 500, UPPERCASE, 0.03em | Buttons |
| `--fs-amount-xl` | 28 px | 36 px | 1.15 | 700 | Premium on quote/checkout |
| `--fs-amount-lg` | 22 px | **32 px** [web stats] | 1.2 | 700 | Sum insured, stats, claim amounts |
| `--fs-amount-md` | 18 px | 20 px | 1.25 | 700 | Amounts in cards and tables |

**Rules**
- Headlines are thin (300). Hierarchy comes from size, not boldness.
- CTAs and category tags are UPPERCASE. Headings use sentence or title case.
- Use `font-variant-numeric: tabular-nums` for amounts, policy numbers and tables.
- Never set body text below 14 px, or legal text below 12 px.
- Text must reflow at 200 % browser zoom and at 320 px width (WCAG 1.4.10).

---

## 4. Layout and responsive grid

### 4.1 Breakpoints [proposed]

Design and build at `lg`/`xl` first, then adapt downwards with `max-width` media queries. Smaller breakpoints change the layout only (stacking, drawers, cards). Features and content stay the same at every width.

| Name | Min width | Columns | Gutter | Page margin | Typical layout |
|---|---|---|---|---|---|
| `xs` | 0 | 4 | 16 | 16 | Single column, bottom sticky CTA |
| `sm` | 576 | 4 | 16 | 24 | Single column, wider cards |
| `md` | 768 | 8 | 24 | 32 | 2-column cards, side-by-side form fields |
| `lg` | 1024 | 12 | 24 | 40 | Sidebar + content, 3-column cards |
| `xl` | 1280 | 12 | 32 | auto | Max container reached |

- **Container max-width:** 1240 px content (1280 with padding), centered. Full-bleed colored bands sit behind it [web pattern].
- **Forms and checkout:** max 640 px reading width. On `lg` and up, place a sticky **summary panel** (premium and plan) in the right column.
- **Dashboards:** at `lg` and up, a left sidebar nav 256 px wide (collapsible to 72 px). Below `lg`, the sidebar becomes a top bar plus off-canvas drawer.

### 4.2 Spacing scale (4-px base)
`--sp-1` 4 · `--sp-2` 8 · `--sp-3` 12 · `--sp-4` 16 · `--sp-5` 20 · `--sp-6` 24 · `--sp-8` 32 · `--sp-10` 40 · `--sp-12` 48 · `--sp-16` 64 · `--sp-20` 80

- Section vertical padding: 40 px mobile → 64–80 px desktop.
- Card padding: 16 mobile → 24 desktop.
- Gap between form fields: 16 (same row) / 20 (stacked).

---

## 5. Shape, borders and elevation

| Token | Value | Usage |
|---|---|---|
| `--radius-sm` | 4 px | Tags, small chips, checkboxes |
| `--radius-md` | **5 px** [web] | Buttons, inputs, tiles (the brand's dominant radius) |
| `--radius-lg` | 8 px [web] | Cards, panels, dropdown menus |
| `--radius-xl` | 12 px | Modals, large hero cards |
| `--radius-pill` | 999 px [web] | Pills, badges, avatars, round icon buttons |

| Token | Value | Usage |
|---|---|---|
| `--shadow-1` | `0 1px 3px rgba(0,0,0,.08)` | Cards at rest (tables, lists) |
| `--shadow-2` | `0 0 12px rgba(0,0,0,.10)` [web] | Tiles, cards, dropdowns |
| `--shadow-3` | `0 0 20px rgba(0,0,0,.10)` [web] | Card hover, sticky header/CTA bar |
| `--shadow-4` | `0 12px 32px rgba(0,0,0,.16)` | Modals, drawers |
| `--border` | `1px solid #CCCCCC` | Inputs, outlined containers |
| `--border-subtle` | `1px solid #EBEBEB` | Dividers, table rows |

The brand's shadow style is centered (0 offset), soft, and 10 % black. Avoid hard or offset drop shadows.

---

## 6. Interaction states (all interactive components)

| State | Treatment |
|---|---|
| Hover (pointer devices only, `@media (hover:hover)`) | Primary → `--gc-red-600`. Outline/secondary → `--gc-red-50` fill. Card → `--shadow-3` and translateY(-2px). Link → underline |
| Focus-visible | `outline: 2px solid #C21B17; outline-offset: 2px`. On red backgrounds use a white outline. **Never remove focus outlines.** |
| Active / pressed | `--gc-red-700`, or scale(0.98) on buttons |
| Disabled | Fill #F6F6F6, text #B0B2B3, `cursor: not-allowed`, no hover effect |
| Selected | 2 px #C21B17 border, `--gc-red-50` fill, check icon |
| Loading | Spinner replaces the label. Keep the button width and set `aria-busy="true"` |

Touch targets are at least **44 × 44 px** on touch devices, with at least 8 px between targets.

---

## 7. Components

### 7.1 Buttons [web styles + proposed states]

| Variant | Background | Text | Border | Usage |
|---|---|---|---|---|
| **Primary** | #C21B17 | #FFF | — | Main action: GET QUOTE, PAY NOW, SUBMIT CLAIM |
| **Secondary (outline)** | #FFF | #C21B17 | 1px #C21B17 | KNOW MORE, COMPARE, BACK |
| **On-brand** (on red or photo panels) [web] | #FFF | #C21B17 | 0.8px #000 (web) or none | CTAs on red banners |
| **Tertiary / link** | transparent | #C21B17 | — | VIEW ALL, Read more, Edit |
| **Destructive** | #FFF | #B3261E | 1px #B3261E | Cancel, Remove member |

| Size | Height | Padding-x | Font |
|---|---|---|---|
| sm | 36 px | 16 | 12 px / 700 (web LOGIN style) |
| md (default) | 44 px | 20 | 14–16 px / 500 |
| lg | 52 px [web ≈50] | 24 | 16 px / 500 |

- Radius 5 px, labels UPPERCASE, icons 18–20 px with a 8 px gap.
- **Mobile (`xs`/`sm`):** the primary action in a flow is full width inside a **sticky bottom bar** (white, `--shadow-3`, safe-area padding) that also shows the premium.
- **Desktop:** buttons size to their content. Primary sits on the right of the button group, secondary on its left.

### 7.2 Header / navigation [web]
- **Utility bar** (optional in apps): 32 px, red background, white 12 px links (Grievance Redressal, Quick Pay, phone numbers). Hide it below `md`.
- **Main header:** white, 64 px desktop / 56 px mobile, sticky with `--shadow-3` once scrolled. Logo on the left (max height 40 px desktop / 32 mobile). Nav items 14 px / 500 ink with chevron dropdowns. Search icon in red. **LOGIN** as a small primary button.
- **Mega/dropdown menu:** white, `--radius-lg`, `--shadow-2`, 2–4 columns of links with product icons.
- **Mobile:** hamburger opens a full-height off-canvas drawer (accordion menus). Optional **bottom tab bar** for logged-in portals: Home · Policies · Claims · Renew · Account (active item red).
- **Logged-in header:** notification bell (red count badge) and avatar menu (Profile, My family, Documents, Logout).

### 7.3 Hero / banner [web]
- Red panel with the white diagonal-stripe motif. Headline in `--fs-display` / 300 in white. Category tag above it, on-brand outline CTA below.
- Image on the right (desktop) / below (mobile). Desktop height about 425–500 px, mobile about 310–640 px [web].
- Carousel: dot pagination (inactive #B0B2B3, active red or white), autoplay at most every 5 s, pause on hover/focus, and prev/next controls for keyboard users.

### 7.4 Product selector ("I am looking for") [web]
- Slate (#454F58) strip with rounded top corners that overlaps the hero bottom on desktop. On mobile it's a plain row.
- Tiles: white, 5 px radius, `--shadow-2`, illustrative icon 40–48 px, 14 px label. Hover lifts the tile.
- Mobile: horizontal scroll with snap, or a 4-column grid. The last tile is "More (+)" in red.
- "New Plans" badge: pill with #FFECCC fill, 10–11 px bold.

### 7.5 Stats strip [web]
Number in red #C21B17 32 px / 700 over a 14–16 px ink label. 4 columns on desktop → 2 × 2 on mobile.

### 7.6 Cards
- **Product card:** white, `--radius-lg`, `--shadow-2`. Icon, H3 name (22 px), 2-line description, "Starting at ₹X/year*", text link or outline CTA. Desktop grid has 4 columns (`lg`), 2 at `md`, and 1 or a carousel at `xs`.
- **Plan card (quote results):** plan name, key benefits (check list), sum insured, premium (`--fs-amount-lg`), "Select" button, "Compare" checkbox. The recommended plan gets a red top border, 4 px, plus a "Recommended" tag.
- **Policy card:** red header band with stripes (product name, policy no., status chip), white body (sum insured, validity, members avatar stack), actions (Download · Renew · Claim · e-Card).
- **Claim card:** claim ID, status chip, amount, mini progress stepper, last updated.
- **Testimonial card** [web]: quote, name, 5-star rating (red/gold SVG stars, half-star support), shown in a carousel on a red band.
- **Blog card** [web]: image (16:9, `--radius-lg` top), "Posted" date and read time in #6F7072, title, red "Read more…" link.

### 7.7 Forms
- **Text input:** height 48 px, `--radius-md`, 1 px #CCCCCC border, 16 px text, label above the field (14 px / 500 ink). Focus has a 2 px #C21B17 border. Error has a 2 px #B3261E border, error icon, and 12 px message below (`aria-describedby`).
- **Prefix and suffix:** "+91", "₹", "lakh" units.
- **OTP:** 6 separate inputs (48 × 52), `autocomplete="one-time-code"`, paste support, resend countdown.
- **Select / dropdown:** native `<select>` on mobile, custom searchable combobox on desktop (city, hospital, vehicle model).
- **Date of birth:** DD / MM / YYYY input mask plus a calendar picker on desktop.
- **Vehicle registration:** auto-uppercase, mask `MH 01 AB 1234`.
- **Radio / checkbox / toggle:** red #C21B17 when checked, 20 px control, label at least 14 px, entire row clickable.
- **Selectable cards** (family type: Self, Hitched, Nuclear Family, Elderly, Joint Family [web]): illustration and label. Selected state: 2 px red border, red-50 fill, check badge.
- **Member stepper:** − / count / + (40 px round buttons).
- **Range slider** (sum insured, IDV): red track and thumb, value bubble in ₹ lakh, keyboard step support.
- **File upload** (claims, KYC): dashed #CCCCCC drop zone with red hover border. Use camera capture on mobile (`accept="image/*,application/pdf" capture`). Show per-file progress, preview and remove. Show size and type limits up front.
- **Layout:** one column on mobile, two on `md` and up for short paired fields (first/last name, city/pincode).
- Validate on blur, and again on submit with an error summary at the top that links to each field.

### 7.8 Multi-step flows (quote → buy, claim intimation)
- **Progress:** "Step 2 of 4" plus a 4 px red progress bar (mobile), or a horizontal labelled stepper (desktop). Completed steps can be clicked to go back.
- **Summary panel:** sticky right column on `lg` and up. Collapsible "View summary" bar above the sticky CTA on mobile.
- Save progress so a refresh doesn't lose data, and support "Continue where you left off".

### 7.9 Tables (portal, agent and admin views)
- Header row on #F8F9FA with 12–13 px / 500 #4D4D4D text. Rows 52 px with `--border-subtle`. Row hover #F8F9FA.
- Amounts are right-aligned and tabular. Status column uses chips.
- **Below `md`, tables turn into stacked cards** (label/value pairs). Don't force horizontal scrolling for key data.

### 7.10 Chips, tags, badges
- **Filter chip:** 32 px height, pill, #F6F6F6 fill. Selected: red-50 fill with red text and border.
- **Category tag** [web]: overline style, white or red-50 fill, red text, 4 px radius.
- **Status chip:** 24 px pill, semantic colors (2.5) plus an icon.
- **Count badge:** red pill, white 11 px / 700.

### 7.11 Feedback and overlays
- **Toast:** #20252B background, white text, optional red-300 action. Bottom-center on mobile, bottom-left on desktop. Auto-dismiss after 5 s, `role="status"`.
- **Inline alert/banner:** semantic background, 4 px left border in the semantic color, icon, text, optional action.
- **Modal:** max-width 560 px, `--radius-xl`, `--shadow-4`, overlay rgba(32,37,43,.5). Traps focus and closes on Esc. On `xs`, use a **bottom sheet** instead (top radius 16, grab handle).
- **Drawer:** right side on desktop (filters, plan details).
- **Tooltip:** #20252B background, white 12 px text, shown on hover and focus. Not used for essential information on touch devices.
- **Skeleton loaders:** #F6F6F6 → #EBEBEB shimmer for cards and tables. Use a red spinner only for blocking actions.
- **Empty states:** illustration, H3, one line of help, primary action.
- **Success page:** check animation, headline, reference number with a copy button, download/next actions.

### 7.12 Support entry points [web]
WhatsApp (#25D366), chatbot, and call 1860 500 3333. On desktop, use the floating right-edge icon stack and the chatbot FAB at bottom-right. On mobile, use a single "Help" FAB that opens a sheet, and keep it clear of the sticky CTA bar.

### 7.13 Footer [web]
#454F58 background, #CCCCCC 14 px links, white headings. Multi-column link groups (Products, About, For Customers, Legal, Regulatory) become accordions on mobile. App-store badges, round social icons, registered address, IRDAI registration and fraud warning in 12 px. Logged-in app pages can use a **compact footer** (legal links, IRDAI line, grievance link).

---

## 8. Key page templates

The **Desktop (lg+)** column is the primary design. The **Mobile** column describes how the same page adapts on narrow screens.

| Template | Mobile (xs–sm) | Desktop (lg+) |
|---|---|---|
| **Landing / product page** | Hero stacked → selector tiles → benefits → plans → FAQs (accordion) → sticky "GET QUOTE" | Hero split → overlap selector → 3–4 col benefits → plan cards → FAQs |
| **Quote & buy flow** | One question group per step, sticky CTA with live premium | Form (8 cols) + sticky summary (4 cols) |
| **Plan comparison** | Swipeable plan cards, "compare 2" drawer | Comparison table with up to 3 plans, sticky header row |
| **Checkout / payment** | Summary accordion → proposer details → pay button | 2-col: details + order summary |
| **Customer dashboard** | Greeting → policy card carousel → action banners → quick actions grid → bottom tab bar | Sidebar nav + content: policy cards grid, renewals, claims table |
| **Policy detail** | Policy card header → tabs (Overview, Members, Coverage, Documents) | Same with 2-col overview |
| **Claim intimation** | Stepper: policy → type → details → documents → review | Stepper + help panel |
| **Claim tracking** | Claim card → vertical timeline → pending actions | Timeline + documents side panel |
| **Network locator** | List/Map toggle, filter chips | Split view: list (left) + map (right) |
| **Login** | Mobile number → OTP; alternative via policy no. + DOB | Centered card (max 420 px) with a brand image panel |

---

## 9. Iconography and imagery

- **UI icons:** 20–24 px outline icons, 1.75–2 px stroke, rounded caps. Ink by default, red when active. Use inline SVG with `currentColor`, kept in the project's own source (no icon package dependency).
- **Product icons** [web]: filled multi-color illustrations (heart = Health, car = Motor, plane = Travel, dog = Pet).
- **Photography:** candid, bright photos of Indian families. Serve WebP/AVIF with `srcset`, lazy-load below the fold, and use separate art direction for mobile and desktop (`<picture>`).
- **Motif:** white diagonal stripes on red panels. Use them for heroes, the policy card header and success screens.
- **Logo:** SVG. Keep clear space of at least half the logo height. Don't recolor or stretch it. Use the white version on red.

---

## 10. Motion

| Token | Duration | Easing | Usage |
|---|---|---|---|
| `--dur-fast` | 120 ms | `cubic-bezier(.2,0,0,1)` | Hover, button press, chip select |
| `--dur-base` | 200 ms | `cubic-bezier(.2,0,0,1)` | Dropdowns, accordions, card hover |
| `--dur-slow` | 300 ms | `cubic-bezier(.05,.7,.1,1)` | Modals, drawers, step transitions |

Wrap motion in `@media (prefers-reduced-motion: reduce)` and turn non-essential animation off when it's set. Carousels have no autoplay when reduced motion is on.

---

## 11. Content and voice

- **Tone:** reassuring, plain, direct. Example: "Extra care meets extra coverage" [web].
- **CTAs:** UPPERCASE verbs, at most 3 words: GET QUOTE, PAY NOW, RAISE CLAIM, RENEW NOW, KNOW MORE.
- **Money:** ₹ with Indian grouping (`Intl.NumberFormat('en-IN')` → ₹1,25,000), with "lakh/crore" for sums insured.
- **Dates:** 03 Dec 2026. Inputs use DD/MM/YYYY.
- **Asterisks:** every "*" links to its terms in the same view.
- **Errors:** say what happened and what to do. Example: "We couldn't verify the OTP. Check the code and try again."
- **Product names** are proper nouns: Health Xtra, Health Unlimited, Health Vital, Health Absolute, Jet Set Secure.

---

## 12. Accessibility, performance and quality

- **WCAG 2.1 AA** minimum. Use semantic HTML, landmarks (`header`, `nav`, `main`, `footer`), one H1 per page, and a logical heading order.
- Make everything keyboard-operable with visible focus and a skip link. Give modals and drawers focus traps.
- Never use color alone for meaning: chips need text and icons too.
- Associate form labels, announce errors (`aria-live`), and set the correct `autocomplete` and `inputmode` (`tel`, `numeric`, `email`).
- Support 200 % zoom and 320 px reflow. No horizontal scrolling except intentional carousels.
- Mask sensitive IDs by default (●●●● 1234) with a show toggle. Re-authenticate (OTP) before payments and document downloads.
- **Performance budget:** LCP < 2.5 s and INP < 200 ms on a standard office desktop. Keep application JS (excluding React) under 200 KB gzipped for the initial route. Subset and preload fonts.
- **Browser support:** current desktop versions of Chrome, Edge, Firefox and Safari (primary). Tablet and mobile browsers: layouts must remain usable (best effort).

---

## 13. Design tokens

### 13.1 CSS custom properties

```css
:root {
  /* Brand */
  --gc-red: #C21B17;
  --gc-red-50: #FCECEB;  --gc-red-100: #F7CFCD; --gc-red-300: #E36F6B;
  --gc-red-600: #A51512; --gc-red-700: #86110E;
  --gc-ink: #20252B;
  --gc-slate: #454F58; --gc-slate-dark: #394148; --gc-slate-light: #5D6770;

  /* Neutrals */
  --gc-grey-0: #FFFFFF;  --gc-grey-50: #F8F9FA; --gc-grey-100: #F6F6F6;
  --gc-grey-200: #EBEBEB; --gc-grey-300: #CCCCCC; --gc-grey-400: #B0B2B3;
  --gc-grey-600: #6F7072; --gc-grey-700: #4D4D4D; --gc-grey-900: #20252B;

  /* Semantic */
  --gc-success: #1E8E3E; --gc-success-bg: #E6F4EA;
  --gc-warning: #B26A00; --gc-warning-bg: #FFF4E0;
  --gc-error:   #B3261E; --gc-error-bg:   #FDECEA;
  --gc-info:    #1565C0; --gc-info-bg:    #F3F9FF;
  --gc-new-bg:  #FFECCC; --gc-whatsapp:   #25D366;

  /* Text */
  --text-primary: var(--gc-ink);
  --text-secondary: var(--gc-grey-600);
  --text-on-brand: #FFFFFF;
  --text-link: var(--gc-red);
  --text-disabled: var(--gc-grey-400);

  /* Typography */
  --font-sans: "Roboto", ui-sans-serif, system-ui, -apple-system, "Segoe UI", sans-serif;
  --fw-light: 300; --fw-regular: 400; --fw-medium: 500; --fw-bold: 700;
  --fs-display: clamp(2rem, 1.4rem + 2.2vw, 3rem);        /* 32 → 48 */
  --fs-h1:      clamp(1.75rem, 1.2rem + 2.1vw, 2.8125rem); /* 28 → 45 */
  --fs-h2:      clamp(1.5rem, 1.2rem + 1.2vw, 2rem);       /* 24 → 32 */
  --fs-h3:      clamp(1.25rem, 1.15rem + 0.4vw, 1.5rem);   /* 20 → 24 */
  --fs-h4:      1.125rem;                                  /* 18 */
  --fs-body-lg: clamp(1rem, 0.95rem + 0.2vw, 1.125rem);    /* 16 → 18 */
  --fs-body:    1rem;                                      /* 16 */
  --fs-body-sm: 0.875rem;                                  /* 14 */
  --fs-caption: 0.75rem;                                   /* 12 */
  --fs-overline: 0.75rem;                                  /* 12 */
  --fs-button:  clamp(0.875rem, 0.83rem + 0.2vw, 1rem);    /* 14 → 16 */
  --fs-amount-xl: clamp(1.75rem, 1.45rem + 1.2vw, 2.25rem);/* 28 → 36 */
  --fs-amount-lg: clamp(1.375rem, 1.1rem + 1.1vw, 2rem);   /* 22 → 32 */
  --fs-amount-md: clamp(1.125rem, 1.08rem + 0.2vw, 1.25rem);/* 18 → 20 */
  --lh-tight: 1.2; --lh-heading: 1.3; --lh-body: 1.5;

  /* Spacing */
  --sp-1: 4px; --sp-2: 8px; --sp-3: 12px; --sp-4: 16px; --sp-5: 20px;
  --sp-6: 24px; --sp-8: 32px; --sp-10: 40px; --sp-12: 48px; --sp-16: 64px; --sp-20: 80px;

  /* Shape */
  --radius-sm: 4px; --radius-md: 5px; --radius-lg: 8px; --radius-xl: 12px; --radius-pill: 999px;

  /* Elevation */
  --shadow-1: 0 1px 3px rgba(0,0,0,.08);
  --shadow-2: 0 0 12px rgba(0,0,0,.10);
  --shadow-3: 0 0 20px rgba(0,0,0,.10);
  --shadow-4: 0 12px 32px rgba(0,0,0,.16);

  /* Layout */
  --container-max: 1240px;
  --header-h: 64px;   /* 56px below 1024 */
  --control-h: 48px;
  --focus-ring: 0 0 0 2px #FFFFFF, 0 0 0 4px var(--gc-red);

  /* Motion */
  --dur-fast: 120ms; --dur-base: 200ms; --dur-slow: 300ms;
  --ease-standard: cubic-bezier(.2,0,0,1);
  --ease-emphasized: cubic-bezier(.05,.7,.1,1);
}

@media (max-width: 1023.98px) { :root { --header-h: 56px; } }
```

### 13.2 Breakpoints (plain CSS, desktop-first)

No preprocessor or CSS framework is used (architecture DEC-028). Write desktop styles as the default and adapt downwards with `max-width` media queries:

```css
/* Default styles = desktop (lg/xl, ≥1024px) */
.container { max-width: var(--container-max); margin: 0 auto; padding: 0 var(--sp-10); }

/* md: tablet */
@media (max-width: 1023.98px) { .container { padding: 0 var(--sp-8); } }

/* sm */
@media (max-width: 767.98px)  { .container { padding: 0 var(--sp-6); } }

/* xs: mobile */
@media (max-width: 575.98px)  { .container { padding: 0 var(--sp-4); } }
```

| Name | Query (desktop-first) |
|---|---|
| `xl` / `lg` | default styles (≥1024 px) |
| `md` | `max-width: 1023.98px` |
| `sm` | `max-width: 767.98px` |
| `xs` | `max-width: 575.98px` |

### 13.3 Reference: primary button

```css
.btn {
  display: inline-flex; align-items: center; justify-content: center; gap: var(--sp-2);
  min-height: 44px; padding: 0 var(--sp-5);
  font: var(--fw-medium) var(--fs-button)/1.2 var(--font-sans);
  text-transform: uppercase; letter-spacing: .03em;
  border-radius: var(--radius-md); border: 1px solid transparent; cursor: pointer;
  transition: background-color var(--dur-fast) var(--ease-standard), box-shadow var(--dur-fast);
}
.btn-primary { background: var(--gc-red); color: #fff; }
.btn-secondary { background: #fff; color: var(--gc-red); border-color: var(--gc-red); }
@media (hover: hover) {
  .btn-primary:hover { background: var(--gc-red-600); }
  .btn-secondary:hover { background: var(--gc-red-50); }
}
.btn-primary:active { background: var(--gc-red-700); }
.btn:focus-visible { outline: none; box-shadow: var(--focus-ring); }
.btn:disabled { background: var(--gc-grey-100); color: var(--gc-grey-400); border-color: transparent; cursor: not-allowed; }
```

---

## 14. Open items to confirm with Generali Central

1. Official brand guidelines: logo SVGs (colour and white), favicon, the exact brand red (confirm #C21B17 against print specs), and whether a brand typeface will replace Roboto.
2. Whether the **[proposed]** additions (red scale, semantic colors, breakpoints) are approved.
3. Whether dark mode is in scope (not defined in v1).
4. Regional languages required at launch.
5. Whether the apps sit inside the main site's header and footer or use their own logged-in shell.
6. Mandatory regulatory content per page (IRDAI, Bima Bharosa grievance link, fraud warning, product disclaimers).
