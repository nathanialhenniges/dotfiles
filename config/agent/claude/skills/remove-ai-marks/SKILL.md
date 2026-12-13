---
name: remove-ai-marks
description: >
  Inspect and remove supported file metadata locally, on demand, from content
  the user owns or is authorized to process. Use for EXIF, XMP, C2PA, and
  document metadata cleanup, or when the user invokes /remove-ai-marks. This
  does not remove or detect every AI watermark, rewrite text to evade detectors,
  or prove human authorship.
---

# Local metadata cleanup

This skill uses the scripts bundled in this skill directory. It requires no
HTTP service, Docker container, daemon, API key, or network connection.

## Inspect

Resolve `SKILL_DIR` to this skill's installed directory, then inspect a file:

```bash
python3 "$SKILL_DIR/scripts/inspect_file.py" --json INPUT
```

Summarize findings and limitations before cleaning. Metadata cleanup can remove
useful authorship, licensing, capture, or editing history, including C2PA
Content Credentials. Do not clean without user intent.

## Clean a copy

Write to a new path so the original remains intact:

```bash
python3 "$SKILL_DIR/scripts/clean_file.py" INPUT -o OUTPUT
python3 "$SKILL_DIR/scripts/inspect_file.py" --json OUTPUT
```

Choose an output path with the same extension in a separate location or with a
`.cleaned` suffix. Never overwrite the original unless the user specifically
asks. Review the output and report which metadata the tool says it removed and
which checks were unavailable.

For plain text, the bundled cleaner only handles supported suspicious Unicode
characters; it does not rewrite prose or remove statistical text watermarks.
Do not alter intentional Unicode in source code, tests, translations, or string
literals. Do not run over source code unless specifically asked to inspect or
clean a known metadata issue.

## Limits

- This is best-effort metadata cleanup for formats supported by the bundled
  scripts. It is not a universal AI-watermark remover.
- It does not guarantee removal of marks embedded in image pixels, audio,
  video, or statistical patterns in generated text.
- A clean inspection result does not prove a file was human-created or that all
  provenance signals are absent.
- Use only on the user's own content or content they are authorized to process.
- No service should be started or contacted for this workflow.
