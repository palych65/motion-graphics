# motion-graphics

An AI-driven **video editing** workspace template. **HyperFrames** (HeyGen's
HTML → MP4 framework) + **Claude Code** or **Codex** + a small set of
conventions on top:

- A **motion-board-first** workflow where the agent agrees on beat-by-beat
  animation cues with you *before* writing any HTML, tied to a word-level
  transcript.
- A **`design.md` brand contract** copied into every scaffolded project so
  colors, fonts, and motion easing are consistent across videos.
- A **scaffold script** that wraps `hyperframes init` and drops a project
  ready to fill in.
- A documented **render workaround** for machines without a discrete GPU
  (overlay-only WebM + ffmpeg composite).

Inspired by [Softgirlnocode's "How I use AI to edit my videos"](https://youtu.be/twaDQ0uwJak),
which demos this exact pattern with HeyGen's [HyperFrames](https://hyperframes.heygen.com/).

## What's in here

```
.
├── CLAUDE.md                  # agent guidance — start here
├── ARCHITECTURE.md            # full pipeline + module boundaries
├── brands/default/design.md   # fonts, colors, spacing, design philosophy
├── inbox/<topic>/             # raw drops: source videos, images, audio
├── projects/<video_name>/     # one HyperFrames project per video
│   ├── sample-landscape/      # 1920×1080 scaffold (long-form YouTube)
│   └── sample-portrait/       # 1080×1920 scaffold (Reels / Shorts / TikTok)
├── output/                    # rendered MP4s
├── examples/                  # reference compositions to copy from
├── scripts/new-project.sh     # wraps `hyperframes init` + design.md + motion-board
├── memory/                    # decisions, learnings, prompting, todo
└── docs/                      # runbooks
```

## Quickstart

### 1. Install dependencies

```bash
# clone this repo
git clone <your-fork-url> motion-graphics && cd motion-graphics

# install HyperFrames skills (one-time, into ./.agents/skills + ./.claude/skills)
npx --yes hyperframes@latest skills

# verify system deps (Node 22+, ffmpeg, Chrome)
npx hyperframes doctor
```

### 2. Configure secrets

```bash
cp .env.example .env
# Edit .env and add ELEVENLABS_API_KEY (https://elevenlabs.io → Developer → API Keys)
```

### 3. Edit the brand

`brands/default/design.md` ships with placeholder colors and fonts. Replace
with your own palette, fonts (drop `.woff2` files into
`brands/default/assets/fonts/`), and a 1–3 sentence design philosophy.

### 4. Make a video

```bash
# drop source footage
mkdir -p "inbox/my-first-video"
cp /path/to/source.mp4 "inbox/my-first-video/"

# scaffold a project
scripts/new-project.sh my-first-video portrait warm-grain
# → projects/my-first-video/  (with design.md + motion-board.md + transcripts/)

# open the repo in Claude Code or Codex, then:
#   1. Ask the agent to transcribe with ElevenLabs Scribe
#   2. Iterate on motion-board.md until you're aligned
#   3. Ask the agent to author the compositions
#   4. Snapshot-review, then render
```

## Inside Claude Code or Codex

Useful slash commands (after `npx hyperframes skills`):

- `/hyperframes` — author compositions
- `/hyperframes-cli` — init, lint, preview, render, doctor
- `/hyperframes-media` — TTS (Kokoro), transcribe (ElevenLabs/Whisper), bg removal
- `/gsap`, `/lottie`, `/three`, `/css-animations`, `/tailwind`, `/animejs` — motion libraries
- `/website-to-hyperframes` — turn a URL into a video

Prompt example:

> Using /hyperframes, transcribe `inbox/launch-teaser/source.mp4` with
> ElevenLabs, then draft a motion board with beat-by-beat animation cues
> for a 30-second launch teaser. Pull style from `brands/default/design.md`.
> Wait for me to sign off the motion board before authoring HTML.

## The motion-board-first workflow

The single most important convention in this repo. **Don't let the agent
go straight from transcript to HTML.** Have it draft the motion board
first, in the form of a beat-by-beat plan:

```markdown
- **0:00.0 – 0:02.4** — "Did you know you're probably burning tokens…"
  Hero question slides up from bottom, primary color, large display weight.
- **0:02.4 – 0:05.1** — "…the MCP tax"
  Lower-third label "MCP tax" — accent color, fades in word by word.
- **0:14.0 – 0:18.2** — "G Drive, Notion, Gmail"
  Three icons fly in from the right, settle in a row, stagger 200ms.
```

Review it, iterate it with the agent, sign off. *Then* the agent writes
HTML. This is the difference between professional output and a
self-verification rabbit hole. See [memory/prompting.md](memory/prompting.md).

## License

[MIT](LICENSE) — fork it, ship videos with it, make it yours.

## Acknowledgements

- [HyperFrames](https://hyperframes.heygen.com/) by HeyGen — Apache 2.0
- [Syne](https://fonts.google.com/specimen/Syne) by Bonjour Monde — SIL OFL
- [Wix Madefor Text](https://fonts.google.com/specimen/Wix+Madefor+Text) by Wix — SIL OFL
- Workflow inspiration: [Softgirlnocode on YouTube](https://www.youtube.com/@Softgirlnocode)
