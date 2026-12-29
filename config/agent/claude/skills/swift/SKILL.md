---
name: swift-development
description: Use for general Swift language and API design, value semantics, ownership, memory layout and cross-platform code. For actor isolation and async diagnostics use swift-concurrency.
allowed-tools: [Read, Glob, Grep]
---

# Swift development

Check the target's compiler, language mode, supported platforms and project conventions. Keep changes compatible with the oldest supported toolchain. Treat examples using newer syntax as conditional.

Choose one guide for the question.

- For compiler diagnostics about actors, tasks, Sendable and async calls use `swift-concurrency`. Start with the exact diagnostic and its isolation boundary.
- For examples of task groups, cancellation or callback bridges see `concurrency-patterns/SKILL.md`.
- For an explicit Swift 6.2 concurrency settings migration see `concurrency/SKILL.md`.
- For fixed-size storage, InlineArray and Span see `memory/SKILL.md`. Measure before optimizing.

Prefer the target's own build and test commands. Check affected call sites when changing an API.
