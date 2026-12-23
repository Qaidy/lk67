---
version: alpha
name: "Hulu (Disney+ surface)"
website: "https://www.hulu.com"
description: >-
  A Disney-owned streaming onboarding canvas where near-black #0f1014 holds the page floor under a tile-grid of show artwork, with a saturated electric blue #095ae6 carrying the single Sign Up CTA fill as a gradient stop into the darker #062794 and the deepest #021843 navy. Type runs Inter across every tier — display headlines sit at 42px / weight 600 with -0.4px tracking ("Watch the way you want"), body at 14-18px / 400-500, and a 28px / weight 600 section step. Cards round to 8px, controls to 6px, and the page builds its surface out of tile-grid bands ("Endless entertainment," "Exclusive originals") stacked on a single near-black floor.

seo:
  title: "Hulu Sign-Up Design System in Electric Blue and Inter"
  metaDescription: "Hulu's Disney-owned onboarding: show artwork tiles on near-black, an electric-blue Sign Up gradient and Inter throughout. For React and AI tools."
  highlights:
    - "Tile-grid as marketing canvas — the Exclusive Originals section is a 3x3 wall of show artwork, not a typographic argument"
    - "Single electric-blue voltage — #095ae6 carries the Sign Up CTA fill as the bright stop of a gradient that runs into #062794 and the deepest #021843 navy"
    - "Inter across every tier — display, heading, body, button, and the muted-gray legal strip all share one variable sans"
    - "Near-black floor #0f1014 — not pure black; the slightly-cool charcoal softens the tile-grid edges and lets the blue voltage read as warmer"
    - "Three-tier text ramp — pure white never appears as the dominant ink; #e5e7eb carries running copy, #8f98b2 secondary, #707a94 legal"
  tags:
    - "Music, Video & Streaming"
  lastUpdated: "2026-05-18"
  author:
    name: "Dov Azencot"
    url: "https://x.com/dovazencot"
  opening: |
    The page opens with a tile-grid wall of show artwork — Disney, Marvel, Star Wars, Pixar, and Hulu-style original-series posters arranged in a single horizontal band across the top, with the centered wordmark and the "New Originals, blockbusters and series" lead sitting beneath. There is no typographic hero shouting over a blank canvas; the catalog is the hero. Below the fold the page becomes a vertical stack of more tile grids — "Watch the way you want," "Exclusive originals" with a 3x3 artwork wall, "Compatible devices" with platform glyphs, "Frequently Asked Questions" with a quiet accordion. Where Netflix splits its hero into a single weight-900 typographic shout over a charcoal floor, this surface trusts the content density end-to-end and lets the typography sit at 42px / weight 600 with -0.4px tracking — the editorial-magazine treatment, not the streaming-shout treatment.

    The DESIGN.md file packages the system into a machine-readable spec for React tooling. Inside: 13 captured color tokens grouped into a saturated electric blue voltage (with two darker navy gradient stops), a near-black canvas, a three-tier graded text ramp (#e5e7eb / #8f98b2 / #707a94), a hairline tone, and the Toastify toast-color set (orange / green / red / blue / purple) wired into CSS for status messaging; 10 Inter typography tokens spanning a 14px / weight 500 caption tier through a 42px / weight 600 display step; 2 corner radii anchored on 8px with a 6px input variant; and 16 component recipes covering the Sign Up CTA, the tile-grid card, the FAQ accordion, the compatible-devices glyph strip, the section-heading scaffold, and the muted-gray copyright footer.

    Feed this file to Claude or Cursor and it reproduces the surface's specific moves: tile-grid hero instead of typographic hero, single electric-blue Sign Up voltage held in reserve, Inter across every tier, near-black-not-pure-black floor, and the three-tier graded text ramp. The one move worth borrowing only if your product is itself visually rich: the willingness to put NO brand chrome above the content grid. The page gets away with it because the Disney-owned catalog is the brand. A typical SaaS landing without that catalog would need an interstitial typographic layer to fill the same vertical space.
  related:
    - href: "/design"
      title: "Browse all design systems"
      description: "The full directory of DESIGN.md files on shadcn.io, with live mockups for each."
    - href: "https://www.hulu.com"
      title: "Hulu — official site"
      description: "The Disney-owned streaming surface this DESIGN.md was extracted from."
    - href: "https://github.com/google-labs-code/design.md"
      title: "The DESIGN.md specification"
      description: "Google Labs' open spec for machine-readable design system files — the format this page is built on."
  questions:
    - id: "primary-color"
      title: "What is the primary brand color?"
      answer: "The brand voltage on the onboarding surface is a saturated electric blue #095ae6 — the bright stop of a three-color gradient that darkens through #062794 mid-stop into a deepest #021843 navy. The blue carries the Sign Up CTA fill at the bright end and the press / depth state at the dark end. Across the captured page the brand blue appears 5 times total, all inside gradient stops on the CTA pill and its companion banners. Every other color the eye sees on the page belongs to show artwork from the Disney-owned catalog, not to brand chrome. The system holds the voltage in reserve for the single direct ask."
    - id: "typography"
      title: "What typeface does the page use, and what should I use as a substitute?"
      answer: "Every visible string runs Inter, wired in CSS as --FONT-FAMILY: 'Inter',sans-serif. The hero h2 'Watch the way you want' sits at 42px / weight 600 / 54px line-height with -0.4px letter-spacing. Section h2 'Endless entertainment' steps down to 32px / weight 600 / 42px line-height. The h3 sub-heading is 28px / weight 600 / 36px. Body and section copy run 14-18px / weight 400-500. There is no second family, no serif tier, no monospace voice. Inter being open-source means the substitution question is trivial — you can use Inter directly; the closest higher-tier alternative would be General Sans for the display tier."
    - id: "canvas-color"
      title: "Why does the surface use near-black #0f1014 instead of pure black?"
      answer: "The page floor is #0f1014 — a slightly-cool charcoal, not pure #000000. The 17 percent lightness gap from true black is intentional: tile-grid card edges soften against the warmer floor, and the electric-blue Sign Up voltage reads as warmer against the cool gray than it would against pure black. Where HBO Max and Netflix commit to true black for maximum poster-art contrast, this Disney-owned surface accepts slightly-reduced contrast in exchange for chromatic warmth on the brand voltage. The result is a quieter floor that lets the catalog tiles do the chromatic work without screaming."
    - id: "rounded-style"
      title: "What is the corner-radius philosophy?"
      answer: "The radius scale is binary: 8px on 3 of 5 captured surfaces (cards, the Sign Up CTA, FAQ rows), and 6px on the remaining 2 (form controls, inputs). There is no 12px / 16px / 20px ladder, no pill variant, no fully-circular treatment in the captured marketing chrome. The 2px difference between 8px cards and 6px inputs reads as a deliberate elevation step between content tiles and the controls the user types into. The system runs the same single-step rounding discipline that Stripe and Linear use for dashboard surfaces — small-step, consistent, with no decorative pill moments."
    - id: "use-in-project"
      title: "Can I use this DESIGN.md to build my own React streaming-marketing site?"
      answer: "Yes — the file is designed to be fed into Claude, Cursor, or any AI tool that reads structured design tokens. The agent will reproduce the surface's specific moves: tile-grid hero instead of typographic hero, single electric-blue Sign Up voltage as a gradient stop, Inter across every tier, near-black-not-pure-black floor, and the three-tier graded text ramp from off-white through gray-blue to muted gray. You can also reference the tokens directly: every hex, font name, radius, and spacing value is a quoted scalar you can paste into Tailwind config or CSS variables. One caveat: the tile-grid-as-hero only reads as confident when you have a catalog of visually-rich content; without it, the same layout feels empty."

mockups:
  - "marketing-hero"
  - "media-grid"

colors:
  primary: "#095ae6"
  primary-dark: "#062794"
  primary-deepest: "#021843"
  canvas: "#0f1014"
  surface-elevated: "#0d1628"
  highlight: "#d1e8ff"
  ink: "#e5e7eb"
  ink-muted: "#8f98b2"
  ink-tertiary: "#707a94"
  hairline: "#e5e7eb"
  toast-info: "#3498db"
  toast-success: "#07bc0c"
  toast-warning: "#f1c40f"
  toast-error: "#e74c3c"
  toast-purple: "#bb86fc"

typography:
  display-xl:
    fontFamily: "Inter, sans-serif"
    fontSize: 42px
    fontWeight: 600
    lineHeight: 54px
    letterSpacing: "-0.4px"
  display-md:
    fontFamily: "Inter, sans-serif"
    fontSize: 32px
    fontWeight: 600
    lineHeight: 42px
    letterSpacing: "-0.4px"
  heading-lg:
    fontFamily: "Inter, sans-serif"
    fontSize: 28px
    fontWeight: 600
    lineHeight: 36px
    letterSpacing: "-0.4px"
  heading-md:
    fontFamily: "Inter, sans-serif"
    fontSize: 20px
    fontWeight: 500
    lineHeight: 32px
    letterSpacing: 0
  heading-sm:
    fontFamily: "Inter, sans-serif"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 28px
    letterSpacing: 0
  body-lg:
    fontFamily: "Inter, sans-serif"
    fontSize: 18px
    fontWeight: 400
    lineHeight: 28px
    letterSpacing: 0
  body-md:
    fontFamily: "Inter, sans-serif"
    fontSize: 16px
    fontWeight: 500
    lineHeight: 24px
    letterSpacing: 0
  body-md-strong:
    fontFamily: "Inter, sans-serif"
    fontSize: 16px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0
  body-sm:
    fontFamily: "Inter, sans-serif"
    fontSize: 14px
    fontWeight: 500
    lineHeight: 20px
    letterSpacing: 0
  h2-strong:
    fontFamily: "Inter, sans-serif"
    fontSize: 18px
    fontWeight: 600
    lineHeight: 24px
    letterSpacing: 0

rounded:
  none: "0px"
  sm: "6px"
  md: "8px"

spacing:
  xs: "4px"
  sm: "8px"
  base: "12px"
  lg: "16px"
  xl: "24px"
  2xl: "40px"
  3xl: "48px"
  4xl: "80px"
  5xl: "96px"
  6xl: "128px"

components:
  button-primary:
    backgroundColor: "{colors.primary}"
    textColor: "{colors.ink}"
    typography: "{typography.body-md-strong}"
    rounded: "{rounded.md}"
    padding: "12px 24px"
    height: "44px"
  button-primary-hover:
    backgroundColor: "{colors.primary-dark}"
    textColor: "{colors.ink}"
    typography: "{typography.body-md-strong}"
    rounded: "{rounded.md}"
    padding: "12px 24px"
    height: "44px"
  button-secondary:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.body-md-strong}"
    rounded: "{rounded.md}"
    padding: "12px 24px"
    height: "44px"
    borderColor: "{colors.hairline}"
  top-nav:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.none}"
    padding: "0px 48px"
    height: "64px"
  nav-link:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.body-sm}"
    padding: "12px 0px"
  hero-heading:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.display-xl}"
    padding: "0"
  section-heading:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.display-md}"
  body-paragraph:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.body-lg}"
  body-paragraph-muted:
    backgroundColor: transparent
    textColor: "{colors.ink-muted}"
    typography: "{typography.body-md}"
  footer-text:
    backgroundColor: transparent
    textColor: "{colors.ink-tertiary}"
    typography: "{typography.body-sm}"
  card:
    backgroundColor: "{colors.surface-elevated}"
    textColor: "{colors.ink}"
    typography: "{typography.body-lg}"
    rounded: "{rounded.md}"
    padding: "24px"
  tile-grid-card:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
    padding: "0"
  faq-row:
    backgroundColor: transparent
    textColor: "{colors.ink}"
    typography: "{typography.body-lg}"
    rounded: "{rounded.md}"
    padding: "24px 0px"
  device-cell:
    backgroundColor: transparent
    textColor: "{colors.ink-muted}"
    typography: "{typography.body-sm}"
    padding: "24px 16px 8px"
  text-input:
    backgroundColor: "{colors.canvas}"
    textColor: "{colors.ink}"
    typography: "{typography.body-md}"
    rounded: "{rounded.sm}"
    padding: "12px"
    height: "44px"
    borderColor: "{colors.hairline}"
  toast:
    backgroundColor: "{colors.surface-elevated}"
    textColor: "{colors.ink}"
    typography: "{typography.body-sm}"
    rounded: "{rounded.md}"
    padding: "16px"
