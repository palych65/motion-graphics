# Architecture

## Goal

Given an existing source video, produce a finished MP4 with synced motion
graphics — lower thirds, callouts, animated emphasis, transitions — tied
to the speaker's words. Supports long-form (1920×1080) and short-form
(1080×1920). HyperFrames is the only render layer; no external NLE.

## Why HyperFrames

HyperFrames keeps the authoring + render layer in **HTML + CSS + seekable
animations** — a format Claude Code (or Codex) can author and verify
directly. The producer is deterministic: identical inputs always produce
identical frames. Output is MP4 end-to-end, no proprietary timeline
format and no NLE round-trip.

## High-level pipeline

```
1. Source             User drops source video into inbox/<topic>/

2. Scaffold           scripts/new-project.sh <name> <portrait|landscape>
                      wraps `hyperframes init`, copies
                      brands/default/design.md into the project, and lays
                      down transcripts/ and motion-board.md scaffolds.

3. Transcribe         /hyperframes-media uses ElevenLabs Scribe (preferred)
                      or bundled Whisper, producing:
                        transcripts/source.json  — word-level timestamps
                        transcripts/source.srt   — subtitle file
                      Cache the result; never re-transcribe unless the
                      source changes.

4. Motion board       projects/<name>/motion-board.md — beat-by-beat plan
                      mapping transcript ranges to animation cues. The
                      agent and the user iterate HERE until aligned, then
                      author HTML. Skipping this step or going straight
                      to HTML produces drift and rabbit-holes the
                      self-verification loop.

5. Author             /hyperframes (+ /gsap, /lottie, /three,
                      /css-animations, /tailwind, /animejs, /waapi)
                      translate each motion-board beat into HTML in
                      index.html and compositions/. Every timed element
                      gets data-start, data-duration, data-track-index,
                      class="clip", and registers its timeline on
                      window.__timelines.

6. Brand              Style pulled from brands/default/design.md (copied
                      into the project's assets/ at scaffold time, also
                      exposed as :root CSS variables). Compositions read
                      var(--color-...) — never hardcode hex.

7. Check              npm run check → lint + validate + inspect.
                      Fix every error before rendering.

8. Preview            npm run dev — browser preview with live reload.
                      MUST run with run_in_background: true.

9. Snapshot review    npx hyperframes snapshot writes key PNG frames.
                      The agent reviews these for overlapping text, wrong-
                      tile arrows, off-beat motion BEFORE the full render.
                      This is the cheap self-verification step.

10. Render            npm run render → projects/<name>/out.mp4.
                      Copy to output/<name>.mp4 for the top-level
                      inbox→output convention.

11. Publish (opt.)    npm run publish → hyperframes.dev URL for sharing.
                      Cloud render via `hyperframes cloud` for heavy jobs.
```

## Module boundaries

| Path                                    | Responsibility                                       | Owned by                  |
|-----------------------------------------|------------------------------------------------------|---------------------------|
| `CLAUDE.md`                             | Agent guidance — what to read, what not to do        | Hand-written              |
| `ARCHITECTURE.md` (this)                | System design + module boundaries                    | Hand-written              |
| `brands/default/design.md`              | Fonts, colors, spacing, motion easing                | Hand-written              |
| `inbox/<topic>/`                        | Raw drops — clips, images, audio                     | User                      |
| `projects/<video_name>/`                | One HyperFrames project per video; self-contained    | Agent (per video)         |
| `projects/<video_name>/transcripts/`    | Word-level transcripts (cached)                      | Agent (via media skill)   |
| `projects/<video_name>/motion-board.md` | Beat-by-beat animation plan                          | Agent + user agreement    |
| `output/<video_name>.mp4`               | Final renders                                        | `npm run render`          |
| `scripts/`                              | Convenience helpers (new-project, render-all, etc.)  | Hand-written              |
| `memory/decisions.md`                   | Why a path was chosen, what was rejected             | Agent (append-only)       |
| `memory/learnings.md`                   | Gotchas discovered while shipping                    | Agent (append-only)       |
| `memory/prompting.md`                   | Prompting playbook                                   | Agent (append-only)       |
| `memory/todo.md`                        | Next actions                                         | User + agent              |
| `docs/`                                 | Runbooks                                             | Hand-written              |
| `examples/`                             | Reference compositions, copy from to learn           | Hand-written              |
| `.agents/skills/`                       | Installed HyperFrames skills (managed)               | `npx hyperframes skills`  |
| `.claude/skills/`                       | Symlinks into `.agents/skills/`                      | `npx hyperframes skills`  |

## Data flow within a video

```
inbox/<topic>/
   └── source.mp4

projects/<video_name>/
   ├── meta.json
   ├── hyperframes.json
   ├── package.json
   ├── CLAUDE.md            (per-project, scaffolded)
   ├── AGENTS.md            (alternate agents reference)
   ├── design.md            (copied from brands/default/)
   ├── motion-board.md      (the contract — written before HTML)
   ├── transcripts/
   │   ├── source.json      (word-level, ElevenLabs Scribe)
   │   └── source.srt       (subtitle export)
   ├── index.html           (root composition / timeline)
   ├── compositions/
   │   ├── intro.html
   │   ├── lower-thirds.html
   │   ├── callouts.html
   │   └── outro.html
   ├── assets/
   │   ├── source.mp4       (copied from inbox)
   │   ├── fonts/           (local @font-face files)
   │   └── logo/
   └── snapshots/           (PNG frames for self-review)

output/
   └── <video_name>.mp4
```

## Key trade-offs and why

### Motion board before HTML

The single biggest lesson from the reference workflow: write the
beat-by-beat motion board first, get the user's sign-off, **then** author
HTML. Jumping straight to compositions causes the agent to spawn draft
after draft of "self-corrections" — many of which weren't problems.
The motion board is cheap; renders are not.

