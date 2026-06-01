#!/usr/bin/env bash
# new-project.sh — scaffold a HyperFrames project under projects/ with the
# default design system copied in and a motion-board.md skeleton.
#
# Usage:
#   scripts/new-project.sh <name> [landscape|portrait] [example]
#
# Examples:
#   scripts/new-project.sh launch-teaser portrait warm-grain
#   scripts/new-project.sh demo-walkthrough landscape blank

set -euo pipefail

REPO_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECTS_DIR="$REPO_ROOT/projects"
DESIGN_FILE="$REPO_ROOT/brands/default/design.md"

NAME="${1:?usage: new-project.sh <name> [landscape|portrait] [example]}"
RES="${2:-landscape}"
EXAMPLE="${3:-warm-grain}"

if [[ ! -f "$DESIGN_FILE" ]]; then
  echo "error: $DESIGN_FILE not found" >&2
  exit 1
fi

mkdir -p "$PROJECTS_DIR"
cd "$PROJECTS_DIR"

npx --yes hyperframes@latest init "$NAME" \
  --example "$EXAMPLE" \
  --resolution "$RES" \
  --non-interactive \
  --skip-transcribe \
  --skip-skills

PROJECT_DIR="$PROJECTS_DIR/$NAME"

mkdir -p "$PROJECT_DIR/assets" "$PROJECT_DIR/transcripts" "$PROJECT_DIR/snapshots"

# Drop in the design system the agent will read at author time.
cp "$DESIGN_FILE" "$PROJECT_DIR/design.md"

# Copy the local brand assets (fonts + logo) into the project so the
# composition can reference assets/fonts/fonts.css with no external
# requests. The HyperFrames linter flags Google Fonts <link>s.
BRAND_ASSETS_DIR="$REPO_ROOT/brands/default/assets"
if [[ -d "$BRAND_ASSETS_DIR/fonts" ]]; then
  mkdir -p "$PROJECT_DIR/assets/fonts"
  cp "$BRAND_ASSETS_DIR/fonts"/*.woff2 "$PROJECT_DIR/assets/fonts/" 2>/dev/null || true
  [[ -f "$BRAND_ASSETS_DIR/fonts/fonts.css" ]] && cp "$BRAND_ASSETS_DIR/fonts/fonts.css" "$PROJECT_DIR/assets/fonts/"
fi
if [[ -d "$BRAND_ASSETS_DIR/logo" ]]; then
  mkdir -p "$PROJECT_DIR/assets/logo"
  cp -R "$BRAND_ASSETS_DIR/logo/." "$PROJECT_DIR/assets/logo/" 2>/dev/null || true
fi

# Motion board scaffold — the contract for the agent.
cat > "$PROJECT_DIR/motion-board.md" <<'EOF'
# Motion board

> The beat-by-beat plan for this video. Edit this with the user BEFORE
> writing any composition HTML. The agent renders this board faithfully —
> deviations need to be flagged as questions, not silent changes.

## Creative direction

_Vibe in 1–3 sentences. What the video should feel like. Reference
`design.md` for color/type/motion tokens._

## Beats

_Each beat maps a transcript range to one animation cue. Format:_

```
- **MM:SS.f – MM:SS.f** — "quoted transcript text"
  Description of the animation: what enters, from where, easing, duration.
```

_Replace this section with real beats from `transcripts/source.json` once
the source video is transcribed._
EOF

# Stub note in transcripts/ so the agent knows where to put the JSON.
cat > "$PROJECT_DIR/transcripts/README.md" <<'EOF'
# Transcripts

Drop the source video into `assets/source.mp4`, then have the agent run
`/hyperframes-media` to transcribe with ElevenLabs Scribe (preferred) or
Whisper (fallback). Output should land here as:

- `source.json` — word-level timestamps (used by the motion board)
- `source.srt`  — subtitles (optional, for captions composition)
EOF

echo
echo "✓ Project scaffolded: projects/$NAME"
echo "  ├─ design.md         (copied from brands/default/)"
echo "  ├─ motion-board.md   (edit with the user before authoring)"
echo "  ├─ transcripts/      (transcribe source.mp4 first)"
echo "  └─ snapshots/        (snapshots for self-review)"
echo
echo "Next:"
echo "  1. Drop the source video at projects/$NAME/assets/source.mp4"
echo "  2. Open this directory in Claude Code or Codex"
echo "  3. Ask: 'Transcribe the source with ElevenLabs, then draft the motion board'"
echo "  4. cd projects/$NAME && npm run dev      # preview (run_in_background)"
echo "  5. cd projects/$NAME && npm run render   # output MP4"