---

## Overview

The page opens the way the product opens. **Tile-grid as canvas.** The hero is not a typographic shout — it is a horizontal band of show artwork from the Disney-owned catalog, with the centered wordmark and a single-line lead sitting beneath. The brand makes its first claim through the catalog itself: Disney, Marvel, Star Wars, Pixar, and Hulu-style original series, arranged in a wall above any nav, any CTA, any chrome. Where Netflix splits the hero into a single 56px / weight 900 typographic shout over a charcoal floor, and where Apple TV+ trusts a single 80px feature poster as the entire above-fold experience, this surface packs the canvas with a dozen-plus thumbnails and trusts the density to do the work.

The chromatic move reinforces the discipline. There is exactly one brand voltage — electric blue (`{colors.primary}` — #095ae6) — and it appears as the bright stop of a three-color gradient that darkens through `{colors.primary-dark}` (#062794) and ends at `{colors.primary-deepest}` (#021843). The gradient carries the Sign Up CTA fill at the bright end and the depth / press state at the dark end. Every other color visible above the fold belongs to show artwork, not to brand chrome. A single highlight tone `{colors.highlight}` (#d1e8ff) handles inline link emphasis but never escapes to a fill role; the system reserves chromatic warmth for the single direct ask.

Typography is **Inter** across every tier — open-source, variable-weight, no second family. Display sits at `{typography.display-xl}` (42px / weight 600 / -0.4px tracking) for "Watch the way you want"; section h2 steps down to `{typography.display-md}` (32px / weight 600); h3 to `{typography.heading-lg}` (28px / weight 600); body at `{typography.body-lg}` (18px / weight 400). The text ramp is graded into three tones — `{colors.ink}` (#e5e7eb) for running copy, `{colors.ink-muted}` (#8f98b2) for secondary, `{colors.ink-tertiary}` (#707a94) for footer / legal. Pure white never appears as the dominant ink.

**Key Characteristics:**
- Near-black canvas (`{colors.canvas}` — #0f1014), not pure black — the 17-point lightness gap from true black softens tile-grid edges and lets the electric blue read as warmer.
- Single electric-blue voltage (`{colors.primary}` — #095ae6) carries the Sign Up CTA as a gradient bright stop; `{colors.primary-dark}` and `{colors.primary-deepest}` handle the gradient mid and end stops. Frequency 5 total across the captured page.
- Inter across every typographic tier, with a 10-step ladder spanning 14px / weight 500 to 42px / weight 600. No second family, no serif tier, no monospace voice.
- Three-tier graded text ramp — `{colors.ink}` (#e5e7eb) for body, `{colors.ink-muted}` (#8f98b2) for secondary, `{colors.ink-tertiary}` (#707a94) for legal — instead of one universal off-white.
- Binary radius scale: `{rounded.md}` (8px) on cards and CTAs, `{rounded.sm}` (6px) on form controls. No pill, no fully-circular, no middle tier.
- Tile-grid density carries the structural argument: "Endless entertainment," "Exclusive Originals" (3x3 wall), "Compatible devices" glyph strip, each opening with another wall of content rather than with marketing illustration.
- Toastify status-color set (info `{colors.toast-info}` blue, success `{colors.toast-success}` green, warning `{colors.toast-warning}` yellow, error `{colors.toast-error}` red, dark-mode `{colors.toast-purple}` accent) wired into CSS for in-product toast messaging — declared but invisible on the onboarding surface.

## Colors

### Brand

- **Electric Blue** (`{colors.primary}` — #095ae6): frequency 2, all inside gradients. The bright stop of the Sign Up CTA gradient. Saturated, chromatic, the only warm voltage in the system.
- **Brand Navy Mid** (`{colors.primary-dark}` — #062794): frequency 2, all inside gradients. The mid stop of the same gradient. Acts as the hover / press state on the Sign Up CTA.
- **Brand Navy Deep** (`{colors.primary-deepest}` — #021843): frequency 1, gradient end-stop. The deepest navy in the system — never appears as a fill on its own.

### Surface

- **Canvas** (`{colors.canvas}` — #0f1014): frequency 10 — the dominant page floor. Used as bg (5), gradient (5). Wired as `--toastify-color-dark`. A slightly-cool charcoal, not pure #000000; the warmth deficit is the deliberate move.
- **Surface Elevated** (`{colors.surface-elevated}` — #0d1628): frequency 2. The card surface that lifts off the canvas floor by a single shade of cool-gray. Used on toast surfaces and the FAQ accordion expanded state.
- **Highlight** (`{colors.highlight}` — #d1e8ff): frequency 5, all as text. The inline link / emphasis tone — pale powder-blue against the near-black floor.

### Text

- **Ink** (`{colors.ink}` — #e5e7eb): frequency 298 — the dominant text color. Used as text (19), border (279). Wired as `--toastify-spinner-color-empty-area`. The body running-text tone — never pure white, slightly cool, the system's workhorse ink.
- **Ink Muted** (`{colors.ink-muted}` — #8f98b2): frequency 87, all as text. Secondary text — feature-row sub-labels, microcopy under section headings. A gray-blue tone that holds the cool undertone of the canvas.
- **Ink Tertiary** (`{colors.ink-tertiary}` — #707a94): frequency 17, all as text. The legal / footer tone — copyright line, terms-of-service link. The quietest tier in the three-step graded ramp.

### Hairline

- **Hairline** (`{colors.hairline}` — #e5e7eb): the dominant border tone — the same value as `{colors.ink}`. Card outlines, input-field borders, FAQ row dividers. The system reuses one off-white for both running text and hairlines.

### Status (in-product)

- **Toast Info** (`{colors.toast-info}` — #3498db): wired as `--toastify-color-info`. The Toastify in-product info-toast color — declared but not rendered on the onboarding surface.
- **Toast Success** (`{colors.toast-success}` — #07bc0c): wired as `--toastify-color-success`. The success-toast green — declared, not rendered.
- **Toast Warning** (`{colors.toast-warning}` — #f1c40f): wired as `--toastify-color-warning`. The warning-toast yellow — declared, not rendered.
- **Toast Error** (`{colors.toast-error}` — #e74c3c): wired as `--toastify-color-error`. The error-toast red — declared, not rendered.
- **Toast Purple** (`{colors.toast-purple}` — #bb86fc): wired as `--toastify-color-progress-dark`. The dark-mode progress-bar tint — declared, not rendered.

## Typography

### Font Family

The system runs **Inter** for every tier — declared in CSS as `--FONT-FAMILY: "Inter",sans-serif`. Inter is open-source and variable-weight; one family does display, heading, body, button, label, and footer. There is no separate display family, no serif tier, no monospace voice. The fallback walks straight to `sans-serif`.

### Hierarchy

| Token | Size | Weight | Line Height | Letter Spacing | Use |
|---|---|---|---|---|---|
| `{typography.display-xl}` | 42px | 600 | 54px | -0.4px | Hero h2 ("Watch the way you want") |
| `{typography.display-md}` | 32px | 600 | 42px | -0.4px | Section h2 ("Endless entertainment") |
| `{typography.heading-lg}` | 28px | 600 | 36px | -0.4px | Section h3, sub-heading bands |
| `{typography.heading-md}` | 20px | 500 | 32px | 0 | h3 / category-strip titles |
| `{typography.heading-sm}` | 18px | 600 | 28px | 0 | h2 / FAQ question titles |
| `{typography.body-lg}` | 18px | 400 | 28px | 0 | Section h3 default running text |
| `{typography.body-md}` | 16px | 500 | 24px | 0 | Default body running text |
| `{typography.body-md-strong}` | 16px | 600 | 24px | 0 | Button label ("Sign Up Now") |
| `{typography.body-sm}` | 14px | 500 | 20px | 0 | Secondary copy, footer text |
| `{typography.h2-strong}` | 18px | 600 | 24px | 0 | Inline h2 emphasis blocks |

### Principles

The display tier tops out at 42px / weight 600 with -0.4px tracking — confidence by tracking, not by weight. Where Netflix runs weight 900 at 56px for the hero shout, this surface holds at weight 600 and lets the catalog tiles do the chromatic shouting. The negative letter-spacing on the display tier (-0.4px) is the only typographic tightening in the system; body and labels run at letter-spacing 0. There is no uppercase-tracked label tier — the system has no small-caps moment anywhere.

### Note on Font Substitutes

Inter is open-source. Use it directly — no substitute needed. If a higher-tier alternative is required for the 42px display, **General Sans** or **Geist** at weight 600 with -0.4px tracking transfer cleanly; Inter's variable-axis support means the same family covers the full 400-600 ladder without falling back to a second font file.

## Layout

### Spacing System

- **Base unit:** 4px — the dominant gap value, with `{spacing.base}` (12px) carrying 18 of the captured padding values.
- **Tokens:** `{spacing.xs}` 4px · `{spacing.sm}` 8px · `{spacing.base}` 12px · `{spacing.lg}` 16px · `{spacing.xl}` 24px · `{spacing.2xl}` 40px · `{spacing.3xl}` 48px · `{spacing.4xl}` 80px · `{spacing.5xl}` 96px · `{spacing.6xl}` 128px.
- **Section padding (vertical):** ~80-96px between major bands on the near-black canvas, stepping up to 128px between the hero and the Exclusive Originals wall.
- **Card internal padding:** `{spacing.xl}` (24px) on standard cards, 0 on tile-grid tiles (the artwork fills the tile edge-to-edge).
- **Top-nav padding:** 0 vertical, `{spacing.3xl}` (48px) horizontal.

### Grid & Container

- **Hero tile-band:** full-bleed horizontal grid, edge-to-edge, no max-width. Show artwork tiles arranged in a single band with minimal gutters.
- **Exclusive Originals wall:** 3x3 grid of show-artwork tiles at max-width ~1080px, collapsing to 2-column on tablet.
- **Watch-the-way-you-want band:** centered single column at max-width ~720px, with a composite device-mockup illustration on the right.
- **Compatible devices strip:** 3-column glyph row (TV, Computer, Mobile & Tablet) at max-width ~960px.
- **FAQ accordion:** centered single column at max-width ~720px.

### Rhythm

The page alternates between **edge-to-edge tile density** (hero wall, Exclusive Originals 3x3) and **constrained centered editorial** (Watch-the-way-you-want band, FAQ accordion). There is no atmospheric gradient between bands — every section terminates on the same near-black floor, and depth comes from tile artwork rather than from background-color shifts. The single in-system gradient is the Sign Up CTA's three-stop brand-blue ramp.

## Elevation

The system has essentially **no shadow tier**. The captured `--tw-shadow` and `--tw-ring-shadow` CSS variables are both wired to explicit zero shadow (a 4-digit transparent value). Hierarchy comes from `{colors.surface-elevated}` (#0d1628) cards lifted off the `{colors.canvas}` (#0f1014) floor by a single shade of cool-gray, plus 1px `{colors.hairline}` borders on form fields and FAQ rows.

- **Flat (no shadow):** body, hero tile wall, footer, every editorial band — 99% of surfaces.
- **Tonal lift:** `{colors.surface-elevated}` (#0d1628) sits on `{colors.canvas}` (#0f1014) — a 3-point lightness step that reads as elevation without any shadow being drawn.
- **Hairline outlines:** `{colors.hairline}` (#e5e7eb) marks input-field borders, FAQ-row dividers, and toast surface edges.

## Shapes

The radius scale is **binary**: small-step rounding on content surfaces, slightly tighter on form controls.

- `{rounded.none}` 0px — full-bleed tile bands, top-nav, hero artwork wall.
- `{rounded.sm}` 6px — form controls (text inputs, dropdowns). Appears 2 times in the captured page.
- `{rounded.md}` 8px — cards, the Sign Up CTA, tile-grid wrappers, FAQ rows. Dominant on 3 of 5 captured surfaces.

There is no 12 / 16 / 20px middle tier, no pill variant, no fully-circular treatment. The 2px difference between cards (8px) and inputs (6px) reads as a deliberate elevation step between content tiles and the controls the user types into.

## Components

**`button-primary`** — The Sign Up CTA. Electric-blue `{colors.primary}` fill (rendered as a gradient stop in the live page), `{colors.ink}` text, `{rounded.md}` 8px radius, 12x24px padding, 44px height, `{typography.body-md-strong}` (16px / weight 600) label. The single in-system instance of the brand voltage.

**`button-primary-hover`** — Background flips to `{colors.primary-dark}` (#062794), a deeper navy stop on the same gradient ramp. The single state variant the system declares.

**`button-secondary`** — Transparent fill with off-white text and a 1px hairline border. Used for "Sign In" in the top nav and for tertiary CTAs.

**`top-nav`** — Near-black surface, 64px height, 0x48px padding. Houses the centered wordmark, with a Sign In / Subscribe cluster flush right.

**`nav-link`** — Transparent background, off-white text in `{typography.body-sm}` (14px / weight 500), 12x0px padding. No hover background visible in the captured surface.

**`hero-heading`** — Off-white text, `{typography.display-xl}` (42px / weight 600 / -0.4px tracking). Used for "Watch the way you want."

**`section-heading`** — Off-white text, `{typography.display-md}` (32px / weight 600 / -0.4px tracking). Used for "Endless entertainment," "Exclusive Originals," "Compatible devices," "Frequently Asked Questions."

**`body-paragraph`** — Default off-white text at `{typography.body-lg}` (18px / 400). Section lead paragraphs and FAQ answers.

**`body-paragraph-muted`** — `{colors.ink-muted}` (#8f98b2) text at `{typography.body-md}` for secondary copy under section headings.

**`footer-text`** — `{colors.ink-tertiary}` (#707a94) text at `{typography.body-sm}` (14px / weight 500) for the copyright strip and terms-of-service links. The quietest tier in the three-step graded ink ramp.

**`card`** — `{colors.surface-elevated}` (#0d1628) fill, off-white text, `{rounded.md}` 8px radius, 24px internal padding. The default content card lifted off the canvas floor by a single shade.

**`tile-grid-card`** — Near-black underneath, show-artwork overlay, `{rounded.md}` 8px radius, 0 padding (the poster image fills the tile edge-to-edge). Used in the hero band and the Exclusive Originals 3x3 wall.

**`faq-row`** — Transparent fill, off-white text, `{rounded.md}` 8px radius, 24x0px padding. The accordion rows in the "Frequently Asked Questions" section at page bottom — minimal chrome, the divider between rows is the 1px hairline.

**`device-cell`** — Transparent fill, `{colors.ink-muted}` text at `{typography.body-sm}`, 24x16x8px padding. The TV / Computer / Mobile & Tablet glyph cells in the Compatible Devices strip.

**`text-input`** — Near-black surface, off-white text, `{rounded.sm}` 6px radius, 12px padding, 44px height, 1px hairline border. The email-capture field in the Sign Up band.

**`toast`** — `{colors.surface-elevated}` fill, off-white text, `{rounded.md}` 8px radius, 16px padding. The Toastify in-product notification surface — declared in CSS but not rendered on the onboarding page.

## Do's and Don'ts

**Do** treat electric blue `{colors.primary}` (#095ae6) as the single brand voltage and run it as a gradient. The CTA fill is a three-stop ramp — bright blue at top, mid navy `{colors.primary-dark}`, deepest navy `{colors.primary-deepest}` at bottom — and rendering it as a flat fill loses the depth-and-press signal the gradient carries.

**Do** use `{colors.canvas}` (#0f1014) — not pure `#000000` — for the page floor. The 17-point lightness gap from true black is intentional and consistent across the entire system; mixing the two destroys the cool-charcoal warmth that lets the electric blue read as chromatic rather than alarmist.

**Do** keep the three-tier graded ink ramp intact: `{colors.ink}` (#e5e7eb) for body, `{colors.ink-muted}` (#8f98b2) for secondary, `{colors.ink-tertiary}` (#707a94) for legal. Collapsing them into one universal off-white loses the hierarchy that lets the eye scan the FAQ accordion and the footer without competing with the section headings.

**Do** let Inter carry every typographic tier. The system has no second family, no serif tier, no monospace voice. Reaching for a display serif or a mono caption strip would break the single-family discipline the brand commits to.

**Don't** introduce a second chromatic voltage. The system has exactly one — `{colors.primary}` (#095ae6) and its two darker gradient stops. Adding a green Hulu accent, a red emergency color, or a yellow promotional band would compete with the single Sign Up ask and dilute the only chromatic brand signal on the page.

**Don't** use `{colors.hairline}` (#e5e7eb) for background fills — it is a border-and-text-only token. The same value doubles as body ink; painting it as a surface would create an invisible-text contrast failure.

**Don't** introduce a pill or fully-circular radius. The system is binary — `{rounded.md}` 8px on cards and CTAs, `{rounded.sm}` 6px on form controls — and the absence of pill chrome is part of why the page reads as content-forward rather than promotional.

**Don't** render the in-product toast colors (`{colors.toast-info}` / `{colors.toast-success}` / `{colors.toast-warning}` / `{colors.toast-error}` / `{colors.toast-purple}`) on marketing surfaces. They are wired into CSS for the Toastify in-app notification component and using them outside that context creates a visual stutter between marketing and product.

## Known Gaps

- **Hover and focus states:** documented for `{component.button-primary-hover}` only (gradient stop swap). The full state matrix — focus rings, disabled tints, active press — is not captured from the onboarding surface.
- **Form input error states:** `{component.text-input}` carries the resting state; validation styling for the email-capture and password fields is not exposed on the marketing surface.
- **Light mode:** the captured onboarding surface is dark-only. The Toastify CSS exposes both a pure-white light-mode variable and a near-black dark-mode variable (#0f1014), suggesting a light-mode variant exists in the in-product toast system but is not represented here.
- **Motion:** the Exclusive Originals wall and the hero tile band animate on scroll (parallax, fade-in via IntersectionObserver) but the spec captures end-state values only. Easing curves, stagger timing, and the active-card-scale transform variables (`--ACTIVE-CARD-SCALE-X`, `--CW-CARD-SCALE-FACTOR`) live in the in-product runtime.
- **Product player surfaces:** this DESIGN.md captures the onboarding surface only. The video player itself carries a much richer token system — playback controls, subtitle styling, episode-list panels, parental-control surfaces — that is not represented here.
- **Themed-tray height variables:** the CSS exposes `--THEMED-TRAY-HEIGHT-MOBILE` (300px), `--THEMED-TRAY-HEIGHT-TABLET` (350px), `--THEMED-TRAY-HEIGHT-NORMAL` (416px), `--THEMED-TRAY-HEIGHT-LG1` (432px), `--THEMED-TRAY-HEIGHT-LG2` (520px), `--THEMED-TRAY-HEIGHT-XL` (600px) — a responsive tray-height ladder for content-browse surfaces that is not exposed on the onboarding page.
- **Swiper navigation theme:** CSS exposes `--swiper-theme-color` as an iOS-style system blue and `--swiper-navigation-size` at 44px, declared for the in-product content-carousel but not rendered on the captured marketing surface.
