# TODO

Pick the top unblocked item unless the user says otherwise. Strike when done,
add follow-ups.

## First-time setup

- [ ] **Copy `.env.example` → `.env`** and add `ELEVENLABS_API_KEY`.
  Sign up at <https://elevenlabs.io>, grab a key from
  Developer → API Keys.
- [ ] **Edit `brands/default/design.md`** with your real brand values —
  colors, fonts, design philosophy paragraph. Drop wordmark/icon SVGs
  into `brands/default/assets/logo/` if you have them. Replace the
  example `Syne` + `Wix Madefor Text` fonts with your own under
  `brands/default/assets/fonts/`.
- [ ] **Run `npx hyperframes skills`** from the repo root to install
  the HyperFrames agent skills.
- [ ] **Run `npx hyperframes doctor`** to verify system deps
  (Node 22+, ffmpeg, Chrome).

## First video

- [ ] **Drop a source video** into `inbox/<topic>/source.mp4`.
- [ ] **Scaffold the project:**
  `scripts/new-project.sh <video_name> portrait warm-grain`
  (or `landscape` for 1920×1080).
- [ ] **Transcribe** with the agent using `/hyperframes-media` →
  ElevenLabs Scribe.
- [ ] **Draft the motion board** with the agent. Iterate until aligned.
- [ ] **Author HTML** only after the motion board is signed off.
- [ ] **Snapshot-review** with `npx hyperframes snapshot` before
  full render.
- [ ] **Render** with `npm run render`. Copy result to `output/`.

## Soon

- [ ] **Upgrade Node to 22+** if running Node 20:
  `brew install node@22 && brew link --overwrite node@22`.
- [ ] **Add `scripts/render-all.sh`** to lint + snapshot + render every
  project under `projects/` and copy results into `output/`.
- [ ] **Drop seed motion-board examples** into `examples/` so the agent
  has working patterns to copy when authoring.
- [ ] **Decide on cloud-vs-local render policy.** When does it make sense
  to `npm run publish` or use `hyperframes cloud`? Document in
  `docs/render-strategy.md`.
