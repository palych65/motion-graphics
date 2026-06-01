# Learnings

Append-only. Things we learned the hard way. Newest at the top.

## Card backgrounds need to clear `#202040` for the overlay-composite workaround
If you use the overlay-only render + ffmpeg-composite path (see
`ARCHITECTURE.md` → "Render strategy on low-power machines"), VP9 will
crush card backgrounds darker than ~`#202040` toward pure black during
WebM encoding. The ffmpeg `colorkey=0x000000` filter then removes them
along with the actual transparent background, leaving the cards
invisible. **Use `#252548` or brighter** for overlay card backgrounds.

## Render with `<video>` source on a software-WebGL machine is impractical
Without a discrete GPU (browser falls back to software WebGL), full
HyperFrames renders that mux a 1080p source video with motion graphics
stall at ~0.06× real-time. The framework cuts off around frame 500. Use
the overlay-only + ffmpeg-composite workaround documented in
`ARCHITECTURE.md`.

## ElevenLabs Scribe is for STT, not just TTS
ElevenLabs is best known for voice generation, but they also offer
"Scribe" — a word-level speech-to-text endpoint on the same API key.
That's the preferred transcription path for this workflow.

## Agent rabbit-holes on self-verification
Documented in `memory/prompting.md` §4. The pattern: agent renders draft
1, reviews, "fixes" something that wasn't broken; draft 2 "fixes" the
new thing; by draft 8 you're nowhere near where you started. Cap at 2
self-review passes before pausing for human direction.

## HyperFrames skills install to `.agents/skills/`, symlinked into `.claude/skills/`
Running `npx hyperframes skills` from the repo root creates
`.agents/skills/<skill>/` directories and `.claude/skills/<skill>` symlinks
pointing to them. Both must exist for slash commands to register.
Re-installing is idempotent — safe to re-run.

## `npm run dev` is a long-running server, not a one-shot
The hyperframes preview server blocks on the terminal until killed.
In Claude Code, ALWAYS launch with `run_in_background: true`. Foreground
launches time out and the preview process dies.

## Every timed element needs `class="clip"`
HyperFrames uses `class="clip"` as the visibility selector. Elements
with `data-start` / `data-duration` but no `clip` class will still mount
but render at all frames (i.e., the composition is broken in a way the
linter will flag). The `/hyperframes` skill enforces this; invoke it
before hand-writing compositions.

## Sub-composition hosts must NOT have `class="clip"`
A `<div data-composition-id data-composition-src>` host element for an
external sub-composition file should NOT have `class="clip"`. If it
does, the framework treats it as a regular clip and doesn't load the
sub-comp's HTML/script. The reference SKILL example omits the class for
this reason.

## Timelines must be paused AND registered on `window.__timelines`
GSAP/Anime timelines created without `{ paused: true }` will autoplay
during render and produce black/garbled frames. The producer seeks via
`window.__timelines[<composition-id>]` and expects them registered there.

## Node 20 vs 22 — warning, not error
HyperFrames `package.json` declares `"node": ">=22"`. On Node 20 the CLI
prints `EBADENGINE` but proceeds. All commands (`init`, `preview`,
`render`, `skills`) work. Upgrade is a should, not a must.

## `hyperframes doctor` reports free memory
On 16 GB machines running other apps, free memory can dip to <1 GB. The
doctor flags this as a render risk. Close other apps before
`npm run render`, especially for portrait-4k or landscape-4k.

## Scaffold does NOT include a `design.md`
The `hyperframes init` scaffold produces:
`AGENTS.md`, `CLAUDE.md`, `index.html`, `compositions/`, `meta.json`,
`hyperframes.json`, `package.json` — no `design.md`. The reference
workflow shows one, but it appears to be a convention the creator adds
herself. `scripts/new-project.sh` in this repo copies
`brands/default/design.md` in automatically so every project starts with
the brand contract.

## Fontsource → jsDelivr is the cleanest local-font path
For HyperFrames (which requires local `@font-face`, not Google Fonts
`<link>`s),
`https://cdn.jsdelivr.net/npm/@fontsource/<family>@5/files/<slug>-latin-<weight>-normal.woff2`
is a stable, no-auth URL for any font on Google Fonts plus most Wix
fonts. Latin subsets are typically 13–18 KB each.
