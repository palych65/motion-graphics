# Decisions

Append-only log. Newest at the top. Each entry: date · decision · why ·
what was rejected.

## Motion board (`motion-board.md`) is the explicit contract
**Decision:** Every project has a `motion-board.md` written and signed off
BEFORE any composition HTML. Beat-by-beat, mapping transcript ranges to
animation cues. The scaffold script lays this down automatically.

**Why:** The reference workflow (Softgirlnocode's "How I use AI to edit my
videos") calls out the failure mode loudly — going straight from
transcript to HTML rabbit-holes the self-verification loop. The agent
generates draft after draft "fixing" non-issues. A motion board is cheap;
a render is not.

**Rejected:** treating compositions as the only contract. Works fine for
templated content (e.g., short Reels with a fixed template library), but
here the creative direction varies per video and needs an upstream
artifact.

## `design.md` (markdown) is the brand source of truth
**Decision:** Brand values live in `brands/default/design.md` —
human-readable markdown with hex codes, fonts, spacing, and a "design
philosophy" paragraph. The scaffold script copies this into each project
as `design.md`.

**Why:** Matches the convention shown in the reference workflow.
Markdown lets the design philosophy live alongside the tokens, which
helps the agent make style judgment calls. JSON would force everything
into key-value form, losing the prose context.

**Rejected:** JSON-only brand spec.

## ElevenLabs Scribe is the primary transcription path
**Decision:** Transcription goes through ElevenLabs Scribe via the API
key in `.env`. Whisper (bundled with `/hyperframes-media`) stays as the
offline fallback. `.env.example` marks `ELEVENLABS_API_KEY` as REQUIRED.

**Why:** Better accuracy on conversational audio, faster, no local model
download. Whisper still has a role when offline or when the user wants
to skip the API spend.

**Rejected:** Whisper-only. Slower and less accurate on noisy/
conversational source material, which is the typical use case.

## Snapshot review is the agent's primary self-check, not full render
**Decision:** Between motion-board sign-off and full render, the agent
runs `npx hyperframes snapshot` and reviews PNG keyframes. Full
`npm run render` only after snapshots pass.

**Why:** Snapshots are cheap; renders aren't. The reference video shows
the agent self-verifying frame by frame on full renders — that's
expensive when two of three iterations were unnecessary. Snapshots catch
the obvious class of bugs (overlapping text, wrong-tile arrows, off-beat
motion) at a fraction of the cost.

**Rejected:** full render → review → render again loop. Documented as
the rabbit-hole failure mode in `memory/prompting.md` and `CLAUDE.md`.

## Use HyperFrames as the authoring + render layer
**Decision:** All video editing in this repo goes through HyperFrames
(HeyGen, open-source, Apache 2.0). Compositions are HTML + CSS +
seekable animation; renders are MP4 via local Puppeteer + FFmpeg.

**Why:** HTML is a format the agent can author and lint directly.
The producer is deterministic (identical inputs → identical frames).
MP4 is the deliverable; no NLE round-trip.

**Rejected:**
- Tools focused on AI-generated voice + Remotion — different goal
  (GENERATE from scratch vs EDIT existing footage).
- Direct CapCut / Premiere workflow — proprietary schemas, manual sync
  steps, not agent-friendly.

## Skills installed via `npx hyperframes skills`
**Decision:** Skills live in `.agents/skills/`, symlinked into
`.claude/skills/`. Both directories are `.gitignore`d.

**Why:** They are large, machine-specific, and updated independently of
the repo via the HyperFrames CLI. Re-installing on a new machine is one
command. Committing them would bloat the repo and risk drift.

**Rejected:** committing skills to lock a known-good version. If a future
HyperFrames upgrade breaks compositions, pin the CLI version in each
project's `package.json` (every scaffold pins a specific version).

## One HyperFrames project per video, all under `projects/`
**Decision:** Each video gets its own self-contained directory under
`projects/`. Two starter scaffolds (`sample-landscape`, `sample-portrait`)
demonstrate both orientations.

**Why:** HyperFrames projects are small and self-contained, but they
share brand + memory + agent context. A single workspace with many
projects lets the agent reuse `CLAUDE.md`, `brands/`, and `memory/`
across videos without copying.

**Rejected:** one repo per video. Too much overhead; loses the shared
brand and decisions log.