### ElevenLabs Scribe over Whisper

ElevenLabs Scribe is higher accuracy on conversational audio than the
bundled Whisper, and faster (cloud, GPU-backed). Whisper stays as the
offline fallback. ElevenLabs key is required in `.env` for the preferred
path.

### HTML + CSS, not a proprietary timeline format

The agent can author this directly with no new DSL, and the linter catches
framework-specific contracts. Net: faster iteration than any opaque NLE
schema.

### Skills over freelance code

The `/hyperframes`, `/gsap`, `/css-animations`, etc. skills encode the
"how to make this seekable" rules. Without them, a model writes plausible-
looking GSAP that isn't seekable and the producer renders black frames.
Always invoke the skill first.

### One HyperFrames project per video, all under `projects/`

HyperFrames projects are small (index.html + a few sub-compositions +
assets). Keeping them under `projects/` in a single workspace gives the
agent the same `CLAUDE.md` + `brands/` + `memory/` every time, and lets
batch scripts work across all projects.

### `design.md` (markdown) not `brand.json`

A human-readable design system doc the AI reads at scaffold time.
Markdown lets the design philosophy live alongside hex codes; JSON would
force everything into key-value form, losing the prose context. The
scaffold script copies this into each project.

### Snapshots for self-review, not full renders

`npx hyperframes snapshot` writes PNG keyframes at a fraction of the cost
of a full render. The agent should look at snapshots first, full-render
only after they pass review. This is what limits the render-loop spend.

### Local render by default, cloud when needed

`hyperframes render` uses local Chrome + FFmpeg and produces deterministic
output. For longer/larger videos, `hyperframes cloud` (HeyGen-hosted) or
`hyperframes lambda` (AWS) are escape hatches — switch only when local
render is too slow, not by default.

## Render strategy on low-power machines

If full `hyperframes render` (source video + overlays composited together)
hits the per-frame timeout — usually on machines without a discrete GPU
where Chrome falls back to software WebGL — use the **overlay-only +
ffmpeg-composite** workaround:

1. Author the composition normally with `<video>` + `<audio>` source media
   for preview/snapshot review.
2. Copy `index.html` → `index-overlays.html`. Strip the source media
   elements and set `html, body { background: transparent; }` plus
   `#root { background: transparent; }`.
3. Render the overlays-only variant:
   ```
   npx hyperframes render --composition index-overlays.html \
     --output overlays.webm --format webm --workers 1 --quiet
   ```
   Renders ~25× faster (just paints overlays on transparent frames, no
   source decode).
4. The output WebM has VP9 yuv420p (NOT yuva420p) — transparency is
   rendered as solid black background. Composite with ffmpeg colorkey:
   ```
   ffmpeg -i assets/source.mov -i overlays.webm \
     -filter_complex "[1:v]colorkey=0x000000:0.10:0.0[ck];[0:v][ck]overlay[out]" \
     -map "[out]" -map 0:a -c:v libx264 -preset medium -crf 20 \
     -c:a aac -b:a 192k -movflags +faststart out.mp4
   ```

**Critical:** the colorkey filter will eat any near-black pixels. Card
backgrounds must be brighter than VP9's compression floor. Use `#252548`
or brighter for overlay card backgrounds — not nominally-correct values
like `#0F0F1C`. VP9 crushes pixel values below ~`#202040` toward pure
black during compression, and the colorkey then removes them along with
the actual transparent background.

## Failure modes & how we handle them

- **Render produces black frames.** Animation isn't seekable. Re-invoke
  the relevant skill (`/gsap`, `/css-animations`) and check that every
  timeline is paused and registered on `window.__timelines`.
- **Transcript wrong / motion board nonsense.** Probable cause: the agent
  copied a sibling project's motion board instead of transcribing. Check
  `transcripts/source.json` exists and matches the actual source. If
  empty, the transcription step failed — re-run `/hyperframes-media`
  pointing at ElevenLabs.
- **`npm run dev` exits immediately.** It was run in the foreground.
  Relaunch with `run_in_background: true`.
- **`EBADENGINE` warning on every `npx hyperframes` command.** Node 20
  vs required Node 22+. Works for now; upgrade when convenient.
- **`npm run render` runs out of memory.** Close apps; render at lower
  resolution first. Or use the overlay-only workaround above.
- **Skills missing from `/hyperframes…` autocomplete.** Skills weren't
  installed or the session predates them. Run `npx hyperframes skills`
  from the repo root and restart the agent.
- **Self-verification loop won't converge.** Two draft passes failed on
  similar issues. Stop. Show the user the snapshot, describe the issue,
  ask for explicit redirection. Don't queue a third blind iteration.
- **Composition references a deleted asset.** Projects are self-
  contained; assets live under `projects/<name>/assets/`. Re-run scaffold
  or copy missing files in manually.

## What's deliberately NOT in scope

- **CapCut, Premiere, DaVinci integration.** This repo is HyperFrames
  end-to-end.
- **Auto-publishing to YouTube / Instagram / TikTok.** Account safety +
  ToS risk. Publish manually.
- **Multi-user / multi-account.** Single user, single workspace.
- **Real-time collaboration.** Each project is a single-author HTML doc.
- **Stock footage search.** Drop assets into `inbox/` manually.
- **Generating source videos from prompts.** Source video is an input.
  This pipeline EDITS existing footage, it doesn't GENERATE.

## System requirements

- Node.js 22+ (Node 20 works with `EBADENGINE` warning)
- FFmpeg + FFprobe
- Chrome (system)
- Docker (only needed for HyperFrames test baselines)
- ElevenLabs account + API key — required for preferred transcription
