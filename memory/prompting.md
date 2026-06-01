# Prompting playbook

Distilled from the reference workflow (Softgirlnocode's "How I use AI to
edit my videos") + iteration on this repo. Read this before writing any
motion-board entry or composition.

## 1. Broad creative direction first, then details

The biggest lever. Tell the agent the *vibe* and *shape* before the
specific beats. Then layer in beat-by-beat instructions on the motion
board. Going straight from raw transcript to detailed HTML produces
drift and triggers the self-verification rabbit hole.

**Good opener:**
> Modern editorial vibe. One warm accent color against near-black. Text-
> driven, sparse motion — one animation per beat, max. Hero question
> opens the video; lower-thirds appear when I introduce a tool by name.

**Then:**
> - 0:00–0:02.4 — hero question slides up from bottom.
> - 0:14.0–0:18.2 — three tool icons fly in stagger 200ms.

## 2. Research motion vocabulary before prompting

Use Perplexity (or any research-mode LLM) to pull professional motion-
design vocabulary you can hand the agent. Search:

> List the professional vocabulary motion designers use to describe
> animation: easing types, transition names, motion principles. Group by
> category.

Then feed your draft prompt back through with: "Rewrite this using the
vocabulary above, preserving timing."

You go from "the text comes in nicely" to "the headline rises with an
out-expo ease over 600ms, body copy follows on a 150ms stagger."

The agent acts on the precise prompt; the vague prompt rabbit-holes.

## 3. Snapshot before render

Always:

```bash
npx hyperframes snapshot
```

Read the PNGs. Look for:
- Overlapping text (the most common bug)
- Arrows / pointers landing on the wrong tile
- Text trapped behind a video crop
- Off-beat motion (animation starts before the word, or hangs after)
- Logo/wordmark cut off by safe-area padding

Full render only after snapshots pass. This is the cheap self-check; a
full render is the expensive one.

## 4. Cap the self-verification loop at 2

The agent can spend hours queueing render → review → re-render → review.
Sometimes the "issue" it flagged isn't an issue. If two passes haven't
converged, **stop and ask the user**. Show the snapshot, describe what
the agent thinks is wrong, ask for redirect.

Sign of a rabbit hole: each draft fixes the previous "error" but the new
draft introduces a different "error" of the same class. That's a
prompting problem, not a rendering problem.

## 5. Split-screen layouts: be explicit about crop

Split screens are the most error-prone layout. Always specify:
- Source video crop (left half? right? a specific aspect ratio?)
- Safe area for the animated side
- Vertical alignment (top, center, bottom)
- Padding from the split line

> Split screen: source video occupies left 60% (1152×1080), cropped from
> center. Right 40% is animation surface with 96px padding. Vertical
> center align.

## 6. One project per video — don't share scaffolds

The agent can recognize sibling projects and reuse their motion board.
That's good when it pulls house style (`design.md`); bad when it copies
beats from a completely different video. **Always have it re-transcribe
the new source.** If the motion board comes back looking like a
neighbour's, ask: "What transcript did you use? Show me
`transcripts/source.json`."

## 7. ElevenLabs > Whisper, but be explicit

If `ELEVENLABS_API_KEY` is set, the agent should use it. It sometimes
falls back to Whisper silently. Verify by checking which transcription
service the media skill calls in its first response. If it picks Whisper:

> Use ElevenLabs Scribe via the API key in .env. Don't use Whisper.

## 8. Drop creative direction into design.md, not the prompt

If you tell the agent "use orange accents" in every prompt, it'll
forget. Put it in `brands/default/design.md` once; future scaffolds
inherit it. The prompt is for *this video's* shape, not the brand.

## 9. The motion board is the contract

When the user signs off on the motion board, the agent's job is to
render that board faithfully — not to improve on it. If the agent thinks
a beat needs a different treatment, surface it as a question before
authoring, not as a unilateral change.

## 10. Long context helps; switch agents if needed

Codex offers a longer context window which helps when motion boards get
long. This repo works with both Claude Code and Codex — universal
skills, both `CLAUDE.md` and `AGENTS.md` in each scaffold. If a motion
board hits ~50+ beats, expect the agent to start forgetting earlier
beats. Either split the project into intro/body/outro sub-projects or
move to a higher-context model.

## 11. Check the source before planning overlays

Many source videos already have burned-in graphics (title cards, lower
thirds, app UI mocks in product shots). Before drafting the motion board,
have the agent extract reference frames from the source at key moments:

```bash
ffmpeg -ss 0.5 -i assets/source.mov -frames:v 1 snapshots/source-0.5.jpg
ffmpeg -ss 12  -i assets/source.mov -frames:v 1 snapshots/source-12.jpg
# ... etc
```

Then read those frames and *plan overlays that complement, not compete*.
A title card already on screen 0:00–0:10 means your "hero intro
typography" beat should be skipped or moved to 0:10+. Phone product mocks
on the right side of the frame mean chips go on the left side at that
beat.
