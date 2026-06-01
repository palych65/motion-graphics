# Motion board — sample-landscape

> Beat-by-beat plan for this video. Edit with the user BEFORE writing
> composition HTML. The agent renders this board faithfully — deviations
> need to be flagged as questions, not silent changes.

## Creative direction

Reference scaffold for landscape (1920×1080) long-form video. Modern,
sparse motion, one cue per beat. Pulls color and type from `design.md`.

## Beats

_Replace these placeholders with real beats from
`transcripts/source.json` once a source video is added._

- **0:00.0 – 0:02.4** — "Did you know you're probably burning tokens…"
  Hero question slides up from bottom, display weight, primary color,
  out-expo ease over 600ms.

- **0:02.4 – 0:05.1** — "…the MCP tax"
  Lower-third label "MCP tax" fades in word-by-word, accent color,
  150ms stagger.

- **0:14.0 – 0:18.2** — "G Drive, Notion, Gmail"
  Three icons fly in from the right and settle in a row across the
  lower third. 200ms stagger between icons, out-expo ease.

## Notes

- Critical text stays inside the 64px safe area.
- Use local @font-face files in `assets/fonts/`; never the Google Fonts
  `<link>`.
- One motion per beat — avoid simultaneous independent animations.
