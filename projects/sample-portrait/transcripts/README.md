# Transcripts

Drop the source video into `assets/source.mp4`, then have the agent run
`/hyperframes-media` to transcribe with ElevenLabs Scribe (preferred) or
Whisper (fallback). Output should land here as:

- `source.json` — word-level timestamps (used by the motion board)
- `source.srt`  — subtitles (optional, for captions composition)
