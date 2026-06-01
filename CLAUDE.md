# Claude Code guide for this repo

> Loaded automatically when Claude Code starts in this directory.
> A fresh agent (Claude Code or Codex) on any machine should be able to pick
> the project up cold by reading this and `ARCHITECTURE.md`.

## What you're working on

An AI-driven **video editing** workspace built around **HyperFrames** —
HeyGen's open-source HTML-to-MP4 framework. The workflow is the one
demonstrated by [Softgirlnocode in "How I use AI to edit my videos"](https://youtu.be/twaDQ0uwJak):
take an existing source video, transcribe it with timestamps, build a
**motion board** of beat-by-beat animation cues tied to the transcript,
then render synced motion graphics over the source.

Each video lives as its own HyperFrames project under `projects/`. You — the
agent — author HTML compositions, drive previews, and render MP4s using
the installed HyperFrames skills.

Scope: both **long-form** (1920×1080) and **short-form** (1080×1920).

## The pipeline at a glance

```
1. Source video    →  inbox/<topic>/source.mp4   (user drops it in)

2. Scaffold project  scripts/new-project.sh <name> portrait|landscape
                     copies brands/default/design.md into the project,
                     creates transcripts/ and motion-board.md scaffolds

3. Transcribe        /hyperframes-media → ElevenLabs Scribe (preferred)
                     or bundled Whisper. Writes:
                       projects/<name>/transcripts/source.json   (word-level)
                       projects/<name>/transcripts/source.srt    (subtitles)

4. Motion board      You + the user agree on beat-by-beat animation cues
                     tied to transcript timestamps. Lives in
                       projects/<name>/motion-board.md
                     Iterate on THIS before authoring HTML.

5. Author            /hyperframes (+ /gsap, /css-animations, /lottie,
                     /three, /tailwind, /animejs, /waapi) translate
                     each motion-board beat into HTML compositions
                     with data-start, data-duration, data-track-index,
                     class="clip", and timelines registered on
                     window.__timelines.

6. Check             npm run check  (lint + validate + inspect).
                     Fix every error.

7. Preview           npm run dev    (long-running — run_in_background: true).

8. Render            npm run render → projects/<name>/out.mp4
                     Self-verify: `npx hyperframes snapshot` for frame-by-
                     frame PNGs; look for overlapping text, wrong-tile
                     arrows, off-beat motion.

9. Iterate           Re-render until clean. Don't let the agent loop
                     forever — pause and ask the user when 2 self-review
                     passes haven't converged.

10. Output           Copy/symlink final MP4 to output/<name>.mp4.
```

Full design rationale: `ARCHITECTURE.md`. Decisions log: `memory/decisions.md`.
Prompting playbook: `memory/prompting.md`.

## Read before doing anything

1. `ARCHITECTURE.md` — system design + per-project boundaries
2. `memory/prompting.md` — how to prompt the motion board well
3. `memory/decisions.md` — why the repo is shaped the way it is
4. `memory/learnings.md` — gotchas discovered the hard way
5. `memory/todo.md` — what's next; pick from here unless the user says otherwise
6. `brands/default/design.md` — fonts, colors, spacing, motion easing
7. The active project's own `CLAUDE.md` (every hyperframes scaffold includes one)

## Skills — USE THESE FIRST

The HyperFrames skills are installed in `.agents/skills/` and symlinked into
`.claude/skills/` (run `npx hyperframes skills` from the repo root on first
setup). **Always invoke the relevant skill** before writing or modifying
compositions. They encode framework-specific patterns (`window.__timelines`
registration, `data-*` attribute semantics, seekable-animation rules) that
aren't in generic web docs.

| Skill                      | When to use                                       |
|----------------------------|---------------------------------------------------|
| `/hyperframes`             | Author or edit any composition HTML               |
| `/hyperframes-cli`         | init, lint, inspect, preview, render, doctor      |
| `/hyperframes-media`       | TTS, transcribe, background removal               |
| `/hyperframes-registry`    | Install blocks/components via `hyperframes add`   |
| `/website-to-hyperframes`  | Capture a URL → turn into a video                 |
| `/remotion-to-hyperframes` | Port Remotion projects in                         |
| `/gsap`                    | GSAP tweens + timelines                           |
| `/animejs`                 | Anime.js animations (`window.__hfAnime`)          |
| `/css-animations`          | Seekable CSS keyframes                            |
| `/lottie`                  | Lottie + dotLottie players (`window.__hfLottie`)  |
| `/three`                   | Three.js scenes via `hf-seek` events              |
| `/waapi`                   | Web Animations API                                |
| `/tailwind`                | Tailwind v4 browser runtime                       |
| `/typegpu`                 | TypeGPU WebGPU effects                            |

Skills missing? Run `npx hyperframes skills` from the repo root and restart
the agent.

## The motion board is the contract

**Before writing any HTML**, work the motion board (`motion-board.md`) with
the user. Each entry maps a transcript range to one animation cue:

```markdown
- **0:00.0 – 0:02.4** — "Did you know you're probably burning tokens…"
  Hero question slides up from bottom, primary color, large display weight.
- **0:02.4 – 0:05.1** — "…the MCP tax"
  Lower-third label appears: "MCP tax" — accent color, fades in word by word.
- **0:14.0 – 0:18.2** — "G Drive, Notion, Gmail"
  Three icons fly in from the right, settle in a row, stagger 200ms.
```

Why: **broad creative direction first → motion board → render**. Jumping
straight to HTML produces drift, and the agent's self-verification loop
will rabbit-hole.

## Hard rules

- **All paths are relative to the repo root or come from `.env`.** Never
  hardcode absolute paths. The repo must move between machines.
- **Secrets live only in `.env`** (gitignored). `ELEVENLABS_API_KEY` is
  required for the preferred transcription path.
- **HyperFrames compositions must be deterministic.** No `Date.now()`, no
  `Math.random()`, no network fetches at render time. Pre-fetch everything
  into `assets/`.
- **Every timed element needs** `data-start`, `data-duration`,
  `data-track-index`, and `class="clip"`.
- **Timelines must be paused and registered on `window.__timelines`.**
- **`npm run dev` is a long-running server.** Always `run_in_background: true`.
- **Run `npm run check` after every composition change** and fix all errors.
- **Use local `@font-face`, never Google Fonts `<link>`.** External font
  requests fail in sandboxed renders; the linter flags them.
- **Don't auto-render.** Confirm the motion board with the user before
  spending render compute. If a draft is wrong, **stop and ask** rather
  than queueing a fifth draft.

## When the user asks for changes

- New video → run `scripts/new-project.sh <name> <portrait|landscape> <example>`.
  This wraps `hyperframes init`, copies `brands/default/design.md` into the
  project, and lays down empty `transcripts/` + `motion-board.md`.
- Reusable visual style → update `brands/default/design.md` once; every
  future scaffold inherits it.
- New pipeline step → update `ARCHITECTURE.md` and the diagram above. If
  it reverses a prior decision, update `memory/decisions.md`.
- New prompting lesson → append to `memory/prompting.md`.

## When you finish a task

1. Update `memory/todo.md` — strike completed, add follow-ups.
2. If you discovered something non-obvious about HyperFrames, GSAP, render
   determinism, ElevenLabs API quirks, etc., add a line to
   `memory/learnings.md`.
3. Don't auto-commit. The user will commit when ready.

## Things to NOT do

- Don't reach for CapCut, Premiere, or DaVinci. This pipeline renders MP4
  end-to-end through HyperFrames.
- Don't transcribe with Whisper if ElevenLabs is configured. The reference
  workflow specifies ElevenLabs Scribe; Whisper is the fallback.
- Don't run `pnpm install`. HyperFrames uses npm. pnpm breaks workspace
  resolution.
- Don't queue self-verification draft #N when N > 2 has produced the same
  class of error. Stop and ask the user to redirect.
- Don't author compositions before the motion board is signed off.
- Don't modify files under `.agents/skills/` or `.claude/skills/`. They are
  managed by `npx hyperframes skills`.

## Testing without a full render

- `npx hyperframes doctor` — sanity-check system deps.
- `npx hyperframes lint` — static check of a composition.
- `npx hyperframes inspect` — visual debug of timeline + element layout.
- `npx hyperframes snapshot` — capture key PNG frames for visual diff
  without rendering full MP4. The agent's main self-verification tool.

## Agent choice

Either Claude Code or Codex works. Codex has a larger context window which
helps with long motion boards. This repo is set up for both — skills are
universal, the `CLAUDE.md`/`AGENTS.md` files in each scaffold cover the
two conventions.

## Node version

HyperFrames officially requires Node 22+. Node 20 works with an
`EBADENGINE` warning but may break on future versions.

## If you get stuck

- The user is collaborative — ask before going down a long path.
- Risky/expensive paths first: motion-board correctness → render
  determinism → composition correctness → skill rediscovery.
- Local docs (no network): `npx hyperframes docs <topic>`.
- Machine-readable index: <https://hyperframes.heygen.com/llms.txt>.
