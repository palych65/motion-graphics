# Design system

> Default design system applied to every project scaffolded under
> `projects/`. Edit this file to match your brand — every value here flows
> through to new projects via `scripts/new-project.sh`.

## Design philosophy

_(Edit this — describe the vibe in 1–3 sentences. The agent leans on it
when making style judgment calls. Examples below; replace with your own.)_

Modern, confident, slightly editorial. Generous negative space. Type
carries the message; motion supports it. Color used sparingly — one warm
accent against near-black.

## Color

| Role        | Hex       | Use                                                    |
|-------------|-----------|--------------------------------------------------------|
| background  | `#1A1A2E` | Stage / page — deep midnight, not pure black           |
| foreground  | `#F5F2EA` | Primary text — warm off-white, easier on eyes than #FFF|
| primary     | `#FF6B35` | Hero accent — CTAs, highlights, animated emphasis      |
| secondary   | `#22C55E` | "Live" / status / data callouts (use sparingly)        |
| accent      | `#FF8C00` | Highlight — bright orange for emphasis moments         |
| warm-dark   | `#6B3A2E` | Deep clay — supporting tone for layered surfaces       |
| muted       | `#535362` | Captions, footnotes, low-emphasis labels               |
| pure-white  | `#FFFFFF` | Reserved for high-contrast moments only                |

Use as CSS variables on `:root`:

```css
:root {
  --color-bg: #1A1A2E;
  --color-fg: #F5F2EA;
  --color-primary: #FF6B35;
  --color-secondary: #22C55E;
  --color-accent: #FF8C00;
  --color-warm-dark: #6B3A2E;
  --color-muted: #535362;
  --color-white: #FFFFFF;
}
```

### Pairing rules

- Default text on background: `--color-fg` on `--color-bg`.
- Primary accents (CTAs, key word emphasis): `--color-primary`.
- "Live" / status / data callouts: `--color-secondary` (use sparingly so
  it stays meaningful).
- Don't pair `--color-primary` and `--color-accent` in the same beat —
  they're adjacent on the warm spectrum and fight each other.
- Pure white (`--color-white`) is for high-contrast moments only (a
  single hero word, a logo lockup). Default text is the warm off-white.

### Render-pipeline note

When using the overlay-only render workaround (see
`ARCHITECTURE.md` → "Render strategy on low-power machines"), card
backgrounds must use values brighter than `#202040` (e.g. `#252548`)
so VP9 compression doesn't crush them toward pure black and trip the
ffmpeg colorkey filter.

## Typography

| Role    | Family                                              | Weights        |
|---------|-----------------------------------------------------|----------------|
| display | `Syne, system-ui, sans-serif`                        | 700, 800       |
| body    | `'Wix Madefor Text', Inter, system-ui, sans-serif`   | 400, 500       |
| mono    | `JetBrains Mono, ui-monospace, monospace`            | 400, 500       |

**Syne** ships with this repo as the example display face — geometric,
slightly editorial, free under SIL OFL. Capture `.woff2` files into
`brands/default/assets/fonts/` per project and reference via local
`@font-face`. **Never use a Google Fonts `<link>`** — external requests
fail in sandboxed renders and add latency.

**Wix Madefor Text** is the example body face. Also free under SIL OFL
via `@fontsource/wix-madefor-text` on npm. If unavailable, Inter is the
fallback — visually close.

Swap both fonts for your brand's actual faces.

## Spacing

- Base unit: `8px`
- Scale: `4, 8, 16, 24, 32, 48, 64, 96, 128`
- Landscape safe area: `64px` padding from each edge for critical text.
- Portrait safe area: `48px` padding; additionally, leave the top 12%
  and bottom 18% clear of critical text — that's where platform UI sits.

## Motion

- Default easing: `cubic-bezier(0.22, 1, 0.36, 1)` (out-expo feel).
- Duration tokens:
  - `fast` 0.2s — micro-interactions, state changes
  - `base` 0.4s — most enter/exit animations
  - `slow` 0.8s — hero reveals, large layout shifts
- Motion principle: **one motion per beat**. Avoid simultaneous
  independent animations unless they serve the same beat (e.g., a
  staggered list).
- Direction language: things grow, rise, expand, settle. Things don't
  shake, glitch, or flash unless the beat genuinely calls for it.

## Logo

- Wordmark: `assets/logo/wordmark.svg` _(not yet captured)_
- Icon mark: `assets/logo/icon.svg` _(not yet captured)_

Drop both into `brands/default/assets/logo/` so `scripts/new-project.sh`
copies them into every new project's `assets/logo/`. Until they exist,
compositions can use a temporary text wordmark in the display font at
weight 800.

## Voice cues for animated text

Prefer phrases that fit your brand voice. Examples of what to aim for vs
what to avoid:

- **Empowering, not preachy:** "Communities lead the work."
  Not "We must save the planet."
- **Concrete, not vague:** "Verified at the source."
  Not "Built for trust."
- **Calm urgency:** "Measurable. Reportable. Verifiable."
  Not "Time is running out."
