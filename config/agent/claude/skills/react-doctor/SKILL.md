---
name: react-doctor
description: Use for an explicit React Doctor audit or a required repository React Doctor check. Skip routine React edits and unrelated reviews.
metadata:
  version: "1.0.0"
---

# React Doctor

Run the repository's check or a pinned local executable from the target package or with its workspace filter. Check its supported flags. For a change review use `--verbose --diff` with the intended base. Scan the full project only when requested. If the tool is unavailable, report the gap and use the project's existing checks. Never download a missing executable automatically.

Prioritize reproducible accessibility, correctness and performance issues. Separate new findings from existing ones. Keep audit-only requests read-only and verify any authorized fixes with the same check.
