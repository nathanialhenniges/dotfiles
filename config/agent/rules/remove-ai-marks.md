## Local metadata cleanup

`/remove-ai-marks` is an on-demand helper for inspecting and cleaning supported
file metadata in content Nathanial owns or is authorized to process. It uses
the scripts bundled with the installed skill. It does not need or start an HTTP
service, Docker container, or background daemon.

Inspect first, preserve the original, and write cleaned output to a separate
path. Report the metadata removed and any unavailable checks. Cleaning may
remove useful authorship, licensing, capture, editing, or C2PA Content
Credentials.

This is best-effort metadata cleanup, not a universal watermark remover. It
cannot guarantee removal of pixel, audio, video, or statistical text marks, and
a clean inspection does not prove human authorship. Do not rewrite prose to
evade AI detectors. Do not process source code, tests, translations, or
intentional Unicode unless the user specifically asks to inspect a known
metadata issue.

Use only for the user's own content or content they are authorized to process.
